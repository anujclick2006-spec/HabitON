# HabitON Native Alarms & Permissions Guide

HabitON schedules real operating-system alarms through a unified Dart bridge (`MethodChannel('com.habiton/alarms')`) backed by native Android `AlarmManager` (Kotlin) and iOS `AlarmKit` + `UNUserNotificationCenter` (Swift).

## 1. Honest Delivery Modes

Every synchronized habit persists its OS scheduling status in SQLite (`habit_alarm_mappings`) using explicit delivery modes — never disguising an inexact fallback notification as a genuine native alarm:

| Delivery Mode | Meaning | UI Label |
| --- | --- | --- |
| `nativeAlarm` | Genuine exact OS alarm (`AlarmManager.setAlarmClock` + `AlarmPlaybackService` on Android; `AlarmManager.shared` AlarmKit on iOS 26+). | **Native alarm active** |
| `notificationFallback` | Inexact reminder notification (`setAndAllowWhileIdle` on Android when exact alarms are denied; `UNUserNotificationCenter` on iOS `< 26` or when AlarmKit is denied). | **Notification fallback (inexact)** |
| `permissionDenied` | OS denied required alarm/notification access and no fallback is permitted or allowed. | **Permission denied** |
| `disabled` | Habit is archived or `alarmEnabled = false`. | **Alarm off** |
| `schedulingError` | Native OS scheduling API failed unexpectedly. | **Schedule retry needed** |

---

## 2. Android Implementation & Doze/Concurrency Hardening

- **Doze-Exempt Exact Alarms (`AlarmScheduler.kt`)**:
  - Exact primary habit alarms and exact snooze timers use `alarmManager.setAlarmClock(AlarmManager.AlarmClockInfo(triggerAtMillis, showIntent), pendingIntent)` rather than `setExactAndAllowWhileIdle`. `setAlarmClock` is exempt from Android Doze per-app 9-minute idle throttling and displays an OS alarm clock indicator cleanly.
  - Only when `canScheduleExactAlarms()` is `false` (and `notificationEnabled` is `true` + notifications allowed) does `AlarmScheduler` schedule `setAndAllowWhileIdle` and report `notificationFallback`.
- **Co-Due Fallback Delivery (`AlarmSpec.kt`, `AlarmReceiver.kt`)**:
  - Because Android Doze throttles `setAndAllowWhileIdle` alarms to ~1 fire per 9 minutes per app, when a fallback trigger lands, `NextTriggerCalculator.findCoDueFallbackHabitIds` (default `+/- 90s` window) finds any other active fallback habits scheduled at that time, delivers their fallback notifications immediately, and advances their next occurrence cleanly (`nowMillis + 95_000L`).
- **Multi-Habit Concurrent Playback (`AlarmPlaybackService.kt`, `AlarmNotificationManager.kt`)**:
  - `AlarmPlaybackService` runs as a `mediaPlayback` foreground service using `AudioAttributes.USAGE_ALARM` without mutating user volume settings.
  - Maintains `activeHabits = LinkedHashMap<String, AlarmSpec>()` so simultaneous habits firing in the same minute do not overwrite each other's notifications or restart `MediaPlayer`.
  - Multiple active alarms display an ongoing per-habit **Stop / Snooze** notification per habit plus a foreground summary notification (`FOREGROUND_SERVICE_NOTIFICATION_ID = 9_901`) with a **Stop All** action.
  - Stopping or snoozing a single habit uses `ACTION_STOP_HABIT` so other concurrently ringing habits continue untouched until stopped, snoozed, or auto-timed out (`AUTO_TIMEOUT_MILLIS`).
- **Lifecycle & Reboot Reconciliation (`BootAndTimeReceiver.kt`)**:
  - Restores and recalculates schedules cleanly on `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `TIME_SET`, `TIMEZONE_CHANGED`, and `ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED`, plus app resume (`AppLifecycleListener.onResume`).
- **Swipe-Away vs OS Force-Stop Behavior**:
  - Swiping HabitON from Android Recents **does not** prevent scheduled `AlarmManager` broadcasts from waking the app and firing alarms.
  - Explicitly tapping **Force Stop** in Android System Settings places the package in the OS stopped state (OS policy blocks all `AlarmManager` broadcasts and `BOOT_COMPLETED` receivers until the user manually relaunches HabitON, at which point `AlarmSyncCoordinator` reconciles schedules on startup).

---

## 3. iOS Implementation & Platform Differences

- **iOS 26+ Native AlarmKit (`ios/Runner/Alarms/AlarmKitManager.swift`)**:
  - Requires `NSAlarmKitUsageDescription` and `NSSupportsLiveActivities = true` in `ios/Runner/Info.plist`.
  - Maps stable persistent `UUID`s per habit (`AlarmMappingStore`) and schedules recurring relative alarms (`Alarm.Schedule.Relative`, `Locale.Weekday`).
  - Configures native AlarmKit snooze countdown behavior (`secondaryButtonBehavior: .countdown` + `Alarm.CountdownDuration`) paired with the companion Widget Extension Live Activity (`ios/HabitOnAlarmWidget/HabitOnAlarmWidget.swift`).
- **iOS `< 26` / Denied Fallback (`NotificationFallbackManager.swift`)**:
  - Schedules recurring weekday `UNCalendarNotificationTrigger` notifications (`HABITON_FALLBACK_ALARM_CATEGORY`) with `Dismiss`, `Snooze 5m`, and `Snooze 10m` actions and reports `notificationFallback`.
- **Verification & Personal Sideloading Note**: All Swift files compile-guard `AlarmKit` (`#if canImport(AlarmKit)`), `AlarmKit.framework` is weakly linked, and `HabitOnAlarmWidget` is registered in `Runner.xcodeproj/project.pbxproj`; final compilation (`macos-26` GitHub Actions or local Mac Xcode 26+) and real iPhone runtime testing (including Personal Team / AltStore behavior) remain pending. See [iOS Setup](IOS_SETUP.md) and [AltStore Sideloading Guide](ALTSTORE_SIDELOADING_GUIDE.md).

---

## 4. Physical Device Alarm Verification Checklist

### Android Device Checks

1. Install and grant permissions (`Settings -> Apps -> HabitON -> Alarms & reminders` + Notifications):
   ```bash
   flutter install
   adb shell dumpsys alarm | findstr /i habiton
   ```
   Confirm `RTC_WAKEUP` / `AlarmClockInfo` entries exist for enabled habits.
2. **Simultaneous Habits Test**: Create two habits 0–1 minute apart with alarms enabled, lock the screen, and swipe HabitON out of Recents -> confirm both ring via `AlarmPlaybackService`, each exposes its own Stop/Snooze notification plus Stop All summary, and stopping Habit A leaves Habit B active.
3. **No Auto-Completion Check**: Trigger Stop and Snooze (`5m` or `10m`) from the notification shade -> verify snoozed alarm re-fires after the interval AND neither Stop nor Snooze marks the habit complete in SQLite.
4. **Permission Revocation Check**: Disable **Alarms & reminders** in Android Settings -> return to HabitON -> verify Home & Settings update to **Notification fallback (inexact)**.
5. **Reboot & Timezone Shift**:
   ```bash
   adb reboot
   ```
   After unlock, confirm `dumpsys alarm` shows restored alarms; change timezone in OS Settings -> confirm triggers update without altering past completion dates.
