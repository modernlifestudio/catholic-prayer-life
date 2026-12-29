import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/data/candle_links.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/main.dart';
import 'package:catholic_prayer/screens/candles_tab_screen.dart';
import 'package:catholic_prayer/screens/main_shell.dart';
import 'package:catholic_prayer/screens/send_candle_screen.dart';

import 'helpers/h170.dart';

Future<void> pushCandleLink(WidgetTester tester, String location) async {
  final ByteData message = const JSONMethodCodec().encodeMethodCall(
    MethodCall('pushRouteInformation', <String, Object?>{
      'location': location,
      'state': null,
    }),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    message,
    (_) {},
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setup170();

  test('eight prayers round-trip with and without a first name', () {
    expect(CandleLinks.prayers, hasLength(8));
    expect(
      CandleLinks.prayers.map((CandlePrayer p) => p.id).toSet(),
      hasLength(8),
    );
    for (final CandlePrayer p in CandleLinks.prayers) {
      for (final String name in <String>[
        '',
        'Tom',
        'Renée',
        "D'Arcy",
        'Anne-Marie',
        'O’Connor',
        'محمد',
      ]) {
        final String link = CandleLinks.build(p, name);
        final Uri uri = Uri.parse(link);
        expect(uri.scheme, 'https');
        expect(uri.host, 'modernlife.studio');
        expect(uri.path, '/candle/');
        expect(link, matches(RegExp(r'^[A-Za-z0-9:/?._~%=-]+$')));
        expect(link.length, lessThan(CandleLinks.baseUrl.length + 260));
        final CandleGift? gift = CandleLinks.decode(uri);
        expect(gift, isNotNull, reason: link);
        expect(gift!.prayer.id, p.id);
        expect(gift.name, name);

        final CandleGift? app = CandleLinks.decode(
          Uri.parse(CandleLinks.appLink(gift)),
        );
        expect(app?.prayer.id, p.id);
        expect(app?.name, name);
      }
    }
    expect(
      CandleLinks.build(CandleLinks.prayers[0], '  Tom  '),
      'https://modernlife.studio/candle/?c=1.Tom',
    );
    expect(
      CandleLinks.build(CandleLinks.prayers[0]),
      'https://modernlife.studio/candle/?c=1',
    );
  });

  test('only a short single first name is accepted', () {
    for (final String name in <String>[
      'x' * 21,
      'Tom Smith',
      '<script>',
      '<img src=x onerror=alert(1)>',
      'https://example.com',
      'example.com',
      'tom@example.com',
      '123',
      '-Tom',
      'Tom-',
      "Tom''s",
      'Tom\nSmith',
      'Tom\u202e',
      'Tom\u200b',
      '😀',
      'fuck',
      'a\u0301\u0301\u0301',
    ]) {
      expect(CandleLinks.normaliseName(name), isNull, reason: name);
      expect(
        () => CandleLinks.build(CandleLinks.prayers.first, name),
        throwsArgumentError,
      );
      final Uri uri = Uri.parse(
        '${CandleLinks.baseUrl}?c=1.${Uri.encodeComponent(name)}',
      );
      expect(CandleLinks.decode(uri), isNull, reason: name);
    }
    expect(CandleLinks.normaliseName('x' * 20), 'x' * 20);
  });

  test('malformed and unexpected links do not produce a candle', () {
    for (final String suffix in <String>[
      '?c=0',
      '?c=9',
      '?c=',
      '?c=1.',
      '?c=01',
      '?c=1&c=2',
      '?c=1&message=hello',
      '?message=hello',
      '?c=1.%FF',
      '?c=1.%3Cscript%3E',
      '?c=1.Tom+Smith',
      '?c=1.%20Tom',
      '?c=1#extra',
      '?c=1.${'a' * 300}',
    ]) {
      final Uri uri = Uri.parse('${CandleLinks.baseUrl}$suffix');
      expect(CandleLinks.decode(uri), isNull, reason: suffix);
      expect(
        DeepLinks.parseUri(uri),
        const DeepLink(LinkKind.receivedCandle),
        reason: suffix,
      );
    }
  });

  test('candle routes preserve names and leave existing routes unchanged', () {
    const DeepLink expected = DeepLink(LinkKind.receivedCandle, '2.Tom');
    for (final String link in <String>[
      'https://modernlife.studio/candle/?c=2.Tom',
      'https://modernlife.studio/candle?c=2.Tom',
      'https://www.modernlife.studio/candle/?c=2.Tom',
      '/candle/?c=2.Tom',
      'catholicprayerlife://candle?c=2.Tom',
      'catholicprayerlife://candle/?c=2.Tom',
      'catholicprayerlife://open/candle?c=2.Tom',
      'https://modernlife.studio/open/candle/?c=2.Tom',
    ]) {
      expect(DeepLinks.parseRoute(link), expected, reason: link);
    }
    for (final String link in <String>[
      'https://example.com/candle/?c=2.Tom',
      'https://modernlife.studio.example.com/candle/?c=2.Tom',
      'https://user@modernlife.studio/candle/?c=2.Tom',
      'https://modernlife.studio:8443/candle/?c=2.Tom',
      'https://modernlife.studio/candle/extra?c=2.Tom',
      'ftp://modernlife.studio/candle/?c=2.Tom',
    ]) {
      expect(DeepLinks.parseRoute(link), isNull, reason: link);
    }
    expect(
      DeepLinks.parseRoute('catholicprayerlife://candles'),
      const DeepLink(LinkKind.candles),
    );
    expect(
      DeepLinks.parseRoute('https://modernlife.studio/candles'),
      const DeepLink(LinkKind.candles),
    );
    expect(
      DeepLinks.parseRoute('catholicprayerlife://need/grief'),
      const DeepLink(LinkKind.need, 'grief'),
    );
    expect(
      DeepLinks.parseRoute('https://modernlife.studio/prayer/cpl-0077'),
      const DeepLink(LinkKind.prayer, 'cpl-0077'),
    );
    expect(
      DeepLinks.parseRoute('https://modernlife.studio/catholic-prayer-life/'),
      isNull,
    );
    expect(
      DeepLinks.parseRoute('https://modernlife.studio/candle/'),
      const DeepLink(LinkKind.receivedCandle, '4'),
    );
  });

  test('web page contains the same prayers and safe store link', () {
    final String page = File('website/candle/index.html').readAsStringSync();
    for (final CandlePrayer p in CandleLinks.prayers) {
      expect(page, contains(p.label));
      expect(page, contains(p.text));
    }
    expect(page, contains('href="https://apps.apple.com/app/id6820480958"'));
    expect(page, contains('function escapeHtml'));
    expect(page, contains('Content-Security-Policy'));
  });

  testWidgets('sender chooses a prayer and shares it through the share sheet', (
    WidgetTester tester,
  ) async {
    Entitlement.instance.debugReset();
    Entitlement.instance.debugSet(complete: false);
    final List<String> shared = <String>[];
    Rect? origin;
    await show170(
      tester,
      SendCandleScreen(
        share: (String text, Rect? rect) async {
          shared.add(text);
          origin = rect;
        },
      ),
    );
    for (final CandlePrayer p in CandleLinks.prayers) {
      await tap170(tester, 'send-candle-prayer-${p.id}');
      expect(
        tester.widget<Text>(find.byKey(const Key('send-candle-preview'))).data,
        p.text,
      );
    }
    await tap170(tester, 'send-candle-prayer-2');
    await tester.enterText(find.byKey(const Key('send-candle-name')), 'Sophie');
    await tester.pump();
    await tap170(tester, 'send-candle-share');
    expect(shared, hasLength(1));
    expect(
      shared.single,
      endsWith('https://modernlife.studio/candle/?c=2.Sophie'),
    );
    expect(origin, isNotNull);

    await tester.enterText(find.byKey(const Key('send-candle-name')), '');
    await tester.pump();
    await tap170(tester, 'send-candle-share');
    expect(shared.last, endsWith('https://modernlife.studio/candle/?c=2'));
  });

  testWidgets('invalid name blocks sharing and share errors are reported', (
    WidgetTester tester,
  ) async {
    int calls = 0;
    await show170(
      tester,
      SendCandleScreen(
        share: (String text, Rect? rect) async {
          calls++;
          throw PlatformException(code: 'unavailable');
        },
      ),
      width: 320,
      scale: 2,
    );
    await tester.enterText(
      find.byKey(const Key('send-candle-name')),
      'buy something now',
    );
    await tester.pump();
    expect(
      find.text('Use a single first name of up to 20 letters.'),
      findsOneWidget,
    );
    final FilledButton b = tester.widget<FilledButton>(
      find.byKey(const Key('send-candle-share')),
    );
    expect(b.onPressed, isNull);
    expect(calls, 0);

    await tester.ensureVisible(find.byKey(const Key('send-candle-name')));
    await tester.enterText(find.byKey(const Key('send-candle-name')), 'Tom');
    await tester.pump();
    await tap170(tester, 'send-candle-share');
    expect(calls, 1);
    expect(
      find.text('The candle could not be shared. Please try again.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Candles tab opens Send a Candle', (WidgetTester tester) async {
    await show170(tester, const CandlesScreen(), settle: false);
    await tap170(tester, 'candles-send-a-candle', settle: false);
    expect(find.byType(SendCandleScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('warm links open the received candle', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CatholicPrayerApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await pushCandleLink(
      tester,
      'https://modernlife.studio/candle/?c=2.Ren%C3%A9e',
    );
    expect(find.text('Renée sent you a candle'), findsOneWidget);
    expect(find.text(CandleLinks.prayers[1].text), findsOneWidget);

    await pushCandleLink(tester, 'catholicprayerlife://candle/?c=3');
    expect(find.text('Someone sent you a candle'), findsOneWidget);
    expect(find.text(CandleLinks.prayers[2].text), findsOneWidget);

    await pushCandleLink(
      tester,
      'https://modernlife.studio/candle/?c=1.%3Cscript%3E',
    );
    expect(find.text('This candle link could not be read'), findsOneWidget);
    expect(find.textContaining('<script>'), findsNothing);

    await tap170(tester, 'received-candle-send', settle: false);
    expect(find.byType(SendCandleScreen), findsOneWidget);

    await pushCandleLink(tester, 'catholicprayerlife://candles');
    expect(find.byType(SendCandleScreen), findsNothing);
    expect(find.byType(MainShell), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('cold link opens the received candle', (
    WidgetTester tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        'https://modernlife.studio/candle/?c=5.Tom';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(const CatholicPrayerApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Tom sent you a candle'), findsOneWidget);
    expect(find.text(CandleLinks.prayers[4].text), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
