package com.habiton.app.alarms

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Handles `MethodChannel('com.habiton/alarms')` invocations from Flutter and
 * delegates runtime notification permission requests through [Activity].
 */
class AlarmMethodChannelHandler(
    private val context: Context,
    private val activityProvider: () -> Activity?,
) : MethodChannel.MethodCallHandler {
    private val scheduler = AlarmScheduler(context)
    private var pendingPermissionResult: MethodChannel.Result? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "requestAlarmPermissions" -> handleRequestPermissions(result)
            "checkAlarmPermissions" -> result.success(scheduler.checkPermissions())
            "openAlarmPermissionSettings" ->
                result.success(scheduler.openAlarmPermissionSettings())
            "scheduleAlarm", "updateAlarm" -> {
                val args = call.arguments as? Map<*, *>
                val spec = args?.let(AlarmSpec::fromMap)
                if (spec == null) {
                    result.error(
                        "invalid_arguments",
                        "Expected a valid habit alarm configuration map.",
                        null,
                    )
                    return
                }
                result.success(scheduler.scheduleAlarm(spec))
            }
            "cancelAlarm" -> {
                val habitId = call.argument<String>("habitId")
                if (habitId.isNullOrBlank()) {
                    result.error("invalid_arguments", "Missing habitId.", null)
                    return
                }
                result.success(scheduler.cancelAlarm(habitId))
            }
            "cancelAllHabitAlarms" -> result.success(scheduler.cancelAllHabitAlarms())
            "getScheduledAlarms" -> result.success(scheduler.getScheduledAlarms())
            "reconcileScheduledAlarms" -> {
                val rawList = call.argument<List<*>>("alarms") ?: emptyList<Any>()
                val specs = rawList.mapNotNull { (it as? Map<*, *>)?.let(AlarmSpec::fromMap) }
                result.success(scheduler.reconcileScheduledAlarms(specs))
            }
            else -> result.notImplemented()
        }
    }

    private fun handleRequestPermissions(result: MethodChannel.Result) {
        val activity = activityProvider()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            activity != null &&
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS,
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            pendingPermissionResult?.error(
                "cancelled",
                "Superseded by a newer permission request.",
                null,
            )
            pendingPermissionResult = result
            ActivityCompat.requestPermissions(
                activity,
                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                REQUEST_POST_NOTIFICATIONS,
            )
            return
        }

        result.success(scheduler.checkPermissions())
    }

    fun onRequestPermissionsResult(requestCode: Int): Boolean {
        if (requestCode != REQUEST_POST_NOTIFICATIONS) return false
        val callback = pendingPermissionResult ?: return false
        pendingPermissionResult = null
        callback.success(scheduler.checkPermissions())
        return true
    }

    companion object {
        const val CHANNEL_NAME = "com.habiton/alarms"
        const val REQUEST_POST_NOTIFICATIONS = 4101
    }
}
