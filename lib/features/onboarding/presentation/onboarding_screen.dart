import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/routing/app_routes.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/data/repositories/preferences_repository.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/alarms/presentation/alarm_permission_ui.dart';
import 'package:habit_on/features/alarms/presentation/alarm_providers.dart';
import 'package:habit_on/shared/widgets/section_card.dart';

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.icon,
    required this.accent,
    required this.badge,
    required this.title,
    required this.body,
    required this.highlight,
  });

  final IconData icon;
  final Color accent;
  final String badge;
  final String title;
  final String body;
  final String highlight;
}

/// Interactive onboarding introducing HabitON, native alarm permissions, and streaks.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isSaving = false;

  static const List<_OnboardingSlideData> _slides = <_OnboardingSlideData>[
    _OnboardingSlideData(
      icon: Icons.bolt_rounded,
      accent: AppColors.accent,
      badge: '1 • PERSONAL HABITS',
      title: 'Habits that actually fire on time.',
      body:
          'Create daily or weekday-specific rituals with custom icons, colors, and dedicated reminder times — stored privately in SQLite on your device.',
      highlight: 'Zero ads, zero sign-ups, zero cloud lock-in.',
    ),
    _OnboardingSlideData(
      icon: Icons.alarm_rounded,
      accent: AppColors.primaryLight,
      badge: '2 • NATIVE OS ALARMS',
      title: 'Real alarms, honest fallbacks.',
      body:
          'HabitON schedules OS-level alarms (Android AlarmManager & iOS AlarmKit on iOS 26+) only when you enable alerts for a habit.',
      highlight:
          'Permissions are requested only with clear context. When exact alarms are denied, HabitON clearly switches to a notification fallback.',
    ),
    _OnboardingSlideData(
      icon: Icons.check_circle_outline_rounded,
      accent: AppColors.cyan,
      badge: '3 • DAILY COMPLETIONS',
      title: 'You decide when a habit is done.',
      body:
          'Snooze 5 or 10 minutes from any alarm alert, or stop the sound first. HabitON never marks a habit complete automatically without your confirmation.',
      highlight:
          'Tap the check circle on Home anytime on the scheduled day — with instant Undo.',
    ),
    _OnboardingSlideData(
      icon: Icons.local_fire_department_rounded,
      accent: AppColors.secondary,
      badge: '4 • CALENDAR STREAKS',
      title: 'Rest days never break your momentum.',
      body:
          'Streaks honor your local calendar date, timezone changes, and effective-dated schedule rules across weekly charts and monthly calendars.',
      highlight:
          'Review past completed and missed days accurately in Calendar & History.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await ref
          .read(preferencesRepositoryProvider)
          .setOnboardingCompleted(true);
      if (mounted) {
        context.go(AppRoutes.home);
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        'OnboardingScreen',
        'Failed saving onboarding completion',
        error,
        stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not persist onboarding status locally.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _handleNext() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final HabitOnThemeTokens tokens = context.habitTokens;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isLastPage = _currentPage == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingMd,
                vertical: AppConstants.spacingSm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    AppConstants.appName,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  TextButton(
                    onPressed: _isSaving ? null : _completeOnboarding,
                    child: const Text('Skip'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (int page) {
                  setState(() => _currentPage = page);
                },
                itemBuilder: (BuildContext context, int index) {
                  final _OnboardingSlideData slide = _slides[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(AppConstants.spacingLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const SizedBox(height: AppConstants.spacingMd),
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: slide.accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusLg,
                            ),
                            border: Border.all(
                              color: slide.accent.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Icon(
                            slide.icon,
                            size: 36,
                            color: slide.accent,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingLg),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: slide.accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusPill,
                            ),
                          ),
                          child: Text(
                            slide.badge,
                            style: textTheme.labelMedium?.copyWith(
                              color: slide.accent,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingMd),
                        Text(slide.title, style: textTheme.displaySmall),
                        const SizedBox(height: AppConstants.spacingMd),
                        Text(
                          slide.body,
                          style: textTheme.bodyLarge?.copyWith(
                            color: tokens.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingLg),
                        SectionCard(
                          borderColor: slide.accent.withValues(alpha: 0.35),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(
                                Icons.verified_user_outlined,
                                color: slide.accent,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  slide.highlight,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: tokens.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (slide.badge == '2 • NATIVE OS ALARMS') ...<Widget>[
                          const SizedBox(height: AppConstants.spacingMd),
                          _OnboardingAlarmPermissionCard(tokens: tokens),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppConstants.spacingLg),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List<Widget>.generate(_slides.length, (
                        int index,
                      ) {
                        final bool active = index == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.only(right: 8),
                          height: 8,
                          width: active ? 26 : 8,
                          decoration: BoxDecoration(
                            color: active ? tokens.accentLime : tokens.border,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusPill,
                            ),
                          ),
                        );
                      }),
                    ),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        if (_currentPage > 0)
                          OutlinedButton(
                            onPressed: _isSaving
                                ? null
                                : () {
                                    _pageController.previousPage(
                                      duration: const Duration(
                                        milliseconds: 250,
                                      ),
                                      curve: Curves.easeOutCubic,
                                    );
                                  },
                            child: const Text('Back'),
                          ),
                        FilledButton(
                          onPressed: _isSaving ? null : _handleNext,
                          child: Text(isLastPage ? 'Get Started' : 'Next'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingAlarmPermissionCard extends ConsumerWidget {
  const _OnboardingAlarmPermissionCard({required this.tokens});

  final HabitOnThemeTokens tokens;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AlarmPermissionState state =
        ref.watch(alarmPermissionProvider).value ??
        const AlarmPermissionState.unsupported();
    final bool granted = state.canScheduleNativeAlarm;

    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(
            child: AlarmStatusChip(
              label: !state.isSupported
                  ? 'Configured on Android / iOS devices'
                  : granted
                  ? 'Alarm permissions granted'
                  : 'Optional: enable exact alarm access',
              icon: granted ? Icons.alarm_on_rounded : Icons.alarm_add_rounded,
              color: granted ? tokens.accentLime : AppColors.primaryLight,
            ),
          ),
          if (!granted && state.isSupported) ...<Widget>[
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => AlarmPermissionUi.showRationaleAndRequest(
                context: context,
                ref: ref,
              ),
              child: const Text('Enable'),
            ),
          ],
        ],
      ),
    );
  }
}
