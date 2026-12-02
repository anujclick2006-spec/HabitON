/// Supported theme presets selectable from Settings.
enum AppThemePreference {
  dark(
    label: 'HabitON Dark',
    description: 'Slate dark with neon lime & electric purple',
  ),
  midnight(
    label: 'Midnight OLED',
    description: 'Deep true-dark background for OLED screens',
  ),
  light(label: 'Daylight Crisp', description: 'High-contrast light surface');

  const AppThemePreference({required this.label, required this.description});

  final String label;
  final String description;
}
