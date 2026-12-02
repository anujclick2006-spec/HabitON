# HabitON Known Limitations & Platform Notes

This file documents known OS behaviors, platform constraints, and remaining hardware verification steps honestly so no deployment assumptions go undocumented.

## 1. Verification Environment Limitations (Current Release Candidate)

- **Physical Android Hardware Not Verified in Session**: `adb devices -l` showed zero attached devices or emulators on the build workstation. All Android alarm scheduling (`setAlarmClock`, `AlarmPlaybackService` multi-habit tracking, reboot persistence, and OEM battery behavior) is verified via static audit, Kotlin JVM unit tests (`6/6`), and Debug/Release APK/AAB compilation — **physical Android device runtime testing remains pending**.
- **iOS Native Compilation Pending Cloud macOS (`macos-26`) / Xcode 26+**: Development ran on Windows 11. Although `HabitOnAlarmWidget` is now registered in `Runner.xcodeproj/project.pbxproj` alongside `Widget.xcconfig`, Weak `AlarmKit.framework`, `Podfile`, and `.github/workflows/ios-unsigned-ipa.yml`, compiling `Runner.app` / `HabitOnAlarmWidget.appex` and executing `RunnerTests` requires running that GitHub Actions workflow (or building on a Mac with Xcode 26+).
- **Free Apple Personal Team / AltStore Limits**:
  - **7-Day Certificate Expiry**: Free provisioning profiles expire every 7 days and require AltServer Wi-Fi/USB refresh (expired apps stop launching/firing until refreshed).
  - **3-App / 10-App-ID Ceiling**: Apple limits free Apple IDs to 3 active sideloaded apps (AltStore takes 1 slot) and 10 App IDs per rolling 7-day window. Including `HabitOnAlarmWidget` uses 2 App IDs (`Keep App Extensions`) unless stripped in AltStore (`Remove App Extensions`).
  - **On-Device `AlarmKit` Enforcement Unverified on Personal Team**: While `AlarmKit` uses `NSAlarmKitUsageDescription` with no paid-only `.entitlements` keys in source, runtime `AlarmManager.shared` authorization/scheduling under AltStore Personal Team re-signing on physical iOS 26 hardware has not yet been tested. If iOS 26 rejects system daemon registration under a free profile, HabitON surfaces `permissionDenied` / `schedulingError` honestly or uses `UNUserNotificationCenter` notification fallback when permitted.
- **Release Signing Key Absent Locally**: No `android/key.properties` upload keystore was supplied in the workspace; therefore local `--release` APK/AAB builds use Gradle's debug keystore fallback solely to validate R8 shrinking, resource shrinking, and packaging.

## 2. Operating-System Alarm Constraints

- **Android Force-Stop Restriction**: If a user explicitly selects **Force Stop** in Android App Info settings, Android moves the app into the OS stopped state and blocks all `AlarmManager` alarms and `BOOT_COMPLETED` broadcasts until the user manually opens HabitON again. *(Swiping HabitON from Recents does NOT block `AlarmManager` triggers.)*
- **Aggressive OEM Battery Managers**: Some vendor ROMs (e.g., Xiaomi MIUI/HyperOS, Oppo ColorOS, Vivo FuntouchOS, Samsung Deep Sleeping Apps) can still restrict background service starts unless the user excludes HabitON from aggressive battery optimization in device settings.
- **Android Inexact Fallback Doze Throttling**: When `SCHEDULE_EXACT_ALARM` is denied, HabitON falls back to `setAndAllowWhileIdle` and clearly labels the mode **Notification fallback (inexact)**. Android Doze still limits inexact `setAndAllowWhileIdle` wakeups to ~1 per 9 minutes per app; HabitON mitigates simultaneous habit losses by co-delivering fallback habits within +/- 90 seconds of each landed fallback trigger.
- **iOS `< 26` AlarmKit Unavailability**: On iOS versions prior to iOS 26 (where Apple's `AlarmKit` framework does not exist), HabitON honestly reports `Notification fallback (inexact)` and delivers scheduled `UNUserNotificationCenter` weekday alerts rather than a lock-screen AlarmKit takeover.
- **Same-Minute Edit Latency**: After an exact trigger fires, Android advances the next recurring alarm by `+65 seconds` so clock jitter never causes duplicate immediate re-fires on the same minute.

## 3. Feature Scope Boundaries (Intentional for V1)

- Local-only offline SQLite storage (`schemaVersion = 1`): No cloud account sync or server backup is included in V1.
- Snooze durations are fixed to `5 min` or `10 min` per application specification and enforced by SQLite `CHECK` constraints (`snooze_minutes IN (5, 10)`).
