import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/utils/local_date.dart';

/// Resolved calendar date and offset in a specific IANA timezone.
@immutable
class ZonedDateTimeResolution {
  const ZonedDateTimeResolution({
    required this.localDate,
    required this.timezoneId,
    required this.offsetMinutes,
    required this.hour,
    required this.minute,
  });

  final LocalDate localDate;
  final String timezoneId;
  final int offsetMinutes;
  final int hour;
  final int minute;
}

/// Resolves the device's current IANA timezone identifier (e.g. "Asia/Kolkata")
/// and converts instants cleanly across IANA timezones & DST transitions.
abstract interface class TimezoneService {
  Future<String> getLocalTimezoneId();

  ZonedDateTimeResolution resolveInstant(
    DateTime instant, {
    required String timezoneId,
  });
}

/// Shared pure-Dart IANA timezone initialization & instant resolution helper.
abstract final class TimezoneHelper {
  static bool _initialized = false;

  /// Idempotently initializes the embedded IANA timezone database.
  static void ensureInitialized() {
    if (_initialized && tz.timeZoneDatabase.locations.isNotEmpty) {
      return;
    }
    tz_data.initializeTimeZones();
    _initialized = true;
  }

  /// Resolves [instant] inside the given IANA [timezoneId] (handling DST cleanly).
  static ZonedDateTimeResolution resolveInstant(
    DateTime instant, {
    required String timezoneId,
  }) {
    ensureInitialized();
    final DateTime utcInstant = instant.isUtc ? instant : instant.toUtc();
    tz.Location location;
    String resolvedName;
    try {
      location = tz.getLocation(timezoneId);
      resolvedName = location.name;
    } catch (error) {
      AppLogger.warning(
        'TimezoneHelper',
        'Unknown IANA timezone "$timezoneId", falling back to UTC: $error',
      );
      location = tz.UTC;
      resolvedName = 'UTC';
    }
    final tz.TZDateTime zoned = tz.TZDateTime.from(utcInstant, location);
    return ZonedDateTimeResolution(
      localDate: LocalDate(zoned.year, zoned.month, zoned.day),
      timezoneId: resolvedName,
      offsetMinutes: zoned.timeZoneOffset.inMinutes,
      hour: zoned.hour,
      minute: zoned.minute,
    );
  }
}

/// Platform-backed implementation via `flutter_timezone` and `timezone`.
class DeviceTimezoneService implements TimezoneService {
  const DeviceTimezoneService();

  @override
  Future<String> getLocalTimezoneId() async {
    try {
      final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
      final String id = info.identifier.trim();
      if (id.isNotEmpty) {
        return id;
      }
    } catch (error, stackTrace) {
      AppLogger.warning(
        'TimezoneService',
        'Falling back to UTC because native IANA timezone lookup failed: $error',
      );
      AppLogger.error(
        'TimezoneService',
        'Timezone lookup stack',
        error,
        stackTrace,
      );
    }
    return 'UTC';
  }

  @override
  ZonedDateTimeResolution resolveInstant(
    DateTime instant, {
    required String timezoneId,
  }) {
    return TimezoneHelper.resolveInstant(instant, timezoneId: timezoneId);
  }
}

/// Riverpod provider exposing [TimezoneService].
final Provider<TimezoneService> timezoneServiceProvider =
    Provider<TimezoneService>((Ref ref) => const DeviceTimezoneService());
