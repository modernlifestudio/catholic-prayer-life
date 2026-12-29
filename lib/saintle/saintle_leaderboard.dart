import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:games_services/games_services.dart';

import '../data/app_storage.dart';
import 'saintle_controller.dart';
import 'saintle_game.dart';
import 'saintle_play.dart';
import 'saintle_text.dart';

abstract class SaintleGameCenter {
  Future<bool> signIn();
  Future<void> submit(int score);
  Future<void> show();
}

class PluginSaintleGameCenter implements SaintleGameCenter {
  @override
  Future<bool> signIn() async {
    await GameAuth.signIn(ignoreImages: true);
    return GameAuth.isSignedIn.timeout(
      const Duration(seconds: 3),
      onTimeout: () => false,
    );
  }

  @override
  Future<void> submit(int score) async {
    await Leaderboards.submitScore(
      score: Score(
        iOSLeaderboardID: SaintleLeaderboard.leaderboardId,
        value: score,
      ),
    );
  }

  @override
  Future<void> show() async {
    await Leaderboards.showLeaderboards(
      iOSLeaderboardID: SaintleLeaderboard.leaderboardId,
      timeScope: TimeScope.allTime,
      playerScope: PlayerScope.global,
    );
  }
}

class SaintleLeaderboard {
  SaintleLeaderboard._();

  static const String leaderboardId = 'saintle_daily';
  static const String submittedKey = 'saintle_submitted_day_v1';

  static SaintleGameCenter _service = PluginSaintleGameCenter();
  static bool? _debugSupported;
  static Future<bool>? _signingIn;
  static bool _signedIn = false;
  static Future<void> _queue = Future<void>.value();

  static bool get supported =>
      _debugSupported ??
      (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  static Future<bool> signIn() {
    if (!supported) return Future<bool>.value(false);
    if (_signedIn) return Future<bool>.value(true);
    return _signingIn ??= () async {
      try {
        _signedIn = await _service.signIn().timeout(
          const Duration(seconds: 30),
          onTimeout: () => false,
        );
      } catch (_) {
        _signedIn = false;
      }
      _signingIn = null;
      return _signedIn;
    }();
  }

  static Future<void> sync() {
    final Future<void> next = _queue.then((_) => _sync());
    _queue = next.catchError((Object _) {});
    return _queue;
  }

  static Future<void> _sync() async {
    if (!supported) return;
    try {
      final SaintleController c = SaintleController.instance;
      await c.load();
      if (!await signIn()) return;
      final SaintleGame? game = c.game;
      if (game == null ||
          game.status != SaintleStatus.won ||
          game.score <= 0 ||
          game.day != SaintleDaily.dayKey(c.now) ||
          AppStorage.getStr(submittedKey) == game.day) {
        return;
      }
      await _service.submit(game.score).timeout(const Duration(seconds: 15));
      AppStorage.setStrQuiet(submittedKey, game.day);
    } catch (_) {}
  }

  static Future<bool> show() async {
    if (!supported) return false;
    try {
      await sync();
      if (!await signIn()) return false;
      await _service.show();
      return true;
    } catch (_) {
      return false;
    }
  }

  @visibleForTesting
  static void debugSet(SaintleGameCenter? service) {
    _service = service ?? PluginSaintleGameCenter();
    _debugSupported = service == null ? null : true;
    _signingIn = null;
    _signedIn = false;
    _queue = Future<void>.value();
  }
}

class SaintleLeaderboardButton extends StatefulWidget {
  const SaintleLeaderboardButton({super.key});

  @override
  State<SaintleLeaderboardButton> createState() =>
      _SaintleLeaderboardButtonState();
}

class _SaintleLeaderboardButtonState extends State<SaintleLeaderboardButton> {
  bool _busy = false;

  Future<void> _open() async {
    setState(() => _busy = true);
    final bool ok = await SaintleLeaderboard.show();
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(SaintleText.t('leaderboardUnavailable'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!SaintleLeaderboard.supported) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: OutlinedButton.icon(
        key: const Key('saintle-leaderboard'),
        onPressed: _busy ? null : _open,
        icon: const Icon(Icons.emoji_events_outlined),
        label: Text(SaintleText.t('leaderboard')),
      ),
    );
  }
}
