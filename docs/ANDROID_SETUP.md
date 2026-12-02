# HabitON Android Setup Guide

This guide documents Android toolchain requirements, SDK targets, permissions, adaptive launcher/splash branding, and ADB verification steps for HabitON (`com.habiton.habit_on`).

## 1. Toolchain & SDK Configuration

Verified configuration on the development workstation:

- **Flutter**: `3.41.5` (stable channel) / **Dart**: `3.11.3`
- **Gradle**: `8.14` (`android/gradle/wrapper/gradle-wrapper.properties`)
- **Android Gradle Plugin**: `8.11.1` (`android/settings.gradle.kts`)
- **Kotlin**: `2.2.20` (`android/settings.gradle.kts`)
- **Java / JVM Target**: Java `17` (`sourceCompatibility` & `targetCompatibility`) with `isCoreLibraryDesugaringEnabled = true` (`com.android.tools:desugar_jdk_libs:2.1.4`)
- **SDK Versions** (via Flutter Gradle extension & `android/app/build.gradle.kts`):
  - `compileSdk`: `36` (`android-36.1`)
  - `targetSdk`: `36`
  - `minSdk`: `24` (Android 7.0+)
  - `ndkVersion`: `28.2.13676358`

### Important JDK Note on Windows

Gradle `8.14` requires Java 17–21 (if your system `PATH` defaults to JDK 25, Gradle builds will fail until `JAVA_HOME` points to Android Studio's bundled JBR 21):

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
```

## 2. Manifest Permissions & Components (`android/app/src/main/AndroidManifest.xml`)

HabitON declares only minimal, strictly justified alarm and playback permissions:

- `android.permission.SCHEDULE_EXACT_ALARM` (no `USE_EXACT_ALARM`, no `USE_FULL_SCREEN_INTENT`)
- `android.permission.POST_NOTIFICATIONS`
- `android.permission.RECEIVE_BOOT_COMPLETED`
- `android.permission.FOREGROUND_SERVICE`
- `android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK`
- `android.permission.WAKE_LOCK`
- `android.permission.VIBRATE`

Declared native components:
- `com.habiton.app.alarms.AlarmPlaybackService` (`foregroundServiceType="mediaPlayback"`, `exported="false"`)
- `com.habiton.app.alarms.AlarmReceiver` (`exported="false"`)
- `com.habiton.app.alarms.AlarmActionReceiver` (`exported="false"`)
- `com.habiton.app.alarms.BootAndTimeReceiver` (`exported="false"` listening to `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `TIME_SET`, `TIMEZONE_CHANGED`, and `android.app.action.SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED`)

## 3. Adaptive Icon, Splash Screen & System Bars

- Adaptive icon manifests (`android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml`, `ic_launcher_round.xml`) reference `#111827` (`@color/habiton_launch_bg`) and `@drawable/ic_launcher_foreground`.
- Fallback density launcher icons live in `mipmap-mdpi`, `mipmap-hdpi`, `mipmap-xhdpi`, `mipmap-xxhdpi`, and `mipmap-xxxhdpi`.
- Dark splash backgrounds (`#111827`) with centered `launch_logo.png` are configured in `drawable/launch_background.xml`, `drawable-v21/launch_background.xml`, `values/styles.xml`, and `values-night/styles.xml`.
- `lib/main.dart` wraps the root app in `AnnotatedRegion<SystemUiOverlayStyle>` synced dynamically to Dark, Midnight OLED, and Light themes.

## 4. Building & Installing Locally

```bash
flutter pub get
flutter build apk --debug
flutter install
```

Or run Kotlin native unit tests without launching an emulator:

```powershell
cd android
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
.\gradlew.bat :app:testDebugUnitTest --tests "com.habiton.app.alarms.*"
```
