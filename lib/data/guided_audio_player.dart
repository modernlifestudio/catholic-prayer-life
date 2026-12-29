import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import 'guided_audio.dart';

/// Plays a guided audio playlist: bundled recordings with silence between
/// them. A seam so the screens can be tested without audio.
abstract class GuidedAudioEngine {
  /// Loads [cues] (each followed by its pause) and prepares playback.
  Future<void> load(List<GuidedCue> cues, {required bool loop});
  Future<void> play();
  Future<void> pause();

  /// Moves to the start of cue [cueIndex].
  Future<void> seekCue(int cueIndex);
  Future<void> setLoop(bool loop);
  Future<void> stop();
  Future<void> dispose();

  /// The cue now playing.
  Stream<int> get cueIndexStream;

  /// True while playing.
  Stream<bool> get playingStream;

  /// Fires when the playlist has played to its end (and is not looping).
  Stream<void> get completedStream;
}

class JustAudioGuidedEngine implements GuidedAudioEngine {
  AudioPlayer? _player;
  List<int> _cueOfItem = <int>[];
  final StreamController<int> _cue = StreamController<int>.broadcast();
  final StreamController<bool> _playing = StreamController<bool>.broadcast();
  final StreamController<void> _completed = StreamController<void>.broadcast();
  StreamSubscription<int?>? _indexSub;
  StreamSubscription<PlayerState>? _stateSub;
  bool _wasCompleted = false;

  AudioPlayer get _p => _player ??= AudioPlayer();

  @override
  Future<void> load(List<GuidedCue> cues, {required bool loop}) async {
    final AudioSession session = await AudioSession.instance;
    // Playback, spoken word: heard with the ring/silent switch on, and it
    // keeps playing when the screen locks (UIBackgroundModes audio).
    await session.configure(const AudioSessionConfiguration.speech());
    await session.setActive(true);
    final List<AudioSource> items = <AudioSource>[];
    final List<int> map = <int>[];
    for (int i = 0; i < cues.length; i++) {
      items.add(AudioSource.asset(cues[i].asset));
      map.add(i);
      final int seconds = (cues[i].pauseMs / 1000).round();
      for (int s = 0; s < seconds; s++) {
        items.add(AudioSource.asset(GuidedAudio.silenceAsset));
        map.add(i);
      }
    }
    _cueOfItem = map;
    await _indexSub?.cancel();
    await _stateSub?.cancel();
    _wasCompleted = false;
    await _p.setLoopMode(loop ? LoopMode.all : LoopMode.off);
    await _p.setAudioSources(items);
    _indexSub = _p.currentIndexStream.listen((int? index) {
      if (index != null && index < _cueOfItem.length) {
        _cue.add(_cueOfItem[index]);
      }
    });
    _stateSub = _p.playerStateStream.listen((PlayerState s) {
      _playing.add(s.playing && s.processingState != ProcessingState.completed);
      final bool done = s.processingState == ProcessingState.completed;
      if (done && !_wasCompleted) _completed.add(null);
      _wasCompleted = done;
    });
  }

  @override
  Future<void> play() async {
    if (_p.processingState == ProcessingState.completed) {
      await _p.seek(Duration.zero, index: 0);
    }
    unawaited(_p.play().catchError((Object _) {}));
  }

  @override
  Future<void> pause() => _p.pause();

  @override
  Future<void> seekCue(int cueIndex) async {
    final int item = _cueOfItem.indexOf(cueIndex);
    if (item < 0) return;
    await _p.seek(Duration.zero, index: item);
  }

  @override
  Future<void> setLoop(bool loop) =>
      _p.setLoopMode(loop ? LoopMode.all : LoopMode.off);

  @override
  Future<void> stop() => _p.stop();

  @override
  Future<void> dispose() async {
    await _indexSub?.cancel();
    await _stateSub?.cancel();
    await _player?.dispose();
    _player = null;
    await _cue.close();
    await _playing.close();
    await _completed.close();
  }

  @override
  Stream<int> get cueIndexStream => _cue.stream;

  @override
  Stream<bool> get playingStream => _playing.stream;

  @override
  Stream<void> get completedStream => _completed.stream;
}

/// Lock-screen and Control Centre controls (iOS), through the small native
/// bridge in AppDelegate.swift. Elsewhere the calls do nothing.
class GuidedAudioLockScreen {
  GuidedAudioLockScreen({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'prayerlife/guided_audio';

  final MethodChannel _channel;

  /// Called with play, pause, toggle, next or previous.
  void Function(String command)? onCommand;

  void listen() {
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'command' && call.arguments is String) {
        onCommand?.call(call.arguments as String);
      }
      return null;
    });
  }

  Future<void> update({
    required String title,
    required String subtitle,
    required bool playing,
  }) async {
    try {
      await _channel.invokeMethod<void>('update', <String, Object>{
        'title': title,
        'subtitle': subtitle,
        'playing': playing,
      });
    } catch (_) {}
  }

  Future<void> clear() async {
    try {
      await _channel.invokeMethod<void>('clear');
    } catch (_) {}
    _channel.setMethodCallHandler(null);
  }
}

/// State of one guided audio prayer session.
class GuidedAudioSession extends ChangeNotifier {
  GuidedAudioSession({
    required this.kind,
    required this.title,
    GuidedAudioEngine? engine,
    GuidedAudioLockScreen? lockScreen,
    DateTime Function()? clock,
  }) : _engine = engine ?? JustAudioGuidedEngine(),
       _lock = lockScreen ?? GuidedAudioLockScreen(),
       _clock = clock ?? DateTime.now;

  final GuidedAudioKind kind;
  final String title;
  final GuidedAudioEngine _engine;
  final GuidedAudioLockScreen _lock;
  final DateTime Function() _clock;

  List<GuidedCue> _cues = <GuidedCue>[];
  int _index = 0;
  bool _playing = false;
  bool _finished = false;
  bool _loaded = false;
  int? _timerMinutes;
  DateTime? _timerEnds;
  int? _timerLeftMs;
  Timer? _ticker;
  final List<StreamSubscription<Object?>> _subs =
      <StreamSubscription<Object?>>[];

  List<GuidedCue> get cues => _cues;
  int get index => _index;
  bool get playing => _playing;
  bool get finished => _finished;
  bool get loaded => _loaded;
  GuidedCue? get current =>
      _cues.isEmpty ? null : _cues[_index.clamp(0, _cues.length - 1)];

  int? get timerMinutes => _timerMinutes;

  /// Milliseconds left on the sleep timer, or null when there is none.
  int? get timerLeftMs {
    final DateTime? ends = _timerEnds;
    if (ends != null) {
      final int left = ends.difference(_clock()).inMilliseconds;
      return left < 0 ? 0 : left;
    }
    return _timerLeftMs;
  }

  bool get supportsTimer => kind == GuidedAudioKind.sleep;

  Future<void> load(List<GuidedCue> cues) async {
    _cues = cues;
    _index = 0;
    _finished = false;
    _playing = false;
    for (final StreamSubscription<Object?> sub in _subs) {
      await sub.cancel();
    }
    _subs.clear();
    if (cues.isEmpty) return;
    _lock.listen();
    _lock.onCommand = handleRemote;
    _subs.add(
      _engine.cueIndexStream.listen((int i) {
        if (i != _index) {
          _index = i;
          _publishLock();
          notifyListeners();
        }
      }),
    );
    _subs.add(
      _engine.playingStream.listen((bool p) {
        if (p != _playing) {
          _playing = p;
          if (!p) _holdTimer();
          _publishLock();
          notifyListeners();
        }
      }),
    );
    _subs.add(
      _engine.completedStream.listen((_) {
        _playing = false;
        _finished = true;
        _publishLock();
        notifyListeners();
      }),
    );
    try {
      await _engine.load(cues, loop: false);
      _loaded = true;
    } catch (_) {
      _loaded = false;
    }
    notifyListeners();
  }

  Future<void> play() async {
    if (!_loaded) return;
    if (_finished) {
      _finished = false;
      _index = 0;
    }
    _playing = true;
    _resumeTimer();
    _startTicker();
    await _engine.play();
    _publishLock();
    notifyListeners();
  }

  Future<void> pause() async {
    _playing = false;
    _holdTimer();
    await _engine.pause();
    _publishLock();
    notifyListeners();
  }

  Future<void> toggle() => _playing ? pause() : play();

  Future<void> next() async {
    if (_index >= _cues.length - 1) return;
    _index++;
    await _engine.seekCue(_index);
    _publishLock();
    notifyListeners();
  }

  Future<void> previous() async {
    if (_index <= 0) {
      await _engine.seekCue(0);
      return;
    }
    _index--;
    await _engine.seekCue(_index);
    _publishLock();
    notifyListeners();
  }

  /// Sets the sleep timer. [minutes] null turns it off. The countdown runs
  /// only while playing, and when it ends playback pauses.
  void setTimer(int? minutes) {
    _timerMinutes = minutes;
    if (supportsTimer && _loaded) {
      unawaited(_engine.setLoop(minutes != null).catchError((Object _) {}));
    }
    _timerEnds = null;
    _timerLeftMs = minutes == null ? null : minutes * 60000;
    if (minutes != null && _playing) _resumeTimer();
    _startTicker();
    notifyListeners();
  }

  void _resumeTimer() {
    final int? left = _timerLeftMs;
    if (_timerMinutes == null || left == null || _timerEnds != null) return;
    _timerEnds = _clock().add(Duration(milliseconds: left));
    _timerLeftMs = null;
  }

  void _holdTimer() {
    final DateTime? ends = _timerEnds;
    if (ends == null) return;
    final int left = ends.difference(_clock()).inMilliseconds;
    _timerLeftMs = left < 0 ? 0 : left;
    _timerEnds = null;
  }

  void _startTicker() {
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  /// Checks the sleep timer; called every second.
  @visibleForTesting
  void tick() {
    if (_timerEnds == null) return;
    if ((timerLeftMs ?? 1) <= 0) {
      _timerEnds = null;
      _timerLeftMs = 0;
      unawaited(pause());
    }
    notifyListeners();
  }

  void handleRemote(String command) {
    switch (command) {
      case 'play':
        unawaited(play());
      case 'pause':
        unawaited(pause());
      case 'toggle':
        unawaited(toggle());
      case 'next':
        unawaited(next());
      case 'previous':
        unawaited(previous());
    }
  }

  void _publishLock() {
    final GuidedCue? c = current;
    unawaited(
      _lock.update(title: title, subtitle: c?.label ?? '', playing: _playing),
    );
  }

  static String clock(int ms) {
    final int total = (ms / 1000).ceil();
    final String m = (total ~/ 60).toString();
    final String s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _ticker?.cancel();
    for (final StreamSubscription<Object?> s in _subs) {
      s.cancel();
    }
    unawaited(_engine.stop().catchError((Object _) {}));
    unawaited(_engine.dispose().catchError((Object _) {}));
    unawaited(_lock.clear());
    super.dispose();
  }
}
