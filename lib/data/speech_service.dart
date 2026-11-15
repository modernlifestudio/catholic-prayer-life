import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart'
    show MissingPluginException, PlatformException;
import 'package:flutter_tts/flutter_tts.dart';

import 'app_storage.dart';
import 'voice_rank.dart';

class SpeechService {
  SpeechService._();

  static final SpeechService instance = SpeechService._();

  static const String language = 'en-US';

  static const double rate = 0.45;

  static const double pitch = 1.0;

  FlutterTts? _tts;

  bool _ready = false;
  bool get isReady => _ready;

  final ValueNotifier<bool> speaking = ValueNotifier<bool>(false);

  bool get isSpeaking => speaking.value;

  final ValueNotifier<int> spokenOffset = ValueNotifier<int>(_nowhere);

  static const int _nowhere = -1;

  bool get isTracking => spokenOffset.value != _nowhere;

  void _silence() {
    speaking.value = false;
    spokenOffset.value = _nowhere;
  }

  Future<bool> init() async {
    if (_ready) return true;
    if (_fakeAvailable != null) {
      _ready = _fakeAvailable!;
      return _ready;
    }

    try {
      final FlutterTts tts = _tts ??= FlutterTts();

      tts.setStartHandler(() => speaking.value = true);
      tts.setCompletionHandler(_silence);
      tts.setCancelHandler(_silence);
      tts.setPauseHandler(_silence);
      tts.setContinueHandler(() => speaking.value = true);
      tts.setErrorHandler((dynamic _) => _silence());
      tts.setProgressHandler((String _, int start, int _, String _) {
        spokenOffset.value = start;
      });

      final dynamic available = await tts.isLanguageAvailable(language);
      if (available == false) return false;

      await tts.setLanguage(language);
      await tts.setSpeechRate(_deliveryRate());
      await tts.setPitch(pitch);

      _ready = true;
    } on MissingPluginException {
      _ready = false;
    } on PlatformException {
      _ready = false;
    }
    return _ready;
  }

  Future<bool> speak(String text, {String contentLanguage = 'en'}) async {
    if (text.trim().isEmpty) return false;
    if (!await init()) return false;

    if (_fakeAvailable != null) {
      debugSpoken.add(text);
      speaking.value = true;
      spokenOffset.value = 0;
      return true;
    }

    try {
      await stop();
      await _preferVoice(contentLanguage);
      await _tts?.setSpeechRate(_deliveryRate());
      final dynamic queued = await _tts?.speak(text);
      final bool started = queued != 0;
      speaking.value = started;
      return started;
    } on MissingPluginException {
      _silence();
      return false;
    } on PlatformException {
      _silence();
      return false;
    }
  }

  Future<void> pause() async {
    if (_fakeAvailable != null) {
      debugPauseCount++;
      _silence();
      return;
    }
    try {
      await _tts?.pause();
    } on MissingPluginException {
    } on PlatformException {}
    _silence();
  }

  Future<void> stop() async {
    if (_fakeAvailable != null) {
      debugStopCount++;
      _silence();
      return;
    }
    try {
      await _tts?.stop();
    } on MissingPluginException {
    } on PlatformException {}
    _silence();
  }

  double _deliveryRate() {
    final bool android =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return narrationRate(android: android, factor: AppStorage.speechFactor);
  }

  Future<void> _preferVoice(String contentLanguage) async {
    final FlutterTts? tts = _tts;
    if (tts == null) return;
    try {
      final dynamic raw = await tts.getVoices;
      if (raw is! List) return;
      final List<RankedVoice> voices = <RankedVoice>[
        for (final dynamic item in raw)
          if (item is Map) rankedVoiceFromMap(item),
      ];
      final RankedVoice? choice = chooseDeviceVoice(
        voices: voices,
        contentLanguage: contentLanguage,
        preferredId: AppStorage.voiceId,
      );
      if (choice == null) return;
      await tts.setLanguage(
        choice.locale.isEmpty ? language : choice.locale,
      );
      await tts.setVoice(<String, String>{
        'name': choice.name,
        'locale': choice.locale,
      });
    } catch (_) {}
  }

  bool? _fakeAvailable;

  @visibleForTesting
  final List<String> debugSpoken = <String>[];

  @visibleForTesting
  void debugSpeakTo(int offset) => spokenOffset.value = offset;

  @visibleForTesting
  int debugStopCount = 0;

  @visibleForTesting
  int debugPauseCount = 0;

  @visibleForTesting
  void debugFakeEngine({required bool available}) {
    _fakeAvailable = available;
    _ready = false;
    speaking.value = false;
    spokenOffset.value = _nowhere;
    debugSpoken.clear();
    debugStopCount = 0;
    debugPauseCount = 0;
  }

  @visibleForTesting
  void debugReset() {
    _fakeAvailable = null;
    _ready = false;
    speaking.value = false;
    spokenOffset.value = _nowhere;
    debugSpoken.clear();
    debugStopCount = 0;
    debugPauseCount = 0;
  }
}
