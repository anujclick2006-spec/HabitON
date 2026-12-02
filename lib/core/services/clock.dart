import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Abstraction over system time so date-sensitive features and tests stay deterministic.
abstract interface class Clock {
  DateTime now();
}

/// Default production clock returning device-local time via [DateTime.now].
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// Riverpod provider supplying the active [Clock] instance.
final Provider<Clock> clockProvider = Provider<Clock>(
  (Ref ref) => const SystemClock(),
);
