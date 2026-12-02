import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/theme/app_theme_mode.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/data/database/app_database.dart';
import 'package:habit_on/data/database/database_provider.dart';
import 'package:habit_on/data/repositories/completion_repository.dart';
import 'package:habit_on/data/repositories/habit_repository.dart';
import 'package:habit_on/data/repositories/preferences_repository.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/alarms/domain/alarm_platform_service.dart';
import 'package:habit_on/features/alarms/presentation/alarm_providers.dart';
import 'package:habit_on/features/habits/presentation/completion_providers.dart';
import 'package:habit_on/features/habits/presentation/habit_providers.dart';
import 'package:habit_on/features/onboarding/presentation/onboarding_state.dart';
import 'package:habit_on/features/statistics/domain/statistics_calculator.dart';
import 'package:habit_on/features/statistics/presentation/statistics_providers.dart';
import 'package:habit_on/main.dart';
import 'package:habit_on/shared/models/habit.dart';

class _TestClock implements Clock {
  _TestClock(this._now);
  DateTime _now;
  void setNow(DateTime next) => _now = next;

  @override
  DateTime now() => _now;
}

class _FixedTimezoneService implements TimezoneService {
  const _FixedTimezoneService(this._tz);
  final String _tz;

  @override
  Future<String> getLocalTimezoneId() async => _tz;

  @override
  ZonedDateTimeResolution resolveInstant(
    DateTime instant, {
    required String timezoneId,
  }) {
    return TimezoneHelper.resolveInstant(instant, timezoneId: timezoneId);
  }
}

class _ConfigurableAlarmService implements AlarmPlatformService {
  _ConfigurableAlarmService({
    this.exactGranted = true,
    this.notificationsGranted = true,
  });

  bool exactGranted;
  bool notificationsGranted;

  @override
  Future<AlarmPermissionState> checkAlarmPermissions() async {
    final bool canNative = exactGranted && notificationsGranted;
    return AlarmPermissionState(
      exactAlarmGranted: exactGranted,
      notificationsGranted: notificationsGranted,
      canScheduleNativeAlarm: canNative,
      requiresUserSettings: !exactGranted,
      isSupported: true,
      platform: 'android',
      statusMessage: canNative
          ? 'Exact alarms and notifications are enabled.'
          : 'Exact alarm disabled — using inexact notification fallback.',
    );
  }

  @override
  Future<AlarmPermissionState> requestAlarmPermissions() async {
    exactGranted = true;
    notificationsGranted = true;
    return checkAlarmPermissions();
  }

  @override
  Future<bool> openAlarmPermissionSettings() async => true;

  @override
  Future<AlarmScheduleResult> scheduleAlarm(HabitAlarmConfig config) async {
    final AlarmDeliveryMode mode = (exactGranted && notificationsGranted)
        ? AlarmDeliveryMode.nativeAlarm
        : (config.notificationEnabled && notificationsGranted)
        ? AlarmDeliveryMode.notificationFallback
        : AlarmDeliveryMode.permissionDenied;
    return AlarmScheduleResult(
      habitId: config.habitId,
      platformAlarmId: config.habitId,
      deliveryMode: mode,
      success: mode.isScheduled,
      nextTriggerUtcMillis: config.nextTriggerUtcMillis,
      timezoneId: config.timezoneId,
    );
  }

  @override
  Future<AlarmScheduleResult> updateAlarm(HabitAlarmConfig config) =>
      scheduleAlarm(config);

  @override
  Future<bool> cancelAlarm(String habitId) async => true;

  @override
  Future<int> cancelAllHabitAlarms() async => 0;

  @override
  Future<List<ScheduledAlarmInfo>> getScheduledAlarms() async =>
      const <ScheduledAlarmInfo>[];

  @override
  Future<AlarmReconciliationResult> reconcileScheduledAlarms(
    List<HabitAlarmConfig> desiredAlarms,
  ) async {
    final List<AlarmScheduleResult> results = <AlarmScheduleResult>[];
    for (final HabitAlarmConfig c in desiredAlarms) {
      results.add(await scheduleAlarm(c));
    }
    return AlarmReconciliationResult(
      results: results,
      cancelledHabitIds: const <String>[],
      scheduledAlarms: const <ScheduledAlarmInfo>[],
      permissionState: await checkAlarmPermissions(),
    );
  }
}

Future<void> _loadRealFontsIfCapturing() async {
  const String fontDir = r'C:\flutter\bin\cache\artifacts\material_fonts';
  if (!Directory(fontDir).existsSync()) return;

  final FontLoader roboto = FontLoader('Roboto');
  for (final String name in <String>[
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
  ]) {
    final File f = File('$fontDir\\$name');
    if (f.existsSync()) {
      final Uint8List bytes = f.readAsBytesSync();
      roboto.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    }
  }
  await roboto.load();

  final File iconsFile = File('$fontDir\\materialicons-regular.otf');
  if (iconsFile.existsSync()) {
    final FontLoader icons = FontLoader('MaterialIcons');
    final Uint8List bytes = iconsFile.readAsBytesSync();
    icons.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    await icons.load();
  }
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  await tester.binding.setSurfaceSize(size);
}

Future<void> _captureScreenshotIfEnabled(
  WidgetTester tester,
  String fileName,
) async {
  final String? dir = Platform.environment['HABITON_SCREENSHOT_DIR'];
  if (dir == null || dir.isEmpty) return;
  Directory(dir).createSync(recursive: true);

  final RenderObject renderObject = tester.binding.renderViews.first;
  if (renderObject is! RenderView) return;
  final OffsetLayer? layer = renderObject.debugLayer as OffsetLayer?;
  if (layer == null) return;

  await tester.runAsync(() async {
    final Size logicalSize =
        tester.view.physicalSize / tester.view.devicePixelRatio;
    final ui.Image image = await layer.toImage(
      Offset.zero & logicalSize,
      pixelRatio: tester.view.devicePixelRatio,
    );
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    image.dispose();
    if (byteData != null) {
      await File(
        '$dir\\$fileName.png',
      ).writeAsBytes(byteData.buffer.asUint8List());
    }
  });
}

Future<void> _seedRichTestData({
  required AppDatabase db,
  required _TestClock clock,
  AppThemePreference theme = AppThemePreference.dark,
}) async {
  const _FixedTimezoneService tz = _FixedTimezoneService('Asia/Kolkata');
  final DriftPreferencesRepository prefsRepo = DriftPreferencesRepository(
    database: db,
    clock: clock,
  );
  await prefsRepo.setOnboardingCompleted(true);
  await prefsRepo.setThemePreference(theme);

  final DriftHabitRepository habitRepo = DriftHabitRepository(
    database: db,
    clock: clock,
    timezoneService: tz,
  );
  final DriftCompletionRepository completionRepo = DriftCompletionRepository(
    database: db,
    clock: clock,
    timezoneService: tz,
  );

  // Day 1: Monday 2026-11-30 06:00 IST
  clock.setNow(DateTime(2026, 11, 30, 6, 0));
  final Habit morningRun = await habitRepo.createHabit(
    HabitInput(
      name: 'Morning Run',
      description: '5km steady pace outdoors',
      iconKey: 'run',
      colorValue: AppColors.primary.toARGB32(),
      scheduledHour: 7,
      scheduledMinute: 0,
      repeatType: HabitRepeatType.daily,
      weekdaysMask: WeekdayMask.allDays,
      alarmEnabled: true,
      notificationEnabled: true,
      snoozeMinutes: 5,
    ),
  );
  final Habit deepRead = await habitRepo.createHabit(
    HabitInput(
      name: 'Read Books',
      description: '20 pages before bed',
      iconKey: 'book',
      colorValue: AppColors.cyan.toARGB32(),
      scheduledHour: 21,
      scheduledMinute: 30,
      repeatType: HabitRepeatType.customWeekdays,
      weekdaysMask: WeekdayMask.fromWeekdays(<int>[
        DateTime.monday,
        DateTime.wednesday,
        DateTime.friday,
      ]),
      alarmEnabled: true,
      notificationEnabled: true,
      snoozeMinutes: 10,
    ),
  );
  final Habit hydrate = await habitRepo.createHabit(
    HabitInput(
      name: 'Hydrate 2L',
      description: 'Track water bottle refills',
      iconKey: 'water',
      colorValue: AppColors.accent.toARGB32(),
      scheduledHour: 11,
      scheduledMinute: 0,
      repeatType: HabitRepeatType.daily,
      weekdaysMask: WeekdayMask.allDays,
      alarmEnabled: false,
      notificationEnabled: true,
      snoozeMinutes: 5,
    ),
  );

  // Nov 30 completions (Mon): Run & Read & Hydrate done.
  await completionRepo.markCompleted(
    habitId: morningRun.id,
    date: const LocalDate(2026, 11, 30),
  );
  await completionRepo.markCompleted(
    habitId: deepRead.id,
    date: const LocalDate(2026, 11, 30),
  );
  await completionRepo.markCompleted(
    habitId: hydrate.id,
    date: const LocalDate(2026, 11, 30),
  );

  // Edit Morning Run schedule on Dec 1 -> takes effect Dec 2 (08:15 Mon-Fri).
  clock.setNow(DateTime(2026, 12, 1, 18, 0));
  await habitRepo.updateHabit(
    morningRun.id,
    HabitInput(
      name: 'Morning Run',
      description: '5km steady pace outdoors',
      iconKey: 'run',
      colorValue: AppColors.primary.toARGB32(),
      scheduledHour: 8,
      scheduledMinute: 15,
      repeatType: HabitRepeatType.customWeekdays,
      weekdaysMask: WeekdayMask.weekdaysOnly,
      alarmEnabled: true,
      notificationEnabled: true,
      snoozeMinutes: 5,
    ),
  );

  // Dec 1 completions (Tue): Morning Run completed, Hydrate missed!
  await completionRepo.markCompleted(
    habitId: morningRun.id,
    date: const LocalDate(2026, 12, 1),
  );

  // Today: Wednesday 2026-12-02 14:30 IST.
  clock.setNow(DateTime(2026, 12, 2, 14, 30));
  await completionRepo.markCompleted(
    habitId: hydrate.id,
    date: const LocalDate(2026, 12, 2),
  );
}

void main() {
  setUpAll(() async {
    await _loadRealFontsIfCapturing();
  });

  Future<void> cleanupTestApp(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await db.close();
  }

  group('Phase 5 Statistics, History, Responsive & State Tests', () {
    testWidgets(
      'Statistics providers & UI render weekly chart, monthly heatmap, and per-habit breakdown accurately',
      (WidgetTester tester) async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        final _TestClock clock = _TestClock(DateTime(2026, 12, 2, 14, 30));
        await _seedRichTestData(db: db, clock: clock);

        // Verify StatisticsCalculator provider directly first.
        final ProviderContainer container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(clock),
            timezoneServiceProvider.overrideWithValue(
              const _FixedTimezoneService('Asia/Kolkata'),
            ),
          ],
        );
        addTearDown(container.dispose);

        container.listen(allHabitsProvider, (_, _) {}, fireImmediately: true);
        container.listen(
          allScheduleHistoryProvider,
          (_, _) {},
          fireImmediately: true,
        );
        container.listen(
          allCompletionsProvider,
          (_, _) {},
          fireImmediately: true,
        );
        await container.read(allHabitsProvider.future);
        await container.read(allScheduleHistoryProvider.future);
        await container.read(allCompletionsProvider.future);

        final AsyncValue<OverallStatisticsSummary> overall = container.read(
          overallStatisticsProvider,
        );
        expect(overall.hasValue, isTrue);
        expect(overall.value!.totalCompletedDays, 5);
        expect(overall.value!.bestLongestStreak, greaterThanOrEqualTo(2));

        await _setViewport(tester, const Size(412, 915));
        addTearDown(() async {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          await tester.binding.setSurfaceSize(null);
        });

        final Widget app = ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            splashDelayProvider.overrideWithValue(
              const Duration(milliseconds: 10),
            ),
            clockProvider.overrideWithValue(clock),
            timezoneServiceProvider.overrideWithValue(
              const _FixedTimezoneService('Asia/Kolkata'),
            ),
            alarmPlatformServiceProvider.overrideWithValue(
              _ConfigurableAlarmService(exactGranted: false),
            ),
          ],
          child: const HabitOnApp(),
        );

        await tester.pumpWidget(app);
        await tester.pump(const Duration(milliseconds: 30));
        await tester.pumpAndSettle();

        // Home verifies honest Upcoming Alarm + Fallback alert + Greeting.
        expect(find.text('Good afternoon'), findsOneWidget);
        expect(find.text('Upcoming Alarm'), findsOneWidget);
        // At 14:30 IST, next scheduled alarm today is Read Books at 21:30 (9:30 PM)!
        expect(find.textContaining('Read Books • Today at'), findsOneWidget);
        expect(find.text('Fallback alert'), findsWidgets);

        await _captureScreenshotIfEnabled(tester, '01_home_dark_412x915');

        // Statistics tab.
        await tester.tap(find.text('Statistics'));
        await tester.pumpAndSettle();

        expect(find.text('Weekly Completion'), findsOneWidget);
        expect(find.text('Monthly Consistency'), findsOneWidget);
        expect(find.text('3/3'), findsOneWidget); // Nov 30 (Monday) 3/3!
        expect(find.text('1/2'), findsOneWidget); // Dec 1 (Tuesday) 1/2!

        await _captureScreenshotIfEnabled(tester, '02_statistics_dark_412x915');

        await tester.scrollUntilVisible(
          find.text('Habit Breakdown'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Habit Breakdown'), findsOneWidget);
        expect(find.text('Morning Run'), findsOneWidget);

        await _captureScreenshotIfEnabled(
          tester,
          '02b_statistics_heatmap_412x915',
        );

        // Tap Morning Run to open 28-day consistency sheet.
        await tester.ensureVisible(find.text('Morning Run'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Morning Run'));
        await tester.pumpAndSettle();
        expect(
          find.text('Last 28 Days (Effective-Dated Schedule)'),
          findsOneWidget,
        );
        Navigator.of(
          tester.element(find.text('Last 28 Days (Effective-Dated Schedule)')),
        ).pop();
        await tester.pumpAndSettle();

        // History screen: verify schedule history & read-only past dates.
        await tester.tap(find.byTooltip('Calendar & History'));
        await tester.pumpAndSettle();

        expect(find.text('December 2026'), findsOneWidget);
        expect(find.textContaining('completed (read-only)'), findsOneWidget);

        await _captureScreenshotIfEnabled(tester, '03_history_dec_412x915');

        // Navigate back to November 2026 and select Nov 30 (pre-edit 7:00 AM rule!).
        await tester.tap(find.byTooltip('Previous month'));
        await tester.pumpAndSettle();
        expect(find.text('November 2026'), findsOneWidget);

        await tester.tap(find.text('30'));
        await tester.pumpAndSettle();
        expect(find.text('Monday, Nov 30, 2026'), findsOneWidget);
        // Historical 7:00 AM Every day rule preserved for Morning Run on Nov 30!
        expect(find.textContaining('Every day'), findsWidgets);

        // Filter to a specific habit cleanly.
        await tester.tap(find.widgetWithText(FilterChip, 'Morning Run'));
        await tester.pumpAndSettle();
        expect(find.text('1/1 completed (100%)'), findsOneWidget);

        await cleanupTestApp(tester, db);
      },
    );

    testWidgets(
      'Compact 360x800 resolution, Theme presets, Settings permission states, Onboarding & New Habit render without overflow',
      (WidgetTester tester) async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        final _TestClock clock = _TestClock(DateTime(2026, 12, 2, 9, 15));
        await _seedRichTestData(
          db: db,
          clock: clock,
          theme: AppThemePreference.light,
        );

        await _setViewport(tester, const Size(360, 800));
        addTearDown(() async {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          await tester.binding.setSurfaceSize(null);
        });

        final _ConfigurableAlarmService alarmService =
            _ConfigurableAlarmService(
              exactGranted: false,
              notificationsGranted: false,
            );

        final Widget app = ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            splashDelayProvider.overrideWithValue(
              const Duration(milliseconds: 10),
            ),
            clockProvider.overrideWithValue(clock),
            timezoneServiceProvider.overrideWithValue(
              const _FixedTimezoneService('Asia/Kolkata'),
            ),
            alarmPlatformServiceProvider.overrideWithValue(alarmService),
          ],
          child: const HabitOnApp(),
        );

        await tester.pumpWidget(app);
        await tester.pump(const Duration(milliseconds: 30));
        await tester.pumpAndSettle();

        // Compact Home in Light Theme with denied permission alert.
        expect(find.text('Alarm permission off'), findsWidgets);
        await _captureScreenshotIfEnabled(tester, '04_home_light_360x800');

        // Navigate to New Habit form at 360x800.
        await tester.tap(find.text('Add Habit'));
        await tester.pumpAndSettle();
        await _captureScreenshotIfEnabled(
          tester,
          '05_habit_form_light_360x800',
        );
        await tester.tap(find.byTooltip('Cancel'));
        await tester.pumpAndSettle();

        // Navigate to Settings at 360x800.
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        expect(find.text('Exact Alarms Off'), findsOneWidget);
        expect(find.text('Notifications Off'), findsOneWidget);
        expect(
          find.text('Fallback Status: Blocked (notifications disabled)'),
          findsOneWidget,
        );
        await _captureScreenshotIfEnabled(tester, '06_settings_denied_360x800');

        // Grant permissions via rationale dialog -> UI updates cleanly.
        await tester.ensureVisible(find.text('Allow Permissions'));
        await tester.pumpAndSettle();
        await _captureScreenshotIfEnabled(
          tester,
          '06b_settings_diagnostics_360x800',
        );
        await tester.tap(find.text('Allow Permissions'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.text('Exact Alarms Allowed'), findsOneWidget);
        expect(find.text('Notifications Allowed'), findsOneWidget);

        // Switch theme to Midnight OLED and capture Midnight Home cleanly.
        await tester.scrollUntilVisible(
          find.text(AppThemePreference.midnight.label),
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppThemePreference.midnight.label));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        await _captureScreenshotIfEnabled(tester, '08_home_midnight_360x800');

        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();

        // Replay Onboarding (4-slide walkthrough) & capture slide 2 at 360x800.
        await tester.scrollUntilVisible(
          find.text('Replay Onboarding Walkthrough'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Replay Onboarding Walkthrough'));
        await tester.pumpAndSettle();

        // Switch theme preset to Midnight directly via repo or Settings? Verify Onboarding 4 slides.
        expect(find.text('1 • PERSONAL HABITS'), findsOneWidget);
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('2 • NATIVE OS ALARMS'), findsOneWidget);
        await _captureScreenshotIfEnabled(
          tester,
          '07_onboarding_alarms_360x800',
        );

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('3 • DAILY COMPLETIONS'), findsOneWidget);
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('4 • CALENDAR STREAKS'), findsOneWidget);
        await tester.tap(find.text('Get Started'));
        await tester.pumpAndSettle();

        expect(find.text('Morning Run'), findsOneWidget);

        await cleanupTestApp(tester, db);
      },
    );

    testWidgets(
      'Handles empty database, loading state, and database error recovery cleanly on Statistics & Settings',
      (WidgetTester tester) async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        final _TestClock clock = _TestClock(DateTime(2026, 12, 2, 10, 0));
        await DriftPreferencesRepository(
          database: db,
          clock: clock,
        ).setOnboardingCompleted(true);

        // Simulate empty DB first.
        final Widget emptyApp = ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            splashDelayProvider.overrideWithValue(
              const Duration(milliseconds: 10),
            ),
            clockProvider.overrideWithValue(clock),
            timezoneServiceProvider.overrideWithValue(
              const _FixedTimezoneService('Asia/Kolkata'),
            ),
            alarmPlatformServiceProvider.overrideWithValue(
              _ConfigurableAlarmService(),
            ),
          ],
          child: const HabitOnApp(),
        );

        await tester.pumpWidget(emptyApp);
        await tester.pump(const Duration(milliseconds: 30));
        await tester.pumpAndSettle();

        expect(find.text('No active habits scheduled yet'), findsOneWidget);
        await tester.tap(find.text('Statistics'));
        await tester.pumpAndSettle();
        expect(find.text('No habit analytics yet'), findsOneWidget);
        expect(find.text('Create First Habit'), findsOneWidget);

        await cleanupTestApp(tester, db);

        // Simulate provider stream error cleanly -> Error + Retry UI rendered.
        final AppDatabase errorDb = AppDatabase(NativeDatabase.memory());
        await DriftPreferencesRepository(
          database: errorDb,
          clock: clock,
        ).setOnboardingCompleted(true);

        final Widget errorApp = ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(errorDb),
            splashDelayProvider.overrideWithValue(
              const Duration(milliseconds: 10),
            ),
            clockProvider.overrideWithValue(clock),
            timezoneServiceProvider.overrideWithValue(
              const _FixedTimezoneService('Asia/Kolkata'),
            ),
            alarmPlatformServiceProvider.overrideWithValue(
              _ConfigurableAlarmService(),
            ),
            allHabitsProvider.overrideWith(
              (Ref ref) => Stream<List<Habit>>.error(
                Exception('Simulated SQLite read failure'),
              ),
            ),
          ],
          child: const HabitOnApp(),
        );

        await tester.pumpWidget(errorApp);
        await tester.pump(const Duration(milliseconds: 30));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Statistics'));
        await tester.pumpAndSettle();
        expect(
          find.text('Unable to calculate statistics right now.'),
          findsOneWidget,
        );
        expect(find.text('Retry'), findsOneWidget);

        await cleanupTestApp(tester, errorDb);
      },
    );
  });
}
