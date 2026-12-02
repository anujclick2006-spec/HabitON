package com.habiton.app.alarms

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import java.time.ZoneId

/**
 * Coordinates scheduling, updating, cancelling, and reconciling native
 * `AlarmManager` triggers and honest notification fallbacks.
 */
class AlarmScheduler(
    private val context: Context,
    private val alarmManager: AlarmManager =
        context.getSystemService(Context.ALARM_SERVICE) as AlarmManager,
    private val store: AlarmStore = AlarmStore(context),
) {
    fun checkPermissions(): Map<String, Any?> {
        val exactGranted = canScheduleExactAlarms()
        val notificationsGranted = AlarmNotificationManager.hasNotificationPermission(context)
        val canScheduleNative = exactGranted && notificationsGranted
        val requiresSettings = !exactGranted || !notificationsGranted
        val message = when {
            canScheduleNative ->
                "Exact alarms and notifications are enabled for reliable habit alarms."
            !notificationsGranted && !exactGranted ->
                "Notifications and exact alarms are disabled. Grant permissions to enable habit alarms."
            !notificationsGranted ->
                "Notifications are disabled. Android requires notification permission for alarm controls."
            else ->
                "Exact alarm permission is disabled. Reminders will use inexact notification fallback if enabled."
        }
        return mapOf(
            "exactAlarmGranted" to exactGranted,
            "notificationsGranted" to notificationsGranted,
            "canScheduleNativeAlarm" to canScheduleNative,
            "requiresUserSettings" to requiresSettings,
            "isSupported" to true,
            "platform" to "android",
            "alarmKitStatus" to "unavailable",
            "statusMessage" to message,
        )
    }

    fun canScheduleExactAlarms(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            alarmManager.canScheduleExactAlarms()
        } else {
            true
        }
    }

    fun openAlarmPermissionSettings(): Boolean {
        val packageUri = Uri.parse("package:${context.packageName}")
        val intents = buildList {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !canScheduleExactAlarms()) {
                add(
                    Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                        data = packageUri
                    },
                )
            }
            if (!AlarmNotificationManager.hasNotificationPermission(context) &&
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
            ) {
                add(
                    Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                        putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
                    },
                )
            }
            add(
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = packageUri
                },
            )
        }

        for (candidate in intents) {
            candidate.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            try {
                context.startActivity(candidate)
                return true
            } catch (_: Exception) {
                // Try next fallback settings screen.
            }
        }
        return false
    }

    fun scheduleAlarm(
        spec: AlarmSpec,
        nowUtcMillis: Long = System.currentTimeMillis(),
    ): Map<String, Any?> {
        // Cancel existing primary PendingIntent before registering replacement.
        cancelPendingIntents(spec.habitId, includeSnooze = false)

        val effectiveZone = NextTriggerCalculator.resolveZoneId(spec.timezoneId).id
        val normalizedSpec = spec.copy(timezoneId = effectiveZone)
        val platformAlarmId = AlarmIdMapper.primaryRequestCode(spec.habitId).toString()

        val nextTriggerUtcMillis = NextTriggerCalculator.computeNextTriggerUtcMillis(
            nowUtcMillis = nowUtcMillis,
            timezoneId = effectiveZone,
            hour = normalizedSpec.hour,
            minute = normalizedSpec.minute,
            weekdays = normalizedSpec.weekdays,
        )

        if (nextTriggerUtcMillis == null) {
            store.saveSpec(normalizedSpec, "schedulingError", null)
            return mapOf(
                "habitId" to normalizedSpec.habitId,
                "platformAlarmId" to platformAlarmId,
                "deliveryMode" to "schedulingError",
                "success" to false,
                "timezoneId" to effectiveZone,
                "errorCode" to "no_upcoming_occurrence",
                "errorMessage" to "Unable to compute a valid upcoming alarm trigger.",
            )
        }

        val canExact = canScheduleExactAlarms()
        val canNotify = AlarmNotificationManager.hasNotificationPermission(context)

        if (canExact && canNotify) {
            val pendingIntent = buildPrimaryPendingIntent(
                habitId = normalizedSpec.habitId,
                isFallback = false,
            )
            try {
                scheduleExactAlarmClock(
                    triggerAtMillis = nextTriggerUtcMillis,
                    habitId = normalizedSpec.habitId,
                    triggerPendingIntent = pendingIntent,
                )
                store.saveSpec(normalizedSpec, "nativeAlarm", nextTriggerUtcMillis)
                return mapOf(
                    "habitId" to normalizedSpec.habitId,
                    "platformAlarmId" to platformAlarmId,
                    "deliveryMode" to "nativeAlarm",
                    "success" to true,
                    "nextTriggerUtcMillis" to nextTriggerUtcMillis,
                    "timezoneId" to effectiveZone,
                )
            } catch (_: SecurityException) {
                // Permission was revoked concurrently; fall through to fallback/denied path.
            }
        }

        if (normalizedSpec.notificationEnabled && canNotify) {
            val fallbackIntent = buildPrimaryPendingIntent(
                habitId = normalizedSpec.habitId,
                isFallback = true,
            )
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                nextTriggerUtcMillis,
                fallbackIntent,
            )
            store.saveSpec(normalizedSpec, "notificationFallback", nextTriggerUtcMillis)
            return mapOf(
                "habitId" to normalizedSpec.habitId,
                "platformAlarmId" to platformAlarmId,
                "deliveryMode" to "notificationFallback",
                "success" to true,
                "nextTriggerUtcMillis" to nextTriggerUtcMillis,
                "timezoneId" to effectiveZone,
            )
        }

        store.saveSpec(normalizedSpec, "permissionDenied", null)
        val errorCode = if (!canNotify) "notifications_denied" else "exact_alarm_denied"
        return mapOf(
            "habitId" to normalizedSpec.habitId,
            "platformAlarmId" to platformAlarmId,
            "deliveryMode" to "permissionDenied",
            "success" to false,
            "timezoneId" to effectiveZone,
            "errorCode" to errorCode,
            "errorMessage" to "Missing required exact-alarm or notification permissions.",
        )
    }

    fun scheduleSnooze(
        habitId: String,
        explicitMinutes: Int? = null,
    ): Boolean {
        val spec = store.getSpec(habitId) ?: return false
        val minutes = (explicitMinutes ?: spec.snoozeDurationMinutes).let {
            if (it == 10) 10 else 5
        }
        val triggerAtMillis = System.currentTimeMillis() + minutes * 60_000L

        cancelPendingIntentOnly(buildSnoozePendingIntent(habitId, isFallback = false))
        val canExact = canScheduleExactAlarms()
        val canNotify = AlarmNotificationManager.hasNotificationPermission(context)

        return if (canExact && canNotify) {
            try {
                scheduleExactAlarmClock(
                    triggerAtMillis = triggerAtMillis,
                    habitId = "snooze:$habitId",
                    triggerPendingIntent = buildSnoozePendingIntent(habitId, isFallback = false),
                )
                store.setSnoozeUntil(habitId, triggerAtMillis)
                true
            } catch (_: SecurityException) {
                scheduleFallbackSnooze(spec, triggerAtMillis, canNotify)
            }
        } else {
            scheduleFallbackSnooze(spec, triggerAtMillis, canNotify)
        }
    }

    private fun scheduleFallbackSnooze(
        spec: AlarmSpec,
        triggerAtMillis: Long,
        canNotify: Boolean,
    ): Boolean {
        if (!spec.notificationEnabled || !canNotify) return false
        alarmManager.setAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            triggerAtMillis,
            buildSnoozePendingIntent(spec.habitId, isFallback = true),
        )
        store.setSnoozeUntil(spec.habitId, triggerAtMillis)
        return true
    }

    fun cancelAlarm(habitId: String): Boolean {
        val existed = store.getSpec(habitId) != null || store.getKnownHabitIds().contains(habitId)
        cancelPendingIntents(habitId, includeSnooze = true)
        AlarmPlaybackService.stopHabitAlarm(context, habitId)
        AlarmNotificationManager.cancelNotification(context, habitId)
        store.removeHabit(habitId)
        return existed
    }

    fun cancelAllHabitAlarms(): Int {
        val ids = store.getKnownHabitIds().toList()
        for (id in ids) {
            cancelPendingIntents(id, includeSnooze = true)
            AlarmNotificationManager.cancelNotification(context, id)
        }
        AlarmPlaybackService.stopAllAlarms(context)
        store.clearAll()
        return ids.size
    }

    fun findCoDueFallbackSpecs(
        nowUtcMillis: Long,
        primaryHabitId: String,
    ): List<AlarmSpec> {
        val allSpecs = store.getAllSpecs()
        val candidates = allSpecs.map { spec ->
            Triple(
                spec.habitId,
                store.getDeliveryMode(spec.habitId),
                store.getNextTriggerUtcMillis(spec.habitId),
            )
        }
        val coDueIds = NextTriggerCalculator.findCoDueFallbackHabitIds(
            nowUtcMillis = nowUtcMillis,
            primaryHabitId = primaryHabitId,
            candidates = candidates,
        ).toSet()
        return allSpecs.filter { coDueIds.contains(it.habitId) }
    }

    private fun scheduleExactAlarmClock(
        triggerAtMillis: Long,
        habitId: String,
        triggerPendingIntent: PendingIntent,
    ) {
        val launchIntent = context.packageManager
            .getLaunchIntentForPackage(context.packageName)
            ?.apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
        val showIntent = PendingIntent.getActivity(
            context,
            AlarmIdMapper.primaryRequestCode("show:$habitId"),
            launchIntent ?: Intent(),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        alarmManager.setAlarmClock(
            AlarmManager.AlarmClockInfo(triggerAtMillis, showIntent),
            triggerPendingIntent,
        )
    }

    fun getScheduledAlarms(): List<Map<String, Any?>> {
        val specs = store.getAllSpecs()
        return specs.map { spec ->
            val mode = store.getDeliveryMode(spec.habitId)
            val isPending = lookupExistingPendingIntent(spec.habitId) != null &&
                (mode == "nativeAlarm" || mode == "notificationFallback")
            mapOf(
                "habitId" to spec.habitId,
                "platformAlarmId" to AlarmIdMapper.primaryRequestCode(spec.habitId).toString(),
                "deliveryMode" to mode,
                "isPending" to isPending,
                "nextTriggerUtcMillis" to store.getNextTriggerUtcMillis(spec.habitId),
                "hour" to spec.hour,
                "minute" to spec.minute,
                "weekdays" to spec.weekdays,
                "timezoneId" to spec.timezoneId,
            )
        }
    }

    fun reconcileScheduledAlarms(desiredSpecs: List<AlarmSpec>): Map<String, Any?> {
        val desiredIds = desiredSpecs.map { it.habitId }.toSet()
        val staleIds = store.getKnownHabitIds().filter { !desiredIds.contains(it) }
        val cancelledIds = mutableListOf<String>()
        for (staleId in staleIds) {
            if (cancelAlarm(staleId)) {
                cancelledIds.add(staleId)
            }
        }

        val results = desiredSpecs.map { spec ->
            scheduleAlarm(spec)
        }

        return mapOf(
            "results" to results,
            "cancelledHabitIds" to cancelledIds,
            "scheduledAlarms" to getScheduledAlarms(),
            "permissionState" to checkPermissions(),
        )
    }

    fun rescheduleAllFromStore(useSystemTimezone: Boolean) {
        val currentTz = ZoneId.systemDefault().id
        val specs = store.getAllSpecs()
        for (spec in specs) {
            val updatedSpec = if (useSystemTimezone) {
                spec.copy(timezoneId = currentTz)
            } else {
                spec
            }
            scheduleAlarm(updatedSpec)
        }
    }

    private fun cancelPendingIntents(habitId: String, includeSnooze: Boolean) {
        cancelPendingIntentOnly(buildPrimaryPendingIntent(habitId, isFallback = false))
        if (includeSnooze) {
            cancelPendingIntentOnly(buildSnoozePendingIntent(habitId, isFallback = false))
            store.setSnoozeUntil(habitId, null)
        }
    }

    private fun cancelPendingIntentOnly(pendingIntent: PendingIntent) {
        alarmManager.cancel(pendingIntent)
        pendingIntent.cancel()
    }

    private fun lookupExistingPendingIntent(habitId: String): PendingIntent? {
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            action = AlarmReceiver.ACTION_TRIGGER_HABIT_ALARM
            data = Uri.parse("habiton://alarm/primary/$habitId")
        }
        return PendingIntent.getBroadcast(
            context,
            AlarmIdMapper.primaryRequestCode(habitId),
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun buildPrimaryPendingIntent(
        habitId: String,
        isFallback: Boolean,
    ): PendingIntent {
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            action = AlarmReceiver.ACTION_TRIGGER_HABIT_ALARM
            data = Uri.parse("habiton://alarm/primary/$habitId")
            putExtra(AlarmNotificationManager.EXTRA_HABIT_ID, habitId)
            putExtra(AlarmReceiver.EXTRA_IS_FALLBACK, isFallback)
            putExtra(AlarmReceiver.EXTRA_IS_SNOOZE, false)
        }
        return PendingIntent.getBroadcast(
            context,
            AlarmIdMapper.primaryRequestCode(habitId),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun buildSnoozePendingIntent(
        habitId: String,
        isFallback: Boolean,
    ): PendingIntent {
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            action = AlarmReceiver.ACTION_TRIGGER_HABIT_ALARM
            data = Uri.parse("habiton://alarm/snooze/$habitId")
            putExtra(AlarmNotificationManager.EXTRA_HABIT_ID, habitId)
            putExtra(AlarmReceiver.EXTRA_IS_FALLBACK, isFallback)
            putExtra(AlarmReceiver.EXTRA_IS_SNOOZE, true)
        }
        return PendingIntent.getBroadcast(
            context,
            AlarmIdMapper.snoozeRequestCode(habitId),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
