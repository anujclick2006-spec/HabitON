/// Application-wide constants for HabitON.
abstract final class AppConstants {
  static const String appName = 'HabitON';
  static const String appTagline = 'Lock in daily rituals with real alarms.';
  static const String appVersion = '1.0.0';

  /// Platform channel identifier bridging Dart and Android/iOS alarm services.
  static const String alarmChannelName = 'com.habiton/alarms';

  /// Allowed snooze durations (in minutes) per product specification.
  static const List<int> snoozeDurationsMinutes = <int>[5, 10];
  static const int defaultSnoozeMinutes = 5;

  /// Layout spacing & shape tokens.
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 16;
  static const double spacingLg = 24;
  static const double spacingXl = 32;

  static const double radiusSm = 12;
  static const double radiusMd = 18;
  static const double radiusLg = 24;
  static const double radiusPill = 999;

  /// Maximum habit name length enforced in UI & domain validation.
  static const int maxHabitNameLength = 60;
  static const int maxHabitDescriptionLength = 200;
}
