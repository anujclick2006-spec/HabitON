// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $HabitsTable extends Habits with TableInfo<$HabitsTable, HabitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledHourMeta = const VerificationMeta(
    'scheduledHour',
  );
  @override
  late final GeneratedColumn<int> scheduledHour = GeneratedColumn<int>(
    'scheduled_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledMinuteMeta = const VerificationMeta(
    'scheduledMinute',
  );
  @override
  late final GeneratedColumn<int> scheduledMinute = GeneratedColumn<int>(
    'scheduled_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repeatTypeMeta = const VerificationMeta(
    'repeatType',
  );
  @override
  late final GeneratedColumn<String> repeatType = GeneratedColumn<String>(
    'repeat_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdaysMaskMeta = const VerificationMeta(
    'weekdaysMask',
  );
  @override
  late final GeneratedColumn<int> weekdaysMask = GeneratedColumn<int>(
    'weekdays_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alarmEnabledMeta = const VerificationMeta(
    'alarmEnabled',
  );
  @override
  late final GeneratedColumn<bool> alarmEnabled = GeneratedColumn<bool>(
    'alarm_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("alarm_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _notificationEnabledMeta =
      const VerificationMeta('notificationEnabled');
  @override
  late final GeneratedColumn<bool> notificationEnabled = GeneratedColumn<bool>(
    'notification_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notification_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _snoozeMinutesMeta = const VerificationMeta(
    'snoozeMinutes',
  );
  @override
  late final GeneratedColumn<int> snoozeMinutes = GeneratedColumn<int>(
    'snooze_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdLocalDateMeta = const VerificationMeta(
    'createdLocalDate',
  );
  @override
  late final GeneratedColumn<String> createdLocalDate = GeneratedColumn<String>(
    'created_local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneIdMeta = const VerificationMeta(
    'timezoneId',
  );
  @override
  late final GeneratedColumn<String> timezoneId = GeneratedColumn<String>(
    'timezone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    iconKey,
    colorValue,
    scheduledHour,
    scheduledMinute,
    repeatType,
    weekdaysMask,
    alarmEnabled,
    notificationEnabled,
    snoozeMinutes,
    isArchived,
    createdAtUtc,
    updatedAtUtc,
    createdLocalDate,
    timezoneId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habits';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('scheduled_hour')) {
      context.handle(
        _scheduledHourMeta,
        scheduledHour.isAcceptableOrUnknown(
          data['scheduled_hour']!,
          _scheduledHourMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledHourMeta);
    }
    if (data.containsKey('scheduled_minute')) {
      context.handle(
        _scheduledMinuteMeta,
        scheduledMinute.isAcceptableOrUnknown(
          data['scheduled_minute']!,
          _scheduledMinuteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledMinuteMeta);
    }
    if (data.containsKey('repeat_type')) {
      context.handle(
        _repeatTypeMeta,
        repeatType.isAcceptableOrUnknown(data['repeat_type']!, _repeatTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_repeatTypeMeta);
    }
    if (data.containsKey('weekdays_mask')) {
      context.handle(
        _weekdaysMaskMeta,
        weekdaysMask.isAcceptableOrUnknown(
          data['weekdays_mask']!,
          _weekdaysMaskMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weekdaysMaskMeta);
    }
    if (data.containsKey('alarm_enabled')) {
      context.handle(
        _alarmEnabledMeta,
        alarmEnabled.isAcceptableOrUnknown(
          data['alarm_enabled']!,
          _alarmEnabledMeta,
        ),
      );
    }
    if (data.containsKey('notification_enabled')) {
      context.handle(
        _notificationEnabledMeta,
        notificationEnabled.isAcceptableOrUnknown(
          data['notification_enabled']!,
          _notificationEnabledMeta,
        ),
      );
    }
    if (data.containsKey('snooze_minutes')) {
      context.handle(
        _snoozeMinutesMeta,
        snoozeMinutes.isAcceptableOrUnknown(
          data['snooze_minutes']!,
          _snoozeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('created_local_date')) {
      context.handle(
        _createdLocalDateMeta,
        createdLocalDate.isAcceptableOrUnknown(
          data['created_local_date']!,
          _createdLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdLocalDateMeta);
    }
    if (data.containsKey('timezone_id')) {
      context.handle(
        _timezoneIdMeta,
        timezoneId.isAcceptableOrUnknown(data['timezone_id']!, _timezoneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HabitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      )!,
      scheduledHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_hour'],
      )!,
      scheduledMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_minute'],
      )!,
      repeatType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_type'],
      )!,
      weekdaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays_mask'],
      )!,
      alarmEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}alarm_enabled'],
      )!,
      notificationEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notification_enabled'],
      )!,
      snoozeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snooze_minutes'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      createdLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_local_date'],
      )!,
      timezoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone_id'],
      )!,
    );
  }

  @override
  $HabitsTable createAlias(String alias) {
    return $HabitsTable(attachedDatabase, alias);
  }
}

class HabitRow extends DataClass implements Insertable<HabitRow> {
  final String id;
  final String name;
  final String? description;
  final String iconKey;
  final int colorValue;
  final int scheduledHour;
  final int scheduledMinute;
  final String repeatType;
  final int weekdaysMask;
  final bool alarmEnabled;
  final bool notificationEnabled;
  final int snoozeMinutes;
  final bool isArchived;
  final int createdAtUtc;
  final int updatedAtUtc;
  final String createdLocalDate;
  final String timezoneId;
  const HabitRow({
    required this.id,
    required this.name,
    this.description,
    required this.iconKey,
    required this.colorValue,
    required this.scheduledHour,
    required this.scheduledMinute,
    required this.repeatType,
    required this.weekdaysMask,
    required this.alarmEnabled,
    required this.notificationEnabled,
    required this.snoozeMinutes,
    required this.isArchived,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.createdLocalDate,
    required this.timezoneId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['icon_key'] = Variable<String>(iconKey);
    map['color_value'] = Variable<int>(colorValue);
    map['scheduled_hour'] = Variable<int>(scheduledHour);
    map['scheduled_minute'] = Variable<int>(scheduledMinute);
    map['repeat_type'] = Variable<String>(repeatType);
    map['weekdays_mask'] = Variable<int>(weekdaysMask);
    map['alarm_enabled'] = Variable<bool>(alarmEnabled);
    map['notification_enabled'] = Variable<bool>(notificationEnabled);
    map['snooze_minutes'] = Variable<int>(snoozeMinutes);
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['created_local_date'] = Variable<String>(createdLocalDate);
    map['timezone_id'] = Variable<String>(timezoneId);
    return map;
  }

  HabitsCompanion toCompanion(bool nullToAbsent) {
    return HabitsCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      iconKey: Value(iconKey),
      colorValue: Value(colorValue),
      scheduledHour: Value(scheduledHour),
      scheduledMinute: Value(scheduledMinute),
      repeatType: Value(repeatType),
      weekdaysMask: Value(weekdaysMask),
      alarmEnabled: Value(alarmEnabled),
      notificationEnabled: Value(notificationEnabled),
      snoozeMinutes: Value(snoozeMinutes),
      isArchived: Value(isArchived),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      createdLocalDate: Value(createdLocalDate),
      timezoneId: Value(timezoneId),
    );
  }

  factory HabitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      scheduledHour: serializer.fromJson<int>(json['scheduledHour']),
      scheduledMinute: serializer.fromJson<int>(json['scheduledMinute']),
      repeatType: serializer.fromJson<String>(json['repeatType']),
      weekdaysMask: serializer.fromJson<int>(json['weekdaysMask']),
      alarmEnabled: serializer.fromJson<bool>(json['alarmEnabled']),
      notificationEnabled: serializer.fromJson<bool>(
        json['notificationEnabled'],
      ),
      snoozeMinutes: serializer.fromJson<int>(json['snoozeMinutes']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      createdLocalDate: serializer.fromJson<String>(json['createdLocalDate']),
      timezoneId: serializer.fromJson<String>(json['timezoneId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'iconKey': serializer.toJson<String>(iconKey),
      'colorValue': serializer.toJson<int>(colorValue),
      'scheduledHour': serializer.toJson<int>(scheduledHour),
      'scheduledMinute': serializer.toJson<int>(scheduledMinute),
      'repeatType': serializer.toJson<String>(repeatType),
      'weekdaysMask': serializer.toJson<int>(weekdaysMask),
      'alarmEnabled': serializer.toJson<bool>(alarmEnabled),
      'notificationEnabled': serializer.toJson<bool>(notificationEnabled),
      'snoozeMinutes': serializer.toJson<int>(snoozeMinutes),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'createdLocalDate': serializer.toJson<String>(createdLocalDate),
      'timezoneId': serializer.toJson<String>(timezoneId),
    };
  }

  HabitRow copyWith({
    String? id,
    String? name,
    Value<String?> description = const Value.absent(),
    String? iconKey,
    int? colorValue,
    int? scheduledHour,
    int? scheduledMinute,
    String? repeatType,
    int? weekdaysMask,
    bool? alarmEnabled,
    bool? notificationEnabled,
    int? snoozeMinutes,
    bool? isArchived,
    int? createdAtUtc,
    int? updatedAtUtc,
    String? createdLocalDate,
    String? timezoneId,
  }) => HabitRow(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    iconKey: iconKey ?? this.iconKey,
    colorValue: colorValue ?? this.colorValue,
    scheduledHour: scheduledHour ?? this.scheduledHour,
    scheduledMinute: scheduledMinute ?? this.scheduledMinute,
    repeatType: repeatType ?? this.repeatType,
    weekdaysMask: weekdaysMask ?? this.weekdaysMask,
    alarmEnabled: alarmEnabled ?? this.alarmEnabled,
    notificationEnabled: notificationEnabled ?? this.notificationEnabled,
    snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
    isArchived: isArchived ?? this.isArchived,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    createdLocalDate: createdLocalDate ?? this.createdLocalDate,
    timezoneId: timezoneId ?? this.timezoneId,
  );
  HabitRow copyWithCompanion(HabitsCompanion data) {
    return HabitRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      scheduledHour: data.scheduledHour.present
          ? data.scheduledHour.value
          : this.scheduledHour,
      scheduledMinute: data.scheduledMinute.present
          ? data.scheduledMinute.value
          : this.scheduledMinute,
      repeatType: data.repeatType.present
          ? data.repeatType.value
          : this.repeatType,
      weekdaysMask: data.weekdaysMask.present
          ? data.weekdaysMask.value
          : this.weekdaysMask,
      alarmEnabled: data.alarmEnabled.present
          ? data.alarmEnabled.value
          : this.alarmEnabled,
      notificationEnabled: data.notificationEnabled.present
          ? data.notificationEnabled.value
          : this.notificationEnabled,
      snoozeMinutes: data.snoozeMinutes.present
          ? data.snoozeMinutes.value
          : this.snoozeMinutes,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      createdLocalDate: data.createdLocalDate.present
          ? data.createdLocalDate.value
          : this.createdLocalDate,
      timezoneId: data.timezoneId.present
          ? data.timezoneId.value
          : this.timezoneId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorValue: $colorValue, ')
          ..write('scheduledHour: $scheduledHour, ')
          ..write('scheduledMinute: $scheduledMinute, ')
          ..write('repeatType: $repeatType, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('alarmEnabled: $alarmEnabled, ')
          ..write('notificationEnabled: $notificationEnabled, ')
          ..write('snoozeMinutes: $snoozeMinutes, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('createdLocalDate: $createdLocalDate, ')
          ..write('timezoneId: $timezoneId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    iconKey,
    colorValue,
    scheduledHour,
    scheduledMinute,
    repeatType,
    weekdaysMask,
    alarmEnabled,
    notificationEnabled,
    snoozeMinutes,
    isArchived,
    createdAtUtc,
    updatedAtUtc,
    createdLocalDate,
    timezoneId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.iconKey == this.iconKey &&
          other.colorValue == this.colorValue &&
          other.scheduledHour == this.scheduledHour &&
          other.scheduledMinute == this.scheduledMinute &&
          other.repeatType == this.repeatType &&
          other.weekdaysMask == this.weekdaysMask &&
          other.alarmEnabled == this.alarmEnabled &&
          other.notificationEnabled == this.notificationEnabled &&
          other.snoozeMinutes == this.snoozeMinutes &&
          other.isArchived == this.isArchived &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.createdLocalDate == this.createdLocalDate &&
          other.timezoneId == this.timezoneId);
}

class HabitsCompanion extends UpdateCompanion<HabitRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<String> iconKey;
  final Value<int> colorValue;
  final Value<int> scheduledHour;
  final Value<int> scheduledMinute;
  final Value<String> repeatType;
  final Value<int> weekdaysMask;
  final Value<bool> alarmEnabled;
  final Value<bool> notificationEnabled;
  final Value<int> snoozeMinutes;
  final Value<bool> isArchived;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<String> createdLocalDate;
  final Value<String> timezoneId;
  final Value<int> rowid;
  const HabitsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.scheduledHour = const Value.absent(),
    this.scheduledMinute = const Value.absent(),
    this.repeatType = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.alarmEnabled = const Value.absent(),
    this.notificationEnabled = const Value.absent(),
    this.snoozeMinutes = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.createdLocalDate = const Value.absent(),
    this.timezoneId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitsCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    required String iconKey,
    required int colorValue,
    required int scheduledHour,
    required int scheduledMinute,
    required String repeatType,
    required int weekdaysMask,
    this.alarmEnabled = const Value.absent(),
    this.notificationEnabled = const Value.absent(),
    this.snoozeMinutes = const Value.absent(),
    this.isArchived = const Value.absent(),
    required int createdAtUtc,
    required int updatedAtUtc,
    required String createdLocalDate,
    required String timezoneId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       iconKey = Value(iconKey),
       colorValue = Value(colorValue),
       scheduledHour = Value(scheduledHour),
       scheduledMinute = Value(scheduledMinute),
       repeatType = Value(repeatType),
       weekdaysMask = Value(weekdaysMask),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       createdLocalDate = Value(createdLocalDate),
       timezoneId = Value(timezoneId);
  static Insertable<HabitRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? iconKey,
    Expression<int>? colorValue,
    Expression<int>? scheduledHour,
    Expression<int>? scheduledMinute,
    Expression<String>? repeatType,
    Expression<int>? weekdaysMask,
    Expression<bool>? alarmEnabled,
    Expression<bool>? notificationEnabled,
    Expression<int>? snoozeMinutes,
    Expression<bool>? isArchived,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<String>? createdLocalDate,
    Expression<String>? timezoneId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (iconKey != null) 'icon_key': iconKey,
      if (colorValue != null) 'color_value': colorValue,
      if (scheduledHour != null) 'scheduled_hour': scheduledHour,
      if (scheduledMinute != null) 'scheduled_minute': scheduledMinute,
      if (repeatType != null) 'repeat_type': repeatType,
      if (weekdaysMask != null) 'weekdays_mask': weekdaysMask,
      if (alarmEnabled != null) 'alarm_enabled': alarmEnabled,
      if (notificationEnabled != null)
        'notification_enabled': notificationEnabled,
      if (snoozeMinutes != null) 'snooze_minutes': snoozeMinutes,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (createdLocalDate != null) 'created_local_date': createdLocalDate,
      if (timezoneId != null) 'timezone_id': timezoneId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<String>? iconKey,
    Value<int>? colorValue,
    Value<int>? scheduledHour,
    Value<int>? scheduledMinute,
    Value<String>? repeatType,
    Value<int>? weekdaysMask,
    Value<bool>? alarmEnabled,
    Value<bool>? notificationEnabled,
    Value<int>? snoozeMinutes,
    Value<bool>? isArchived,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<String>? createdLocalDate,
    Value<String>? timezoneId,
    Value<int>? rowid,
  }) {
    return HabitsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      scheduledHour: scheduledHour ?? this.scheduledHour,
      scheduledMinute: scheduledMinute ?? this.scheduledMinute,
      repeatType: repeatType ?? this.repeatType,
      weekdaysMask: weekdaysMask ?? this.weekdaysMask,
      alarmEnabled: alarmEnabled ?? this.alarmEnabled,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      isArchived: isArchived ?? this.isArchived,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      createdLocalDate: createdLocalDate ?? this.createdLocalDate,
      timezoneId: timezoneId ?? this.timezoneId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (scheduledHour.present) {
      map['scheduled_hour'] = Variable<int>(scheduledHour.value);
    }
    if (scheduledMinute.present) {
      map['scheduled_minute'] = Variable<int>(scheduledMinute.value);
    }
    if (repeatType.present) {
      map['repeat_type'] = Variable<String>(repeatType.value);
    }
    if (weekdaysMask.present) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask.value);
    }
    if (alarmEnabled.present) {
      map['alarm_enabled'] = Variable<bool>(alarmEnabled.value);
    }
    if (notificationEnabled.present) {
      map['notification_enabled'] = Variable<bool>(notificationEnabled.value);
    }
    if (snoozeMinutes.present) {
      map['snooze_minutes'] = Variable<int>(snoozeMinutes.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (createdLocalDate.present) {
      map['created_local_date'] = Variable<String>(createdLocalDate.value);
    }
    if (timezoneId.present) {
      map['timezone_id'] = Variable<String>(timezoneId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorValue: $colorValue, ')
          ..write('scheduledHour: $scheduledHour, ')
          ..write('scheduledMinute: $scheduledMinute, ')
          ..write('repeatType: $repeatType, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('alarmEnabled: $alarmEnabled, ')
          ..write('notificationEnabled: $notificationEnabled, ')
          ..write('snoozeMinutes: $snoozeMinutes, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('createdLocalDate: $createdLocalDate, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HabitScheduleHistoryTable extends HabitScheduleHistory
    with TableInfo<$HabitScheduleHistoryTable, HabitScheduleHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitScheduleHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<String> habitId = GeneratedColumn<String>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES habits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _effectiveFromDateMeta = const VerificationMeta(
    'effectiveFromDate',
  );
  @override
  late final GeneratedColumn<String> effectiveFromDate =
      GeneratedColumn<String>(
        'effective_from_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _weekdaysMaskMeta = const VerificationMeta(
    'weekdaysMask',
  );
  @override
  late final GeneratedColumn<int> weekdaysMask = GeneratedColumn<int>(
    'weekdays_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledHourMeta = const VerificationMeta(
    'scheduledHour',
  );
  @override
  late final GeneratedColumn<int> scheduledHour = GeneratedColumn<int>(
    'scheduled_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledMinuteMeta = const VerificationMeta(
    'scheduledMinute',
  );
  @override
  late final GeneratedColumn<int> scheduledMinute = GeneratedColumn<int>(
    'scheduled_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneIdMeta = const VerificationMeta(
    'timezoneId',
  );
  @override
  late final GeneratedColumn<String> timezoneId = GeneratedColumn<String>(
    'timezone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    habitId,
    effectiveFromDate,
    weekdaysMask,
    scheduledHour,
    scheduledMinute,
    timezoneId,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_schedule_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitScheduleHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('effective_from_date')) {
      context.handle(
        _effectiveFromDateMeta,
        effectiveFromDate.isAcceptableOrUnknown(
          data['effective_from_date']!,
          _effectiveFromDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromDateMeta);
    }
    if (data.containsKey('weekdays_mask')) {
      context.handle(
        _weekdaysMaskMeta,
        weekdaysMask.isAcceptableOrUnknown(
          data['weekdays_mask']!,
          _weekdaysMaskMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weekdaysMaskMeta);
    }
    if (data.containsKey('scheduled_hour')) {
      context.handle(
        _scheduledHourMeta,
        scheduledHour.isAcceptableOrUnknown(
          data['scheduled_hour']!,
          _scheduledHourMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledHourMeta);
    }
    if (data.containsKey('scheduled_minute')) {
      context.handle(
        _scheduledMinuteMeta,
        scheduledMinute.isAcceptableOrUnknown(
          data['scheduled_minute']!,
          _scheduledMinuteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledMinuteMeta);
    }
    if (data.containsKey('timezone_id')) {
      context.handle(
        _timezoneIdMeta,
        timezoneId.isAcceptableOrUnknown(data['timezone_id']!, _timezoneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneIdMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {habitId, effectiveFromDate},
  ];
  @override
  HabitScheduleHistoryRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitScheduleHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habit_id'],
      )!,
      effectiveFromDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_from_date'],
      )!,
      weekdaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays_mask'],
      )!,
      scheduledHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_hour'],
      )!,
      scheduledMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_minute'],
      )!,
      timezoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone_id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $HabitScheduleHistoryTable createAlias(String alias) {
    return $HabitScheduleHistoryTable(attachedDatabase, alias);
  }
}

class HabitScheduleHistoryRow extends DataClass
    implements Insertable<HabitScheduleHistoryRow> {
  final String id;
  final String habitId;
  final String effectiveFromDate;
  final int weekdaysMask;
  final int scheduledHour;
  final int scheduledMinute;
  final String timezoneId;
  final int createdAtUtc;
  const HabitScheduleHistoryRow({
    required this.id,
    required this.habitId,
    required this.effectiveFromDate,
    required this.weekdaysMask,
    required this.scheduledHour,
    required this.scheduledMinute,
    required this.timezoneId,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['habit_id'] = Variable<String>(habitId);
    map['effective_from_date'] = Variable<String>(effectiveFromDate);
    map['weekdays_mask'] = Variable<int>(weekdaysMask);
    map['scheduled_hour'] = Variable<int>(scheduledHour);
    map['scheduled_minute'] = Variable<int>(scheduledMinute);
    map['timezone_id'] = Variable<String>(timezoneId);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    return map;
  }

  HabitScheduleHistoryCompanion toCompanion(bool nullToAbsent) {
    return HabitScheduleHistoryCompanion(
      id: Value(id),
      habitId: Value(habitId),
      effectiveFromDate: Value(effectiveFromDate),
      weekdaysMask: Value(weekdaysMask),
      scheduledHour: Value(scheduledHour),
      scheduledMinute: Value(scheduledMinute),
      timezoneId: Value(timezoneId),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory HabitScheduleHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitScheduleHistoryRow(
      id: serializer.fromJson<String>(json['id']),
      habitId: serializer.fromJson<String>(json['habitId']),
      effectiveFromDate: serializer.fromJson<String>(json['effectiveFromDate']),
      weekdaysMask: serializer.fromJson<int>(json['weekdaysMask']),
      scheduledHour: serializer.fromJson<int>(json['scheduledHour']),
      scheduledMinute: serializer.fromJson<int>(json['scheduledMinute']),
      timezoneId: serializer.fromJson<String>(json['timezoneId']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'habitId': serializer.toJson<String>(habitId),
      'effectiveFromDate': serializer.toJson<String>(effectiveFromDate),
      'weekdaysMask': serializer.toJson<int>(weekdaysMask),
      'scheduledHour': serializer.toJson<int>(scheduledHour),
      'scheduledMinute': serializer.toJson<int>(scheduledMinute),
      'timezoneId': serializer.toJson<String>(timezoneId),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
    };
  }

  HabitScheduleHistoryRow copyWith({
    String? id,
    String? habitId,
    String? effectiveFromDate,
    int? weekdaysMask,
    int? scheduledHour,
    int? scheduledMinute,
    String? timezoneId,
    int? createdAtUtc,
  }) => HabitScheduleHistoryRow(
    id: id ?? this.id,
    habitId: habitId ?? this.habitId,
    effectiveFromDate: effectiveFromDate ?? this.effectiveFromDate,
    weekdaysMask: weekdaysMask ?? this.weekdaysMask,
    scheduledHour: scheduledHour ?? this.scheduledHour,
    scheduledMinute: scheduledMinute ?? this.scheduledMinute,
    timezoneId: timezoneId ?? this.timezoneId,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  HabitScheduleHistoryRow copyWithCompanion(
    HabitScheduleHistoryCompanion data,
  ) {
    return HabitScheduleHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      effectiveFromDate: data.effectiveFromDate.present
          ? data.effectiveFromDate.value
          : this.effectiveFromDate,
      weekdaysMask: data.weekdaysMask.present
          ? data.weekdaysMask.value
          : this.weekdaysMask,
      scheduledHour: data.scheduledHour.present
          ? data.scheduledHour.value
          : this.scheduledHour,
      scheduledMinute: data.scheduledMinute.present
          ? data.scheduledMinute.value
          : this.scheduledMinute,
      timezoneId: data.timezoneId.present
          ? data.timezoneId.value
          : this.timezoneId,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitScheduleHistoryRow(')
          ..write('id: $id, ')
          ..write('habitId: $habitId, ')
          ..write('effectiveFromDate: $effectiveFromDate, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('scheduledHour: $scheduledHour, ')
          ..write('scheduledMinute: $scheduledMinute, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    habitId,
    effectiveFromDate,
    weekdaysMask,
    scheduledHour,
    scheduledMinute,
    timezoneId,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitScheduleHistoryRow &&
          other.id == this.id &&
          other.habitId == this.habitId &&
          other.effectiveFromDate == this.effectiveFromDate &&
          other.weekdaysMask == this.weekdaysMask &&
          other.scheduledHour == this.scheduledHour &&
          other.scheduledMinute == this.scheduledMinute &&
          other.timezoneId == this.timezoneId &&
          other.createdAtUtc == this.createdAtUtc);
}

class HabitScheduleHistoryCompanion
    extends UpdateCompanion<HabitScheduleHistoryRow> {
  final Value<String> id;
  final Value<String> habitId;
  final Value<String> effectiveFromDate;
  final Value<int> weekdaysMask;
  final Value<int> scheduledHour;
  final Value<int> scheduledMinute;
  final Value<String> timezoneId;
  final Value<int> createdAtUtc;
  final Value<int> rowid;
  const HabitScheduleHistoryCompanion({
    this.id = const Value.absent(),
    this.habitId = const Value.absent(),
    this.effectiveFromDate = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.scheduledHour = const Value.absent(),
    this.scheduledMinute = const Value.absent(),
    this.timezoneId = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitScheduleHistoryCompanion.insert({
    required String id,
    required String habitId,
    required String effectiveFromDate,
    required int weekdaysMask,
    required int scheduledHour,
    required int scheduledMinute,
    required String timezoneId,
    required int createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       habitId = Value(habitId),
       effectiveFromDate = Value(effectiveFromDate),
       weekdaysMask = Value(weekdaysMask),
       scheduledHour = Value(scheduledHour),
       scheduledMinute = Value(scheduledMinute),
       timezoneId = Value(timezoneId),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<HabitScheduleHistoryRow> custom({
    Expression<String>? id,
    Expression<String>? habitId,
    Expression<String>? effectiveFromDate,
    Expression<int>? weekdaysMask,
    Expression<int>? scheduledHour,
    Expression<int>? scheduledMinute,
    Expression<String>? timezoneId,
    Expression<int>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (habitId != null) 'habit_id': habitId,
      if (effectiveFromDate != null) 'effective_from_date': effectiveFromDate,
      if (weekdaysMask != null) 'weekdays_mask': weekdaysMask,
      if (scheduledHour != null) 'scheduled_hour': scheduledHour,
      if (scheduledMinute != null) 'scheduled_minute': scheduledMinute,
      if (timezoneId != null) 'timezone_id': timezoneId,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitScheduleHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? habitId,
    Value<String>? effectiveFromDate,
    Value<int>? weekdaysMask,
    Value<int>? scheduledHour,
    Value<int>? scheduledMinute,
    Value<String>? timezoneId,
    Value<int>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return HabitScheduleHistoryCompanion(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      effectiveFromDate: effectiveFromDate ?? this.effectiveFromDate,
      weekdaysMask: weekdaysMask ?? this.weekdaysMask,
      scheduledHour: scheduledHour ?? this.scheduledHour,
      scheduledMinute: scheduledMinute ?? this.scheduledMinute,
      timezoneId: timezoneId ?? this.timezoneId,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (habitId.present) {
      map['habit_id'] = Variable<String>(habitId.value);
    }
    if (effectiveFromDate.present) {
      map['effective_from_date'] = Variable<String>(effectiveFromDate.value);
    }
    if (weekdaysMask.present) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask.value);
    }
    if (scheduledHour.present) {
      map['scheduled_hour'] = Variable<int>(scheduledHour.value);
    }
    if (scheduledMinute.present) {
      map['scheduled_minute'] = Variable<int>(scheduledMinute.value);
    }
    if (timezoneId.present) {
      map['timezone_id'] = Variable<String>(timezoneId.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitScheduleHistoryCompanion(')
          ..write('id: $id, ')
          ..write('habitId: $habitId, ')
          ..write('effectiveFromDate: $effectiveFromDate, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('scheduledHour: $scheduledHour, ')
          ..write('scheduledMinute: $scheduledMinute, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HabitCompletionsTable extends HabitCompletions
    with TableInfo<$HabitCompletionsTable, HabitCompletionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitCompletionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<String> habitId = GeneratedColumn<String>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES habits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneIdMeta = const VerificationMeta(
    'timezoneId',
  );
  @override
  late final GeneratedColumn<String> timezoneId = GeneratedColumn<String>(
    'timezone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtUtcMeta = const VerificationMeta(
    'completedAtUtc',
  );
  @override
  late final GeneratedColumn<int> completedAtUtc = GeneratedColumn<int>(
    'completed_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneOffsetMinutesMeta =
      const VerificationMeta('timezoneOffsetMinutes');
  @override
  late final GeneratedColumn<int> timezoneOffsetMinutes = GeneratedColumn<int>(
    'timezone_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    habitId,
    localDate,
    timezoneId,
    completedAtUtc,
    timezoneOffsetMinutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_completions';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitCompletionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('timezone_id')) {
      context.handle(
        _timezoneIdMeta,
        timezoneId.isAcceptableOrUnknown(data['timezone_id']!, _timezoneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneIdMeta);
    }
    if (data.containsKey('completed_at_utc')) {
      context.handle(
        _completedAtUtcMeta,
        completedAtUtc.isAcceptableOrUnknown(
          data['completed_at_utc']!,
          _completedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtUtcMeta);
    }
    if (data.containsKey('timezone_offset_minutes')) {
      context.handle(
        _timezoneOffsetMinutesMeta,
        timezoneOffsetMinutes.isAcceptableOrUnknown(
          data['timezone_offset_minutes']!,
          _timezoneOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timezoneOffsetMinutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {habitId, localDate},
  ];
  @override
  HabitCompletionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitCompletionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habit_id'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      timezoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone_id'],
      )!,
      completedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_utc'],
      )!,
      timezoneOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timezone_offset_minutes'],
      )!,
    );
  }

  @override
  $HabitCompletionsTable createAlias(String alias) {
    return $HabitCompletionsTable(attachedDatabase, alias);
  }
}

class HabitCompletionRow extends DataClass
    implements Insertable<HabitCompletionRow> {
  final String id;
  final String habitId;
  final String localDate;
  final String timezoneId;
  final int completedAtUtc;
  final int timezoneOffsetMinutes;
  const HabitCompletionRow({
    required this.id,
    required this.habitId,
    required this.localDate,
    required this.timezoneId,
    required this.completedAtUtc,
    required this.timezoneOffsetMinutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['habit_id'] = Variable<String>(habitId);
    map['local_date'] = Variable<String>(localDate);
    map['timezone_id'] = Variable<String>(timezoneId);
    map['completed_at_utc'] = Variable<int>(completedAtUtc);
    map['timezone_offset_minutes'] = Variable<int>(timezoneOffsetMinutes);
    return map;
  }

  HabitCompletionsCompanion toCompanion(bool nullToAbsent) {
    return HabitCompletionsCompanion(
      id: Value(id),
      habitId: Value(habitId),
      localDate: Value(localDate),
      timezoneId: Value(timezoneId),
      completedAtUtc: Value(completedAtUtc),
      timezoneOffsetMinutes: Value(timezoneOffsetMinutes),
    );
  }

  factory HabitCompletionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitCompletionRow(
      id: serializer.fromJson<String>(json['id']),
      habitId: serializer.fromJson<String>(json['habitId']),
      localDate: serializer.fromJson<String>(json['localDate']),
      timezoneId: serializer.fromJson<String>(json['timezoneId']),
      completedAtUtc: serializer.fromJson<int>(json['completedAtUtc']),
      timezoneOffsetMinutes: serializer.fromJson<int>(
        json['timezoneOffsetMinutes'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'habitId': serializer.toJson<String>(habitId),
      'localDate': serializer.toJson<String>(localDate),
      'timezoneId': serializer.toJson<String>(timezoneId),
      'completedAtUtc': serializer.toJson<int>(completedAtUtc),
      'timezoneOffsetMinutes': serializer.toJson<int>(timezoneOffsetMinutes),
    };
  }

  HabitCompletionRow copyWith({
    String? id,
    String? habitId,
    String? localDate,
    String? timezoneId,
    int? completedAtUtc,
    int? timezoneOffsetMinutes,
  }) => HabitCompletionRow(
    id: id ?? this.id,
    habitId: habitId ?? this.habitId,
    localDate: localDate ?? this.localDate,
    timezoneId: timezoneId ?? this.timezoneId,
    completedAtUtc: completedAtUtc ?? this.completedAtUtc,
    timezoneOffsetMinutes: timezoneOffsetMinutes ?? this.timezoneOffsetMinutes,
  );
  HabitCompletionRow copyWithCompanion(HabitCompletionsCompanion data) {
    return HabitCompletionRow(
      id: data.id.present ? data.id.value : this.id,
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      timezoneId: data.timezoneId.present
          ? data.timezoneId.value
          : this.timezoneId,
      completedAtUtc: data.completedAtUtc.present
          ? data.completedAtUtc.value
          : this.completedAtUtc,
      timezoneOffsetMinutes: data.timezoneOffsetMinutes.present
          ? data.timezoneOffsetMinutes.value
          : this.timezoneOffsetMinutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitCompletionRow(')
          ..write('id: $id, ')
          ..write('habitId: $habitId, ')
          ..write('localDate: $localDate, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('completedAtUtc: $completedAtUtc, ')
          ..write('timezoneOffsetMinutes: $timezoneOffsetMinutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    habitId,
    localDate,
    timezoneId,
    completedAtUtc,
    timezoneOffsetMinutes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitCompletionRow &&
          other.id == this.id &&
          other.habitId == this.habitId &&
          other.localDate == this.localDate &&
          other.timezoneId == this.timezoneId &&
          other.completedAtUtc == this.completedAtUtc &&
          other.timezoneOffsetMinutes == this.timezoneOffsetMinutes);
}

class HabitCompletionsCompanion extends UpdateCompanion<HabitCompletionRow> {
  final Value<String> id;
  final Value<String> habitId;
  final Value<String> localDate;
  final Value<String> timezoneId;
  final Value<int> completedAtUtc;
  final Value<int> timezoneOffsetMinutes;
  final Value<int> rowid;
  const HabitCompletionsCompanion({
    this.id = const Value.absent(),
    this.habitId = const Value.absent(),
    this.localDate = const Value.absent(),
    this.timezoneId = const Value.absent(),
    this.completedAtUtc = const Value.absent(),
    this.timezoneOffsetMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitCompletionsCompanion.insert({
    required String id,
    required String habitId,
    required String localDate,
    required String timezoneId,
    required int completedAtUtc,
    required int timezoneOffsetMinutes,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       habitId = Value(habitId),
       localDate = Value(localDate),
       timezoneId = Value(timezoneId),
       completedAtUtc = Value(completedAtUtc),
       timezoneOffsetMinutes = Value(timezoneOffsetMinutes);
  static Insertable<HabitCompletionRow> custom({
    Expression<String>? id,
    Expression<String>? habitId,
    Expression<String>? localDate,
    Expression<String>? timezoneId,
    Expression<int>? completedAtUtc,
    Expression<int>? timezoneOffsetMinutes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (habitId != null) 'habit_id': habitId,
      if (localDate != null) 'local_date': localDate,
      if (timezoneId != null) 'timezone_id': timezoneId,
      if (completedAtUtc != null) 'completed_at_utc': completedAtUtc,
      if (timezoneOffsetMinutes != null)
        'timezone_offset_minutes': timezoneOffsetMinutes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitCompletionsCompanion copyWith({
    Value<String>? id,
    Value<String>? habitId,
    Value<String>? localDate,
    Value<String>? timezoneId,
    Value<int>? completedAtUtc,
    Value<int>? timezoneOffsetMinutes,
    Value<int>? rowid,
  }) {
    return HabitCompletionsCompanion(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      localDate: localDate ?? this.localDate,
      timezoneId: timezoneId ?? this.timezoneId,
      completedAtUtc: completedAtUtc ?? this.completedAtUtc,
      timezoneOffsetMinutes:
          timezoneOffsetMinutes ?? this.timezoneOffsetMinutes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (habitId.present) {
      map['habit_id'] = Variable<String>(habitId.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (timezoneId.present) {
      map['timezone_id'] = Variable<String>(timezoneId.value);
    }
    if (completedAtUtc.present) {
      map['completed_at_utc'] = Variable<int>(completedAtUtc.value);
    }
    if (timezoneOffsetMinutes.present) {
      map['timezone_offset_minutes'] = Variable<int>(
        timezoneOffsetMinutes.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitCompletionsCompanion(')
          ..write('id: $id, ')
          ..write('habitId: $habitId, ')
          ..write('localDate: $localDate, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('completedAtUtc: $completedAtUtc, ')
          ..write('timezoneOffsetMinutes: $timezoneOffsetMinutes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HabitAlarmMappingsTable extends HabitAlarmMappings
    with TableInfo<$HabitAlarmMappingsTable, HabitAlarmMappingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitAlarmMappingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<String> habitId = GeneratedColumn<String>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES habits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _platformAlarmIdMeta = const VerificationMeta(
    'platformAlarmId',
  );
  @override
  late final GeneratedColumn<String> platformAlarmId = GeneratedColumn<String>(
    'platform_alarm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deliveryModeMeta = const VerificationMeta(
    'deliveryMode',
  );
  @override
  late final GeneratedColumn<String> deliveryMode = GeneratedColumn<String>(
    'delivery_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _lastScheduledUtcMeta = const VerificationMeta(
    'lastScheduledUtc',
  );
  @override
  late final GeneratedColumn<int> lastScheduledUtc = GeneratedColumn<int>(
    'last_scheduled_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextTriggerUtcMeta = const VerificationMeta(
    'nextTriggerUtc',
  );
  @override
  late final GeneratedColumn<int> nextTriggerUtc = GeneratedColumn<int>(
    'next_trigger_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timezoneIdMeta = const VerificationMeta(
    'timezoneId',
  );
  @override
  late final GeneratedColumn<String> timezoneId = GeneratedColumn<String>(
    'timezone_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    habitId,
    platformAlarmId,
    deliveryMode,
    lastScheduledUtc,
    nextTriggerUtc,
    timezoneId,
    updatedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_alarm_mappings';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitAlarmMappingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('platform_alarm_id')) {
      context.handle(
        _platformAlarmIdMeta,
        platformAlarmId.isAcceptableOrUnknown(
          data['platform_alarm_id']!,
          _platformAlarmIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_platformAlarmIdMeta);
    }
    if (data.containsKey('delivery_mode')) {
      context.handle(
        _deliveryModeMeta,
        deliveryMode.isAcceptableOrUnknown(
          data['delivery_mode']!,
          _deliveryModeMeta,
        ),
      );
    }
    if (data.containsKey('last_scheduled_utc')) {
      context.handle(
        _lastScheduledUtcMeta,
        lastScheduledUtc.isAcceptableOrUnknown(
          data['last_scheduled_utc']!,
          _lastScheduledUtcMeta,
        ),
      );
    }
    if (data.containsKey('next_trigger_utc')) {
      context.handle(
        _nextTriggerUtcMeta,
        nextTriggerUtc.isAcceptableOrUnknown(
          data['next_trigger_utc']!,
          _nextTriggerUtcMeta,
        ),
      );
    }
    if (data.containsKey('timezone_id')) {
      context.handle(
        _timezoneIdMeta,
        timezoneId.isAcceptableOrUnknown(data['timezone_id']!, _timezoneIdMeta),
      );
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {habitId};
  @override
  HabitAlarmMappingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitAlarmMappingRow(
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habit_id'],
      )!,
      platformAlarmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform_alarm_id'],
      )!,
      deliveryMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_mode'],
      )!,
      lastScheduledUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_scheduled_utc'],
      ),
      nextTriggerUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_trigger_utc'],
      ),
      timezoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone_id'],
      ),
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
    );
  }

  @override
  $HabitAlarmMappingsTable createAlias(String alias) {
    return $HabitAlarmMappingsTable(attachedDatabase, alias);
  }
}

class HabitAlarmMappingRow extends DataClass
    implements Insertable<HabitAlarmMappingRow> {
  final String habitId;
  final String platformAlarmId;
  final String deliveryMode;
  final int? lastScheduledUtc;
  final int? nextTriggerUtc;
  final String? timezoneId;
  final int updatedAtUtc;
  const HabitAlarmMappingRow({
    required this.habitId,
    required this.platformAlarmId,
    required this.deliveryMode,
    this.lastScheduledUtc,
    this.nextTriggerUtc,
    this.timezoneId,
    required this.updatedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['habit_id'] = Variable<String>(habitId);
    map['platform_alarm_id'] = Variable<String>(platformAlarmId);
    map['delivery_mode'] = Variable<String>(deliveryMode);
    if (!nullToAbsent || lastScheduledUtc != null) {
      map['last_scheduled_utc'] = Variable<int>(lastScheduledUtc);
    }
    if (!nullToAbsent || nextTriggerUtc != null) {
      map['next_trigger_utc'] = Variable<int>(nextTriggerUtc);
    }
    if (!nullToAbsent || timezoneId != null) {
      map['timezone_id'] = Variable<String>(timezoneId);
    }
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    return map;
  }

  HabitAlarmMappingsCompanion toCompanion(bool nullToAbsent) {
    return HabitAlarmMappingsCompanion(
      habitId: Value(habitId),
      platformAlarmId: Value(platformAlarmId),
      deliveryMode: Value(deliveryMode),
      lastScheduledUtc: lastScheduledUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScheduledUtc),
      nextTriggerUtc: nextTriggerUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(nextTriggerUtc),
      timezoneId: timezoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(timezoneId),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory HabitAlarmMappingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitAlarmMappingRow(
      habitId: serializer.fromJson<String>(json['habitId']),
      platformAlarmId: serializer.fromJson<String>(json['platformAlarmId']),
      deliveryMode: serializer.fromJson<String>(json['deliveryMode']),
      lastScheduledUtc: serializer.fromJson<int?>(json['lastScheduledUtc']),
      nextTriggerUtc: serializer.fromJson<int?>(json['nextTriggerUtc']),
      timezoneId: serializer.fromJson<String?>(json['timezoneId']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'habitId': serializer.toJson<String>(habitId),
      'platformAlarmId': serializer.toJson<String>(platformAlarmId),
      'deliveryMode': serializer.toJson<String>(deliveryMode),
      'lastScheduledUtc': serializer.toJson<int?>(lastScheduledUtc),
      'nextTriggerUtc': serializer.toJson<int?>(nextTriggerUtc),
      'timezoneId': serializer.toJson<String?>(timezoneId),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
    };
  }

  HabitAlarmMappingRow copyWith({
    String? habitId,
    String? platformAlarmId,
    String? deliveryMode,
    Value<int?> lastScheduledUtc = const Value.absent(),
    Value<int?> nextTriggerUtc = const Value.absent(),
    Value<String?> timezoneId = const Value.absent(),
    int? updatedAtUtc,
  }) => HabitAlarmMappingRow(
    habitId: habitId ?? this.habitId,
    platformAlarmId: platformAlarmId ?? this.platformAlarmId,
    deliveryMode: deliveryMode ?? this.deliveryMode,
    lastScheduledUtc: lastScheduledUtc.present
        ? lastScheduledUtc.value
        : this.lastScheduledUtc,
    nextTriggerUtc: nextTriggerUtc.present
        ? nextTriggerUtc.value
        : this.nextTriggerUtc,
    timezoneId: timezoneId.present ? timezoneId.value : this.timezoneId,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
  );
  HabitAlarmMappingRow copyWithCompanion(HabitAlarmMappingsCompanion data) {
    return HabitAlarmMappingRow(
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      platformAlarmId: data.platformAlarmId.present
          ? data.platformAlarmId.value
          : this.platformAlarmId,
      deliveryMode: data.deliveryMode.present
          ? data.deliveryMode.value
          : this.deliveryMode,
      lastScheduledUtc: data.lastScheduledUtc.present
          ? data.lastScheduledUtc.value
          : this.lastScheduledUtc,
      nextTriggerUtc: data.nextTriggerUtc.present
          ? data.nextTriggerUtc.value
          : this.nextTriggerUtc,
      timezoneId: data.timezoneId.present
          ? data.timezoneId.value
          : this.timezoneId,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitAlarmMappingRow(')
          ..write('habitId: $habitId, ')
          ..write('platformAlarmId: $platformAlarmId, ')
          ..write('deliveryMode: $deliveryMode, ')
          ..write('lastScheduledUtc: $lastScheduledUtc, ')
          ..write('nextTriggerUtc: $nextTriggerUtc, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    habitId,
    platformAlarmId,
    deliveryMode,
    lastScheduledUtc,
    nextTriggerUtc,
    timezoneId,
    updatedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitAlarmMappingRow &&
          other.habitId == this.habitId &&
          other.platformAlarmId == this.platformAlarmId &&
          other.deliveryMode == this.deliveryMode &&
          other.lastScheduledUtc == this.lastScheduledUtc &&
          other.nextTriggerUtc == this.nextTriggerUtc &&
          other.timezoneId == this.timezoneId &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class HabitAlarmMappingsCompanion
    extends UpdateCompanion<HabitAlarmMappingRow> {
  final Value<String> habitId;
  final Value<String> platformAlarmId;
  final Value<String> deliveryMode;
  final Value<int?> lastScheduledUtc;
  final Value<int?> nextTriggerUtc;
  final Value<String?> timezoneId;
  final Value<int> updatedAtUtc;
  final Value<int> rowid;
  const HabitAlarmMappingsCompanion({
    this.habitId = const Value.absent(),
    this.platformAlarmId = const Value.absent(),
    this.deliveryMode = const Value.absent(),
    this.lastScheduledUtc = const Value.absent(),
    this.nextTriggerUtc = const Value.absent(),
    this.timezoneId = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitAlarmMappingsCompanion.insert({
    required String habitId,
    required String platformAlarmId,
    this.deliveryMode = const Value.absent(),
    this.lastScheduledUtc = const Value.absent(),
    this.nextTriggerUtc = const Value.absent(),
    this.timezoneId = const Value.absent(),
    required int updatedAtUtc,
    this.rowid = const Value.absent(),
  }) : habitId = Value(habitId),
       platformAlarmId = Value(platformAlarmId),
       updatedAtUtc = Value(updatedAtUtc);
  static Insertable<HabitAlarmMappingRow> custom({
    Expression<String>? habitId,
    Expression<String>? platformAlarmId,
    Expression<String>? deliveryMode,
    Expression<int>? lastScheduledUtc,
    Expression<int>? nextTriggerUtc,
    Expression<String>? timezoneId,
    Expression<int>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (habitId != null) 'habit_id': habitId,
      if (platformAlarmId != null) 'platform_alarm_id': platformAlarmId,
      if (deliveryMode != null) 'delivery_mode': deliveryMode,
      if (lastScheduledUtc != null) 'last_scheduled_utc': lastScheduledUtc,
      if (nextTriggerUtc != null) 'next_trigger_utc': nextTriggerUtc,
      if (timezoneId != null) 'timezone_id': timezoneId,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitAlarmMappingsCompanion copyWith({
    Value<String>? habitId,
    Value<String>? platformAlarmId,
    Value<String>? deliveryMode,
    Value<int?>? lastScheduledUtc,
    Value<int?>? nextTriggerUtc,
    Value<String?>? timezoneId,
    Value<int>? updatedAtUtc,
    Value<int>? rowid,
  }) {
    return HabitAlarmMappingsCompanion(
      habitId: habitId ?? this.habitId,
      platformAlarmId: platformAlarmId ?? this.platformAlarmId,
      deliveryMode: deliveryMode ?? this.deliveryMode,
      lastScheduledUtc: lastScheduledUtc ?? this.lastScheduledUtc,
      nextTriggerUtc: nextTriggerUtc ?? this.nextTriggerUtc,
      timezoneId: timezoneId ?? this.timezoneId,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (habitId.present) {
      map['habit_id'] = Variable<String>(habitId.value);
    }
    if (platformAlarmId.present) {
      map['platform_alarm_id'] = Variable<String>(platformAlarmId.value);
    }
    if (deliveryMode.present) {
      map['delivery_mode'] = Variable<String>(deliveryMode.value);
    }
    if (lastScheduledUtc.present) {
      map['last_scheduled_utc'] = Variable<int>(lastScheduledUtc.value);
    }
    if (nextTriggerUtc.present) {
      map['next_trigger_utc'] = Variable<int>(nextTriggerUtc.value);
    }
    if (timezoneId.present) {
      map['timezone_id'] = Variable<String>(timezoneId.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitAlarmMappingsCompanion(')
          ..write('habitId: $habitId, ')
          ..write('platformAlarmId: $platformAlarmId, ')
          ..write('deliveryMode: $deliveryMode, ')
          ..write('lastScheduledUtc: $lastScheduledUtc, ')
          ..write('nextTriggerUtc: $nextTriggerUtc, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppPreferencesTable extends AppPreferences
    with TableInfo<$AppPreferencesTable, AppPreferenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _themePreferenceMeta = const VerificationMeta(
    'themePreference',
  );
  @override
  late final GeneratedColumn<String> themePreference = GeneratedColumn<String>(
    'theme_preference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('dark'),
  );
  static const VerificationMeta _defaultSnoozeMinutesMeta =
      const VerificationMeta('defaultSnoozeMinutes');
  @override
  late final GeneratedColumn<int> defaultSnoozeMinutes = GeneratedColumn<int>(
    'default_snooze_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    onboardingCompleted,
    themePreference,
    defaultSnoozeMinutes,
    notificationsEnabled,
    updatedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPreferenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('theme_preference')) {
      context.handle(
        _themePreferenceMeta,
        themePreference.isAcceptableOrUnknown(
          data['theme_preference']!,
          _themePreferenceMeta,
        ),
      );
    }
    if (data.containsKey('default_snooze_minutes')) {
      context.handle(
        _defaultSnoozeMinutesMeta,
        defaultSnoozeMinutes.isAcceptableOrUnknown(
          data['default_snooze_minutes']!,
          _defaultSnoozeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppPreferenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreferenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      themePreference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_preference'],
      )!,
      defaultSnoozeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_snooze_minutes'],
      )!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
    );
  }

  @override
  $AppPreferencesTable createAlias(String alias) {
    return $AppPreferencesTable(attachedDatabase, alias);
  }
}

class AppPreferenceRow extends DataClass
    implements Insertable<AppPreferenceRow> {
  final int id;
  final bool onboardingCompleted;
  final String themePreference;
  final int defaultSnoozeMinutes;
  final bool notificationsEnabled;
  final int updatedAtUtc;
  const AppPreferenceRow({
    required this.id,
    required this.onboardingCompleted,
    required this.themePreference,
    required this.defaultSnoozeMinutes,
    required this.notificationsEnabled,
    required this.updatedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['theme_preference'] = Variable<String>(themePreference);
    map['default_snooze_minutes'] = Variable<int>(defaultSnoozeMinutes);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    return map;
  }

  AppPreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppPreferencesCompanion(
      id: Value(id),
      onboardingCompleted: Value(onboardingCompleted),
      themePreference: Value(themePreference),
      defaultSnoozeMinutes: Value(defaultSnoozeMinutes),
      notificationsEnabled: Value(notificationsEnabled),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory AppPreferenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreferenceRow(
      id: serializer.fromJson<int>(json['id']),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
      themePreference: serializer.fromJson<String>(json['themePreference']),
      defaultSnoozeMinutes: serializer.fromJson<int>(
        json['defaultSnoozeMinutes'],
      ),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'themePreference': serializer.toJson<String>(themePreference),
      'defaultSnoozeMinutes': serializer.toJson<int>(defaultSnoozeMinutes),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
    };
  }

  AppPreferenceRow copyWith({
    int? id,
    bool? onboardingCompleted,
    String? themePreference,
    int? defaultSnoozeMinutes,
    bool? notificationsEnabled,
    int? updatedAtUtc,
  }) => AppPreferenceRow(
    id: id ?? this.id,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    themePreference: themePreference ?? this.themePreference,
    defaultSnoozeMinutes: defaultSnoozeMinutes ?? this.defaultSnoozeMinutes,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
  );
  AppPreferenceRow copyWithCompanion(AppPreferencesCompanion data) {
    return AppPreferenceRow(
      id: data.id.present ? data.id.value : this.id,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      themePreference: data.themePreference.present
          ? data.themePreference.value
          : this.themePreference,
      defaultSnoozeMinutes: data.defaultSnoozeMinutes.present
          ? data.defaultSnoozeMinutes.value
          : this.defaultSnoozeMinutes,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferenceRow(')
          ..write('id: $id, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('themePreference: $themePreference, ')
          ..write('defaultSnoozeMinutes: $defaultSnoozeMinutes, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    onboardingCompleted,
    themePreference,
    defaultSnoozeMinutes,
    notificationsEnabled,
    updatedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPreferenceRow &&
          other.id == this.id &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.themePreference == this.themePreference &&
          other.defaultSnoozeMinutes == this.defaultSnoozeMinutes &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class AppPreferencesCompanion extends UpdateCompanion<AppPreferenceRow> {
  final Value<int> id;
  final Value<bool> onboardingCompleted;
  final Value<String> themePreference;
  final Value<int> defaultSnoozeMinutes;
  final Value<bool> notificationsEnabled;
  final Value<int> updatedAtUtc;
  const AppPreferencesCompanion({
    this.id = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.themePreference = const Value.absent(),
    this.defaultSnoozeMinutes = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
  });
  AppPreferencesCompanion.insert({
    this.id = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.themePreference = const Value.absent(),
    this.defaultSnoozeMinutes = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    required int updatedAtUtc,
  }) : updatedAtUtc = Value(updatedAtUtc);
  static Insertable<AppPreferenceRow> custom({
    Expression<int>? id,
    Expression<bool>? onboardingCompleted,
    Expression<String>? themePreference,
    Expression<int>? defaultSnoozeMinutes,
    Expression<bool>? notificationsEnabled,
    Expression<int>? updatedAtUtc,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (themePreference != null) 'theme_preference': themePreference,
      if (defaultSnoozeMinutes != null)
        'default_snooze_minutes': defaultSnoozeMinutes,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
    });
  }

  AppPreferencesCompanion copyWith({
    Value<int>? id,
    Value<bool>? onboardingCompleted,
    Value<String>? themePreference,
    Value<int>? defaultSnoozeMinutes,
    Value<bool>? notificationsEnabled,
    Value<int>? updatedAtUtc,
  }) {
    return AppPreferencesCompanion(
      id: id ?? this.id,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      themePreference: themePreference ?? this.themePreference,
      defaultSnoozeMinutes: defaultSnoozeMinutes ?? this.defaultSnoozeMinutes,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (themePreference.present) {
      map['theme_preference'] = Variable<String>(themePreference.value);
    }
    if (defaultSnoozeMinutes.present) {
      map['default_snooze_minutes'] = Variable<int>(defaultSnoozeMinutes.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferencesCompanion(')
          ..write('id: $id, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('themePreference: $themePreference, ')
          ..write('defaultSnoozeMinutes: $defaultSnoozeMinutes, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $HabitsTable habits = $HabitsTable(this);
  late final $HabitScheduleHistoryTable habitScheduleHistory =
      $HabitScheduleHistoryTable(this);
  late final $HabitCompletionsTable habitCompletions = $HabitCompletionsTable(
    this,
  );
  late final $HabitAlarmMappingsTable habitAlarmMappings =
      $HabitAlarmMappingsTable(this);
  late final $AppPreferencesTable appPreferences = $AppPreferencesTable(this);
  late final Index idxHabitsArchivedTime = Index(
    'idx_habits_archived_time',
    'CREATE INDEX idx_habits_archived_time ON habits (is_archived, scheduled_hour, scheduled_minute)',
  );
  late final Index idxScheduleHistoryHabitDate = Index(
    'idx_schedule_history_habit_date',
    'CREATE INDEX idx_schedule_history_habit_date ON habit_schedule_history (habit_id, effective_from_date)',
  );
  late final Index idxCompletionsHabitDate = Index(
    'idx_completions_habit_date',
    'CREATE INDEX idx_completions_habit_date ON habit_completions (habit_id, local_date)',
  );
  late final Index idxCompletionsLocalDate = Index(
    'idx_completions_local_date',
    'CREATE INDEX idx_completions_local_date ON habit_completions (local_date)',
  );
  late final Index idxAlarmMappingsPlatformId = Index(
    'idx_alarm_mappings_platform_id',
    'CREATE INDEX idx_alarm_mappings_platform_id ON habit_alarm_mappings (platform_alarm_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    habits,
    habitScheduleHistory,
    habitCompletions,
    habitAlarmMappings,
    appPreferences,
    idxHabitsArchivedTime,
    idxScheduleHistoryHabitDate,
    idxCompletionsHabitDate,
    idxCompletionsLocalDate,
    idxAlarmMappingsPlatformId,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'habits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('habit_schedule_history', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'habits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('habit_completions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'habits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('habit_alarm_mappings', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$HabitsTableCreateCompanionBuilder =
    HabitsCompanion Function({
      required String id,
      required String name,
      Value<String?> description,
      required String iconKey,
      required int colorValue,
      required int scheduledHour,
      required int scheduledMinute,
      required String repeatType,
      required int weekdaysMask,
      Value<bool> alarmEnabled,
      Value<bool> notificationEnabled,
      Value<int> snoozeMinutes,
      Value<bool> isArchived,
      required int createdAtUtc,
      required int updatedAtUtc,
      required String createdLocalDate,
      required String timezoneId,
      Value<int> rowid,
    });
typedef $$HabitsTableUpdateCompanionBuilder =
    HabitsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> description,
      Value<String> iconKey,
      Value<int> colorValue,
      Value<int> scheduledHour,
      Value<int> scheduledMinute,
      Value<String> repeatType,
      Value<int> weekdaysMask,
      Value<bool> alarmEnabled,
      Value<bool> notificationEnabled,
      Value<int> snoozeMinutes,
      Value<bool> isArchived,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<String> createdLocalDate,
      Value<String> timezoneId,
      Value<int> rowid,
    });

final class $$HabitsTableReferences
    extends BaseReferences<_$AppDatabase, $HabitsTable, HabitRow> {
  $$HabitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $HabitScheduleHistoryTable,
    List<HabitScheduleHistoryRow>
  >
  _habitScheduleHistoryRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.habitScheduleHistory,
        aliasName: 'habits__id__habit_schedule_history__habit_id',
      );

  $$HabitScheduleHistoryTableProcessedTableManager
  get habitScheduleHistoryRefs {
    final manager = $$HabitScheduleHistoryTableTableManager(
      $_db,
      $_db.habitScheduleHistory,
    ).filter((f) => f.habitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _habitScheduleHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$HabitCompletionsTable, List<HabitCompletionRow>>
  _habitCompletionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.habitCompletions,
    aliasName: 'habits__id__habit_completions__habit_id',
  );

  $$HabitCompletionsTableProcessedTableManager get habitCompletionsRefs {
    final manager = $$HabitCompletionsTableTableManager(
      $_db,
      $_db.habitCompletions,
    ).filter((f) => f.habitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _habitCompletionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $HabitAlarmMappingsTable,
    List<HabitAlarmMappingRow>
  >
  _habitAlarmMappingsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.habitAlarmMappings,
        aliasName: 'habits__id__habit_alarm_mappings__habit_id',
      );

  $$HabitAlarmMappingsTableProcessedTableManager get habitAlarmMappingsRefs {
    final manager = $$HabitAlarmMappingsTableTableManager(
      $_db,
      $_db.habitAlarmMappings,
    ).filter((f) => f.habitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _habitAlarmMappingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HabitsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledHour => $composableBuilder(
    column: $table.scheduledHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledMinute => $composableBuilder(
    column: $table.scheduledMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatType => $composableBuilder(
    column: $table.repeatType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get alarmEnabled => $composableBuilder(
    column: $table.alarmEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationEnabled => $composableBuilder(
    column: $table.notificationEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozeMinutes => $composableBuilder(
    column: $table.snoozeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdLocalDate => $composableBuilder(
    column: $table.createdLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> habitScheduleHistoryRefs(
    Expression<bool> Function($$HabitScheduleHistoryTableFilterComposer f) f,
  ) {
    final $$HabitScheduleHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.habitScheduleHistory,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitScheduleHistoryTableFilterComposer(
            $db: $db,
            $table: $db.habitScheduleHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> habitCompletionsRefs(
    Expression<bool> Function($$HabitCompletionsTableFilterComposer f) f,
  ) {
    final $$HabitCompletionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.habitCompletions,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitCompletionsTableFilterComposer(
            $db: $db,
            $table: $db.habitCompletions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> habitAlarmMappingsRefs(
    Expression<bool> Function($$HabitAlarmMappingsTableFilterComposer f) f,
  ) {
    final $$HabitAlarmMappingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.habitAlarmMappings,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitAlarmMappingsTableFilterComposer(
            $db: $db,
            $table: $db.habitAlarmMappings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HabitsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledHour => $composableBuilder(
    column: $table.scheduledHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledMinute => $composableBuilder(
    column: $table.scheduledMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatType => $composableBuilder(
    column: $table.repeatType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get alarmEnabled => $composableBuilder(
    column: $table.alarmEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationEnabled => $composableBuilder(
    column: $table.notificationEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozeMinutes => $composableBuilder(
    column: $table.snoozeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdLocalDate => $composableBuilder(
    column: $table.createdLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduledHour => $composableBuilder(
    column: $table.scheduledHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduledMinute => $composableBuilder(
    column: $table.scheduledMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repeatType => $composableBuilder(
    column: $table.repeatType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get alarmEnabled => $composableBuilder(
    column: $table.alarmEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationEnabled => $composableBuilder(
    column: $table.notificationEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snoozeMinutes => $composableBuilder(
    column: $table.snoozeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdLocalDate => $composableBuilder(
    column: $table.createdLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => column,
  );

  Expression<T> habitScheduleHistoryRefs<T extends Object>(
    Expression<T> Function($$HabitScheduleHistoryTableAnnotationComposer a) f,
  ) {
    final $$HabitScheduleHistoryTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.habitScheduleHistory,
          getReferencedColumn: (t) => t.habitId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$HabitScheduleHistoryTableAnnotationComposer(
                $db: $db,
                $table: $db.habitScheduleHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> habitCompletionsRefs<T extends Object>(
    Expression<T> Function($$HabitCompletionsTableAnnotationComposer a) f,
  ) {
    final $$HabitCompletionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.habitCompletions,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitCompletionsTableAnnotationComposer(
            $db: $db,
            $table: $db.habitCompletions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> habitAlarmMappingsRefs<T extends Object>(
    Expression<T> Function($$HabitAlarmMappingsTableAnnotationComposer a) f,
  ) {
    final $$HabitAlarmMappingsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.habitAlarmMappings,
          getReferencedColumn: (t) => t.habitId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$HabitAlarmMappingsTableAnnotationComposer(
                $db: $db,
                $table: $db.habitAlarmMappings,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$HabitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitsTable,
          HabitRow,
          $$HabitsTableFilterComposer,
          $$HabitsTableOrderingComposer,
          $$HabitsTableAnnotationComposer,
          $$HabitsTableCreateCompanionBuilder,
          $$HabitsTableUpdateCompanionBuilder,
          (HabitRow, $$HabitsTableReferences),
          HabitRow,
          PrefetchHooks Function({
            bool habitScheduleHistoryRefs,
            bool habitCompletionsRefs,
            bool habitAlarmMappingsRefs,
          })
        > {
  $$HabitsTableTableManager(_$AppDatabase db, $HabitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<int> scheduledHour = const Value.absent(),
                Value<int> scheduledMinute = const Value.absent(),
                Value<String> repeatType = const Value.absent(),
                Value<int> weekdaysMask = const Value.absent(),
                Value<bool> alarmEnabled = const Value.absent(),
                Value<bool> notificationEnabled = const Value.absent(),
                Value<int> snoozeMinutes = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<String> createdLocalDate = const Value.absent(),
                Value<String> timezoneId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitsCompanion(
                id: id,
                name: name,
                description: description,
                iconKey: iconKey,
                colorValue: colorValue,
                scheduledHour: scheduledHour,
                scheduledMinute: scheduledMinute,
                repeatType: repeatType,
                weekdaysMask: weekdaysMask,
                alarmEnabled: alarmEnabled,
                notificationEnabled: notificationEnabled,
                snoozeMinutes: snoozeMinutes,
                isArchived: isArchived,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                createdLocalDate: createdLocalDate,
                timezoneId: timezoneId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> description = const Value.absent(),
                required String iconKey,
                required int colorValue,
                required int scheduledHour,
                required int scheduledMinute,
                required String repeatType,
                required int weekdaysMask,
                Value<bool> alarmEnabled = const Value.absent(),
                Value<bool> notificationEnabled = const Value.absent(),
                Value<int> snoozeMinutes = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                required int createdAtUtc,
                required int updatedAtUtc,
                required String createdLocalDate,
                required String timezoneId,
                Value<int> rowid = const Value.absent(),
              }) => HabitsCompanion.insert(
                id: id,
                name: name,
                description: description,
                iconKey: iconKey,
                colorValue: colorValue,
                scheduledHour: scheduledHour,
                scheduledMinute: scheduledMinute,
                repeatType: repeatType,
                weekdaysMask: weekdaysMask,
                alarmEnabled: alarmEnabled,
                notificationEnabled: notificationEnabled,
                snoozeMinutes: snoozeMinutes,
                isArchived: isArchived,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                createdLocalDate: createdLocalDate,
                timezoneId: timezoneId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$HabitsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                habitScheduleHistoryRefs = false,
                habitCompletionsRefs = false,
                habitAlarmMappingsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (habitScheduleHistoryRefs) db.habitScheduleHistory,
                    if (habitCompletionsRefs) db.habitCompletions,
                    if (habitAlarmMappingsRefs) db.habitAlarmMappings,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (habitScheduleHistoryRefs)
                        await $_getPrefetchedData<
                          HabitRow,
                          $HabitsTable,
                          HabitScheduleHistoryRow
                        >(
                          currentTable: table,
                          referencedTable: $$HabitsTableReferences
                              ._habitScheduleHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$HabitsTableReferences(
                                db,
                                table,
                                p0,
                              ).habitScheduleHistoryRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.habitId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (habitCompletionsRefs)
                        await $_getPrefetchedData<
                          HabitRow,
                          $HabitsTable,
                          HabitCompletionRow
                        >(
                          currentTable: table,
                          referencedTable: $$HabitsTableReferences
                              ._habitCompletionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$HabitsTableReferences(
                                db,
                                table,
                                p0,
                              ).habitCompletionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.habitId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (habitAlarmMappingsRefs)
                        await $_getPrefetchedData<
                          HabitRow,
                          $HabitsTable,
                          HabitAlarmMappingRow
                        >(
                          currentTable: table,
                          referencedTable: $$HabitsTableReferences
                              ._habitAlarmMappingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$HabitsTableReferences(
                                db,
                                table,
                                p0,
                              ).habitAlarmMappingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.habitId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$HabitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitsTable,
      HabitRow,
      $$HabitsTableFilterComposer,
      $$HabitsTableOrderingComposer,
      $$HabitsTableAnnotationComposer,
      $$HabitsTableCreateCompanionBuilder,
      $$HabitsTableUpdateCompanionBuilder,
      (HabitRow, $$HabitsTableReferences),
      HabitRow,
      PrefetchHooks Function({
        bool habitScheduleHistoryRefs,
        bool habitCompletionsRefs,
        bool habitAlarmMappingsRefs,
      })
    >;
typedef $$HabitScheduleHistoryTableCreateCompanionBuilder =
    HabitScheduleHistoryCompanion Function({
      required String id,
      required String habitId,
      required String effectiveFromDate,
      required int weekdaysMask,
      required int scheduledHour,
      required int scheduledMinute,
      required String timezoneId,
      required int createdAtUtc,
      Value<int> rowid,
    });
typedef $$HabitScheduleHistoryTableUpdateCompanionBuilder =
    HabitScheduleHistoryCompanion Function({
      Value<String> id,
      Value<String> habitId,
      Value<String> effectiveFromDate,
      Value<int> weekdaysMask,
      Value<int> scheduledHour,
      Value<int> scheduledMinute,
      Value<String> timezoneId,
      Value<int> createdAtUtc,
      Value<int> rowid,
    });

final class $$HabitScheduleHistoryTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $HabitScheduleHistoryTable,
          HabitScheduleHistoryRow
        > {
  $$HabitScheduleHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $HabitsTable _habitIdTable(_$AppDatabase db) =>
      db.habits.createAlias('habit_schedule_history__habit_id__habits__id');

  $$HabitsTableProcessedTableManager get habitId {
    final $_column = $_itemColumn<String>('habit_id')!;

    final manager = $$HabitsTableTableManager(
      $_db,
      $_db.habits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_habitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HabitScheduleHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $HabitScheduleHistoryTable> {
  $$HabitScheduleHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveFromDate => $composableBuilder(
    column: $table.effectiveFromDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledHour => $composableBuilder(
    column: $table.scheduledHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledMinute => $composableBuilder(
    column: $table.scheduledMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$HabitsTableFilterComposer get habitId {
    final $$HabitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableFilterComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitScheduleHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitScheduleHistoryTable> {
  $$HabitScheduleHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveFromDate => $composableBuilder(
    column: $table.effectiveFromDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledHour => $composableBuilder(
    column: $table.scheduledHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledMinute => $composableBuilder(
    column: $table.scheduledMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$HabitsTableOrderingComposer get habitId {
    final $$HabitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableOrderingComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitScheduleHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitScheduleHistoryTable> {
  $$HabitScheduleHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get effectiveFromDate => $composableBuilder(
    column: $table.effectiveFromDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduledHour => $composableBuilder(
    column: $table.scheduledHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduledMinute => $composableBuilder(
    column: $table.scheduledMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  $$HabitsTableAnnotationComposer get habitId {
    final $$HabitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableAnnotationComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitScheduleHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitScheduleHistoryTable,
          HabitScheduleHistoryRow,
          $$HabitScheduleHistoryTableFilterComposer,
          $$HabitScheduleHistoryTableOrderingComposer,
          $$HabitScheduleHistoryTableAnnotationComposer,
          $$HabitScheduleHistoryTableCreateCompanionBuilder,
          $$HabitScheduleHistoryTableUpdateCompanionBuilder,
          (HabitScheduleHistoryRow, $$HabitScheduleHistoryTableReferences),
          HabitScheduleHistoryRow,
          PrefetchHooks Function({bool habitId})
        > {
  $$HabitScheduleHistoryTableTableManager(
    _$AppDatabase db,
    $HabitScheduleHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitScheduleHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitScheduleHistoryTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HabitScheduleHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> habitId = const Value.absent(),
                Value<String> effectiveFromDate = const Value.absent(),
                Value<int> weekdaysMask = const Value.absent(),
                Value<int> scheduledHour = const Value.absent(),
                Value<int> scheduledMinute = const Value.absent(),
                Value<String> timezoneId = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitScheduleHistoryCompanion(
                id: id,
                habitId: habitId,
                effectiveFromDate: effectiveFromDate,
                weekdaysMask: weekdaysMask,
                scheduledHour: scheduledHour,
                scheduledMinute: scheduledMinute,
                timezoneId: timezoneId,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String habitId,
                required String effectiveFromDate,
                required int weekdaysMask,
                required int scheduledHour,
                required int scheduledMinute,
                required String timezoneId,
                required int createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => HabitScheduleHistoryCompanion.insert(
                id: id,
                habitId: habitId,
                effectiveFromDate: effectiveFromDate,
                weekdaysMask: weekdaysMask,
                scheduledHour: scheduledHour,
                scheduledMinute: scheduledMinute,
                timezoneId: timezoneId,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$HabitScheduleHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({habitId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (habitId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.habitId,
                                referencedTable:
                                    $$HabitScheduleHistoryTableReferences
                                        ._habitIdTable(db),
                                referencedColumn:
                                    $$HabitScheduleHistoryTableReferences
                                        ._habitIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HabitScheduleHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitScheduleHistoryTable,
      HabitScheduleHistoryRow,
      $$HabitScheduleHistoryTableFilterComposer,
      $$HabitScheduleHistoryTableOrderingComposer,
      $$HabitScheduleHistoryTableAnnotationComposer,
      $$HabitScheduleHistoryTableCreateCompanionBuilder,
      $$HabitScheduleHistoryTableUpdateCompanionBuilder,
      (HabitScheduleHistoryRow, $$HabitScheduleHistoryTableReferences),
      HabitScheduleHistoryRow,
      PrefetchHooks Function({bool habitId})
    >;
typedef $$HabitCompletionsTableCreateCompanionBuilder =
    HabitCompletionsCompanion Function({
      required String id,
      required String habitId,
      required String localDate,
      required String timezoneId,
      required int completedAtUtc,
      required int timezoneOffsetMinutes,
      Value<int> rowid,
    });
typedef $$HabitCompletionsTableUpdateCompanionBuilder =
    HabitCompletionsCompanion Function({
      Value<String> id,
      Value<String> habitId,
      Value<String> localDate,
      Value<String> timezoneId,
      Value<int> completedAtUtc,
      Value<int> timezoneOffsetMinutes,
      Value<int> rowid,
    });

final class $$HabitCompletionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $HabitCompletionsTable,
          HabitCompletionRow
        > {
  $$HabitCompletionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $HabitsTable _habitIdTable(_$AppDatabase db) =>
      db.habits.createAlias('habit_completions__habit_id__habits__id');

  $$HabitsTableProcessedTableManager get habitId {
    final $_column = $_itemColumn<String>('habit_id')!;

    final manager = $$HabitsTableTableManager(
      $_db,
      $_db.habits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_habitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HabitCompletionsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitCompletionsTable> {
  $$HabitCompletionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtUtc => $composableBuilder(
    column: $table.completedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timezoneOffsetMinutes => $composableBuilder(
    column: $table.timezoneOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  $$HabitsTableFilterComposer get habitId {
    final $$HabitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableFilterComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitCompletionsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitCompletionsTable> {
  $$HabitCompletionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtUtc => $composableBuilder(
    column: $table.completedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timezoneOffsetMinutes => $composableBuilder(
    column: $table.timezoneOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  $$HabitsTableOrderingComposer get habitId {
    final $$HabitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableOrderingComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitCompletionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitCompletionsTable> {
  $$HabitCompletionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAtUtc => $composableBuilder(
    column: $table.completedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timezoneOffsetMinutes => $composableBuilder(
    column: $table.timezoneOffsetMinutes,
    builder: (column) => column,
  );

  $$HabitsTableAnnotationComposer get habitId {
    final $$HabitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableAnnotationComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitCompletionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitCompletionsTable,
          HabitCompletionRow,
          $$HabitCompletionsTableFilterComposer,
          $$HabitCompletionsTableOrderingComposer,
          $$HabitCompletionsTableAnnotationComposer,
          $$HabitCompletionsTableCreateCompanionBuilder,
          $$HabitCompletionsTableUpdateCompanionBuilder,
          (HabitCompletionRow, $$HabitCompletionsTableReferences),
          HabitCompletionRow,
          PrefetchHooks Function({bool habitId})
        > {
  $$HabitCompletionsTableTableManager(
    _$AppDatabase db,
    $HabitCompletionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitCompletionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitCompletionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitCompletionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> habitId = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<String> timezoneId = const Value.absent(),
                Value<int> completedAtUtc = const Value.absent(),
                Value<int> timezoneOffsetMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitCompletionsCompanion(
                id: id,
                habitId: habitId,
                localDate: localDate,
                timezoneId: timezoneId,
                completedAtUtc: completedAtUtc,
                timezoneOffsetMinutes: timezoneOffsetMinutes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String habitId,
                required String localDate,
                required String timezoneId,
                required int completedAtUtc,
                required int timezoneOffsetMinutes,
                Value<int> rowid = const Value.absent(),
              }) => HabitCompletionsCompanion.insert(
                id: id,
                habitId: habitId,
                localDate: localDate,
                timezoneId: timezoneId,
                completedAtUtc: completedAtUtc,
                timezoneOffsetMinutes: timezoneOffsetMinutes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$HabitCompletionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({habitId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (habitId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.habitId,
                                referencedTable:
                                    $$HabitCompletionsTableReferences
                                        ._habitIdTable(db),
                                referencedColumn:
                                    $$HabitCompletionsTableReferences
                                        ._habitIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HabitCompletionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitCompletionsTable,
      HabitCompletionRow,
      $$HabitCompletionsTableFilterComposer,
      $$HabitCompletionsTableOrderingComposer,
      $$HabitCompletionsTableAnnotationComposer,
      $$HabitCompletionsTableCreateCompanionBuilder,
      $$HabitCompletionsTableUpdateCompanionBuilder,
      (HabitCompletionRow, $$HabitCompletionsTableReferences),
      HabitCompletionRow,
      PrefetchHooks Function({bool habitId})
    >;
typedef $$HabitAlarmMappingsTableCreateCompanionBuilder =
    HabitAlarmMappingsCompanion Function({
      required String habitId,
      required String platformAlarmId,
      Value<String> deliveryMode,
      Value<int?> lastScheduledUtc,
      Value<int?> nextTriggerUtc,
      Value<String?> timezoneId,
      required int updatedAtUtc,
      Value<int> rowid,
    });
typedef $$HabitAlarmMappingsTableUpdateCompanionBuilder =
    HabitAlarmMappingsCompanion Function({
      Value<String> habitId,
      Value<String> platformAlarmId,
      Value<String> deliveryMode,
      Value<int?> lastScheduledUtc,
      Value<int?> nextTriggerUtc,
      Value<String?> timezoneId,
      Value<int> updatedAtUtc,
      Value<int> rowid,
    });

final class $$HabitAlarmMappingsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $HabitAlarmMappingsTable,
          HabitAlarmMappingRow
        > {
  $$HabitAlarmMappingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $HabitsTable _habitIdTable(_$AppDatabase db) =>
      db.habits.createAlias('habit_alarm_mappings__habit_id__habits__id');

  $$HabitsTableProcessedTableManager get habitId {
    final $_column = $_itemColumn<String>('habit_id')!;

    final manager = $$HabitsTableTableManager(
      $_db,
      $_db.habits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_habitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HabitAlarmMappingsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitAlarmMappingsTable> {
  $$HabitAlarmMappingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get platformAlarmId => $composableBuilder(
    column: $table.platformAlarmId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryMode => $composableBuilder(
    column: $table.deliveryMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastScheduledUtc => $composableBuilder(
    column: $table.lastScheduledUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextTriggerUtc => $composableBuilder(
    column: $table.nextTriggerUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$HabitsTableFilterComposer get habitId {
    final $$HabitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableFilterComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitAlarmMappingsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitAlarmMappingsTable> {
  $$HabitAlarmMappingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get platformAlarmId => $composableBuilder(
    column: $table.platformAlarmId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryMode => $composableBuilder(
    column: $table.deliveryMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastScheduledUtc => $composableBuilder(
    column: $table.lastScheduledUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextTriggerUtc => $composableBuilder(
    column: $table.nextTriggerUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$HabitsTableOrderingComposer get habitId {
    final $$HabitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableOrderingComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitAlarmMappingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitAlarmMappingsTable> {
  $$HabitAlarmMappingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get platformAlarmId => $composableBuilder(
    column: $table.platformAlarmId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deliveryMode => $composableBuilder(
    column: $table.deliveryMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastScheduledUtc => $composableBuilder(
    column: $table.lastScheduledUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextTriggerUtc => $composableBuilder(
    column: $table.nextTriggerUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  $$HabitsTableAnnotationComposer get habitId {
    final $$HabitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableAnnotationComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitAlarmMappingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitAlarmMappingsTable,
          HabitAlarmMappingRow,
          $$HabitAlarmMappingsTableFilterComposer,
          $$HabitAlarmMappingsTableOrderingComposer,
          $$HabitAlarmMappingsTableAnnotationComposer,
          $$HabitAlarmMappingsTableCreateCompanionBuilder,
          $$HabitAlarmMappingsTableUpdateCompanionBuilder,
          (HabitAlarmMappingRow, $$HabitAlarmMappingsTableReferences),
          HabitAlarmMappingRow,
          PrefetchHooks Function({bool habitId})
        > {
  $$HabitAlarmMappingsTableTableManager(
    _$AppDatabase db,
    $HabitAlarmMappingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitAlarmMappingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitAlarmMappingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitAlarmMappingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> habitId = const Value.absent(),
                Value<String> platformAlarmId = const Value.absent(),
                Value<String> deliveryMode = const Value.absent(),
                Value<int?> lastScheduledUtc = const Value.absent(),
                Value<int?> nextTriggerUtc = const Value.absent(),
                Value<String?> timezoneId = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitAlarmMappingsCompanion(
                habitId: habitId,
                platformAlarmId: platformAlarmId,
                deliveryMode: deliveryMode,
                lastScheduledUtc: lastScheduledUtc,
                nextTriggerUtc: nextTriggerUtc,
                timezoneId: timezoneId,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String habitId,
                required String platformAlarmId,
                Value<String> deliveryMode = const Value.absent(),
                Value<int?> lastScheduledUtc = const Value.absent(),
                Value<int?> nextTriggerUtc = const Value.absent(),
                Value<String?> timezoneId = const Value.absent(),
                required int updatedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => HabitAlarmMappingsCompanion.insert(
                habitId: habitId,
                platformAlarmId: platformAlarmId,
                deliveryMode: deliveryMode,
                lastScheduledUtc: lastScheduledUtc,
                nextTriggerUtc: nextTriggerUtc,
                timezoneId: timezoneId,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$HabitAlarmMappingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({habitId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (habitId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.habitId,
                                referencedTable:
                                    $$HabitAlarmMappingsTableReferences
                                        ._habitIdTable(db),
                                referencedColumn:
                                    $$HabitAlarmMappingsTableReferences
                                        ._habitIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HabitAlarmMappingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitAlarmMappingsTable,
      HabitAlarmMappingRow,
      $$HabitAlarmMappingsTableFilterComposer,
      $$HabitAlarmMappingsTableOrderingComposer,
      $$HabitAlarmMappingsTableAnnotationComposer,
      $$HabitAlarmMappingsTableCreateCompanionBuilder,
      $$HabitAlarmMappingsTableUpdateCompanionBuilder,
      (HabitAlarmMappingRow, $$HabitAlarmMappingsTableReferences),
      HabitAlarmMappingRow,
      PrefetchHooks Function({bool habitId})
    >;
typedef $$AppPreferencesTableCreateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<int> id,
      Value<bool> onboardingCompleted,
      Value<String> themePreference,
      Value<int> defaultSnoozeMinutes,
      Value<bool> notificationsEnabled,
      required int updatedAtUtc,
    });
typedef $$AppPreferencesTableUpdateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<int> id,
      Value<bool> onboardingCompleted,
      Value<String> themePreference,
      Value<int> defaultSnoozeMinutes,
      Value<bool> notificationsEnabled,
      Value<int> updatedAtUtc,
    });

class $$AppPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultSnoozeMinutes => $composableBuilder(
    column: $table.defaultSnoozeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultSnoozeMinutes => $composableBuilder(
    column: $table.defaultSnoozeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultSnoozeMinutes => $composableBuilder(
    column: $table.defaultSnoozeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );
}

class $$AppPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppPreferencesTable,
          AppPreferenceRow,
          $$AppPreferencesTableFilterComposer,
          $$AppPreferencesTableOrderingComposer,
          $$AppPreferencesTableAnnotationComposer,
          $$AppPreferencesTableCreateCompanionBuilder,
          $$AppPreferencesTableUpdateCompanionBuilder,
          (
            AppPreferenceRow,
            BaseReferences<
              _$AppDatabase,
              $AppPreferencesTable,
              AppPreferenceRow
            >,
          ),
          AppPreferenceRow,
          PrefetchHooks Function()
        > {
  $$AppPreferencesTableTableManager(
    _$AppDatabase db,
    $AppPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<String> themePreference = const Value.absent(),
                Value<int> defaultSnoozeMinutes = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
              }) => AppPreferencesCompanion(
                id: id,
                onboardingCompleted: onboardingCompleted,
                themePreference: themePreference,
                defaultSnoozeMinutes: defaultSnoozeMinutes,
                notificationsEnabled: notificationsEnabled,
                updatedAtUtc: updatedAtUtc,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<String> themePreference = const Value.absent(),
                Value<int> defaultSnoozeMinutes = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                required int updatedAtUtc,
              }) => AppPreferencesCompanion.insert(
                id: id,
                onboardingCompleted: onboardingCompleted,
                themePreference: themePreference,
                defaultSnoozeMinutes: defaultSnoozeMinutes,
                notificationsEnabled: notificationsEnabled,
                updatedAtUtc: updatedAtUtc,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppPreferencesTable,
      AppPreferenceRow,
      $$AppPreferencesTableFilterComposer,
      $$AppPreferencesTableOrderingComposer,
      $$AppPreferencesTableAnnotationComposer,
      $$AppPreferencesTableCreateCompanionBuilder,
      $$AppPreferencesTableUpdateCompanionBuilder,
      (
        AppPreferenceRow,
        BaseReferences<_$AppDatabase, $AppPreferencesTable, AppPreferenceRow>,
      ),
      AppPreferenceRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$HabitsTableTableManager get habits =>
      $$HabitsTableTableManager(_db, _db.habits);
  $$HabitScheduleHistoryTableTableManager get habitScheduleHistory =>
      $$HabitScheduleHistoryTableTableManager(_db, _db.habitScheduleHistory);
  $$HabitCompletionsTableTableManager get habitCompletions =>
      $$HabitCompletionsTableTableManager(_db, _db.habitCompletions);
  $$HabitAlarmMappingsTableTableManager get habitAlarmMappings =>
      $$HabitAlarmMappingsTableTableManager(_db, _db.habitAlarmMappings);
  $$AppPreferencesTableTableManager get appPreferences =>
      $$AppPreferencesTableTableManager(_db, _db.appPreferences);
}
