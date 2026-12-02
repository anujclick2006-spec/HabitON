package com.habiton.app.alarms

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Handles Stop, Stop All, Snooze, and Dismiss notification actions without
 * interrupting unrelated active habit alarms or modifying completion history.
 */
class AlarmActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_STOP_ALL_ALARMS -> {
                val store = AlarmStore(context)
                for (id in store.getKnownHabitIds()) {
                    AlarmNotificationManager.cancelNotification(context, id)
                    store.setSnoozeUntil(id, null)
                }
                AlarmPlaybackService.stopAllAlarms(context)
                return
            }
        }

        val habitId = intent.getStringExtra(AlarmNotificationManager.EXTRA_HABIT_ID) ?: return
        when (intent.action) {
            ACTION_STOP_ALARM -> {
                AlarmPlaybackService.stopHabitAlarm(context, habitId)
                AlarmNotificationManager.cancelNotification(context, habitId)
                AlarmStore(context).setSnoozeUntil(habitId, null)
            }
            ACTION_SNOOZE_ALARM -> {
                val minutes = intent.getIntExtra(
                    AlarmNotificationManager.EXTRA_SNOOZE_MINUTES,
                    5,
                )
                AlarmPlaybackService.stopHabitAlarm(context, habitId)
                AlarmNotificationManager.cancelNotification(context, habitId)
                AlarmScheduler(context).scheduleSnooze(habitId, explicitMinutes = minutes)
            }
            ACTION_DISMISS_FALLBACK -> {
                AlarmNotificationManager.cancelNotification(context, habitId)
            }
        }
    }

    companion object {
        const val ACTION_STOP_ALARM = "com.habiton.app.alarms.ACTION_STOP_ALARM"
        const val ACTION_STOP_ALL_ALARMS = "com.habiton.app.alarms.ACTION_STOP_ALL_ALARMS"
        const val ACTION_SNOOZE_ALARM = "com.habiton.app.alarms.ACTION_SNOOZE_ALARM"
        const val ACTION_DISMISS_FALLBACK = "com.habiton.app.alarms.ACTION_DISMISS_FALLBACK"
    }
}
