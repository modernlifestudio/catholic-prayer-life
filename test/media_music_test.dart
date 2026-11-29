import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/v12/hubs.dart';
import 'package:catholic_prayer/v12/strings.dart';

/// 1.2.0 holy music (Tom, 29 Nov 2026): Infinite timer, one compact track
/// picker shown only while music is on, four licensed looping tracks.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel audio = MethodChannel('prayerlife/audio');
  final List<MethodCall> calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    GentleMusic.debugPlayed.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(audio, (MethodCall call) async {
      calls.add(call);
      return true;
    });
    Entitlement.instance.debugReset();
    AppStorage.debugClearMemory();
    UiCopy.debugSystemCode = 'en';
  });
  tearDown(() {
    Entitlement.instance.debugReset();
    UiCopy.debugSystemCode = null;
  });

  Future<void> tall(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  test('four tracks, each bundled, declared in pubspec and licensed', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    final String licence = File('assets/audio/MUSIC-LICENSE.txt').readAsStringSync();
    expect(GentleMusic.tracks, hasLength(4));
    expect(GentleMusic.tracks.first.asset, 'assets/audio/gymnopedie1.m4a');
    for (final MusicTrack t in GentleMusic.tracks) {
      expect(File(t.asset).existsSync(), isTrue, reason: t.asset);
      expect(pubspec, contains('- ${t.asset}'));
      final String name = t.asset.split('/').last;
      expect(licence, contains(name));
      expect(File('docs/licences/music/README.md').readAsStringSync(), contains(name));
    }
    for (final String line in licence.split('\n').where((String l) => l.startsWith('Recording') || l.startsWith('Composition'))) {
      expect(line, isNot(contains('CC BY')), reason: line);
    }
    for (final String n in <String>['satie', 'bach_prelude_c', 'goldberg_aria', 'veni_sancte_spiritus']) {
      expect(File('docs/licences/music/$n.commons-api.json').existsSync(), isTrue, reason: n);
      expect(File('docs/licences/music/$n.commons-page.html').existsSync(), isTrue, reason: n);
    }
  });

  test('track names and the Infinite label exist in all five languages', () {
    for (final String code in <String>['en', 'es', 'fr', 'pt', 'it']) {
      UiCopy.debugSystemCode = code;
      for (final String k in <String>['momentInfinite', 'trackSatie', 'trackBach', 'trackGoldberg', 'trackVeni']) {
        final String v = V12.t(k);
        expect(v, isNot(k), reason: '$code $k');
        expect(v.toLowerCase(), isNot(contains('machine')));
      }
      expect(V12.t('musicCredit'), contains('Ishizaka'));
      expect(V12.t('musicCredit'), contains('Membeth'));
    }
  });

  testWidgets('Infinite is locked for free users like the other long timers', (WidgetTester tester) async {
    await tall(tester);
    Entitlement.instance.debugSet(complete: false);
    await tester.pumpWidget(const MaterialApp(home: MomentScreen()));
    await tester.pump();
    expect(find.byKey(const Key('moment-0')), findsOneWidget);
    expect(find.text('Infinite'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('moment-0')), matching: find.byIcon(Icons.lock_outline)), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('moment-5')), matching: find.byIcon(Icons.lock_outline)), findsNothing);
    // Music is Complete only: no track picker for free users.
    expect(find.byKey(const Key('moment-track')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Infinite counts up and never finishes on its own', (WidgetTester tester) async {
    await tall(tester);
    Entitlement.instance.debugSet(complete: true);
    await tester.pumpWidget(const MaterialApp(home: MomentScreen()));
    await tester.pump();
    await tester.tap(find.byKey(const Key('moment-0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('moment-start')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('0:01'), findsOneWidget);
    await tester.pump(const Duration(minutes: 61));
    expect(find.byKey(const Key('moment-done')), findsNothing);
    expect(find.text('1:01:01'), findsOneWidget);
    await tester.tap(find.byKey(const Key('moment-stop')));
    await tester.pump();
    expect(find.byKey(const Key('moment-start')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the track picker shows only while music is on, and the chosen track plays', (WidgetTester tester) async {
    await tall(tester);
    Entitlement.instance.debugSet(complete: true);
    await tester.pumpWidget(const MaterialApp(home: MomentScreen()));
    await tester.pump();
    expect(find.byKey(const Key('moment-track')), findsNothing);
    await tester.tap(find.byKey(const Key('moment-music')));
    await tester.pump();
    expect(find.byKey(const Key('moment-track')), findsOneWidget);
    expect(find.text('Satie, Gymnopédie No. 1'), findsOneWidget);
    await tester.tap(find.byKey(const Key('moment-track')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('moment-track-goldberg')), findsOneWidget);
    expect(find.byKey(const Key('moment-track-bach')), findsOneWidget);
    await tester.tap(find.byKey(const Key('moment-track-veni')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Veni Sancte Spiritus (chant)'), findsOneWidget);
    expect(GentleMusic.current.id, 'veni');
    await tester.tap(find.byKey(const Key('moment-start')));
    await tester.pump(const Duration(seconds: 1));
    expect(GentleMusic.debugPlayed.last, 'assets/audio/veni_sancte_spiritus.m4a');
    expect(calls.where((MethodCall c) => c.method == 'play').last.arguments, <String, Object>{'asset': 'assets/audio/veni_sancte_spiritus.m4a'});
    await tester.tap(find.byKey(const Key('moment-stop')));
    await tester.pump();
    expect(calls.last.method, 'stop');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('switching music off hides the picker again', (WidgetTester tester) async {
    await tall(tester);
    Entitlement.instance.debugSet(complete: true);
    AppStorage.setFlag('moment_music', true);
    await tester.pumpWidget(const MaterialApp(home: MomentScreen()));
    await tester.pump();
    expect(find.byKey(const Key('moment-track')), findsOneWidget);
    await tester.tap(find.byKey(const Key('moment-music')));
    await tester.pump();
    expect(find.byKey(const Key('moment-track')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
