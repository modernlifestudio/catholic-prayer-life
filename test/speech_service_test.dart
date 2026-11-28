import 'package:catholic_prayer/data/speech_service.dart';
import 'package:catholic_prayer/data/voice_rank.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeEngine implements TtsEngine {
  final List<String> calls = <String>[];
  Set<String> installed = <String>{'en-US', 'es-ES'};
  List<dynamic> voices = <dynamic>[];
  bool categoryWithMixingOk = true;
  bool categoryPlainOk = true;
  bool setVoiceOk = true;
  bool speakOk = true;
  Object? speakThrows;
  VoidCallback? onCancel;
  void Function(dynamic)? onError;
  VoidCallback? onStart;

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
    this.onStart = onStart;
    this.onCancel = onCancel;
    this.onError = onError;
  }

  @override
  Future<bool> setIosPlaybackCategory({required bool mixWithOthers}) async {
    calls.add('category:playback+spokenAudio mix=$mixWithOthers');
    return mixWithOthers ? categoryWithMixingOk : categoryPlainOk;
  }

  @override
  Future<bool> setSharedInstance(bool shared) async {
    calls.add('shared:$shared');
    return true;
  }

  @override
  Future<bool> isLanguageAvailable(String language) async {
    calls.add('available:$language');
    return installed.contains(language);
  }

  @override
  Future<bool> setLanguage(String language) async {
    calls.add('language:$language');
    return installed.contains(language);
  }

  @override
  Future<List<String>> getLanguages() async => installed.toList();

  @override
  Future<List<dynamic>> getVoices() async => voices;

  @override
  Future<bool> setVoice(Map<String, String> voice) async {
    calls.add('voice:${voice['name']}');
    return setVoiceOk;
  }

  @override
  Future<void> clearVoice() async => calls.add('clearVoice');

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  Future<void> setPitch(double pitch) async {}

  @override
  Future<bool> speak(String text) async {
    calls.add('speak');
    final Object? boom = speakThrows;
    if (boom != null) throw boom;
    return speakOk;
  }

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> stop() async => calls.add('stop');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final SpeechService service = SpeechService.instance;
  late FakeEngine engine;

  setUp(() {
    service.debugReset();
    engine = FakeEngine();
    service.debugUseEngine(engine);
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    service.debugReset();
  });

  group('iOS audio session', () {
    test('category and shared instance are set before the utterance', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(await service.speak('Hail Mary'), isTrue);
      final int category =
          engine.calls.indexWhere((String c) => c.startsWith('category:'));
      final int shared = engine.calls.indexOf('shared:true');
      final int speak = engine.calls.indexOf('speak');
      expect(category, isNonNegative);
      expect(shared, greaterThan(category));
      expect(speak, greaterThan(shared));
      expect(
        engine.calls,
        contains('category:playback+spokenAudio mix=true'),
      );
    });

    test('session is re-asserted on every speak', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await service.speak('one');
      engine.calls.clear();
      await service.speak('two');
      final int shared = engine.calls.indexOf('shared:true');
      expect(shared, isNonNegative);
      expect(engine.calls.indexOf('speak'), greaterThan(shared));
    });

    test('falls back to playback without options if mixing is refused',
        () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      engine.categoryWithMixingOk = false;
      expect(await service.speak('Hail Mary'), isTrue);
      expect(
        engine.calls,
        contains('category:playback+spokenAudio mix=false'),
      );
    });

    test('Android never touches the iOS audio session', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(await service.speak('Hail Mary'), isTrue);
      expect(
        engine.calls.where(
          (String c) => c.startsWith('category:') || c.startsWith('shared:'),
        ),
        isEmpty,
      );
    });
  });

  group('language and voice fallback', () {
    test('uses en-GB when en-US is not installed', () async {
      engine.installed = <String>{'en-GB'};
      expect(await service.init(), isTrue);
      expect(engine.calls, contains('language:en-GB'));
      expect(engine.calls, isNot(contains('language:en-US')));
    });

    test('still ready when no English locale is reported but voices exist',
        () async {
      engine.installed = <String>{'de-DE'};
      expect(await service.init(), isTrue);
    });

    test('not ready when the device has no languages at all', () async {
      engine.installed = <String>{};
      expect(await service.init(), isFalse);
      expect(await service.speak('Hail Mary'), isFalse);
    });

    test('preferred voice is used when installed', () async {
      engine.voices = <dynamic>[
        <String, String>{
          'name': 'Samantha',
          'locale': 'en-US',
          'quality': 'enhanced',
          'identifier': 'com.apple.voice.enhanced.en-US.Samantha',
        },
      ];
      await service.speak('Hail Mary');
      expect(engine.calls, contains('voice:Samantha'));
      expect(engine.calls, isNot(contains('clearVoice')));
    });

    test('falls back to the default voice when the voice is refused',
        () async {
      engine.setVoiceOk = false;
      engine.voices = <dynamic>[
        <String, String>{'name': 'Ghost', 'locale': 'en-US'},
      ];
      expect(await service.speak('Hail Mary'), isTrue);
      expect(engine.calls, containsAllInOrder(<String>[
        'voice:Ghost',
        'clearVoice',
        'language:en-US',
        'speak',
      ]));
    });

    test('falls back to the default voice when there is no voice list',
        () async {
      engine.voices = <dynamic>[];
      expect(await service.speak('Hail Mary'), isTrue);
      expect(engine.calls, contains('clearVoice'));
      expect(engine.calls.last, 'speak');
    });

    test('Spanish prayer falls back to the Spanish default locale', () async {
      engine.setVoiceOk = false;
      engine.voices = <dynamic>[
        <String, String>{'name': 'Mónica', 'locale': 'es-ES'},
      ];
      await service.speak('Dios te salve', contentLanguage: 'es');
      final int clear = engine.calls.indexOf('clearVoice');
      expect(engine.calls.sublist(clear), contains('language:es-ES'));
    });

    test('novelty voices are never chosen', () {
      const List<RankedVoice> voices = <RankedVoice>[
        RankedVoice(
          id: 'com.apple.speech.synthesis.voice.Zarvox',
          name: 'Zarvox',
          locale: 'en-US',
          qualityRank: 1,
          network: false,
        ),
        RankedVoice(
          id: 'com.apple.eloquence.en-US.Rocko',
          name: 'Rocko',
          locale: 'en-US',
          qualityRank: 1,
          network: false,
        ),
        RankedVoice(
          id: 'com.apple.voice.compact.en-US.Samantha',
          name: 'Samantha',
          locale: 'en-US',
          qualityRank: 1,
          network: false,
        ),
      ];
      expect(
        chooseDeviceVoice(voices: voices, contentLanguage: 'en')!.name,
        'Samantha',
      );
    });

    test('en-US and en-GB beat other English regions at equal quality', () {
      const List<RankedVoice> voices = <RankedVoice>[
        RankedVoice(
          id: 'a',
          name: 'Karen',
          locale: 'en-AU',
          qualityRank: 1,
          network: false,
        ),
        RankedVoice(
          id: 'b',
          name: 'Daniel',
          locale: 'en-GB',
          qualityRank: 1,
          network: false,
        ),
      ];
      expect(
        chooseDeviceVoice(voices: voices, contentLanguage: 'en')!.name,
        'Daniel',
      );
    });
  });

  group('error path', () {
    test('a platform error while speaking resets the state', () async {
      engine.speakThrows = PlatformException(code: 'tts');
      expect(await service.speak('Hail Mary'), isFalse);
      expect(service.isSpeaking, isFalse);
      expect(service.isTracking, isFalse);
    });

    test('a refused utterance leaves speaking false', () async {
      engine.speakOk = false;
      expect(await service.speak('Hail Mary'), isFalse);
      expect(service.isSpeaking, isFalse);
    });

    test('the error and cancel callbacks clear the speaking state', () async {
      expect(await service.speak('Hail Mary'), isTrue);
      engine.onStart!();
      service.debugSpeakTo(5);
      expect(service.isSpeaking, isTrue);
      engine.onError!('boom');
      expect(service.isSpeaking, isFalse);
      expect(service.isTracking, isFalse);

      engine.onStart!();
      service.debugSpeakTo(7);
      engine.onCancel!();
      expect(service.isSpeaking, isFalse);
      expect(service.isTracking, isFalse);
    });

    test('a missing plugin is treated as unavailable, not a crash', () async {
      engine.speakThrows = MissingPluginException();
      expect(await service.speak('Hail Mary'), isFalse);
      expect(service.isSpeaking, isFalse);
    });

    test('stop and pause clear the state', () async {
      await service.speak('Hail Mary');
      engine.onStart!();
      await service.pause();
      expect(service.isSpeaking, isFalse);
      engine.onStart!();
      await service.stop();
      expect(service.isSpeaking, isFalse);
    });
  });

  group('real flutter_tts over a mocked channel', () {
    final List<MethodCall> log = <MethodCall>[];

    setUp(() {
      log.clear();
      service.debugReset();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'),
              (MethodCall call) async {
        log.add(call);
        switch (call.method) {
          case 'isLanguageAvailable':
            return call.arguments == 'en-GB';
          case 'setLanguage':
            return call.arguments == 'en-GB' ? 1 : 0;
          case 'getVoices':
            return <dynamic>[
              <String, String>{
                'name': 'Daniel',
                'locale': 'en-GB',
                'quality': 'default',
                'identifier': 'com.apple.voice.compact.en-GB.Daniel',
              },
            ];
          case 'setVoice':
            return 1;
          default:
            return 1;
        }
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'), null);
    });

    test('en-US missing: falls back to en-GB, then speaks', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(await service.speak('Hail Mary'), isTrue);
      final List<String> names = log.map((MethodCall c) => c.method).toList();
      expect(names, contains('setSharedInstance'));
      expect(
        log.firstWhere((MethodCall c) => c.method == 'setLanguage').arguments,
        'en-GB',
      );
      final MethodCall voice =
          log.firstWhere((MethodCall c) => c.method == 'setVoice');
      expect((voice.arguments as Map<dynamic, dynamic>)['identifier'],
          'com.apple.voice.compact.en-GB.Daniel');
      expect(names.indexOf('setSharedInstance'),
          lessThan(names.lastIndexOf('speak')));
      expect(log.last.method, 'speak');
    });
  });
}
