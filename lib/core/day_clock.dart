import 'dart:async';

import 'package:flutter/foundation.dart';

import 'day_math.dart';

/// Tells the app when the local date changes, so the prayer of the day,
/// the date line, Today in the Church and the seasonal card move on at
/// midnight while the app stays open, and when it comes back from the
/// background on a later day.
///
/// [now] is injectable so tests can use a fake clock.
class DayClock {
  DayClock({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static final DayClock instance = DayClock();

  DateTime Function() _now;

  @visibleForTesting
  set clock(DateTime Function() now) => _now = now;

  /// The local date last seen (midnight). Listeners run when it changes.
  late final ValueNotifier<DateTime> date =
      ValueNotifier<DateTime>(DayMath.dateOnly(_now()));

  /// Bumped on every resume and every date change, for screens that also
  /// show time-of-day text (the greeting).
  final ValueNotifier<int> tick = ValueNotifier<int>(0);

  Timer? _timer;

  /// The current time by this clock (real time in the app, fake in tests).
  DateTime now() => _now();

  bool get running => _timer != null;

  /// Starts the midnight timer.
  void start() {
    check();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Re-reads the clock: call on app resume and from the midnight timer.
  /// Returns true when the date changed.
  bool check() {
    final DateTime today = DayMath.dateOnly(_now());
    final bool changed = today != date.value;
    if (changed) date.value = today;
    tick.value++;
    _schedule();
    return changed;
  }

  /// Time until just after the next local midnight.
  @visibleForTesting
  Duration untilNextMidnight() {
    final DateTime now = _now();
    final DateTime next = DayMath.addDays(now, 1);
    final Duration d = next.difference(now) + const Duration(seconds: 1);
    return d.isNegative ? const Duration(seconds: 1) : d;
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(untilNextMidnight(), check);
  }
}
