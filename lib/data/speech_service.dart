import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart'
    show MissingPluginException, PlatformException;
import 'package:flutter_tts/flutter_tts.dart';

import '../models/prayer.dart';
import 'app_storage.dart';
import 'human_voice.dart';
import 'voice_rank.dart';

/// The few text-to-speech calls the app needs. A thin seam over [FlutterTts]
/// so the audio-session and fallback logic can be tested without a device.
abstract class TtsEngine {
  void setHandlers({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onCancel,
    required VoidCallback onPause,
    required VoidCallback onContinue,
    required void Function(dynamic message) onError,
    required void Function(int start) onProgress,
  });

  /// iOS only: category playback + spoken-audio mode, so speech is heard with
  /// the ring/silent switch on. Returns false when iOS refused the category.
  Future<bool> setIosPlaybackCategory({required bool mixWithOthers});

  /// iOS only: activates the shared audio session.
  Future<bool> setSharedInstance(bool shared);

  Future<bool> isLanguageAvailable(String language);
  Future<bool> setLanguage(String language);
  Future<List<String>> getLanguages();
  Future<List<dynamic>> getVoices();
  Future<bool> setVoice(Map<String, String> voice);
  Future<void> clearVoice();
  Future<void> setSpeechRate(double rate);
  Future<void> setPitch(double pitch);
  Future<bool> speak(String text);
  Future<void> pause();
  Future<void> stop();
}

bool _truthy(dynamic result) => result == true || result == 1;

class FlutterTtsEngine implements TtsEngine {
  final FlutterTts _tts = FlutterTts();

  @override
  void setHandlers({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onCancel,
    required VoidCallback onPause,
    required VoidCallback onContinue,
    required void Function(dynamic message) onError,
    required void Function(int start) onProgress,
  }) {
    _tts.setStartHandler(onStart);
    _tts.setCompletionHandler(onComplete);
    _tts.setCancelHandler(onCancel);
    _tts.setPauseHandler(onPause);
    _tts.setContinueHandler(onContinue);
    _tts.setErrorHandler(onError);
    _tts.setProgressHandler((String _, int start, int _, String _) {
      onProgress(start);
    });
  }

  @override
  Future<bool> setIosPlaybackCategory({required bool mixWithOthers}) async {
    // flutter_tts ignores this call off iOS. Bluetooth options are left out on
    // purpose: allowBluetooth/allowAirPlay are only valid for playAndRecord,
    // and iOS rejects the whole category if they are passed with playback.
    final dynamic result = await _tts.setIosAudioCategory(
      IosTextToSpeechAudioCategory.playback,
      <IosTextToSpeechAudioCategoryOptions>[
        if (mixWithOthers) IosTextToSpeechAudioCategoryOptions.mixWithOthers,
      ],
      IosTextToSpeechAudioMode.spokenAudio,
    );
    return _truthy(result);
  }

  @override
  Future<bool> setSharedInstance(bool shared) async =>
      _truthy(await _tts.setSharedInstance(shared));

  @override
  Future<bool> isLanguageAvailable(String language) async =>
      _truthy(await _tts.isLanguageAvailable(language));

  @override
  Future<bool> setLanguage(String language) async =>
      _truthy(await _tts.setLanguage(language));

  @override
  Future<List<String>> getLanguages() async {
    final dynamic raw = await _tts.getLanguages;
    return raw is List
        ? <String>[for (final dynamic item in raw) '$item']
        : <String>[];
  }

  @override
  Future<List<dynamic>> getVoices() async {
    final dynamic raw = await _tts.getVoices;
    return raw is List ? raw : <dynamic>[];
  }

  @override
  Future<bool> setVoice(Map<String, String> voice) async =>
      _truthy(await _tts.setVoice(voice));

  @override
  Future<void> clearVoice() async {
    await _tts.clearVoice();
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    await _tts.setSpeechRate(rate);
  }

  @override
  Future<void> setPitch(double pitch) async {
    await _tts.setPitch(pitch);
  }

  @override
  Future<bool> speak(String text) async => await _tts.speak(text) != 0;

  @override
  Future<void> pause() async {
    await _tts.pause();
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }
}

class SpeechService {
  SpeechService._();

  static final SpeechService instance = SpeechService._();

  static const String language = 'en-US';

  /// Tried in order when the first is not installed.
  static const List<String> _englishFallbacks = <String>[
    'en-US',
    'en-GB',
    'en',
  ];

  static const double rate = 0.45;

  static const double pitch = 1.0;

  TtsEngine? _engine;

  VoicePlayer? _voice;

  /// True while a bundled natural-voice recording (not the device voice) is
  /// playing. Recordings have no word timing, so nothing is highlighted.
  bool _human = false;
  bool get isHumanVoice => _human && speaking.value;

  bool _ready = false;
  bool get isReady => _ready;

  final ValueNotifier<bool> speaking = ValueNotifier<bool>(false);

  bool get isSpeaking => speaking.value;

  final ValueNotifier<int> spokenOffset = ValueNotifier<int>(_nowhere);

  static const int _nowhere = -1;

  bool get isTracking => spokenOffset.value != _nowhere;

  void _silence() {
    _human = false;
    speaking.value = false;
    spokenOffset.value = _nowhere;
  }

  bool get _isIos => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<bool> init() async {
    if (_ready) return true;
    if (_fakeAvailable != null) {
      _ready = _fakeAvailable!;
      return _ready;
    }

    try {
      final TtsEngine engine = _engine ??= FlutterTtsEngine();

      engine.setHandlers(
        onStart: () => speaking.value = true,
        onComplete: _silence,
        onCancel: _silence,
        onPause: _silence,
        onContinue: () => speaking.value = true,
        onError: (dynamic _) => _silence(),
        onProgress: (int start) => spokenOffset.value = start,
      );

      await _prepareAudioSession(engine);

      // English first, then any other English locale the device has. When
      // none is reported the device may still have a default voice, so only
      // give up if it reports no voices at all.
      bool languageSet = false;
      for (final String candidate in _englishFallbacks) {
        if (await engine.isLanguageAvailable(candidate) &&
            await engine.setLanguage(candidate)) {
          languageSet = true;
          break;
        }
      }
      if (!languageSet) {
        final List<String> languages = await engine.getLanguages();
        if (languages.isEmpty) return false;
      }
      await engine.setSpeechRate(_deliveryRate());
      await engine.setPitch(pitch);

      _ready = true;
    } on MissingPluginException {
      _ready = false;
    } on PlatformException {
      _ready = false;
    }
    return _ready;
  }

  /// iOS starts apps in an ambient audio session, which the ring/silent
  /// switch mutes, so prayers were silent for anyone with the switch on.
  /// Playback + spoken audio is heard regardless. Done before every speak
  /// because another interruption (a call, Siri) can deactivate the session.
  Future<void> _prepareAudioSession(TtsEngine engine) async {
    if (!_isIos) return;
    try {
      if (!await engine.setIosPlaybackCategory(mixWithOthers: true)) {
        await engine.setIosPlaybackCategory(mixWithOthers: false);
      }
      await engine.setSharedInstance(true);
    } on MissingPluginException {
      // Carry on: speech may still work with the default session.
    } on PlatformException {
      // Same.
    }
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

    final TtsEngine? engine = _engine;
    if (engine == null) return false;
    try {
      await stop();
      await _prepareAudioSession(engine);
      await _preferVoice(engine, contentLanguage);
      await engine.setSpeechRate(_deliveryRate());
      final bool started = await engine.speak(text);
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

  /// Listen on a prayer: the bundled natural voice when the prayer has a
  /// recording (cleared English text, words unchanged) and the setting is
  /// on; otherwise, or if the recording can't start, the device voice.
  Future<bool> speakPrayer(Prayer shown) async {
    final VoiceClip? clip = AppStorage.naturalVoice ? HumanVoice.clipFor(shown) : null;
    if (clip != null && await _playRecording(clip)) return true;
    return speak(shown.spokenText, contentLanguage: shown.contentLanguage);
  }

  Future<bool> _playRecording(VoiceClip clip) async {
    if (_fakeAvailable != null && _voice == null) {
      debugRecordings.add(clip.asset);
      _human = true;
      speaking.value = true;
      spokenOffset.value = _nowhere;
      return true;
    }
    await stop();
    final VoicePlayer player = _voice ??= JustAudioVoicePlayer();
    final bool started = await player.play(
      clip.asset,
      speed: AppStorage.speechFactor.clamp(0.5, 1.5).toDouble(),
      onDone: _silence,
    );
    if (!started) return false;
    debugRecordings.add(clip.asset);
    _human = true;
    spokenOffset.value = _nowhere;
    speaking.value = true;
    return true;
  }

  Future<void> _stopRecording() async {
    if (!_human) return;
    try {
      await _voice?.stop();
    } catch (_) {}
  }

  Future<void> pause() async {
    await _stopRecording();
    if (_fakeAvailable != null) {
      debugPauseCount++;
      _silence();
      return;
    }
    try {
      await _engine?.pause();
    } on MissingPluginException {
    } on PlatformException {}
    _silence();
  }

  Future<void> stop() async {
    await _stopRecording();
    if (_fakeAvailable != null) {
      debugStopCount++;
      _silence();
      return;
    }
    try {
      await _engine?.stop();
    } on MissingPluginException {
    } on PlatformException {}
    _silence();
  }

  double _deliveryRate() {
    final bool android =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return narrationRate(android: android, factor: AppStorage.speechFactor);
  }

  /// Picks the best installed voice for the prayer's language. Any failure
  /// (no voice list, voice refused) falls back to the default voice for the
  /// language, then to the English default, so speech never goes quiet just
  /// because the preferred voice is missing.
  Future<void> _preferVoice(TtsEngine engine, String contentLanguage) async {
    try {
      final List<dynamic> raw = await engine.getVoices();
      final List<RankedVoice> voices = <RankedVoice>[
        for (final dynamic item in raw)
          if (item is Map) rankedVoiceFromMap(item),
      ];
      final RankedVoice? choice = chooseDeviceVoice(
        voices: voices,
        contentLanguage: contentLanguage,
        preferredId: AppStorage.voiceId,
      );
      if (choice != null) {
        final String locale = choice.locale.isEmpty ? language : choice.locale;
        await engine.setLanguage(locale);
        final bool voiceSet = await engine.setVoice(<String, String>{
          'name': choice.name,
          'locale': choice.locale,
          if (_isIos) 'identifier': choice.id,
        });
        if (voiceSet) return;
      }
    } catch (_) {}
    await _fallBackToDefaultVoice(engine, contentLanguage);
  }

  Future<void> _fallBackToDefaultVoice(
    TtsEngine engine,
    String contentLanguage,
  ) async {
    try {
      await engine.clearVoice();
      const Map<String, String> locales = <String, String>{
        'es': 'es-ES',
        'fr': 'fr-FR',
        'pt': 'pt-BR',
        'it': 'it-IT',
      };
      final String? own = locales[contentLanguage];
      if (own != null && await engine.setLanguage(own)) return;
      for (final String candidate in _englishFallbacks) {
        if (await engine.setLanguage(candidate)) return;
      }
    } catch (_) {}
  }

  bool? _fakeAvailable;

  @visibleForTesting
  final List<String> debugSpoken = <String>[];

  /// Recording assets started (tests).
  @visibleForTesting
  final List<String> debugRecordings = <String>[];

  @visibleForTesting
  void debugUseVoicePlayer(VoicePlayer? player) => _voice = player;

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
    debugRecordings.clear();
    debugStopCount = 0;
    debugPauseCount = 0;
  }

  @visibleForTesting
  void debugUseEngine(TtsEngine engine) {
    _fakeAvailable = null;
    _engine = engine;
    _ready = false;
    speaking.value = false;
    spokenOffset.value = _nowhere;
  }

  @visibleForTesting
  void debugReset() {
    _fakeAvailable = null;
    _engine = null;
    _voice = null;
    _human = false;
    debugRecordings.clear();
    _ready = false;
    speaking.value = false;
    spokenOffset.value = _nowhere;
    debugSpoken.clear();
    debugStopCount = 0;
    debugPauseCount = 0;
  }
}
