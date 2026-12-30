import 'dart:io';

import 'package:catholic_prayer/core/app_colors.dart';
import 'package:catholic_prayer/core/day_clock.dart';
import 'package:catholic_prayer/core/liturgical_theme.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/church_calendar.dart';
import 'package:catholic_prayer/data/prayer_chain.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/screens/church_calendar_screen.dart';
import 'package:catholic_prayer/screens/today_screen.dart';
import 'package:catholic_prayer/widgets/liturgical_look.dart';
import 'package:catholic_prayer/widgets/season_ribbon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final DateTime christmas = DateTime(2026, 12, 30, 9, 30);

Finder key(String k) => find.byKey(Key(k));

Future<void> show(
  WidgetTester tester,
  DateTime now, {
  Size size = const Size(430, 932),
  double scale = 1,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: TodayScreen(key: UniqueKey(), now: now),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
    ChurchCalendar.install(
      File('assets/data/liturgical_calendar.json').readAsStringSync(),
    );
  });

  setUp(() async {
    AppStorage.debugClearMemory();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    ChurchCalendar.setRegion('general');
    UiCopy.debugSystemCode = 'en';
    DayClock.instance.clock = () => christmas;
    debugResetWelcomeBack();
  });

  tearDown(() {
    UiCopy.debugSystemCode = null;
    AppColors.dark = false;
    DayClock.instance.clock = DateTime.now;
    debugResetWelcomeBack();
  });

  final List<(DateTime, String)> seasons = <(DateTime, String)>[
    (DateTime(2026, 12, 2, 9, 30), 'Advent'),
    (christmas, 'Christmas'),
    (DateTime(2027, 2, 24, 9, 30), 'Lent'),
    (DateTime(2027, 4, 7, 9, 30), 'Easter'),
    (DateTime(2027, 7, 14, 9, 30), 'Ordinary Time'),
  ];

  for (final bool dark in <bool>[false, true]) {
    for (final (DateTime date, String name) in seasons) {
      testWidgets(
        'home follows the season: $name, dark: $dark',
        (WidgetTester tester) async {
          AppColors.dark = dark;
          await show(tester, date);
          final LiturgicalPalette p = LiturgicalTheme.paletteFor(
            date,
            dark: dark,
          );
          final Scaffold scaffold = tester.widget<Scaffold>(
            find
                .descendant(
                  of: find.byType(TodayScreen),
                  matching: find.byType(Scaffold),
                )
                .first,
          );
          expect(scaffold.backgroundColor, p.background);
          expect(
            find.descendant(of: key('today-date'), matching: find.text(name)),
            findsWidgets,
          );
          final Ink ink = tester.widget<Ink>(
            find.descendant(
              of: key('today-focus-card'),
              matching: find.byType(Ink),
            ),
          );
          expect(
            ((ink.decoration! as BoxDecoration).gradient! as LinearGradient)
                .colors,
            <Color>[p.heroStart, p.heroEnd],
          );
          expect(find.byType(SeasonRibbon), findsNothing);
          expect(find.textContaining('Design preview'), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('home cards appear in the chosen order', (
    WidgetTester tester,
  ) async {
    SpiritualDays.record(DateTime(2026, 12, 29));
    await show(tester, christmas, size: const Size(430, 1800));
    final List<String> order = <String>[
      'today-date',
      'today-focus-card',
      'today-calendar-card',
      'prayer-chain-slot',
      'today-saintle',
      'today-tomorrow',
    ];
    final List<double> ys = <double>[
      for (final String k in order) tester.getTopLeft(key(k)).dy,
    ];
    for (int i = 1; i < ys.length; i++) {
      expect(ys[i], greaterThan(ys[i - 1]), reason: order[i]);
    }
    expect(
      find.text('Sixth Day within the Octave of the Nativity of the Lord'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: key('today-calendar-card'),
        matching: find.text('Open calendar'),
      ),
      findsOneWidget,
    );
  });

  for (final String target in <String>['today-calendar-card', 'today-date']) {
    testWidgets('$target opens the Catholic calendar', (
      WidgetTester tester,
    ) async {
      await show(tester, christmas);
      await tester.ensureVisible(key(target));
      await tester.tap(key(target));
      await tester.pumpAndSettle();
      expect(find.byType(ChurchCalendarScreen), findsOneWidget);
    });
  }

  testWidgets('prayer card keeps the prayed state', (
    WidgetTester tester,
  ) async {
    await show(tester, christmas);
    expect(key('today-focus-done'), findsNothing);
    SpiritualDays.record(christmas);
    await show(tester, christmas);
    expect(key('today-focus-done'), findsOneWidget);
    expect(tester.widget<LookButton>(key('today-focus-pray')).quiet, isTrue);
  });

  testWidgets('first steps can be dismissed', (WidgetTester tester) async {
    FirstSteps.start(christmas);
    await show(tester, christmas);
    expect(key('first-steps-hint'), findsOneWidget);
    await tester.ensureVisible(key('first-steps-dismiss'));
    await tester.tap(key('first-steps-dismiss'));
    await tester.pump();
    expect(key('first-steps-hint'), findsNothing);
  });

  testWidgets('welcome back is still shown after time away', (
    WidgetTester tester,
  ) async {
    AppStorage.setLastOpen(DateTime(2026, 12, 20));
    await show(tester, christmas, size: const Size(430, 1600));
    expect(key('welcome-back'), findsOneWidget);
  });

  testWidgets('hidden prayer chain stays hidden', (WidgetTester tester) async {
    PrayerChain.setShown(false);
    await show(tester, christmas);
    expect(key('prayer-chain-slot'), findsNothing);
  });

  for (final String lang in <String>['en', 'es', 'fr', 'pt', 'it']) {
    testWidgets('home fits a narrow phone with large text: $lang', (
      WidgetTester tester,
    ) async {
      UiCopy.debugSystemCode = lang;
      await show(tester, christmas, size: const Size(320, 700), scale: 2);
      expect(tester.takeException(), isNull);
      await show(tester, christmas, size: const Size(375, 812), scale: 1.35);
      expect(tester.takeException(), isNull);
    });
  }
}
