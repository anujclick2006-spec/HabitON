import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/routing/app_router.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/core/theme/app_theme_mode.dart';
import 'package:habit_on/features/alarms/presentation/alarm_providers.dart';
import 'package:habit_on/features/habits/presentation/completion_providers.dart';
import 'package:habit_on/features/onboarding/presentation/onboarding_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    AppLogger.error(
      'FlutterError',
      details.exceptionAsString(),
      details.exception,
      details.stack,
    );
  };

  runZonedGuarded(() => runApp(const ProviderScope(child: HabitOnApp())), (
    Object error,
    StackTrace stackTrace,
  ) {
    AppLogger.error(
      'UncaughtZoneError',
      'Unhandled async exception in root zone',
      error,
      stackTrace,
    );
  });
}

/// Root HabitON application widget configured with Riverpod, GoRouter, and AppTheme.
class HabitOnApp extends ConsumerStatefulWidget {
  const HabitOnApp({super.key});

  @override
  ConsumerState<HabitOnApp> createState() => _HabitOnAppState();
}

class _HabitOnAppState extends ConsumerState<HabitOnApp> {
  late final AppLifecycleListener _lifecycleListener;
  bool _reconcileInProgress = false;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: _reconcileOnLifecycleEvent,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reconcileOnLifecycleEvent();
    });
  }

  Future<void> _reconcileOnLifecycleEvent() async {
    if (!mounted || _reconcileInProgress) return;
    _reconcileInProgress = true;
    try {
      ref.invalidate(localTimezoneIdProvider);
      await ref.read(alarmSyncCoordinatorProvider).handleAppResumed();
      if (mounted) {
        await ref.read(alarmPermissionProvider.notifier).refresh();
      }
    } catch (error, stackTrace) {
      AppLogger.warning(
        'HabitOnApp',
        'Alarm reconciliation skipped or failed during lifecycle sync: $error',
      );
      AppLogger.error(
        'HabitOnApp',
        'Lifecycle alarm reconciliation error',
        error,
        stackTrace,
      );
    } finally {
      _reconcileInProgress = false;
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppThemePreference themePreference = ref.watch(
      activeThemePreferenceProvider,
    );
    final router = ref.watch(appRouterProvider);
    final bool isLight = themePreference == AppThemePreference.light;
    final SystemUiOverlayStyle overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
      statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: switch (themePreference) {
        AppThemePreference.dark => AppColors.surface,
        AppThemePreference.midnight => AppColors.midnightSurface,
        AppThemePreference.light => AppColors.lightSurface,
      },
      systemNavigationBarIconBrightness: isLight
          ? Brightness.dark
          : Brightness.light,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(themePreference),
        routerConfig: router,
      ),
    );
  }
}
