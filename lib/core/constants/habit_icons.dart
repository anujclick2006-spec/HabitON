import 'package:flutter/material.dart';

/// Metadata for a curated habit icon entry.
class HabitIconOption {
  const HabitIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });

  final String key;
  final String label;
  final IconData icon;
}

/// Curated vector icon registry keyed by stable string identifiers so
/// SQLite persistence remains independent of Flutter font codepoints.
abstract final class HabitIcons {
  static const String defaultKey = 'bolt';

  static const List<HabitIconOption> options = <HabitIconOption>[
    HabitIconOption(key: 'bolt', label: 'Energy', icon: Icons.bolt_rounded),
    HabitIconOption(
      key: 'book',
      label: 'Reading',
      icon: Icons.menu_book_rounded,
    ),
    HabitIconOption(
      key: 'fitness',
      label: 'Workout',
      icon: Icons.fitness_center_rounded,
    ),
    HabitIconOption(
      key: 'water',
      label: 'Hydrate',
      icon: Icons.water_drop_rounded,
    ),
    HabitIconOption(
      key: 'meditate',
      label: 'Mindful',
      icon: Icons.self_improvement_rounded,
    ),
    HabitIconOption(key: 'code', label: 'Deep Work', icon: Icons.code_rounded),
    HabitIconOption(
      key: 'run',
      label: 'Run',
      icon: Icons.directions_run_rounded,
    ),
    HabitIconOption(key: 'sleep', label: 'Sleep', icon: Icons.bedtime_rounded),
    HabitIconOption(
      key: 'music',
      label: 'Practice',
      icon: Icons.music_note_rounded,
    ),
    HabitIconOption(
      key: 'journal',
      label: 'Journal',
      icon: Icons.edit_note_rounded,
    ),
    HabitIconOption(
      key: 'nutrition',
      label: 'Eat Well',
      icon: Icons.restaurant_rounded,
    ),
    HabitIconOption(
      key: 'pill',
      label: 'Health',
      icon: Icons.medication_rounded,
    ),
  ];

  static final Map<String, HabitIconOption> _byKey = <String, HabitIconOption>{
    for (final HabitIconOption option in options) option.key: option,
  };

  /// Returns the [IconData] for [key], falling back to [Icons.bolt_rounded].
  static IconData resolve(String key) {
    return (_byKey[key] ?? options.first).icon;
  }

  /// Returns the human-readable label for [key].
  static String labelOf(String key) {
    return (_byKey[key] ?? options.first).label;
  }
}
