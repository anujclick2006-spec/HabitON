# HabitON Release & Distribution Guide

This document describes HabitON's release build configuration, R8 shrinking rules, keystore setup (`android/key.properties`), verified artifact outputs, and Play Store / App Store readiness checklist.

## 1. Local Build Verification Status

Executed cleanly on Windows (`Flutter 3.41.5`, `compileSdk 36`, `targetSdk 36`, `minSdk 24`):

| Artifact | Path | Verified Size | Notes |
| --- | --- | --- | --- |
| Debug APK | `build/app/outputs/flutter-apk/app-debug.apk` | `158,221,137` bytes (`150.89 MB`) | Reduced from `179.8 MB` after removing unused dependencies (`flutter_local_notifications`, `path_provider`, `path`). |
| Release APK | `build/app/outputs/flutter-apk/app-release.apk` | `60,453,080` bytes (`57.65 MB`) | Built with R8 minification (`isMinifyEnabled = true`), resource shrinking (`isShrinkResources = true`), and icon tree-shaking (`CupertinoIcons` 99.7%, `MaterialIcons` 99.3%). |
| Release AAB | `build/app/outputs/bundle/release/app-release.aab` | `49,235,563` bytes (`46.95 MB`) | Release Android App Bundle with R8 shrinking enabled (`mapping.txt` generated under `build/app/outputs/mapping/release/`). |

> **Signing Notice**: `android/key.properties` is intentionally **not committed** to version control. When `android/key.properties` is absent, `android/app/build.gradle.kts` falls back to the **debug signing key** for local verification builds. **Local builds without `android/key.properties` are NOT Play-Store-ready signed release builds.**

## 2. Configuring Google Play Release Signing

1. Generate an upload keystore (keep outside Git, never commit secrets):
   ```bash
   keytool -genkey -v -keystore ~/habiton-upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias habiton_upload
   ```
2. Create `android/key.properties` (and ensure `.gitignore` excludes `*.properties` / `*.jks` / `*.keystore`):
   ```properties
   storePassword=<YOUR_STORE_PASSWORD>
   keyPassword=<YOUR_KEY_PASSWORD>
   keyAlias=habiton_upload
   storeFile=C:/path/to/habiton-upload-keystore.jks
   ```
3. Build signed release artifacts:
   ```bash
   flutter build apk --release
   flutter build appbundle --release
   ```
   `android/app/build.gradle.kts` detects `android/key.properties` automatically (`hasReleaseSigning == true`) and applies `signingConfigs.release` with `proguard-android-optimize.txt` + `android/app/proguard-rules.pro`.

## 3. Android R8 / ProGuard Rules (`android/app/proguard-rules.pro`)

HabitON preserves native MethodChannel handlers, broadcast receivers, and foreground services explicitly:
- `-keep class com.habiton.app.alarms.** { *; }`
- `-keep class com.habiton.habit_on.** { *; }`

Always verify release APK behavior on a real device after enabling R8 (confirm MethodChannel calls and `BootAndTimeReceiver` broadcasts fire cleanly without obfuscation issues).

## 4. Personal iOS Sideloading & Store Distribution Checklist

### Option A — Personal iPhone Sideloading (Windows 11 + AltStore, No Paid Apple Developer Account)

1. Trigger `.github/workflows/ios-unsigned-ipa.yml` on GitHub Actions (`macos-26` runner) to compile `Runner`, `AlarmKit`, and `HabitOnAlarmWidget.appex` into `HabitON-unsigned.ipa`.
2. Download `HabitON-unsigned.ipa` to Windows 11 and sign/install locally onto your iPhone using AltServer / AltStore (`Keep App Extensions` recommended if App ID quota allows; see [AltStore Sideloading Guide](ALTSTORE_SIDELOADING_GUIDE.md)).
3. Refresh via AltServer over Wi-Fi or USB every 7 days cleanly without deleting app data.

### Option B — Play Store & App Store Pre-Submission Checklist (If Ever Publishing Publicly)

- [x] `applicationId` set to `com.habiton.habit_on` (not `com.example.*`) and `CFBundleIdentifier` set to `com.habiton.habitOn` (+ `com.habiton.habitOn.HabitOnAlarmWidget`).
- [x] Custom adaptive Android icons (`ic_launcher`), dark splash screens, and all 15 opaque iOS AppIcon PNGs configured.
- [x] `SCHEDULE_EXACT_ALARM` used cleanly without `USE_EXACT_ALARM` or `USE_FULL_SCREEN_INTENT`; `NSAlarmKitUsageDescription` and `NSSupportsLiveActivities` declared in `Info.plist`.
- [ ] Supply production keystore in `android/key.properties` before Play Console upload.
- [ ] Execute physical Android 13/14/15 alarm, Doze, snooze, and reboot verification on real hardware.
- [ ] Execute cloud `macos-26` / Xcode 26+ compile verification and physical iPhone testing (`AlarmKit` + `NotificationFallbackManager` + `HabitOnAlarmWidget`).
