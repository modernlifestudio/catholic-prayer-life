import 'dart:convert';

import 'app_storage.dart';

enum HolyStage {
  adoration(10, 1378, 'P41'),
  scripture(15, 2653, 'P9D'),
  silence(15, 2717, 'P9M'),
  intercession(12, 2634, 'P98'),
  closing(8, 2865, 'PAE');

  const HolyStage(this.minutes, this.ccc, this.page);
  final int minutes;
  final int ccc;
  final String page;
}

/// A 60-minute guided Holy Hour. Time is measured by the clock, so it keeps
/// going correctly if the screen is locked or the app is in the background.
class HolyHour {
  HolyHour({
    this.stage = 0,
    int? remainingMs,
    this.runningSince,
    this.prayedMs = 0,
  }) : remainingMs = remainingMs ?? HolyStage.values[stage].minutes * 60000;

  static const String storageKey = 'holy_hour_session_v1';

  int stage;
  int remainingMs;
  DateTime? runningSince;
  int prayedMs;

  bool get paused => runningSince == null;
  bool get finished => stage >= HolyStage.values.length;
  HolyStage get current => HolyStage.values[stage.clamp(0, 4)];

  static int totalMinutes = HolyStage.values.fold<int>(
    0,
    (int a, HolyStage s) => a + s.minutes,
  );

  void start(DateTime now) {
    if (!finished) runningSince ??= now;
  }

  /// Applies elapsed time; returns true when the stage changed.
  bool tick(DateTime now) {
    final DateTime? since = runningSince;
    if (since == null || finished) return false;
    int elapsed = now.difference(since).inMilliseconds;
    if (elapsed < 0) {
      // The device clock was moved back: carry on from now.
      runningSince = now;
      return false;
    }
    if (elapsed == 0) return false;
    runningSince = now;
    bool changed = false;
    while (elapsed > 0 && !finished) {
      if (elapsed < remainingMs) {
        remainingMs -= elapsed;
        prayedMs += elapsed;
        elapsed = 0;
      } else {
        elapsed -= remainingMs;
        prayedMs += remainingMs;
        changed = true;
        _enter(stage + 1);
      }
    }
    return changed;
  }

  void pause(DateTime now) {
    tick(now);
    runningSince = null;
  }

  void _enter(int i) {
    stage = i;
    if (finished) {
      remainingMs = 0;
      runningSince = null;
    } else {
      remainingMs = HolyStage.values[i].minutes * 60000;
    }
  }

  void next(DateTime now) {
    tick(now);
    if (!finished) _enter(stage + 1);
  }

  void back(DateTime now) {
    tick(now);
    if (!finished && stage > 0) _enter(stage - 1);
  }

  int get remainingStageAndLaterMs {
    if (finished) return 0;
    int ms = remainingMs;
    for (int i = stage + 1; i < HolyStage.values.length; i++) {
      ms += HolyStage.values[i].minutes * 60000;
    }
    return ms;
  }

  static String clock(int ms) {
    final int total = (ms / 1000).ceil();
    final String m = (total ~/ 60).toString().padLeft(2, '0');
    final String s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void save() {
    if (finished) {
      clear();
      return;
    }
    AppStorage.setStrQuiet(
      storageKey,
      jsonEncode(<String, Object?>{
        'stage': stage,
        'remaining': remainingMs,
        'since': runningSince?.millisecondsSinceEpoch,
        'prayed': prayedMs,
      }),
    );
  }

  static HolyHour? load() {
    final String? raw = AppStorage.getStr(storageKey);
    if (raw == null) return null;
    try {
      final Object? o = jsonDecode(raw);
      if (o is! Map) return null;
      final Object? stage = o['stage'];
      final Object? remaining = o['remaining'];
      final Object? since = o['since'];
      final Object? prayed = o['prayed'];
      if (stage is! int ||
          stage < 0 ||
          stage >= HolyStage.values.length ||
          remaining is! int ||
          remaining < 0 ||
          remaining > HolyStage.values[stage].minutes * 60000 ||
          prayed is! int ||
          prayed < 0 ||
          (since != null && since is! int)) {
        return null;
      }
      return HolyHour(
        stage: stage,
        remainingMs: remaining,
        prayedMs: prayed,
        runningSince: since is int
            ? DateTime.fromMillisecondsSinceEpoch(since)
            : null,
      );
    } on FormatException {
      return null;
    }
  }

  static void clear() => AppStorage.setStrQuiet(storageKey, null);
}
