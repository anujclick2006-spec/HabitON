import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/constants/habit_icons.dart';
import 'package:habit_on/core/errors/app_exception.dart';
import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/data/repositories/habit_repository.dart';
import 'package:habit_on/features/alarms/application/alarm_sync_coordinator.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/alarms/presentation/alarm_permission_ui.dart';
import 'package:habit_on/features/alarms/presentation/alarm_providers.dart';
import 'package:habit_on/features/habits/presentation/habit_actions.dart';
import 'package:habit_on/features/onboarding/presentation/onboarding_state.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/widgets/section_card.dart';

/// Add/Edit Habit form backed by SQLite [HabitRepository].
class HabitFormScreen extends ConsumerStatefulWidget {
  const HabitFormScreen({super.key, this.habitId});

  final String? habitId;

  bool get isEditing => habitId != null;

  @override
  ConsumerState<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends ConsumerState<HabitFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedIconKey = HabitIcons.defaultKey;
  Color _selectedColor = AppColors.habitPalette.first;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 7, minute: 30);
  HabitRepeatType _repeatType = HabitRepeatType.daily;
  final Set<int> _selectedWeekdays = <int>{1, 2, 3, 4, 5, 6, 7};
  bool _alarmEnabled = true;
  bool _notificationEnabled = true;
  late int _snoozeMinutes;
  String? _weekdayError;

  bool _isLoadingHabit = false;
  bool _isSaving = false;
  String? _loadError;
  Habit? _loadedHabit;

  static const List<({int weekday, String shortLabel})> _weekdayOptions =
      <({int weekday, String shortLabel})>[
        (weekday: DateTime.monday, shortLabel: 'M'),
        (weekday: DateTime.tuesday, shortLabel: 'T'),
        (weekday: DateTime.wednesday, shortLabel: 'W'),
        (weekday: DateTime.thursday, shortLabel: 'T'),
        (weekday: DateTime.friday, shortLabel: 'F'),
        (weekday: DateTime.saturday, shortLabel: 'S'),
        (weekday: DateTime.sunday, shortLabel: 'S'),
      ];

  @override
  void initState() {
    super.initState();
    _snoozeMinutes = ref.read(persistedDefaultSnoozeMinutesProvider);
    if (widget.isEditing) {
      _isLoadingHabit = true;
      Future<void>.microtask(_loadExistingHabit);
    }
  }

  Future<void> _loadExistingHabit() async {
    final String? id = widget.habitId;
    if (id == null) return;
    setState(() {
      _isLoadingHabit = true;
      _loadError = null;
    });
    try {
      final Habit? habit = await ref
          .read(habitRepositoryProvider)
          .getHabitById(id);
      if (!mounted) return;
      if (habit == null) {
        setState(() {
          _isLoadingHabit = false;
          _loadError = 'This habit could not be found.';
        });
        return;
      }
      _applyHabit(habit);
    } catch (error, stackTrace) {
      AppLogger.error(
        'HabitFormScreen',
        'Failed loading habit "$id"',
        error,
        stackTrace,
      );
      if (!mounted) return;
      setState(() {
        _isLoadingHabit = false;
        _loadError = error is AppException
            ? error.message
            : 'Unable to load habit details.';
      });
    }
  }

  void _applyHabit(Habit habit) {
    _nameController.text = habit.name;
    _descriptionController.text = habit.description ?? '';
    setState(() {
      _loadedHabit = habit;
      _selectedIconKey = habit.iconKey;
      _selectedColor = Color(habit.colorValue);
      _selectedTime = TimeOfDay(
        hour: habit.scheduledHour,
        minute: habit.scheduledMinute,
      );
      _repeatType = habit.repeatType;
      _selectedWeekdays
        ..clear()
        ..addAll(WeekdayMask.toWeekdays(habit.weekdaysMask));
      _alarmEnabled = habit.alarmEnabled;
      _notificationEnabled = habit.notificationEnabled;
      _snoozeMinutes =
          AppConstants.snoozeDurationsMinutes.contains(habit.snoozeMinutes)
          ? habit.snoozeMinutes
          : AppConstants.defaultSnoozeMinutes;
      _weekdayError = null;
      _isLoadingHabit = false;
      _loadError = null;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  void _toggleWeekday(int weekday) {
    setState(() {
      if (_selectedWeekdays.contains(weekday)) {
        _selectedWeekdays.remove(weekday);
      } else {
        _selectedWeekdays.add(weekday);
      }
      _repeatType = _selectedWeekdays.length == 7
          ? HabitRepeatType.daily
          : HabitRepeatType.customWeekdays;
      _weekdayError = _selectedWeekdays.isEmpty
          ? 'Select at least one weekday.'
          : null;
    });
  }

  void _setFrequency(HabitRepeatType frequency) {
    setState(() {
      _repeatType = frequency;
      if (frequency == HabitRepeatType.daily) {
        _selectedWeekdays
          ..clear()
          ..addAll(<int>{1, 2, 3, 4, 5, 6, 7});
        _weekdayError = null;
      } else if (_selectedWeekdays.length == 7) {
        _selectedWeekdays
          ..clear()
          ..addAll(<int>{1, 2, 3, 4, 5});
      }
    });
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    final bool formValid = _formKey.currentState?.validate() ?? false;
    final bool hasWeekdays = _selectedWeekdays.isNotEmpty;

    setState(() {
      _weekdayError = hasWeekdays ? null : 'Select at least one weekday.';
    });

    if (!formValid || !hasWeekdays) return;

    setState(() => _isSaving = true);
    try {
      final int mask = WeekdayMask.fromWeekdays(_selectedWeekdays);
      final HabitRepeatType effectiveRepeat = mask == WeekdayMask.allDays
          ? HabitRepeatType.daily
          : HabitRepeatType.customWeekdays;

      final HabitInput input = HabitInput(
        name: _nameController.text,
        description: _descriptionController.text,
        iconKey: _selectedIconKey,
        colorValue: _selectedColor.toARGB32(),
        scheduledHour: _selectedTime.hour,
        scheduledMinute: _selectedTime.minute,
        repeatType: effectiveRepeat,
        weekdaysMask: mask,
        alarmEnabled: _alarmEnabled,
        notificationEnabled: _notificationEnabled,
        snoozeMinutes: _snoozeMinutes,
      );

      final HabitRepository repository = ref.read(habitRepositoryProvider);
      final AlarmSyncCoordinator alarmCoordinator = ref.read(
        alarmSyncCoordinatorProvider,
      );
      final AlarmScheduleResult alarmResult;
      if (widget.isEditing) {
        final Habit updated = await repository.updateHabit(
          widget.habitId!,
          input,
        );
        alarmResult = await alarmCoordinator.onHabitUpdated(updated);
      } else {
        final Habit created = await repository.createHabit(input);
        alarmResult = await alarmCoordinator.onHabitCreated(created);
      }

      if (!mounted) return;
      final String baseAction = widget.isEditing ? 'Updated' : 'Created';
      final String statusSuffix = switch (alarmResult.deliveryMode) {
        AlarmDeliveryMode.notificationFallback when input.alarmEnabled =>
          ' (using notification fallback — exact alarm permission not granted)',
        AlarmDeliveryMode.permissionDenied when input.alarmEnabled =>
          ' (alarm permission needed in Settings)',
        _ => '',
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$baseAction "${input.name}"$statusSuffix.')),
      );
      context.pop(true);
    } catch (error, stackTrace) {
      AppLogger.error(
        'HabitFormScreen',
        'Failed saving habit',
        error,
        stackTrace,
      );
      if (!mounted) return;
      final String message = error is AppException
          ? error.message
          : 'Failed to save habit locally.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _handleArchiveToggle() async {
    final Habit? habit = _loadedHabit;
    if (habit == null || _isSaving) return;
    setState(() => _isSaving = true);
    final bool ok = await HabitUiActions.toggleArchiveHabit(
      context: context,
      ref: ref,
      habit: habit,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (ok) {
      context.pop(true);
    }
  }

  Future<void> _handleDelete() async {
    final Habit? habit = _loadedHabit;
    if (habit == null || _isSaving) return;
    setState(() => _isSaving = true);
    final bool deleted = await HabitUiActions.confirmAndDeleteHabit(
      context: context,
      ref: ref,
      habit: habit,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (deleted) {
      context.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final HabitOnThemeTokens tokens = context.habitTokens;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String formattedTime = _selectedTime.format(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Cancel',
          onPressed: _isSaving ? null : () => context.pop(),
        ),
        title: Text(widget.isEditing ? 'Edit Habit' : 'New Habit'),
        actions: <Widget>[
          if (widget.isEditing && _loadedHabit != null) ...<Widget>[
            IconButton(
              tooltip: _loadedHabit!.isArchived
                  ? 'Restore habit'
                  : 'Archive habit',
              onPressed: _isSaving ? null : _handleArchiveToggle,
              icon: Icon(
                _loadedHabit!.isArchived
                    ? Icons.unarchive_rounded
                    : Icons.archive_outlined,
              ),
            ),
            IconButton(
              tooltip: 'Delete habit',
              onPressed: _isSaving ? null : _handleDelete,
              icon: Icon(Icons.delete_outline_rounded, color: tokens.coral),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: _buildBody(context, tokens, textTheme, formattedTime),
      ),
      bottomNavigationBar: _isLoadingHabit || _loadError != null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(
                AppConstants.spacingMd,
                AppConstants.spacingSm,
                AppConstants.spacingMd,
                AppConstants.spacingMd,
              ),
              child: FilledButton(
                onPressed: _isSaving ? null : _handleSave,
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(widget.isEditing ? 'Update Habit' : 'Save Habit'),
              ),
            ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    HabitOnThemeTokens tokens,
    TextTheme textTheme,
    String formattedTime,
  ) {
    if (_isLoadingHabit) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.error_outline_rounded, size: 42, color: tokens.coral),
              const SizedBox(height: AppConstants.spacingMd),
              Text(_loadError!, textAlign: TextAlign.center),
              const SizedBox(height: AppConstants.spacingMd),
              FilledButton(
                onPressed: _loadExistingHabit,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SectionCard(
              borderColor: _selectedColor.withValues(alpha: 0.5),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: _selectedColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusMd,
                      ),
                    ),
                    child: Icon(
                      HabitIcons.resolve(_selectedIconKey),
                      color: _selectedColor,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _nameController.text.trim().isEmpty
                              ? 'Your Habit Preview'
                              : _nameController.text.trim(),
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$formattedTime • ${WeekdayMask.formatSummary(_selectedWeekdays.isEmpty ? 0 : WeekdayMask.fromWeekdays(_selectedWeekdays))}',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (widget.isEditing) ...<Widget>[
              const SizedBox(height: AppConstants.spacingSm),
              Text(
                'Schedule edits apply from the next local calendar day while preserving past schedule history.',
                style: textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: AppConstants.spacingLg),
            Text('Habit Name', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              maxLength: AppConstants.maxHabitNameLength,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'e.g. Morning Reading',
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a habit name.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppConstants.spacingSm),
            Text('Description (Optional)', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLength: AppConstants.maxHabitDescriptionLength,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'e.g. Read 15 pages before checking messages',
              ),
            ),
            const SizedBox(height: AppConstants.spacingMd),
            Text('Icon', style: textTheme.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: HabitIcons.options.map((HabitIconOption option) {
                final bool selected = option.key == _selectedIconKey;
                return InkWell(
                  onTap: () => setState(() => _selectedIconKey = option.key),
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: selected
                          ? _selectedColor.withValues(alpha: 0.2)
                          : tokens.surface,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSm,
                      ),
                      border: Border.all(
                        color: selected ? _selectedColor : tokens.border,
                        width: selected ? 1.8 : 1,
                      ),
                    ),
                    child: Icon(
                      option.icon,
                      color: selected ? _selectedColor : tokens.textSecondary,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppConstants.spacingLg),
            Text('Color', style: textTheme.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: AppColors.habitPalette.map((Color color) {
                final bool selected =
                    color.toARGB32() == _selectedColor.toARGB32();
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Semantics(
                    selected: selected,
                    label: 'Select habit color',
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? tokens.textPrimary
                              : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: selected
                          ? const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppConstants.spacingLg),
            Text('Reminder Time', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            SectionCard(
              onTap: _pickTime,
              child: Row(
                children: <Widget>[
                  Icon(Icons.schedule_rounded, color: tokens.accentLime),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(formattedTime, style: textTheme.titleMedium),
                  ),
                  Text(
                    'Change',
                    style: textTheme.labelLarge?.copyWith(
                      color: tokens.accentLime,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacingLg),
            Text('Repeat Frequency', style: textTheme.titleSmall),
            const SizedBox(height: 10),
            SegmentedButton<HabitRepeatType>(
              segments: HabitRepeatType.values
                  .map(
                    (HabitRepeatType f) => ButtonSegment<HabitRepeatType>(
                      value: f,
                      label: Text(f.label),
                    ),
                  )
                  .toList(),
              selected: <HabitRepeatType>{_repeatType},
              onSelectionChanged: (Set<HabitRepeatType> value) {
                _setFrequency(value.first);
              },
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _weekdayOptions.map((option) {
                final bool selected = _selectedWeekdays.contains(
                  option.weekday,
                );
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      onTap: () => _toggleWeekday(option.weekday),
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSm,
                      ),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary
                              : tokens.surfaceElevated,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSm,
                          ),
                          border: Border.all(
                            color: selected
                                ? AppColors.primaryLight
                                : tokens.border,
                          ),
                        ),
                        child: Text(
                          option.shortLabel,
                          style: textTheme.labelLarge?.copyWith(
                            color: selected
                                ? Colors.white
                                : tokens.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (_weekdayError != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _weekdayError!,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: AppConstants.spacingLg),
            SectionCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: <Widget>[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Native Alarm Alert'),
                    subtitle: const Text(
                      'Play audible OS alarm with Stop & Snooze',
                    ),
                    value: _alarmEnabled,
                    onChanged: (bool value) {
                      setState(() => _alarmEnabled = value);
                    },
                  ),
                  Divider(color: tokens.border, height: 1),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Notifications'),
                    subtitle: const Text('Show reminder alert banner'),
                    value: _notificationEnabled,
                    onChanged: (bool value) {
                      setState(() => _notificationEnabled = value);
                    },
                  ),
                  if (_alarmEnabled) ...<Widget>[
                    Divider(color: tokens.border, height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 8,
                          children: <Widget>[
                            Text(
                              'Snooze Duration',
                              style: textTheme.titleSmall,
                            ),
                            SegmentedButton<int>(
                              segments: AppConstants.snoozeDurationsMinutes
                                  .map(
                                    (int m) => ButtonSegment<int>(
                                      value: m,
                                      label: Text('$m min'),
                                    ),
                                  )
                                  .toList(),
                              selected: <int>{_snoozeMinutes},
                              onSelectionChanged: (Set<int> val) {
                                setState(() => _snoozeMinutes = val.first);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (ref.watch(alarmPermissionProvider).value
                        case final AlarmPermissionState permState
                        when permState.isSupported &&
                            !permState.canScheduleNativeAlarm) ...<Widget>[
                      Divider(color: tokens.border, height: 1),
                      Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 4),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: tokens.warning,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _notificationEnabled &&
                                        permState.notificationsGranted
                                    ? 'Exact alarm permission disabled — this habit will use an inexact notification fallback.'
                                    : 'Alarm or notification permissions are disabled — grant permission so alerts fire.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: tokens.warning,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  AlarmPermissionUi.showRationaleAndRequest(
                                    context: context,
                                    ref: ref,
                                  ),
                              child: const Text('Allow'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacingLg),
          ],
        ),
      ),
    );
  }
}
