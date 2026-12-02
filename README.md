# HabitON

**HabitON** is an offline-first, cross-platform habit tracker built with Flutter, Riverpod, GoRouter, and Drift/SQLite, paired with genuine native operating-system alarm integrations on Android (`AlarmManager`) and iOS (`AlarmKit` for iOS 26+ with `UNUserNotificationCenter` fallback for earlier iOS versions).

- **Flutter Package**: `habit_on` (`1.0.0+1`)
- **Android Application ID**: `com.habiton.habit_on`
- **iOS Bundle Identifier**: `com.habiton.habitOn`
- **MethodChannel**: `com.habiton/alarms`

## Core Features

1. **Offline-First Habit Management (SQLite / Drift)**
   - Create, edit, archive, restore, and permanently delete habits with effective-dated schedule history (`habit_schedule_history`), so schedule changes never rewrite past historical completion records.
   - Supports daily or custom ISO-8601 weekday schedules (`Mon`–`Sun`), custom icon and color themes, local notification toggles, and `5 min` / `10 min` snooze durations.
2. **Mathematically Verified Streaks & Calendar Consistency**
   - `StreakCalculator` evaluates `currentStreak`, `longestStreak`, eligible scheduled days, and completion percentages strictly using canonical local calendar dates (`LocalDate`) and historical schedule rules.
   - Today's pending scheduled habit does not break an active streak before midnight; rest/unscheduled days preserve streaks without inflating them.
   - `StatisticsCalculator` powers interactive 7-day bar charts, monthly completion heatmaps, per-habit completion rankings, and full calendar history views.
3. **Genuine Native OS Alarms & Honest Fallbacks**
   - **Android**: Uses Doze-exempt `AlarmManager.setAlarmClock` for exact native alarms backed by foreground `AlarmPlaybackService` (`AudioAttributes.USAGE_ALARM` + multi-habit concurrent tracking + **Stop**, **Stop All**, **Snooze 5m / 10m** actions), plus `setAndAllowWhileIdle` co-due notification fallback when exact alarm permission is denied.
   - **iOS**: Implements Apple `AlarmKit` (`AlarmManager.shared`) with `AlarmPresentation.Countdown` snooze Live Activities (`HabitOnAlarmWidget`) on iOS 26+, falling back transparently to `UNUserNotificationCenter` weekday triggers (`notificationFallback`) on earlier iOS versions or when AlarmKit is denied. *(Prepared in Swift + `HabitOnAlarmWidget` Xcode target + [GitHub Actions macOS build](.github/workflows/ios-unsigned-ipa.yml) for AltStore sideloading on Windows; requires cloud `macos-26` or Mac with Xcode 26+ for native iOS compilation and physical iPhone verification.)*
4. **Polished Multi-Theme UI**
   - Includes Dark (`#111827`), Midnight OLED (`#000000`), and Light themes synced to Android status/navigation bar system overlays, verified responsive at compact `360x800` viewports and `1.4x` accessibility font scaling.

## Quick Start

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test -r expanded
```

To run on a connected Android device or emulator:

```bash
flutter run
```

To build debug and release artifacts locally:

```bash
flutter build apk --debug
flutter build apk --release
flutter build appbundle --release
```

## Documentation Index

- [Architecture Guide](docs/ARCHITECTURE.md) — Clean modular structure, Riverpod dependency graph, GoRouter shell, Drift SQLite schema, and native alarm bridge.
- [Android Setup](docs/ANDROID_SETUP.md) — Android SDK levels, Java/JDK configuration, permissions, adaptive launcher/splash branding, and ADB verification commands.
- [iOS Setup](docs/IOS_SETUP.md) — Xcode 26+ workspace setup, Weak `AlarmKit` linking, `HabitOnAlarmWidget` target wiring, `Podfile`, and `RunnerTests`.
- [AltStore Personal Sideloading Guide](docs/ALTSTORE_SIDELOADING_GUIDE.md) — Windows 11 + cloud `macos-26` unsigned IPA workflow, AltServer setup, Personal Team compatibility, and 7-day certificate refresh.
- [Alarms & Permissions](docs/ALARMS_AND_PERMISSIONS.md) — Delivery modes (`nativeAlarm`, `notificationFallback`, `permissionDenied`, `disabled`, `schedulingError`), Android Doze exemption, co-due fallback strategy, and device testing procedures.
- [Testing Guide](docs/TESTING_GUIDE.md) — Automated Flutter unit/widget/UI accessibility tests, Android Kotlin JUnit tests, iOS XCTest targets, and manual hardware QA steps.
- [Release Guide](docs/RELEASE_GUIDE.md) — Release signing (`android/key.properties`), R8/ProGuard shrinking, verified build artifact sizes, and App Store / Google Play readiness checklist.
- [Known Limitations](docs/KNOWN_LIMITATIONS.md) — Platform constraints, Android force-stop OS behavior, unverified hardware items on Windows, and scope boundaries.
