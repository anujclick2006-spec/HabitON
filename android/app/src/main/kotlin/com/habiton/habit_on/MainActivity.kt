package com.habiton.habit_on

import com.habiton.app.alarms.AlarmMethodChannelHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var alarmHandler: AlarmMethodChannelHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val handler = AlarmMethodChannelHandler(
            context = applicationContext,
            activityProvider = { this },
        )
        alarmHandler = handler
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AlarmMethodChannelHandler.CHANNEL_NAME,
        ).setMethodCallHandler(handler)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (alarmHandler?.onRequestPermissionsResult(requestCode) == true) {
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }
}
