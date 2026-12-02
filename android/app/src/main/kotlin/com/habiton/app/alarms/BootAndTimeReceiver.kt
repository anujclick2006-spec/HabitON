package com.habiton.app.alarms

import android.app.AlarmManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Restores stored HabitON alarms after reboot, app updates, clock edits,
 * timezone changes, or exact-alarm permission revocation/grant changes.
 */
class BootAndTimeReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        val scheduler = AlarmScheduler(context)

        when (action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> {
                val updateZone = action == Intent.ACTION_TIMEZONE_CHANGED
                scheduler.rescheduleAllFromStore(useSystemTimezone = updateZone)
            }
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED -> {
                scheduler.rescheduleAllFromStore(useSystemTimezone = false)
            }
        }
    }
}
