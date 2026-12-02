/// Named route paths used across GoRouter navigation.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String statistics = '/statistics';
  static const String history = '/statistics/history';
  static const String settings = '/settings';
  static const String newHabit = '/habits/new';
  static const String editHabitPattern = '/habits/:id/edit';

  static String editHabit(String habitId) => '/habits/$habitId/edit';
}
