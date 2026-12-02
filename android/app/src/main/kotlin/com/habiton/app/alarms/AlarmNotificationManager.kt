package com.habiton.app.alarms

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import com.habiton.habit_on.R

/**
 * Manages distinct notification channels and actionable notifications for
 * native foreground alarms vs inexact notification fallbacks.
 */
object AlarmNotificationManager {
    const val CHANNEL_NATIVE_ALARM = "habiton_native_alarms"
    const val CHANNEL_FALLBACK_REMINDER = "habiton_fallback_reminders"

    const val FOREGROUND_SERVICE_NOTIFICATION_ID = 9_901

    fun ensureChannels(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(NotificationManager::class.java) ?: return

        val alarmChannel = NotificationChannel(
            CHANNEL_NATIVE_ALARM,
            "HabitON Alarms",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Active HabitON alarm playback controls (Stop and Snooze)."
            // Audio is handled directly by AlarmPlaybackService via USAGE_ALARM.
            setSound(null, null)
            enableVibration(true)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        }

        val fallbackChannel = NotificationChannel(
            CHANNEL_FALLBACK_REMINDER,
            "HabitON Fallback Reminders",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description =
                "Inexact reminder notifications used when exact alarm permission is unavailable."
            enableVibration(true)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        }

        manager.createNotificationChannel(alarmChannel)
        manager.createNotificationChannel(fallbackChannel)
    }

    fun hasNotificationPermission(context: Context): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) return false
        }
        return NotificationManagerCompat.from(context).areNotificationsEnabled()
    }

    fun buildNativeAlarmNotification(
        context: Context,
        spec: AlarmSpec,
    ): Notification {
        ensureChannels(context)
        val notifId = AlarmIdMapper.notificationId(spec.habitId)

        val stopIntent = Intent(context, AlarmActionReceiver::class.java).apply {
            action = AlarmActionReceiver.ACTION_STOP_ALARM
            putExtra(EXTRA_HABIT_ID, spec.habitId)
        }
        val stopPendingIntent = PendingIntent.getBroadcast(
            context,
            AlarmIdMapper.primaryRequestCode("stop:${spec.habitId}"),
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val snoozeIntent = Intent(context, AlarmActionReceiver::class.java).apply {
            action = AlarmActionReceiver.ACTION_SNOOZE_ALARM
            putExtra(EXTRA_HABIT_ID, spec.habitId)
            putExtra(EXTRA_SNOOZE_MINUTES, spec.snoozeDurationMinutes)
        }
        val snoozePendingIntent = PendingIntent.getBroadcast(
            context,
            AlarmIdMapper.snoozeRequestCode("act:${spec.habitId}"),
            snoozeIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val bodyText = if (!spec.description.isNullOrBlank()) {
            "${spec.description} • Tap Stop or Snooze (${spec.snoozeDurationMinutes}m)"
        } else {
            "HabitON Alarm • Tap Stop or Snooze (${spec.snoozeDurationMinutes}m)"
        }

        return NotificationCompat.Builder(context, CHANNEL_NATIVE_ALARM)
            .setSmallIcon(R.drawable.ic_alarm_notification)
            .setContentTitle(spec.habitName)
            .setContentText(bodyText)
            .setStyle(NotificationCompat.BigTextStyle().bigText(bodyText))
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setSilent(true) // Playback audio is handled by AlarmPlaybackService.
            .setContentIntent(launchAppPendingIntent(context, notifId))
            .addAction(0, "Stop", stopPendingIntent)
            .addAction(
                0,
                "Snooze ${spec.snoozeDurationMinutes}m",
                snoozePendingIntent,
            )
            .build()
    }

    fun showFallbackNotification(context: Context, spec: AlarmSpec) {
        if (!hasNotificationPermission(context)) return
        ensureChannels(context)
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                ?: return
        val notifId = AlarmIdMapper.notificationId(spec.habitId)

        val dismissIntent = Intent(context, AlarmActionReceiver::class.java).apply {
            action = AlarmActionReceiver.ACTION_DISMISS_FALLBACK
            putExtra(EXTRA_HABIT_ID, spec.habitId)
        }
        val dismissPendingIntent = PendingIntent.getBroadcast(
            context,
            AlarmIdMapper.primaryRequestCode("dismiss:${spec.habitId}"),
            dismissIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val snoozeIntent = Intent(context, AlarmActionReceiver::class.java).apply {
            action = AlarmActionReceiver.ACTION_SNOOZE_ALARM
            putExtra(EXTRA_HABIT_ID, spec.habitId)
            putExtra(EXTRA_SNOOZE_MINUTES, spec.snoozeDurationMinutes)
        }
        val snoozePendingIntent = PendingIntent.getBroadcast(
            context,
            AlarmIdMapper.snoozeRequestCode("fb:${spec.habitId}"),
            snoozeIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val body = buildString {
            append("Reminder Notification (Inexact Fallback)")
            if (!spec.description.isNullOrBlank()) {
                append(" • ")
                append(spec.description)
            }
        }

        val notification = NotificationCompat.Builder(context, CHANNEL_FALLBACK_REMINDER)
            .setSmallIcon(R.drawable.ic_alarm_notification)
            .setContentTitle("${spec.habitName} (Reminder)")
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setAutoCancel(true)
            .setContentIntent(launchAppPendingIntent(context, notifId))
            .addAction(0, "Dismiss", dismissPendingIntent)
            .addAction(
                0,
                "Snooze ${spec.snoozeDurationMinutes}m",
                snoozePendingIntent,
            )
            .build()

        manager.notify(notifId, notification)
    }

    fun showOngoingHabitNotification(context: Context, spec: AlarmSpec) {
        if (!hasNotificationPermission(context)) return
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                ?: return
        manager.notify(
            AlarmIdMapper.notificationId(spec.habitId),
            buildNativeAlarmNotification(context, spec),
        )
    }

    fun buildMultiAlarmSummaryNotification(
        context: Context,
        specs: Collection<AlarmSpec>,
    ): Notification {
        ensureChannels(context)
        val stopAllIntent = Intent(context, AlarmActionReceiver::class.java).apply {
            action = AlarmActionReceiver.ACTION_STOP_ALL_ALARMS
        }
        val stopAllPendingIntent = PendingIntent.getBroadcast(
            context,
            9_902,
            stopAllIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val habitNames = specs.joinToString(", ") { it.habitName }
        return NotificationCompat.Builder(context, CHANNEL_NATIVE_ALARM)
            .setSmallIcon(R.drawable.ic_alarm_notification)
            .setContentTitle("${specs.size} HabitON Alarms Active")
            .setContentText(habitNames)
            .setStyle(NotificationCompat.BigTextStyle().bigText(habitNames))
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setSilent(true)
            .setContentIntent(launchAppPendingIntent(context, FOREGROUND_SERVICE_NOTIFICATION_ID))
            .addAction(0, "Stop All", stopAllPendingIntent)
            .build()
    }

    fun buildEmptySafeServiceNotification(context: Context): Notification {
        ensureChannels(context)
        return NotificationCompat.Builder(context, CHANNEL_NATIVE_ALARM)
            .setSmallIcon(R.drawable.ic_alarm_notification)
            .setContentTitle("HabitON")
            .setContentText("Stopping alarm playback")
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setSilent(true)
            .build()
    }

    fun cancelNotification(context: Context, habitId: String) {
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                ?: return
        manager.cancel(AlarmIdMapper.notificationId(habitId))
    }

    private fun launchAppPendingIntent(context: Context, requestCode: Int): PendingIntent? {
        val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?.apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            ?: return null
        return PendingIntent.getActivity(
            context,
            requestCode,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    const val EXTRA_HABIT_ID = "extra_habit_id"
    const val EXTRA_SNOOZE_MINUTES = "extra_snooze_minutes"
}
