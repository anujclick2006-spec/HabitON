# HabitON Architecture

HabitON follows a strict layered architecture designed around offline-first local SQLite truth, pure-Dart clock-injected domain logic, Riverpod reactive state management, and native OS alarm delegation over a typed `MethodChannel`.

## 1. Layer Organization (`lib/`)

- **`core/`**
  - `constants/` — Design color palette (`AppColors`), layout/snooze tokens (`AppConstants`), habit icons (`HabitIcons`).
  - `theme/` — Dark (`#111827` canvas / `#1F2937` surface / `#7C3AED` purple / `#C7F36B` lime / `#FF6B6B` coral), Midnight OLED, and Light theme builders (`AppTheme`) and persisted theme preference enum (`AppThemePreference`).
  - `routing/` — `GoRouter` setup (`app_router.dart`, `app_routes.dart`) with splash initialization, 4-slide onboarding, persistent 3-tab `StatefulShellRoute.indexedStack` (`Home`, `Statistics`, `Settings`), and pushed routes for `HabitFormScreen` and `HistoryScreen`.
  - `services/` — Injectable `Clock` interface and IANA timezone resolution via `TimezoneService` / `DeviceTimezoneService` (`flutter_timezone` + `timezone`).
  - `utils/` — Canonical local calendar date arithmetic (`LocalDate`) and 7-bit ISO-8601 weekday masks (`WeekdayMask`).
  - `errors/` — Typed exceptions (`ValidationException`, `StorageException`) and structured logging (`AppLogger`).
- **`data/`**
  - `database/` — Drift SQLite database (`AppDatabase`, `schemaVersion = 1`, `PRAGMA foreign_keys = ON`), table declarations (`tables.dart`), and generated code (`app_database.g.dart`).
  - `repositories/` — Transactional SQLite repositories (`DriftHabitRepository`, `DriftCompletionRepository`, `DriftAlarmMappingRepository`, `DriftPreferencesRepository`).
- **`shared/`**
  - `models/` — Immutable domain value objects (`Habit`, `HabitInput`, `HabitScheduleRule`, `HabitCompletion`, `AppPreferencesData`).
  - `widgets/` — Reusable UI components (`AppShell`, `HabitOnLogo`, `SectionCard`, `EmptyStateCard`).
- **`features/`**
  - `onboarding/` — Animated `SplashScreen`, 4-slide `OnboardingScreen`, and persisted completion flag.
  - `home/` — Personalized dashboard (`HomeScreen`, `HabitCard`) showing daily progress, active streak badges, alarm status pills, completion toggles with snackbar Undo, and collapsible archived habits.
  - `habits/` — Pure-Dart `StreakCalculator`, reactive providers (`habit_providers.dart`, `completion_providers.dart`), shared confirmation actions (`habit_actions.dart`), and `HabitFormScreen`.
  - `statistics/` — Pure-Dart `StatisticsCalculator`, derived providers (`statistics_providers.dart`), `StatisticsScreen`, weekly bar chart, monthly consistency heatmap, and per-habit breakdown cards.
  - `history/` — Monthly calendar grid (`HistoryScreen`), habit filter chips, completion status indicators, and selected-day completion toggles.
  - `settings/` — Theme selection, default snooze (`5` / `10` min), global notification toggle, and live alarm permission/mapping diagnostics (`SettingsScreen`).
  - `alarms/` — Unified Dart alarm contract (`AlarmPlatformService`, `MethodChannelAlarmPlatformService`, `AlarmSyncCoordinator`, `NextAlarmCalculator`, `AlarmPermissionUi`, and Riverpod lifecycle providers).

## 2. Drift SQLite Schema (`schemaVersion = 1`)

Foreign keys are enabled (`PRAGMA foreign_keys = ON`) on every connection (`lib/data/database/app_database.dart`):

1. **`habits`**: `id` (PK), `name` (1–60 chars), `description`, `icon_key`, `color_value`, `scheduled_hour` (0–23), `scheduled_minute` (0–59), `repeat_type`, `weekdays_mask` (1–127), `alarm_enabled`, `notification_enabled`, `snooze_minutes` (5 or 10), `is_archived`, `created_at_utc`, `updated_at_utc`, `created_local_date`, `timezone_id`. Indexed on `(is_archived, scheduled_hour, scheduled_minute)`.
2. **`habit_schedule_history`**: `id` (PK), `habit_id` (FK -> `habits.id` `ON DELETE CASCADE`), `effective_from_date`, `weekdays_mask`, `scheduled_hour`, `scheduled_minute`, `timezone_id`, `created_at_utc`. Unique on `(habit_id, effective_from_date)` and indexed on `(habit_id, effective_from_date)`.
3. **`habit_completions`**: `id` (PK), `habit_id` (FK -> `habits.id` `ON DELETE CASCADE`), `local_date`, `timezone_id`, `completed_at_utc`, `timezone_offset_minutes`. Unique on `(habit_id, local_date)` and indexed on `(habit_id, local_date)` and `(local_date)`.
4. **`habit_alarm_mappings`**: `habit_id` (PK, FK -> `habits.id` `ON DELETE CASCADE`), `platform_alarm_id`, `delivery_mode`, `last_scheduled_utc`, `next_trigger_utc`, `timezone_id`, `updated_at_utc`. Indexed on `platform_alarm_id`.
5. **`app_preferences`**: Singleton row (`id = 1`) storing `onboarding_completed`, `theme_preference`, `default_snooze_minutes` (`5` or `10`), `notifications_enabled`, `updated_at_utc`.

## 3. Effective-Dated Schedule Changes & Completion Rules

- Editing a habit's schedule does not alter historical completion rows. New schedule rules take effect from the **next local calendar day** unless no completions exist on the current day and the habit was just created today (updating the same-day rule safely when appropriate).
- Completions are persisted using the canonical `YYYY-MM-DD` `LocalDate` plus the resolved IANA timezone (`Asia/Kolkata`, `America/New_York`, etc.) and UTC offset minutes, ensuring timezone shifts reschedule upcoming alarms cleanly while leaving past completed calendar dates intact.
- Native alarm firing never auto-completes a habit; explicit user action on Home or History creates/deletes the row in `habit_completions`.

## 4. Native Alarm Bridge (`MethodChannel('com.habiton/alarms')`)

All native alarm coordination flows sequentially through `AlarmSyncCoordinator`'s FIFO operation queue (`_enqueue`) to prevent race conditions during rapid habit edits, app launches, and lifecycle resume (`AppLifecycleListener.onResume` in `lib/main.dart`):

- `requestAlarmPermissions()` / `checkAlarmPermissions()` / `openAlarmPermissionSettings()`
- `scheduleAlarm(config)` / `updateAlarm(config)` / `cancelAlarm(habitId)` / `cancelAllHabitAlarms()`
- `getScheduledAlarms()` / `reconcileScheduledAlarms(desiredAlarms)`

Native implementations reside in:
- Android (Kotlin): `android/app/src/main/kotlin/com/habiton/app/alarms/`
- iOS (Swift): `ios/Runner/Alarms/` + `ios/HabitOnAlarmWidget/`
