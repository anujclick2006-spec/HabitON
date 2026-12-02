package com.habiton.app.alarms

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.content.ContextCompat

/**
 * Fires when an exact `AlarmManager.setAlarmClock` trigger or inexact
 * `setAndAllowWhileIdle` fallback reminder lands.
 *
 * Always reschedules the next recurring weekday occurrence automatically and
 * never marks a habit completed on the user's behalf.
 */
class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val habitId = intent.getStringExtra(AlarmNotificationManager.EXTRA_HABIT_ID) ?: return
        val isFallback = intent.getBooleanExtra(EXTRA_IS_FALLBACK, false)
        val isSnooze = intent.getBooleanExtra(EXTRA_IS_SNOOZE, false)

        val nowMillis = System.currentTimeMillis()
        val store = AlarmStore(context)
        val spec = store.getSpec(habitId) ?: return
        val scheduler = AlarmScheduler(context)

        if (isSnooze) {
            store.setSnoozeUntil(habitId, null)
        } else {
            // Advance past the current trigger minute so clock skew never causes same-minute re-fire.
            scheduler.scheduleAlarm(spec, nowUtcMillis = nowMillis + 65_000L)
        }

        val canNotify = AlarmNotificationManager.hasNotificationPermission(context)
        val canExact = scheduler.canScheduleExactAlarms()

        if (!isFallback && canExact && canNotify) {
            val serviceIntent = Intent(context, AlarmPlaybackService::class.java).apply {
                action = AlarmPlaybackService.ACTION_START_ALARM
                putExtra(AlarmNotificationManager.EXTRA_HABIT_ID, spec.habitId)
                putExtra(
                    AlarmNotificationManager.EXTRA_SNOOZE_MINUTES,
                    spec.snoozeDurationMinutes,
                )
            }
            try {
                ContextCompat.startForegroundService(context, serviceIntent)
                return
            } catch (_: Exception) {
                // Fall back visibly if an OEM blocks foreground service start unexpectedly.
            }
        }

        if (spec.notificationEnabled && canNotify) {
            AlarmNotificationManager.showFallbackNotification(context, spec)
            // Deliver any co-due fallback habits within the Doze window together.
            val coDue = scheduler.findCoDueFallbackSpecs(
                nowUtcMillis = nowMillis,
                primaryHabitId = spec.habitId,
            )
            for (extra in coDue) {
                scheduler.scheduleAlarm(extra, nowUtcMillis = nowMillis + 95_000L)
                if (extra.notificationEnabled) {
                    AlarmNotificationManager.showFallbackNotification(context, extra)
                }
            }
        }
    }

    companion object {
        const val ACTION_TRIGGER_HABIT_ALARM = "com.habiton.app.alarms.ACTION_TRIGGER_HABIT_ALARM"
        const val EXTRA_IS_FALLBACK = "extra_is_fallback"
        const val EXTRA_IS_SNOOZE = "extra_is_snooze"
    }
}
