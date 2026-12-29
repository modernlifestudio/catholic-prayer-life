import 'dart:io';

import 'package:catholic_prayer/core/strings_130.dart';
import 'package:catholic_prayer/screens/candles_tab_screen.dart';
import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/strings_125.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/church_calendar.dart';
import 'package:catholic_prayer/data/content_l10n.dart';
import 'package:catholic_prayer/data/devotions.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/models/intention.dart';
import 'package:catholic_prayer/screens/candle_sanctuary_screen.dart';
import 'package:catholic_prayer/screens/today_screen.dart';
import 'package:catholic_prayer/widgets/candle_sanctuary_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const List<String> _langs = <String>['en', 'es', 'fr', 'pt', 'it'];
final DateTime _day = DateTime(2026, 12, 28, 9);
final RegExp _aiWords = RegExp(
  r'\b(AI|A\.I\.|artificial intelligence|intelligence artificielle|inteligencia artificial|intelligenza artificiale|inteligência artificial|chatbot|GPT)\b',
);
final RegExp _guiltWords = RegExp(
  r'streak|missed|don.t forget|hurry|last chance|in a row',
  caseSensitive: false,
);

/// Candle sanctuary hero at the top of the Candles tab (1.3.0).
void main() {
  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
    Devotions.install(File('assets/data/devotions.json').readAsStringSync());
    ContentL10n.install(
      File('assets/data/content_l10n.json').readAsStringSync(),
    );
    ChurchCalendar.install(
      File('assets/data/liturgical_calendar.json').readAsStringSync(),
    );
  });
  tearDownAll(PrayerRepository.resetInstalled);
  setUp(() {
    AppStorage.debugClearMemory();
    ChurchCalendar.setRegion('general');
    debugResetWelcomeBack();
  });
  tearDown(() => UiCopy.debugSystemCode = null);

  Future<void> pumpToday(
    WidgetTester tester, {
    IntentionsController? store,
  }) async {
    tester.view.physicalSize = const Size(1200, 24000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    Widget home = CandlesScreen(now: _day);
    if (store != null) {
      home = IntentionsScope(controller: store, child: home);
    }
    await tester.pumpWidget(MaterialApp(home: home));
    await tester.pump();
  }

  test(
    'hero copy exists, is translated, and stays reverent in all 5 languages',
    () {
      for (final String l in _langs) {
        for (final String k in <String>[
          'sanctuaryHeroInvite',
          'sanctuaryHeroOpen',
        ]) {
          final String? v = strings125[l]![k];
          expect(v, isNotNull, reason: '$l $k');
          expect(v!.trim(), isNotEmpty, reason: '$l $k');
          expect(_aiWords.hasMatch(v), isFalse, reason: v);
          expect(_guiltWords.hasMatch(v), isFalse, reason: v);
          if (l != 'en') {
            expect(
              v,
              isNot(strings125['en']![k]),
              reason: '$l $k leaks English',
            );
          }
        }
      }
    },
  );

  test(
    'intentionLitToday picks the latest intention candle lit today only',
    () {
      final List<Intention> items = <Intention>[
        Intention(name: 'Mum', lastLitAt: DateTime(2026, 12, 28, 7)),
        Intention(name: 'Dad', lastLitAt: DateTime(2026, 12, 28, 8, 30)),
        Intention(name: 'Gran', lastLitAt: DateTime(2026, 12, 27, 22)),
        const Intention(name: 'Parish'),
      ];
      expect(intentionLitToday(items, _day), 'Dad');
      expect(intentionLitToday(items, DateTime(2026, 12, 29, 9)), isNull);
      expect(intentionLitToday(const <Intention>[], _day), isNull);
    },
  );

  for (final String lang in _langs) {
    testWidgets(
      '[$lang] unlit: hero is the first thing in Candles and opens the sanctuary',
      (WidgetTester tester) async {
        UiCopy.debugSystemCode = lang;
        await pumpToday(tester);

        final Finder hero = find.byKey(const Key('today-sanctuary'));
        expect(hero, findsOneWidget);
        expect(find.byKey(const Key('today-sanctuary-unlit')), findsOneWidget);
        expect(
          find.byKey(const Key('today-sanctuary-flame-unlit')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('today-sanctuary-lit')), findsNothing);
        expect(find.text(S125.t('sanctuaryHeroInvite')), findsOneWidget);
        expect(find.byKey(const Key('today-sanctuary-action')), findsOneWidget);
        expect(find.text(S125.t('sanctuaryLight')), findsNothing);

        // Below the Candles title and above the intentions.
        final double heroY = tester.getTopLeft(hero).dy;
        final double needsY = tester
            .getTopLeft(find.byKey(const Key('today-intentions')))
            .dy;
        final double greetingY = tester
            .getTopLeft(find.text(S130.t('tabCandles')))
            .dy;
        expect(heroY, greaterThan(greetingY));
        expect(heroY, lessThan(needsY));

        await tester.tap(find.byKey(const Key('today-sanctuary-hero')));
        await tester.pumpAndSettle();
        expect(find.byType(CandleSanctuaryScreen), findsOneWidget);
      },
    );

    testWidgets(
      '[$lang] lit today: hero shows the burning candle and the way back',
      (WidgetTester tester) async {
        UiCopy.debugSystemCode = lang;
        SpiritualDays.record(_day);
        await pumpToday(tester);

        expect(find.byKey(const Key('today-sanctuary')), findsOneWidget);
        expect(find.byKey(const Key('today-sanctuary-lit')), findsOneWidget);
        expect(
          find.byKey(const Key('today-sanctuary-flame-lit')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('today-sanctuary-unlit')), findsNothing);
        expect(find.text(S125.t('sanctuaryLit')), findsOneWidget);
        expect(find.text(S125.t('sanctuaryHeroOpen')), findsOneWidget);
        expect(
          find.byKey(const Key('today-sanctuary-intention')),
          findsNothing,
        );

        await tester.tap(find.byKey(const Key('today-sanctuary-hero')));
        await tester.pumpAndSettle();
        expect(find.byType(CandleSanctuaryScreen), findsOneWidget);
      },
    );
  }

  testWidgets('lit today for a named intention: the hero names it', (
    WidgetTester tester,
  ) async {
    SpiritualDays.record(_day);
    final IntentionsController store = IntentionsController(
      initial: <Intention>[
        Intention(
          name: 'Mum',
          litCount: 1,
          lastLitAt: DateTime(2026, 12, 28, 8),
        ),
        Intention(
          name: 'Gran',
          litCount: 1,
          lastLitAt: DateTime(2026, 12, 20, 8),
        ),
      ],
    );
    await pumpToday(tester, store: store);
    expect(find.byKey(const Key('today-sanctuary-intention')), findsOneWidget);
    expect(find.text(AppStrings.candleLitFor('Mum')), findsOneWidget);
  });

  testWidgets('a candle lit yesterday no longer counts as lit today', (
    WidgetTester tester,
  ) async {
    SpiritualDays.record(DateTime(2026, 12, 27, 20));
    await pumpToday(tester);
    expect(find.byKey(const Key('today-sanctuary-unlit')), findsOneWidget);
    expect(find.byKey(const Key('today-sanctuary-lit')), findsNothing);
  });

  testWidgets('lighting today in the sanctuary updates the hero on return', (
    WidgetTester tester,
  ) async {
    await pumpToday(tester);
    expect(find.byKey(const Key('today-sanctuary-unlit')), findsOneWidget);
    await tester.tap(find.byKey(const Key('today-sanctuary-hero')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sanctuary-light')));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('today-sanctuary-lit')), findsOneWidget);
    expect(find.byKey(const Key('today-sanctuary-unlit')), findsNothing);
  });

  testWidgets('hero copy shows no digits, streaks or guilt', (
    WidgetTester tester,
  ) async {
    SpiritualDays.record(_day);
    await pumpToday(tester);
    final Finder texts = find.descendant(
      of: find.byKey(const Key('today-sanctuary')),
      matching: find.byType(Text),
    );
    for (final Text t in tester.widgetList<Text>(texts)) {
      final String s = t.data ?? '';
      expect(RegExp(r'\d').hasMatch(s), isFalse, reason: s);
      expect(_guiltWords.hasMatch(s), isFalse, reason: s);
    }
  });
}
