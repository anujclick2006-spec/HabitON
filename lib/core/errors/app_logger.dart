import 'package:flutter/foundation.dart';

/// Lightweight centralized diagnostic logger for HabitON.
abstract final class AppLogger {
  static void info(String tag, String message) {
    debugPrint('[HabitON][$tag] $message');
  }

  static void warning(String tag, String message, [Object? error]) {
    final String suffix = error == null ? '' : ' | error=$error';
    debugPrint('[HabitON][WARN][$tag] $message$suffix');
  }

  static void error(
    String tag,
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    final String errorText = error == null ? '' : ' | error=$error';
    debugPrint('[HabitON][ERROR][$tag] $message$errorText');
    if (stackTrace != null && kDebugMode) {
      debugPrint(stackTrace.toString());
    }
  }
}
