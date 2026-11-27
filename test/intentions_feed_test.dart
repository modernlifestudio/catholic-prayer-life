import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/church_calendar.dart';
import 'package:catholic_prayer/data/intentions_feed.dart';
import 'package:catholic_prayer/v12/church_today_screen.dart';
import 'package:catholic_prayer/v12/extras.dart';

const List<String> _langs = <String>['en', 'es', 'fr', 'pt', 'it'];
const String _src = 'https://www.popesprayer.va/the-popes-prayer-intentions-for-2028/';

Map<String, Object?> _month(String key, {String prefix = 'Feed'}) => <String, Object?>{
      'month': key,
      for (final String c in _langs)
        c: <String, String>{
          'title': '$prefix $c $key',
          'summary': 'Summary $c $key.',
          'source': _src,
        },
    };

String _feed(List<Map<String, Object?>> months) => jsonEncode(<String, Object?>{
      'schema': 'prayerlife.intentions',
      'version': 1,
      'source': 'https://www.popesprayer.va/',
      'months': months,
    });

Future<void> _readyStore({bool onboarded = true}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  await AppStorage.init();
  if (onboarded) AppStorage.setOnboardSeen();
}

void main() {
  setUp(() {
    AppStorage.debugClearMemory();
    IntentionsFeed.debugReset();
    UiCopy.debugSystemCode = 'en';
  });

  tearDown(() {
    IntentionsFeed.debugReset();
    UiCopy.debugSystemCode = null;
  });

  group('schema', () {
    test('a valid feed is accepted, in every language', () {
      final String raw = _feed(<Map<String, Object?>>[_month('2028-01'), _month('2028-02')]);
      expect(IntentionsFeed.install(raw), isTrue);
      expect(IntentionsFeed.monthCount, 2);
      expect(IntentionsFeed.entry(2028, 1, 'en')!.title, 'Feed en 2028-01');
      expect(IntentionsFeed.entry(2028, 2, 'pt')!.summary, 'Summary pt 2028-02.');
      expect(IntentionsFeed.entry(2028, 2, 'de')!.title, 'Feed en 2028-02');
      expect(IntentionsFeed.entry(2028, 3, 'en'), isNull);
    });

    test('malformed feeds are ignored as a whole', () {
      final Map<String, Object?> noIt = _month('2028-01')..remove('it');
      final Map<String, Object?> httpSrc = _month('2028-01');
      (httpSrc['fr']! as Map<String, String>)['source'] =
          'http://www.popesprayer.va/x';
      final Map<String, Object?> otherHost = _month('2028-01');
      (otherHost['es']! as Map<String, String>)['source'] = 'https://example.com/x';
      final Map<String, Object?> blank = _month('2028-01');
      (blank['en']! as Map<String, String>)['title'] = '  ';
      final Map<String, Object?> long = _month('2028-01');
      (long['en']! as Map<String, String>)['summary'] = 'x' * 1000;
      final List<String> bad = <String>[
        '',
        'not json',
        '[]',
        '{"schema":"prayerlife.intentions","version":2,"months":[]}',
        '{"schema":"other","version":1,"months":[]}',
        '{"schema":"prayerlife.intentions","version":1,"months":{}}',
        '{"schema":"prayerlife.intentions","version":1}',
        _feed(<Map<String, Object?>>[noIt]),
        _feed(<Map<String, Object?>>[httpSrc]),
        _feed(<Map<String, Object?>>[otherHost]),
        _feed(<Map<String, Object?>>[blank]),
        _feed(<Map<String, Object?>>[long]),
        _feed(<Map<String, Object?>>[_month('2028-13')]),
        _feed(<Map<String, Object?>>[_month('28-01')]),
        _feed(<Map<String, Object?>>[_month('2028-01'), _month('2028-01')]),
        // One good month does not rescue a bad one.
        _feed(<Map<String, Object?>>[_month('2028-01'), noIt]),
      ];
      for (final String raw in bad) {
        expect(IntentionsFeed.parse(raw), isNull, reason: raw.length > 80 ? raw.substring(0, 80) : raw);
        expect(IntentionsFeed.install(raw), isFalse);
      }
      expect(IntentionsFeed.monthCount, 0);
    });

    test('an oversized feed is ignored', () {
      final String pad = 'x' * (IntentionsFeed.maxBytes + 1);
      final String raw = jsonEncode(<String, Object?>{
        'schema': 'prayerlife.intentions',
        'version': 1,
        'pad': pad,
        'months': <Object>[_month('2028-01')],
      });
      expect(IntentionsFeed.parse(raw), isNull);
      final List<Map<String, Object?>> many = <Map<String, Object?>>[
        for (int i = 0; i < IntentionsFeed.maxMonths + 1; i++)
          _month('${2030 + i ~/ 12}-${(i % 12 + 1).toString().padLeft(2, '0')}'),
      ];
      expect(IntentionsFeed.parse(_feed(many)), isNull);
    });

    test('only HTTPS links to the Holy See are allowed as sources', () {
      expect(IntentionsFeed.isAllowedSource('https://www.popesprayer.va/x'), isTrue);
      expect(IntentionsFeed.isAllowedSource('https://www.vaticannews.va/en/x.html'), isTrue);
      expect(IntentionsFeed.isAllowedSource('http://www.popesprayer.va/x'), isFalse);
      expect(IntentionsFeed.isAllowedSource('https://popesprayer.va.evil.com/x'), isFalse);
      expect(IntentionsFeed.isAllowedSource('https://user@www.popesprayer.va/x'), isFalse);
      expect(IntentionsFeed.isAllowedSource('javascript:alert(1)'), isFalse);
      expect(IntentionsFeed.url, startsWith('https://modernlife.studio/'));
    });

    test('the downloader refuses plain HTTP', () async {
      expect(await IntentionsFeed.download(Uri.parse('http://modernlife.studio/prayerlife/intentions.json')), isNull);
    });
  });

  group('merge with the bundled intentions', () {
    test('the feed adds a month the app did not ship with, in the UI language', () {
      expect(PopeIntention.forMonth(DateTime(2028, 1)), isNull);
      IntentionsFeed.install(_feed(<Map<String, Object?>>[_month('2028-01')]));
      expect(PopeIntention.forMonth(DateTime(2028, 1))!.title, 'Feed en 2028-01');
      UiCopy.debugSystemCode = 'it';
      expect(PopeIntention.forMonth(DateTime(2028, 1))!.title, 'Feed it 2028-01');
    });

    test('bundled months stay as the fallback when the feed lacks them', () {
      IntentionsFeed.install(_feed(<Map<String, Object?>>[_month('2028-01')]));
      expect(PopeIntention.forMonth(DateTime(2027, 6))!.title, 'For the good use of artificial intelligence');
      UiCopy.debugSystemCode = 'es';
      expect(PopeIntention.forMonth(DateTime(2026, 11))!.title, 'Por el buen uso de la riqueza');
    });

    test('a month in neither shows nothing', () {
      IntentionsFeed.install(_feed(<Map<String, Object?>>[_month('2028-01')]));
      expect(PopeIntention.forMonth(DateTime(2028, 2)), isNull);
    });

    testWidgets('month missing: no intention card; a feed month: the card', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 2600);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      ChurchCalendar.setRegion('general');
      IntentionsFeed.install(_feed(<Map<String, Object?>>[_month('2028-01')]));
      await tester.pumpWidget(MaterialApp(home: ChurchTodayScreen(now: DateTime(2028, 3, 5, 9))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('pope-intention')), findsNothing);
      await tester.pumpWidget(MaterialApp(home: ChurchTodayScreen(now: DateTime(2028, 1, 5, 9))));
      await tester.pumpAndSettle();
      expect(find.text('Feed en 2028-01'), findsOneWidget);
    });
  });

  group('download, cache and once a day', () {
    final DateTime morning = DateTime(2026, 12, 2, 9);

    test('never under the test binding, the screenshot path, or before onboarding', () {
      expect(
        IntentionsFeed.shouldCheck(now: morning, lastChecked: null, onboardFinished: true, screenshotPath: false, underTest: false),
        isTrue,
      );
      expect(
        IntentionsFeed.shouldCheck(now: morning, lastChecked: null, onboardFinished: false, screenshotPath: false, underTest: false),
        isFalse,
      );
      expect(
        IntentionsFeed.shouldCheck(now: morning, lastChecked: null, onboardFinished: true, screenshotPath: true, underTest: false),
        isFalse,
      );
      expect(
        IntentionsFeed.shouldCheck(now: morning, lastChecked: null, onboardFinished: true, screenshotPath: false, underTest: true),
        isFalse,
      );
      expect(
        IntentionsFeed.shouldCheck(now: DateTime(2026, 12, 2, 23), lastChecked: morning, onboardFinished: true, screenshotPath: false, underTest: false),
        isFalse,
      );
      expect(
        IntentionsFeed.shouldCheck(now: DateTime(2026, 12, 3, 0, 5), lastChecked: morning, onboardFinished: true, screenshotPath: false, underTest: false),
        isTrue,
      );
    });

    testWidgets('no download under the test binding unless forced', (WidgetTester tester) async {
      await _readyStore();
      int calls = 0;
      IntentionsFeed.debugFetch = (Uri uri) async {
        calls++;
        return _feed(<Map<String, Object?>>[_month('2028-01')]);
      };
      expect(await IntentionsFeed.maybeRefresh(now: morning), isFalse);
      expect(calls, 0);
    });

    test('no download before onboarding', () async {
      await _readyStore(onboarded: false);
      IntentionsFeed.debugForce = true;
      int calls = 0;
      IntentionsFeed.debugFetch = (Uri uri) async {
        calls++;
        return null;
      };
      expect(await IntentionsFeed.maybeRefresh(now: morning), isFalse);
      expect(calls, 0);
    });

    test('valid download: installed, cached, reloaded at launch, once a day', () async {
      await _readyStore();
      IntentionsFeed.debugForce = true;
      final List<Uri> asked = <Uri>[];
      final String raw = _feed(<Map<String, Object?>>[_month('2028-01')]);
      IntentionsFeed.debugFetch = (Uri uri) async {
        asked.add(uri);
        return raw;
      };
      expect(await IntentionsFeed.maybeRefresh(now: morning), isTrue);
      expect(asked.single.toString(), IntentionsFeed.url);
      expect(asked.single.hasQuery, isFalse);
      expect(PopeIntention.forMonth(DateTime(2028, 1))!.title, 'Feed en 2028-01');
      // Same day: no second download.
      expect(await IntentionsFeed.maybeRefresh(now: morning.add(const Duration(hours: 5))), isFalse);
      expect(asked, hasLength(1));
      // A fresh launch reads the device cache, offline.
      IntentionsFeed.debugReset();
      expect(PopeIntention.forMonth(DateTime(2028, 1)), isNull);
      IntentionsFeed.loadCached();
      expect(PopeIntention.forMonth(DateTime(2028, 1))!.title, 'Feed en 2028-01');
    });

    test('offline, malformed or slow: nothing changes and nothing throws', () async {
      await _readyStore();
      IntentionsFeed.debugForce = true;
      final String good = _feed(<Map<String, Object?>>[_month('2028-01')]);
      IntentionsFeed.debugFetch = (Uri uri) async => good;
      expect(await IntentionsFeed.maybeRefresh(now: DateTime(2026, 12, 1, 9)), isTrue);

      // Offline (the downloader returns null, or throws).
      IntentionsFeed.debugFetch = (Uri uri) async => null;
      expect(await IntentionsFeed.maybeRefresh(now: DateTime(2026, 12, 2, 9)), isFalse);
      IntentionsFeed.debugFetch = (Uri uri) async => throw const SocketException('offline');
      expect(await IntentionsFeed.maybeRefresh(now: DateTime(2026, 12, 3, 9)), isFalse);
      // Malformed.
      IntentionsFeed.debugFetch = (Uri uri) async => '{"schema":';
      expect(await IntentionsFeed.maybeRefresh(now: DateTime(2026, 12, 4, 9)), isFalse);
      // Slow: gives up after the timeout.
      IntentionsFeed.debugTimeout = const Duration(milliseconds: 50);
      IntentionsFeed.debugFetch = (Uri uri) => Completer<String?>().future;
      expect(await IntentionsFeed.maybeRefresh(now: DateTime(2026, 12, 5, 9)), isFalse);

      // The last good feed is still in use and still cached.
      expect(PopeIntention.forMonth(DateTime(2028, 1))!.title, 'Feed en 2028-01');
      IntentionsFeed.debugReset();
      IntentionsFeed.loadCached();
      expect(PopeIntention.forMonth(DateTime(2028, 1))!.title, 'Feed en 2028-01');
    });

    test('a corrupted cache is ignored at launch', () async {
      await _readyStore();
      AppStorage.setStr('intentions_feed_json', '{broken');
      IntentionsFeed.loadCached();
      expect(IntentionsFeed.monthCount, 0);
      expect(PopeIntention.forMonth(DateTime(2027, 6)), isNotNull);
    });
  });

  group('the published feed file', () {
    test('tool/intentions/intentions.json passes the parser and matches the bundled text', () {
      final String raw = File('tool/intentions/intentions.json').readAsStringSync();
      final Map<String, Map<String, FeedIntention>> months = IntentionsFeed.parse(raw)!;
      expect(months.keys.first, '2026-11');
      expect(months.keys, contains('2027-12'));
      for (final MapEntry<String, Map<String, FeedIntention>> m in months.entries) {
        final int y = int.parse(m.key.substring(0, 4));
        final int mo = int.parse(m.key.substring(5));
        expect(m.value['en']!.title, PopeIntention.debugBundled[y]![mo]![0], reason: m.key);
        for (final String c in <String>['es', 'fr', 'pt', 'it']) {
          expect(m.value[c]!.title, PopeIntention.debugL10n[c]![y]![mo]![0], reason: '$c ${m.key}');
          expect(m.value[c]!.summary, PopeIntention.debugL10n[c]![y]![mo]![1], reason: '$c ${m.key}');
        }
        for (final String c in _langs) {
          expect(m.value[c]!.source, startsWith('https://www.popesprayer.va/'));
        }
      }
    });

    test('a downloaded copy (INTENTIONS_FEED_FILE) passes the parser', () {
      final String? path = Platform.environment['INTENTIONS_FEED_FILE'];
      if (path == null) return;
      final Map<String, Map<String, FeedIntention>>? months =
          IntentionsFeed.parse(File(path).readAsStringSync());
      expect(months, isNotNull);
      expect(months!.length, greaterThanOrEqualTo(13));
    });
  });

  test('the privacy policy names the download in every language', () {
    for (final String code in _langs) {
      UiCopy.debugSystemCode = code;
      final String t = AppStrings.thirdPartyText;
      expect(t, contains('modernlife.studio'), reason: code);
      expect(t, contains('intentions.json'), reason: code);
      expect(t, contains('IP'), reason: code);
      expect(t, contains('App Store'), reason: code);
      if (code != 'en') {
        expect(t, isNot(contains('The App does not')), reason: code);
      }
    }
  });
}
