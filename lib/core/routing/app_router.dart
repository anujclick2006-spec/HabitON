import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_on/core/routing/app_routes.dart';
import 'package:habit_on/features/habits/presentation/habit_form_screen.dart';
import 'package:habit_on/features/history/presentation/history_screen.dart';
import 'package:habit_on/features/home/presentation/home_screen.dart';
import 'package:habit_on/features/onboarding/presentation/onboarding_screen.dart';
import 'package:habit_on/features/onboarding/presentation/splash_screen.dart';
import 'package:habit_on/features/settings/presentation/settings_screen.dart';
import 'package:habit_on/features/statistics/presentation/statistics_screen.dart';
import 'package:habit_on/shared/widgets/app_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'rootNavigator',
);

/// Riverpod provider exposing the centralized [GoRouter] configuration.
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _buildFadeSlidePage(
              key: state.pageKey,
              child: const OnboardingScreen(),
            ),
      ),
      StatefulShellRoute.indexedStack(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) {
              return AppShell(navigationShell: navigationShell);
            },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (BuildContext context, GoRouterState state) =>
                    const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.statistics,
                name: 'statistics',
                builder: (BuildContext context, GoRouterState state) =>
                    const StatisticsScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'history',
                    name: 'history',
                    pageBuilder: (BuildContext context, GoRouterState state) =>
                        _buildFadeSlidePage(
                          key: state.pageKey,
                          child: const HistoryScreen(),
                        ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.settings,
                name: 'settings',
                builder: (BuildContext context, GoRouterState state) =>
                    const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.newHabit,
        name: 'newHabit',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _buildFadeSlidePage(
              key: state.pageKey,
              child: const HabitFormScreen(),
            ),
      ),
      GoRoute(
        path: AppRoutes.editHabitPattern,
        name: 'editHabit',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (BuildContext context, GoRouterState state) {
          final String? habitId = state.pathParameters['id'];
          return _buildFadeSlidePage(
            key: state.pageKey,
            child: HabitFormScreen(habitId: habitId),
          );
        },
      ),
    ],
  );
});

CustomTransitionPage<void> _buildFadeSlidePage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 240),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget pageChild,
        ) {
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: pageChild,
            ),
          );
        },
  );
}
