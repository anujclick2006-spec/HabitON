import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/routing/app_routes.dart';
import 'package:habit_on/data/repositories/preferences_repository.dart';
import 'package:habit_on/features/onboarding/presentation/onboarding_state.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/widgets/habit_on_logo.dart';

/// Animated launch screen routing to onboarding (first run) or home from SQLite state.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _navigationTimer;
  Future<AppPreferencesData>? _preferencesFuture;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();

    _preferencesFuture = ref
        .read(preferencesRepositoryProvider)
        .getPreferences();
    final Duration delay = ref.read(splashDelayProvider);
    _navigationTimer = Timer(delay, _navigateNext);
  }

  Future<void> _navigateNext() async {
    bool onboardingDone = false;
    try {
      final AppPreferencesData prefs =
          await (_preferencesFuture ??
              ref.read(preferencesRepositoryProvider).getPreferences());
      onboardingDone = prefs.onboardingCompleted;
    } catch (error, stackTrace) {
      AppLogger.error(
        'SplashScreen',
        'Failed loading initial preferences; defaulting to onboarding',
        error,
        stackTrace,
      );
    }
    if (!mounted) return;
    context.go(onboardingDone ? AppRoutes.home : AppRoutes.onboarding);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLg),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const HabitOnLogo(size: 88),
                    const SizedBox(height: AppConstants.spacingMd),
                    Text(
                      AppConstants.appTagline,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppConstants.spacingXl),
                    SizedBox(
                      width: 120,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusPill,
                        ),
                        child: LinearProgressIndicator(
                          minHeight: 4,
                          backgroundColor: AppColors.surfaceElevated,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.accent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
