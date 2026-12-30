import 'dart:convert';
import 'dart:io';

import 'package:catholic_prayer/core/strings_126.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/watch_sync.dart';
import 'package:catholic_prayer/data/widget_sync.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 1.2.6: the home-screen widget prayer choice, and Apple Watch background
/// sync. The Swift sides are checked statically (untested on device).
void main() {
  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
    PrayerL10n.install(
      File('assets/data/prayers_l10n.json').readAsStringSync(),
    );
  });
  tearDownAll(PrayerRepository.resetInstalled);
  setUp(AppStorage.debugClearMemory);

  test('strings ship in all five languages with the same keys', () {
    final Set<String> en = strings126['en']!.keys.toSet();
    for (final String code in <String>['es', 'fr', 'pt', 'it']) {
      expect(strings126[code]!.keys.toSet(), en, reason: code);
      for (final String v in strings126[code]!.values) {
        expect(v.trim(), isNotEmpty);
      }
    }
    for (final String key in WidgetSync.choices.keys) {
      expect(en, contains('w_$key'));
    }
  });

  test('every widget choice opens a real prayer', () {
    for (final MapEntry<String, String> c in WidgetSync.choices.entries) {
      final p = WidgetSync.prayer(c.value);
      expect(p, isNotNull, reason: c.key);
      expect(p!.bookId, c.value);
    }
  });

  test('Automatic is the default and sends Morning and Evening', () {
    expect(WidgetSync.choice, WidgetSync.auto);
    final Map<String, Object?> p = WidgetSync.payload(complete: false);
    expect(p['mode'], 'auto');
    expect((p['morning'] as Map<String, Object?>)['id'], 'cpl-0077');
    expect((p['evening'] as Map<String, Object?>)['id'], 'cpl-0132');
    expect(p.containsKey('fixed'), isFalse);
    expect(jsonEncode(p).length, lessThan(120000));
  });

  test('a chosen free prayer shows in full on the large widget', () {
    final Map<String, Object?> p = WidgetSync.payload(
      complete: false,
      choiceKey: 'our-father',
    );
    expect(p['mode'], 'fixed');
    final Map<String, Object?> f = p['fixed']! as Map<String, Object?>;
    expect(f['id'], 'cpl-0007');
    expect(f['title'], S126.t('w_our-father'));
    expect(f['full'], isTrue);
    final String text = WidgetSync.prayer(
      'cpl-0007',
    )!.paragraphs.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    expect(f['large'], text);
    expect((f['opening']! as String).length, lessThanOrEqualTo(111));
  });

  test('a locked prayer shows only its opening; Complete shows it all', () {
    for (final String key in WidgetSync.choices.keys) {
      final Map<String, Object?> f =
          WidgetSync.payload(complete: false, choiceKey: key)['fixed']!
              as Map<String, Object?>;
      if (f['full'] != true) expect(f['large'], f['passage'], reason: key);
      final Map<String, Object?> c =
          WidgetSync.payload(complete: true, choiceKey: key)['fixed']!
              as Map<String, Object?>;
      expect(c['full'], isTrue, reason: key);
    }
  });

  test('the widget text follows the app language', () {
    UiCopy.debugSystemCode = 'es';
    addTearDown(() => UiCopy.debugSystemCode = null);
    expect(UiCopy.code, 'es');
    final Map<String, Object?> f =
        WidgetSync.payload(complete: true, choiceKey: 'hail-mary')['fixed']!
            as Map<String, Object?>;
    expect(f['title'], 'Ave María');
    expect(f['label'], 'Oración');
  });

  test('openings and passages cut cleanly', () {
    final String long = List<String>.filled(40, 'Lord, have mercy.').join(' ');
    expect(WidgetSync.opening(long).endsWith('…'), isTrue);
    expect(WidgetSync.passage(long).length, lessThanOrEqualTo(232));
    expect(WidgetSync.passage('Short prayer.'), 'Short prayer.');
  });

  testWidgets(
    'Settings has a quiet Home Screen widget row that saves the choice',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 8000);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();
      final Finder row = find.byKey(const Key('widget-prayer-row'));
      expect(row, findsOneWidget);
      expect(find.text(S126.t('widgetAutoShort')), findsOneWidget);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text(S126.t('widgetAuto')), findsOneWidget);
      await tester.tap(find.text(S126.t('w_st-michael')).last);
      await tester.pumpAndSettle();
      expect(WidgetSync.choice, 'st-michael');
      expect(find.text(S126.t('w_st-michael')), findsOneWidget);
    },
  );

  test('Swift: shared keychain group without an App Group or new bundle id', () {
    final String runner = File(
      'ios/Runner/Runner.entitlements',
    ).readAsStringSync();
    final String widget = File(
      'ios/PrayerLifeWidget/PrayerLifeWidget.entitlements',
    ).readAsStringSync();
    for (final String e in <String>[runner, widget]) {
      expect(
        e,
        contains(r'$(AppIdentifierPrefix)com.modernlife.catholicPrayer.shared'),
      );
      expect(e, isNot(contains('application-groups')));
    }
    // The app's own group stays first, so its default keychain group is unchanged.
    expect(
      runner.indexOf(
        r'$(AppIdentifierPrefix)com.modernlife.catholicPrayer</string>',
      ),
      lessThan(runner.indexOf('.shared')),
    );
    expect(
      File('ios/PrayerLifeWidget/Widget.xcconfig').readAsStringSync(),
      contains(
        'CODE_SIGN_ENTITLEMENTS = PrayerLifeWidget/PrayerLifeWidget.entitlements',
      ),
    );
    final Set<String> ids = RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);')
        .allMatches(
          File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(),
        )
        .map((RegExpMatch m) => m.group(1)!)
        .toSet();
    expect(ids, <String>{
      'com.modernlife.catholicPrayer',
      'com.modernlife.catholicPrayer.RunnerTests',
      'com.modernlife.catholicPrayer.watchkitapp',
      // 1.2.4: the watch face complications extension.
      'com.modernlife.catholicPrayer.watchkitapp.complications',
      'com.modernlife.catholicPrayer.widget',
      // 1.7.1: the free iMessage sticker pack.
      'com.modernlife.catholicPrayer.Stickers',
    });
    final String app = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    expect(app, contains('"prayerlife/widget"'));
    expect(app, contains('WidgetCenter.shared.reloadAllTimelines()'));
    expect(app, contains('S9T6GF59C6.com.modernlife.catholicPrayer.shared'));
    final String view = File(
      'ios/PrayerLifeWidget/PrayerLifeWidget.swift',
    ).readAsStringSync();
    expect(view, contains('S9T6GF59C6.com.modernlife.catholicPrayer.shared'));
    expect(view, contains('entry.large'));
  });

  test('Swift: watch sync activates at launch and works in the background', () {
    final String app = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    final int launch = app.indexOf('didFinishLaunchingWithOptions');
    final int engine = app.indexOf('func didInitializeImplicitFlutterEngine');
    final int activate = app.indexOf('WatchSyncHub.shared.activate()');
    expect(activate, greaterThan(launch));
    expect(activate, lessThan(engine));
    expect(app, contains('updateApplicationContext'));
    expect(app, contains('transferUserInfo'));
    expect(app, contains('didReceiveMessage'));
    expect(app, contains('sessionWatchStateDidChange'));
    final String watch = File(
      'ios/PrayerLifeWatch/WatchStore.swift',
    ).readAsStringSync();
    expect(watch, contains('didReceiveApplicationContext'));
    expect(watch, contains('didReceiveUserInfo'));
    expect(watch, contains('refreshIfNeeded'));
    expect(watch, contains('UserDefaults.standard.set'));
    expect(WatchSync.daysAhead, 14);
  });
}
