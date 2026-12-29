import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/strings_guided_audio.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/guided_audio.dart';
import 'package:catholic_prayer/data/guided_audio_player.dart';
import 'package:catholic_prayer/data/human_voice.dart';
import 'package:catholic_prayer/screens/guided_audio_screen.dart';
import 'package:catholic_prayer/data/rosary.dart';

import 'helpers/h170.dart';

class FakeEngine implements GuidedAudioEngine {
  List<GuidedCue> loaded = <GuidedCue>[];
  bool loop = false;
  int plays = 0;
  int pauses = 0;
  final List<int> seeks = <int>[];
  final StreamController<int> cue = StreamController<int>.broadcast();
  final StreamController<bool> playing = StreamController<bool>.broadcast();
  final StreamController<void> completed = StreamController<void>.broadcast();

  @override
  Future<void> load(List<GuidedCue> cues, {required bool loop}) async {
    loaded = cues;
    this.loop = loop;
  }

  @override
  Future<void> play() async => plays++;

  @override
  Future<void> pause() async => pauses++;

  @override
  Future<void> seekCue(int cueIndex) async => seeks.add(cueIndex);

  @override
  Future<void> setLoop(bool loop) async => this.loop = loop;

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}

  @override
  Stream<int> get cueIndexStream => cue.stream;

  @override
  Stream<bool> get playingStream => playing.stream;

  @override
  Stream<void> get completedStream => completed.stream;
}

class FakeLock extends GuidedAudioLockScreen {
  FakeLock() : super(channel: const MethodChannel('test/guided'));
  final List<String> updates = <String>[];
  int clears = 0;

  @override
  void listen() {}

  @override
  Future<void> update({
    required String title,
    required String subtitle,
    required bool playing,
  }) async => updates.add('$title|$subtitle|$playing');

  @override
  Future<void> clear() async => clears++;
}

void main() {
  setup170();

  setUpAll(() {
    HumanVoice.install(File(HumanVoice.manifestAsset).readAsStringSync());
  });

  group('playlists', () {
    test('every Rosary set has the guided Rosary order, voiced', () {
      for (final MysterySet set in MysterySet.values) {
        final List<GuidedCue> cues = GuidedAudio.rosary(set);
        // intro, set, sign, creed, Our Father, 3 Hail Marys, Glory,
        // 5 x (mystery, Our Father, 10 Hail Marys, Glory, Fatima),
        // Hail Holy Queen, concluding prayer, sign.
        expect(cues.length, 2 + 7 + 5 * 14 + 3, reason: set.name);
        expect(cues.first.asset, GuidedAudio.guided('ga-rosary-intro'));
        expect(cues[3].asset, 'assets/audio/voice/en/cpl-0014.m4a');
        final List<String> mysteries = cues
            .where(
              (GuidedCue c) =>
                  c.asset.contains('/ga-${set.name[0]}') &&
                  RegExp(r'ga-[jlsg]\d\.m4a$').hasMatch(c.asset),
            )
            .map((GuidedCue c) => c.asset)
            .toList();
        expect(mysteries.length, 5, reason: set.name);
        expect(cues.where((GuidedCue c) => c.bead != null).length, 50);
        expect(cues.last.asset, 'assets/audio/voice/en/cpl-0001.m4a');
        for (final GuidedCue c in cues) {
          expect(File(c.asset).existsSync(), isTrue, reason: c.asset);
          expect(c.text.trim(), isNotEmpty);
        }
      }
    });

    test('mystery announcements match the recorded lines', () {
      final Map<String, dynamic> lines =
          jsonDecode(File('tool/guided_audio/lines.json').readAsStringSync())
              as Map<String, dynamic>;
      for (final MysterySet set in MysterySet.values) {
        for (int d = 1; d <= 5; d++) {
          final String id = 'ga-${set.name[0]}$d';
          expect(GuidedAudio.mysteryAnnouncement(set, d), lines[id]);
        }
      }
    });

    test('Night Prayer and sleep prayers use cleared recordings only', () {
      final List<GuidedCue> night = GuidedAudio.nightPrayer();
      final List<GuidedCue> sleep = GuidedAudio.sleep();
      expect(night.length, 10);
      expect(sleep.length, 10);
      expect(
        night.any(
          (GuidedCue c) => c.asset.endsWith('ga-compline-responsory.m4a'),
        ),
        isTrue,
      );
      for (final GuidedCue c in <GuidedCue>[...night, ...sleep]) {
        expect(File(c.asset).existsSync(), isTrue, reason: c.asset);
        for (final String flagged in <String>[
          'cpl-0135',
          'cpl-0297',
          'cpl-0574',
          'cpl-0575',
        ]) {
          expect(c.asset.contains(flagged), isFalse);
        }
        expect(c.pauseMs, greaterThanOrEqualTo(3000));
      }
      expect(File(GuidedAudio.silenceAsset).existsSync(), isTrue);
    });

    test('today\'s mysteries follow the weekday', () {
      final List<GuidedCue> monday = GuidedAudio.cues(
        GuidedAudioKind.rosary,
        now: DateTime(2026, 12, 28),
      );
      expect(monday[1].asset, GuidedAudio.guided('ga-set-joyful'));
    });
  });

  group('deep links', () {
    test('audio links open guided audio and existing links are unchanged', () {
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://audio')),
        const DeepLink(LinkKind.page, 'audio'),
      );
      for (final String slug in <String>['rosary', 'night-prayer', 'sleep']) {
        expect(
          DeepLinks.parseUri(Uri.parse('catholicprayerlife://audio/$slug')),
          DeepLink(LinkKind.page, 'audio/$slug'),
        );
        expect(
          DeepLinks.parseUri(
            Uri.parse('https://modernlife.studio/open/audio/$slug'),
          ),
          DeepLink(LinkKind.page, 'audio/$slug'),
        );
      }
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://audio/other')),
        isNull,
      );
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://rosary')),
        const DeepLink(LinkKind.rosary),
      );
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://holy-hour')),
        const DeepLink(LinkKind.page, 'holy-hour'),
      );
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://evening')),
        const DeepLink(LinkKind.page, 'evening'),
      );
    });
  });

  group('session', () {
    test('play, pause, next, previous and remote commands', () async {
      final FakeEngine engine = FakeEngine();
      final FakeLock lock = FakeLock();
      final GuidedAudioSession s = GuidedAudioSession(
        kind: GuidedAudioKind.nightPrayer,
        title: 'Night Prayer',
        engine: engine,
        lockScreen: lock,
      );
      await s.load(GuidedAudio.nightPrayer());
      expect(s.loaded, isTrue);
      await s.play();
      expect(engine.plays, 1);
      expect(s.playing, isTrue);
      s.handleRemote('pause');
      await Future<void>.delayed(Duration.zero);
      expect(engine.pauses, 1);
      expect(s.playing, isFalse);
      await s.next();
      expect(s.index, 1);
      await s.previous();
      expect(s.index, 0);
      expect(engine.seeks, <int>[1, 0]);
      s.handleRemote('next');
      await Future<void>.delayed(Duration.zero);
      expect(s.index, 1);
      engine.cue.add(4);
      await Future<void>.delayed(Duration.zero);
      expect(s.index, 4);
      expect(lock.updates.last, contains('Night Prayer'));
      s.dispose();
      expect(lock.clears, 1);
    });

    test(
      'sleep timer counts down while playing and pauses at the end',
      () async {
        DateTime now = DateTime(2026, 12, 29, 22);
        final FakeEngine engine = FakeEngine();
        final GuidedAudioSession s = GuidedAudioSession(
          kind: GuidedAudioKind.sleep,
          title: 'Sleep',
          engine: engine,
          lockScreen: FakeLock(),
          clock: () => now,
        );
        await s.load(GuidedAudio.sleep());
        expect(s.supportsTimer, isTrue);
        s.setTimer(10);
        expect(engine.loop, isTrue);
        expect(s.timerLeftMs, 10 * 60000);
        await s.play();
        now = now.add(const Duration(minutes: 4));
        s.tick();
        expect(s.timerLeftMs, 6 * 60000);
        await s.pause();
        now = now.add(const Duration(minutes: 30));
        s.tick();
        expect(s.timerLeftMs, 6 * 60000, reason: 'paused time does not count');
        await s.play();
        now = now.add(const Duration(minutes: 6));
        s.tick();
        await Future<void>.delayed(Duration.zero);
        expect(s.playing, isFalse);
        expect(s.timerLeftMs, 0);
        s.setTimer(null);
        expect(engine.loop, isFalse);
        expect(s.timerLeftMs, isNull);
        s.dispose();
      },
    );
  });

  group('screens', () {
    testWidgets('locked without Complete', (WidgetTester tester) async {
      Entitlement.instance.debugSet(complete: false);
      await show170(tester, const GuidedAudioScreen());
      expect(find.byKey(const Key('gate170-body')), findsOneWidget);
    });

    testWidgets('player locked without Complete', (WidgetTester tester) async {
      Entitlement.instance.debugSet(complete: false);
      await show170(
        tester,
        const GuidedAudioPlayerScreen(kind: GuidedAudioKind.sleep),
      );
      expect(find.byKey(const Key('gate170-body')), findsOneWidget);
    });

    testWidgets('list opens each prayer', (WidgetTester tester) async {
      await show170(tester, const GuidedAudioScreen());
      expect(find.byKey(const Key('guided-audio-rosary')), findsOneWidget);
      expect(
        find.byKey(const Key('guided-audio-night-prayer')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('guided-audio-sleep')), findsOneWidget);
    });

    testWidgets('player shows play controls and the sleep timer', (
      WidgetTester tester,
    ) async {
      final FakeEngine engine = FakeEngine();
      await show170(
        tester,
        GuidedAudioPlayerScreen(
          kind: GuidedAudioKind.sleep,
          engine: engine,
          lockScreen: FakeLock(),
        ),
      );
      expect(engine.loaded.length, 10);
      expect(find.byKey(const Key('guided-audio-play')), findsOneWidget);
      expect(find.byKey(const Key('guided-audio-timer-20')), findsOneWidget);
      await tester.tap(find.byKey(const Key('guided-audio-play')));
      await tester.pump();
      expect(engine.plays, 1);
      await tap170(tester, 'guided-audio-timer-20');
      expect(engine.loop, isTrue);
      expect(find.byKey(const Key('guided-audio-timer-left')), findsOneWidget);
    });

    testWidgets('Rosary player has no sleep timer and Night Prayer none', (
      WidgetTester tester,
    ) async {
      await show170(
        tester,
        GuidedAudioPlayerScreen(
          kind: GuidedAudioKind.rosary,
          engine: FakeEngine(),
          lockScreen: FakeLock(),
          now: DateTime(2026, 12, 29),
        ),
      );
      expect(find.byKey(const Key('guided-audio-sets')), findsOneWidget);
      expect(find.byKey(const Key('guided-audio-timer-20')), findsNothing);
    });

    testWidgets('no overflow at large text', (WidgetTester tester) async {
      await show170(
        tester,
        GuidedAudioPlayerScreen(
          kind: GuidedAudioKind.sleep,
          engine: FakeEngine(),
          lockScreen: FakeLock(),
        ),
        width: 375,
        scale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });

  test('strings exist in every language and mention no AI', () {
    for (final String lang in <String>['en', 'es', 'fr', 'pt', 'it']) {
      final Map<String, String> t = SGA.table[lang]!;
      for (final String key in SGA.table['en']!.keys) {
        expect(t[key], isNotNull, reason: '$lang $key');
        expect(t[key]!.toLowerCase().contains(' ai '), isFalse);
      }
    }
    UiCopy.debugSystemCode = 'en';
    expect(SGA.t('timerMinutes', <Object>[20]), '20 min');
  });
}
