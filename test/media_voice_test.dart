import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/models/intention.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/human_voice.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/rights_flags.dart';
import 'package:catholic_prayer/data/speech_service.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/v12/strings.dart';

class FakeVoicePlayer implements VoicePlayer {
  FakeVoicePlayer({this.works = true});
  final bool works;
  final List<String> played = <String>[];
  final List<double> speeds = <double>[];
  int stops = 0;
  VoidCallback? done;

  @override
  Future<bool> play(String asset, {required double speed, required VoidCallback onDone}) async {
    if (!works) return false;
    played.add(asset);
    speeds.add(speed);
    done = onDone;
    return true;
  }

  @override
  Future<void> stop() async => stops++;
}

/// 1.2.0 natural voice (Tom, 29 Nov 2026): bundled Kokoro af_heart recordings
/// of the cleared English prayers; device voice for everything else.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Map<String, Prayer> byId;
  late Map<String, dynamic> manifest;
  final SpeechService speech = SpeechService.instance;

  setUpAll(() {
    final List<Section> library = BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync());
    PrayerL10n.install(File('assets/data/prayers_l10n.json').readAsStringSync());
    byId = <String, Prayer>{
      for (final Section s in library)
        for (final Need n in s.needs)
          for (final Prayer p in n.prayers) p.bookId!: p,
    };
    final String raw = File(HumanVoice.manifestAsset).readAsStringSync();
    manifest = jsonDecode(raw) as Map<String, dynamic>;
    HumanVoice.install(raw);
  });

  setUp(() {
    AppStorage.debugClearMemory();
    UiCopy.debugSystemCode = 'en';
    speech.debugReset();
    speech.debugFakeEngine(available: true);
  });
  tearDown(() {
    UiCopy.debugSystemCode = null;
    speech.debugReset();
  });

  List<Map<String, dynamic>> clips() => (manifest['clips'] as List<dynamic>).cast<Map<String, dynamic>>();

  test('the manifest is bundled, declared and matches every prayer it voices', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- assets/audio/voice/manifest.json'));
    expect(pubspec, contains('- assets/audio/voice/en/'));
    expect(manifest['voice'], 'af_heart');
    expect(manifest['speed'], 0.92);
    expect(clips().length, greaterThan(500));
    expect(HumanVoice.count, clips().length);
    for (final Map<String, dynamic> c in clips()) {
      final String id = c['id'] as String;
      final Prayer p = byId[id]!;
      expect(p.contentLanguage, 'en', reason: id);
      expect(File('assets/audio/voice/en/$id.m4a').existsSync(), isTrue, reason: id);
      // Dart's hash equals the render script's: the clip is used for the prayer as shown.
      expect(HumanVoice.textHash(p.spokenText), c['h'], reason: id);
      expect(HumanVoice.clipFor(p)?.asset, 'assets/audio/voice/en/$id.m4a');
    }
    final Set<String> files = Directory('assets/audio/voice/en')
        .listSync()
        .map((FileSystemEntity f) => f.uri.pathSegments.last.replaceAll('.m4a', ''))
        .toSet();
    expect(files, clips().map((Map<String, dynamic> c) => c['id']).toSet());
  });

  test('no rights-flagged, Latin or excluded prayer has a recording', () {
    final Set<String> voiced = clips().map((Map<String, dynamic> c) => c['id'] as String).toSet();
    expect(voiced.intersection(kRightsFlaggedPrayerIds), isEmpty);
    expect(voiced, isNot(contains('cpl-0008')));
    expect(voiced, isNot(contains('cpl-0029')));
    for (final String id in <String>['cpl-0015', 'cpl-0017', 'cpl-0181', 'cpl-0101', 'cpl-0604', 'cpl-0362']) {
      expect(HumanVoice.clipFor(byId[id]!), isNull, reason: id);
    }
    final List<String> excluded = File('docs/licences/voice/voice-exclusions.csv').readAsLinesSync().skip(1).map((String l) => l.split(',').first).toList();
    expect(voiced.intersection(excluded.toSet()), isEmpty);
    final List<dynamic> flagged = (jsonDecode(File('docs/licences/voice/flagged-ids.json').readAsStringSync()) as Map<String, dynamic>)['ids'] as List<dynamic>;
    expect(flagged.toSet(), kRightsFlaggedPrayerIds);
  });

  test('changed words or another language fall back to the device voice', () {
    final Prayer ours = byId['cpl-0007']!;
    expect(HumanVoice.clipFor(ours), isNotNull);
    final Prayer edited = Prayer(
      title: ours.title,
      attribution: ours.attribution,
      paragraphs: <String>[...ours.paragraphs, 'Amen.'],
      aboutText: ours.aboutText,
      category: ours.category,
      bookId: ours.bookId,
    );
    expect(HumanVoice.clipFor(edited), isNull);
    for (final String code in <String>['es', 'fr', 'pt', 'it']) {
      UiCopy.debugSystemCode = code;
      final Prayer shown = PrayerL10n.shown(ours);
      expect(shown.contentLanguage, code);
      expect(HumanVoice.clipFor(shown), isNull, reason: code);
    }
  });

  test('Listen plays the recording when there is one', () async {
    expect(await speech.speakPrayer(byId['cpl-0007']!), isTrue);
    expect(speech.debugRecordings, <String>['assets/audio/voice/en/cpl-0007.m4a']);
    expect(speech.debugSpoken, isEmpty);
    expect(speech.isSpeaking, isTrue);
    expect(speech.isHumanVoice, isTrue);
    expect(speech.isTracking, isFalse);
    await speech.stop();
    expect(speech.isSpeaking, isFalse);
  });

  test('Spanish, French, Portuguese and Italian prayers use the device voice', () async {
    for (final String code in <String>['es', 'fr', 'pt', 'it']) {
      UiCopy.debugSystemCode = code;
      speech.debugFakeEngine(available: true);
      final Prayer shown = PrayerL10n.shown(byId['cpl-0007']!);
      expect(await speech.speakPrayer(shown), isTrue);
      expect(speech.debugRecordings, isEmpty, reason: code);
      expect(speech.debugSpoken.single, shown.spokenText);
    }
  });

  test('flagged prayers and the setting switched off use the device voice', () async {
    expect(await speech.speakPrayer(byId['cpl-0015']!), isTrue);
    expect(speech.debugRecordings, isEmpty);
    expect(speech.debugSpoken, hasLength(1));
    AppStorage.setNaturalVoice(false);
    speech.debugFakeEngine(available: true);
    expect(await speech.speakPrayer(byId['cpl-0007']!), isTrue);
    expect(speech.debugRecordings, isEmpty);
    expect(speech.debugSpoken.single, byId['cpl-0007']!.spokenText);
  });

  test('the player gets the pace setting, stops on Stop, and ends by itself', () async {
    final FakeVoicePlayer player = FakeVoicePlayer();
    speech.debugUseVoicePlayer(player);
    expect(await speech.speakPrayer(byId['cpl-0001']!), isTrue);
    expect(player.played.single, 'assets/audio/voice/en/cpl-0001.m4a');
    expect(player.speeds.single, AppStorage.speechFactor);
    expect(speech.isSpeaking, isTrue);
    await speech.stop();
    expect(player.stops, greaterThanOrEqualTo(1));
    expect(speech.isSpeaking, isFalse);
    expect(await speech.speakPrayer(byId['cpl-0001']!), isTrue);
    player.done!();
    expect(speech.isSpeaking, isFalse);
  });

  test('a recording that will not start falls back to the device voice', () async {
    speech.debugUseVoicePlayer(FakeVoicePlayer(works: false));
    expect(await speech.speakPrayer(byId['cpl-0007']!), isTrue);
    expect(speech.debugSpoken.single, byId['cpl-0007']!.spokenText);
  });

  test('setting and credit strings exist in five languages; licence notes are filed', () {
    for (final String code in <String>['en', 'es', 'fr', 'pt', 'it']) {
      UiCopy.debugSystemCode = code;
      for (final String k in <String>['voiceNatural', 'voiceNaturalSub', 'voiceCredit']) {
        expect(V12.t(k), isNot(k), reason: '$code $k');
        expect(V12.t(k).toLowerCase(), isNot(contains('machine')));
      }
      final String credit = V12.t('voiceCredit');
      expect(credit, contains('Kokoro'));
      expect(credit, contains('Apache'));
      expect(credit, contains('hexgrad'));
      expect(credit, contains('af_heart'));
      // Neutral licence credit: no AI, synthetic or text-to-speech wording.
      expect(
        credit.toLowerCase(),
        isNot(contains(RegExp(
          r'synthetic|text-to-speech|texto a voz|texto para fala|'
          r'synthèse vocale|sintesi vocale|sintética|sintetica|'
          r'voix de synthèse|neural|machine|\bai\b|'
          r'artificial intelligence',
        ))),
      );
    }
    expect(File('docs/licences/voice/apache-2.0.txt').readAsStringSync(), contains('Apache License'));
    expect(File('docs/licences/voice/kokoro-82m-README.md').readAsStringSync(), contains('license: apache-2.0'));
    expect(File('docs/licences/voice/README.md').existsSync(), isTrue);
    expect(AppStorage.naturalVoice, isTrue);
  });

  testWidgets('Settings has one Natural voice switch, on by default', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(IntentionsScope(
      controller: IntentionsController(initial: <Intention>[]),
      child: const MaterialApp(home: SettingsScreen()),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.scrollUntilVisible(find.byKey(const Key('natural-voice-row')), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Natural voice'), findsOneWidget);
    await tester.tap(find.byKey(const Key('natural-voice-row')));
    await tester.pump();
    expect(AppStorage.naturalVoice, isFalse);
    await tester.tap(find.byKey(const Key('natural-voice-row')));
    await tester.pump();
    expect(AppStorage.naturalVoice, isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
