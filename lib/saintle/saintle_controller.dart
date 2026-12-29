import 'dart:async';
import 'dart:convert';

import '../data/notification_service.dart';
import 'saintle_reminders.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/day_clock.dart';
import '../data/app_storage.dart';
import 'saintle_game.dart';
import 'saintle_play.dart';
import 'saintle_leaderboard.dart';

class SaintleController extends ChangeNotifier {
  SaintleController();

  static final SaintleController instance = SaintleController();

  static const String storageKey = 'saintle_state_v1';

  SaintleDaily? daily;
  Future<SaintleDaily>? _loading;
  VoidCallback? onFinished;

  @visibleForTesting
  DateTime Function()? debugNow;

  DateTime get now => debugNow?.call() ?? DayClock.instance.now();

  Future<SaintleDaily> load() {
    final SaintleDaily? d = daily;
    if (d != null) return Future<SaintleDaily>.value(d);
    return _loading ??= _load();
  }

  Future<SaintleDaily> _load() async {
    try {
      final SaintleDaily loaded = SaintleDaily.decode(
        await rootBundle.loadString(SaintleDaily.asset),
      );
      daily = loaded;
      return loaded;
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }

  Map<String, dynamic> _read() {
    try {
      final String? raw = AppStorage.getStr(storageKey);
      if (raw == null) return <String, dynamic>{};
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  SaintleGame? get game {
    final SaintleDaily? d = daily;
    if (d == null) return null;
    return SaintleGame.restore(_read()['game'], d.gameFor(now));
  }

  SaintleStreak get streak => SaintleStreak.restore(_read()['days']);

  SaintleMove guess(String day, String id) {
    final SaintleDaily? d = daily;
    if (d == null || !d.byId.containsKey(id)) return SaintleMove.ignored;
    return _move(day, (SaintleGame g) => g.guess(id));
  }

  SaintleMove reveal(String day) =>
      _move(day, (SaintleGame g) => g.revealNext());

  SaintleMove _move(String day, SaintleMove Function(SaintleGame) action) {
    final SaintleGame? g = game;
    if (g == null) return SaintleMove.ignored;
    if (g.day != day) {
      notifyListeners();
      return SaintleMove.ignored;
    }
    final SaintleMove move = action(g);
    if (move == SaintleMove.ignored) return move;
    final SaintleStreak s = streak;
    if (g.finished) s.record(g.day);
    AppStorage.setStrQuiet(
      storageKey,
      jsonEncode(<String, Object>{'game': g.toJson(), 'days': s.toJson()}),
    );
    notifyListeners();
    if (g.finished) {
      unawaited(SaintleLeaderboard.sync());
      if (SaintleReminders.enabled) {
        unawaited(NotificationService.instance.reschedule());
      }
      onFinished?.call();
    }
    return move;
  }

  void refresh() => notifyListeners();

  @visibleForTesting
  void debugSet(SaintleDaily? value) {
    daily = value;
    _loading = null;
  }
}
