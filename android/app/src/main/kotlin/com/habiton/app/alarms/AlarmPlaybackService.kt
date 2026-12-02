package com.habiton.app.alarms

import android.app.Notification
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager

/**
 * Foreground media playback service delivering genuine audible alarms on
 * `AudioAttributes.USAGE_ALARM` without altering system volume settings.
 *
 * Tracks multiple concurrent active habits independently so simultaneous alarms
 * do not overwrite notifications, cut audio playback mid-ring, or cancel an
 * unrelated habit when one alarm is stopped or snoozed.
 */
class AlarmPlaybackService : Service() {
    private val mainHandler = Handler(Looper.getMainLooper())
    private val activeHabits = LinkedHashMap<String, AlarmSpec>()
    private var mediaPlayer: MediaPlayer? = null
    private var audioManager: AudioManager? = null
    private var audioFocusRequest: AudioFocusRequest? = null
    private var legacyFocusListener: AudioManager.OnAudioFocusChangeListener? = null
    private var vibrator: Vibrator? = null
    private var wakeLock: PowerManager.WakeLock? = null

    private val autoTimeoutRunnable = Runnable {
        stopAllAndCleanup()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        isRunning = true
        when (intent?.action) {
            ACTION_STOP_SERVICE -> {
                stopAllAndCleanup()
                return START_NOT_STICKY
            }
            ACTION_STOP_HABIT -> {
                val habitId = intent.getStringExtra(AlarmNotificationManager.EXTRA_HABIT_ID)
                if (habitId.isNullOrBlank()) {
                    if (activeHabits.isEmpty()) stopAllAndCleanup()
                } else {
                    handleStopHabit(habitId)
                }
                return START_NOT_STICKY
            }
        }

        val habitId = intent?.getStringExtra(AlarmNotificationManager.EXTRA_HABIT_ID)
        if (habitId.isNullOrBlank()) {
            if (activeHabits.isEmpty()) {
                startForegroundCompat(
                    AlarmNotificationManager.buildEmptySafeServiceNotification(this),
                )
                stopAllAndCleanup()
            }
            return START_NOT_STICKY
        }

        val storedSpec = AlarmStore(this).getSpec(habitId)
        if (storedSpec == null) {
            if (activeHabits.isEmpty()) {
                startForegroundCompat(
                    AlarmNotificationManager.buildEmptySafeServiceNotification(this),
                )
                stopAllAndCleanup()
            }
            return START_NOT_STICKY
        }

        activeHabits[storedSpec.habitId] = storedSpec
        refreshNotifications()
        acquireShortWakeLock()
        ensureAlarmAudioAndVibration()
        mainHandler.removeCallbacks(autoTimeoutRunnable)
        mainHandler.postDelayed(autoTimeoutRunnable, AUTO_TIMEOUT_MILLIS)

        return START_NOT_STICKY
    }

    override fun onDestroy() {
        isRunning = false
        mainHandler.removeCallbacks(autoTimeoutRunnable)
        releasePlaybackResources()
        activeHabits.clear()
        super.onDestroy()
    }

    private fun handleStopHabit(habitId: String) {
        activeHabits.remove(habitId)
        AlarmNotificationManager.cancelNotification(this, habitId)
        if (activeHabits.isEmpty()) {
            stopAllAndCleanup()
        } else {
            refreshNotifications()
        }
    }

    private fun refreshNotifications() {
        if (activeHabits.size == 1) {
            val single = activeHabits.values.first()
            AlarmNotificationManager.cancelNotification(this, single.habitId)
            startForegroundCompat(
                AlarmNotificationManager.buildNativeAlarmNotification(this, single),
            )
            return
        }

        startForegroundCompat(
            AlarmNotificationManager.buildMultiAlarmSummaryNotification(
                this,
                activeHabits.values,
            ),
        )
        for (spec in activeHabits.values) {
            AlarmNotificationManager.showOngoingHabitNotification(this, spec)
        }
    }

    private fun startForegroundCompat(notification: Notification) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                AlarmNotificationManager.FOREGROUND_SERVICE_NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
            )
        } else {
            startForeground(
                AlarmNotificationManager.FOREGROUND_SERVICE_NOTIFICATION_ID,
                notification,
            )
        }
    }

    private fun ensureAlarmAudioAndVibration() {
        if (mediaPlayer?.isPlaying == true) {
            return
        }
        releaseMediaAndVibrationOnly()
        requestAlarmAudioFocus()

        val alarmUri = resolveAlarmSoundUri()
        if (alarmUri != null) {
            try {
                val player = MediaPlayer().apply {
                    setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_ALARM)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build(),
                    )
                    setOnErrorListener { _, _, _ ->
                        releaseMediaAndVibrationOnly()
                        true
                    }
                    setDataSource(this@AlarmPlaybackService, alarmUri)
                    isLooping = true
                    prepare()
                    start()
                }
                mediaPlayer = player
            } catch (_: Exception) {
                // Keep foreground notification & vibration active even if audio fails.
            }
        }

        startVibration()
    }

    private fun resolveAlarmSoundUri(): Uri? {
        return RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
    }

    private fun requestAlarmAudioFocus() {
        val manager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager ?: return
        audioManager = manager
        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(attrs)
                .setWillPauseWhenDucked(false)
                .build()
            audioFocusRequest = request
            manager.requestAudioFocus(request)
        } else {
            val listener = AudioManager.OnAudioFocusChangeListener { }
            legacyFocusListener = listener
            @Suppress("DEPRECATION")
            manager.requestAudioFocus(
                listener,
                AudioManager.STREAM_ALARM,
                AudioManager.AUDIOFOCUS_GAIN_TRANSIENT,
            )
        }
    }

    private fun startVibration() {
        val resolvedVibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = getSystemService(VibratorManager::class.java)
            manager?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
        vibrator = resolvedVibrator ?: return
        if (!resolvedVibrator.hasVibrator()) return

        val pattern = longArrayOf(0L, 600L, 400L)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val effect = VibrationEffect.createWaveform(pattern, 0)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                resolvedVibrator.vibrate(
                    effect,
                    android.os.VibrationAttributes.Builder()
                        .setUsage(android.os.VibrationAttributes.USAGE_ALARM)
                        .build(),
                )
            } else {
                @Suppress("DEPRECATION")
                resolvedVibrator.vibrate(
                    effect,
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .build(),
                )
            }
        } else {
            @Suppress("DEPRECATION")
            resolvedVibrator.vibrate(pattern, 0)
        }
    }

    private fun acquireShortWakeLock() {
        val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return
        if (wakeLock == null) {
            wakeLock = pm.newWakeLock(
                PowerManager.PARTIAL_WAKE_LOCK,
                "HabitON:AlarmPlaybackWakeLock",
            ).apply {
                setReferenceCounted(false)
            }
        }
        wakeLock?.acquire(AUTO_TIMEOUT_MILLIS + 5_000L)
    }

    private fun stopAllAndCleanup() {
        isRunning = false
        mainHandler.removeCallbacks(autoTimeoutRunnable)
        for (id in activeHabits.keys.toList()) {
            AlarmNotificationManager.cancelNotification(this, id)
        }
        activeHabits.clear()
        releasePlaybackResources()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
    }

    private fun releaseMediaAndVibrationOnly() {
        try {
            mediaPlayer?.let { player ->
                if (player.isPlaying) player.stop()
                player.reset()
                player.release()
            }
        } catch (_: Exception) {
        } finally {
            mediaPlayer = null
        }

        try {
            vibrator?.cancel()
        } catch (_: Exception) {
        }
    }

    private fun releasePlaybackResources() {
        releaseMediaAndVibrationOnly()

        val manager = audioManager
        if (manager != null) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                audioFocusRequest?.let { manager.abandonAudioFocusRequest(it) }
            } else {
                @Suppress("DEPRECATION")
                legacyFocusListener?.let { manager.abandonAudioFocus(it) }
            }
        }
        audioFocusRequest = null
        legacyFocusListener = null

        try {
            if (wakeLock?.isHeld == true) {
                wakeLock?.release()
            }
        } catch (_: Exception) {
        } finally {
            wakeLock = null
        }
    }

    companion object {
        const val ACTION_START_ALARM = "com.habiton.app.alarms.ACTION_START_SERVICE"
        const val ACTION_STOP_HABIT = "com.habiton.app.alarms.ACTION_STOP_HABIT"
        const val ACTION_STOP_SERVICE = "com.habiton.app.alarms.ACTION_STOP_SERVICE"
        const val EXTRA_HABIT_NAME = "extra_habit_name"
        const val EXTRA_HABIT_DESCRIPTION = "extra_habit_description"
        private const val AUTO_TIMEOUT_MILLIS = 3 * 60_000L

        @Volatile
        var isRunning: Boolean = false
            private set

        fun stopHabitAlarm(context: Context, habitId: String) {
            if (!isRunning) return
            val intent = Intent(context, AlarmPlaybackService::class.java).apply {
                action = ACTION_STOP_HABIT
                putExtra(AlarmNotificationManager.EXTRA_HABIT_ID, habitId)
            }
            try {
                context.startService(intent)
            } catch (_: Exception) {
                context.stopService(Intent(context, AlarmPlaybackService::class.java))
            }
        }

        fun stopAllAlarms(context: Context) {
            context.stopService(Intent(context, AlarmPlaybackService::class.java))
        }
    }
}
