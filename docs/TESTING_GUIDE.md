# HabitON Testing & Verification Guide

HabitON separates automated verification into three layers: **Flutter/Dart unit & widget QA suites**, **Android Kotlin JVM unit tests**, and **iOS XCTests** (macOS + Xcode 26+), plus manual physical-device hardware alarm checklists.

## 1. Automated Verification Commands

Always run verification checks sequentially from the repository root (`HabitON/`):

```powershell
# 1. Code formatting & static analysis
dart format lib test
flutter analyze

# 2. Complete Flutter unit, repository, alarm coordinator, streak, and UI QA suite (54 tests)
flutter test -r expanded

# 3. Native Android Kotlin alarm unit tests (6 tests)
Push-Location android
if (Test-Path "C:\Program Files\Android\Android Studio\jbr") { $env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr" }
.\gradlew.bat :app:testDebugUnitTest --tests "com.habiton.app.alarms.*" --console=plain
Pop-Location
```

## 2. Flutter Test Suite Coverage (`test/` — 54 Tests Total)

- **`test/core/theme/app_theme_test.dart`** (3 tests): Dark, Midnight OLED, Light theme design tokens and unique habit icon keys.
- **`test/core/utils/local_date_test.dart`** (4 tests): Canonical `YYYY-MM-DD` date arithmetic, leap years, validation, and 7-bit ISO weekday masks.
- **`test/data/habit_repository_test.dart` & `completion_repository_test.dart`**: Drift SQLite schema (`schemaVersion = 1`, `PRAGMA foreign_keys = ON`), all 5 tables, unique/check constraints, habit CRUD, archive/restore persistence, completion deduplication, pre-creation/future/unscheduled guards, Undo, and timezone preservation.
- **`test/features/habits/streak_calculator_test.dart`** (9 tests): Current/longest streaks, pending today rule, unscheduled gap preservation, historical effective-dated schedule transitions, leap-year & Dec 31 -> Jan 1 transitions, and `America/New_York` DST transitions.
- **`test/features/statistics/statistics_calculator_test.dart`** (3 tests): Weekly & monthly summaries, leap-year days, and archived/restored historical streak consistency.
- **`test/features/alarms/alarm_sync_coordinator_test.dart` & `method_channel_alarm_platform_service_test.dart`**: FIFO serialization, all 9 MethodChannel operations, honest fallback modes (`nativeAlarm`, `notificationFallback`, `permissionDenied`, `disabled`, `schedulingError`), orphan cancellation, and timezone reconciliation.
- **`test/widget_test.dart` & `test/features/ui/phase5_screens_test.dart`** (8 widget tests): First-run onboarding navigation, Home/Statistics/Settings flows, full UI CRUD + archive + delete confirmation, empty/error states, compact `360x800` Light/Dark/Midnight rendering.
- **`test/features/ui/phase6_qa_test.dart`** (3 QA/accessibility tests): Full navigation walkthrough across Splash, Onboarding slides 1–4, Home, HabitForm, Statistics, History, and Settings at **1.4x accessibility font scale on `360x800`**, SQLite permanent-delete cascade checks (`habit_completions`, `habit_schedule_history`, `habit_alarm_mappings`), and custom weekday streak preservation.

## 3. Native Android JUnit Tests (`android/app/src/test/kotlin/...`)

Verified XML report location: `build/app/test-results/testDebugUnitTest/TEST-com.habiton.app.alarms.AlarmSpecAndCalculatorTest.xml` (6 tests):
1. `nextTriggerCalculator_returnsNullForEmptyWeekdays`
2. `nextTriggerCalculator_schedulesSameDayWhenFuture`
3. `idMapper_separatesPrimaryAndSnoozeCodesDeterministically`
4. `alarmSpec_roundTripsThroughJsonCleanly`
5. `nextTriggerCalculator_skipsUnscheduledWeekdaysAfterTimezoneShift`
6. `coDueFallbackFinder_matchesSimultaneousFallbackAlarmsWithinWindow`

## 4. Native iOS XCTests (`ios/RunnerTests/AlarmMappingTests.swift`)

Contains 3 unit tests covering `HabitAlarmRequest` payload parsing, ISO-to-Apple weekday mapping, and `AlarmMappingStore` persistence:
```bash
xcodebuild test -workspace ios/Runner.xcworkspace -scheme Runner -destination 'platform=iOS Simulator,name=iPhone 16'
```
*(Pending execution on macOS + Xcode 26+.)*

## 5. Manual Hardware Verification (Android & iOS)

Because no physical Android device or macOS/iPhone hardware was attached on this Windows host, complete the physical-device alarm tests in [Alarms & Permissions](ALARMS_AND_PERMISSIONS.md#4-physical-device-alarm-verification-checklist) before store distribution.
