import 'package:catholic_prayer/core/strings_125.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/screens/candle_sanctuary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const List<String> _langs = <String>['en', 'es', 'fr', 'pt', 'it'];
final RegExp _guiltWords = RegExp(r'streak|missed|don.t forget|hurry|last chance|in a row', caseSensitive: false);

/// Records [n] distinct prayed days, all well before the test's "today".
void _recordDays(int n) {
  for (int i = 0; i < n; i++) {
    SpiritualDays.record(DateTime(2025, 1, 1).add(Duration(days: i)));
  }
}

List<SanctuaryPainter> _painters(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byWidgetPredicate((Widget w) => w is CustomPaint && w.painter is SanctuaryPainter))
    .map((CustomPaint c) => c.painter! as SanctuaryPainter)
    .toList();

void main() {
  setUp(AppStorage.debugClearMemory);

  test('bay arithmetic: 42 per bay, every lit day kept', () {
    expect(CandleSanctuaryScreen.candlesPerBay, 42);
    expect(CandleSanctuaryScreen.maxCandles, 42);
    expect(SpiritualDays.keep, greaterThanOrEqualTo(400));
    const Map<int, int> expected = <int, int>{0: 1, 1: 1, 42: 1, 43: 2, 84: 2, 85: 3, 200: 5, 400: 10};
    expected.forEach((int days, int bays) => expect(CandleSanctuaryScreen.bayCount(days), bays, reason: '$days days'));
    for (int days = 0; days <= 400; days++) {
      final int bays = CandleSanctuaryScreen.bayCount(days);
      int total = 0;
      for (int b = 0; b < bays; b++) {
        final int lit = CandleSanctuaryScreen.lightsInBay(days, b);
        expect(lit, inInclusiveRange(0, 42));
        if (b < bays - 1) expect(lit, 42);
        total += lit;
      }
      expect(total, days, reason: '$days days');
    }
  });

  const Map<int, int> cases = <int, int>{0: 1, 1: 1, 42: 1, 43: 2, 85: 3, 200: 5};
  for (final String lang in _langs) {
    for (final MapEntry<int, int> c in cases.entries) {
      testWidgets('[$lang] DAYS lit days render BAYS scrollable bay(s)'.replaceFirst('DAYS', c.key.toString()).replaceFirst('BAYS', c.value.toString()), (WidgetTester tester) async {
        UiCopy.debugSystemCode = lang;
        tester.view.physicalSize = const Size(1170, 2532);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        _recordDays(c.key);
        expect(SpiritualDays.load().length, c.key);

        await tester.pumpWidget(MaterialApp(home: CandleSanctuaryScreen(now: DateTime(2026, 12, 12, 9))));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final PageView pv = tester.widget<PageView>(find.byKey(const Key('sanctuary-bays')));
        expect(pv.childrenDelegate.estimatedChildCount, c.value);

        if (c.value == 1) {
          expect(find.byKey(const Key('sanctuary-bay-dots')), findsNothing);
        } else {
          final Finder dots = find.descendant(
            of: find.byKey(const Key('sanctuary-bay-dots')),
            matching: find.byType(AnimatedContainer),
          );
          expect(dots, findsNWidgets(c.value));
        }

        // Opens on the newest bay.
        final int newest = c.value - 1;
        final List<SanctuaryPainter> shown = _painters(tester);
        expect(shown, isNotEmpty);
        expect(shown.first.lights, CandleSanctuaryScreen.lightsInBay(c.key, newest));

        // Swipe back through every bay; each shows exactly its share, and the
        // lights across all bays add up to every kept day.
        int total = shown.first.lights;
        for (int b = newest - 1; b >= 0; b--) {
          await tester.fling(find.byKey(const Key('sanctuary-bays')), const Offset(400, 0), 1200);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final SanctuaryPainter p = _painters(tester).first;
          expect(p.lights, CandleSanctuaryScreen.lightsInBay(c.key, b), reason: 'bay $b');
          total += p.lights;
        }
        expect(total, c.key);
        // Cannot scroll past the first bay.
        await tester.fling(find.byKey(const Key('sanctuary-bays')), const Offset(400, 0), 1200);
        await tester.pumpAndSettle();
        expect(_painters(tester).first.lights, CandleSanctuaryScreen.lightsInBay(c.key, 0));

        for (final Text w in tester.widgetList<Text>(find.byType(Text))) {
          final String s = w.data ?? '';
          expect(RegExp(r'\d').hasMatch(s), isFalse, reason: s);
          expect(_guiltWords.hasMatch(s), isFalse, reason: s);
        }
        expect(find.text(S125.t('sanctuaryLine')), findsOneWidget);
      });
    }
  }

  testWidgets('lighting day 43 opens and glides to a second bay', (WidgetTester tester) async {
    _recordDays(42);
    await tester.pumpWidget(MaterialApp(home: CandleSanctuaryScreen(now: DateTime(2026, 12, 12, 9))));
    await tester.pumpAndSettle();
    expect(tester.widget<PageView>(find.byKey(const Key('sanctuary-bays'))).childrenDelegate.estimatedChildCount, 1);
    await tester.tap(find.byKey(const Key('sanctuary-light')));
    await tester.pumpAndSettle();
    expect(SpiritualDays.load().length, 43);
    expect(tester.widget<PageView>(find.byKey(const Key('sanctuary-bays'))).childrenDelegate.estimatedChildCount, 2);
    expect(_painters(tester).first.lights, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('small screen: 200 days, no overflow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(640, 1136);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    _recordDays(200);
    await tester.pumpWidget(MaterialApp(home: CandleSanctuaryScreen(now: DateTime(2026, 12, 12, 9))));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.widget<PageView>(find.byKey(const Key('sanctuary-bays'))).childrenDelegate.estimatedChildCount, 5);
  });
}
