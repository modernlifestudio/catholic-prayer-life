import 'dart:io';

import 'package:catholic_prayer/core/app_colors.dart';
import 'package:catholic_prayer/core/day_clock.dart';
import 'package:catholic_prayer/core/liturgical_theme.dart';
import 'package:catholic_prayer/core/strings_171.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/church_calendar.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/saintle/saintle_controller.dart';
import 'package:catholic_prayer/saintle/saintle_entries.dart';
import 'package:catholic_prayer/saintle/saintle_game.dart';
import 'package:catholic_prayer/saintle/saintle_screen.dart';
import 'package:catholic_prayer/screens/pray_tab_screen.dart';
import 'package:catholic_prayer/screens/today_screen.dart';
import 'package:catholic_prayer/widgets/liturgical_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const MethodChannel shareChannel = MethodChannel(
  'dev.fluttercommunity.plus/share',
);

Finder key(String k) => find.byKey(Key(k));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final SaintleController c = SaintleController.instance;
  late SaintleDaily daily;
  late DateTime now;
  final List<MethodCall> shares = <MethodCall>[];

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
    AppStorage.setStrQuiet(SaintleController.storageKey, null);
    ChurchCalendar.setRegion('general');
    UiCopy.debugSystemCode = 'en';
    now = DateTime.utc(2026, 12, 30, 9, 30);
    DayClock.instance.clock = () => now;
    debugResetWelcomeBack();
    daily = SaintleDaily.decode(
      File('assets/data/saintle.json').readAsStringSync(),
    );
    c.debugSet(daily);
    c.debugNow = () => now;
    shares.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(shareChannel, (MethodCall call) async {
          shares.add(call);
          return 'dev.fluttercommunity.plus/share/unavailable';
        });
  });

  tearDown(() {
    c.debugSet(null);
    c.debugNow = null;
    c.onFinished = null;
    AppStorage.setStrQuiet(SaintleController.storageKey, null);
    UiCopy.debugSystemCode = null;
    AppColors.dark = false;
    DayClock.instance.clock = DateTime.now;
    debugResetWelcomeBack();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(shareChannel, null);
  });

  Future<void> show(
    WidgetTester tester, {
    Widget? home,
    Size size = const Size(430, 1800),
    double scale = 1,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: home ?? TodayScreen(key: UniqueKey(), now: now),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  List<String> visibleText(WidgetTester tester) => <String>[
    for (final RichText t in tester.widgetList<RichText>(
      find.byType(RichText, skipOffstage: false),
    ))
      t.text.toPlainText(),
    for (final Semantics s in tester.widgetList<Semantics>(
      find.byType(Semantics, skipOffstage: false),
    )) ...<String>[
      ?s.properties.label,
      ?s.properties.value,
      ?s.properties.hint,
    ],
  ];

  void expectNoNumber(WidgetTester tester) {
    final List<String> numbered = visibleText(
      tester,
    ).where((String t) => RegExp(r'#\s*\d+').hasMatch(t)).toList();
    expect(numbered, isEmpty);
  }

  void solveInThree() {
    final String day = c.game!.day;
    c.reveal(day);
    c.reveal(day);
    c.guess(day, c.game!.answer.id);
  }

  Future<void> back(WidgetTester tester) async {
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
  }

  for (final bool dark in <bool>[false, true]) {
    testWidgets('unsolved card offers today’s puzzle, dark: $dark', (
      WidgetTester tester,
    ) async {
      AppColors.dark = dark;
      await show(tester);
      expect(key('today-focus-card'), findsOneWidget);
      expect(key('today-date'), findsOneWidget);
      expect(key('today-saintle'), findsOneWidget);
      expect(find.text('Today’s Saintle · 30 Dec'), findsOneWidget);
      expect(find.text('Which saint is it?'), findsOneWidget);
      expect(
        find.text('Guess the daily saint in up to six clues.'),
        findsOneWidget,
      );
      expect(find.text('Play today’s Saintle'), findsOneWidget);
      expect(find.text(daily.saintFor(now).name), findsNothing);
      expect(key('today-saintle-result'), findsNothing);
      expect(key('today-saintle-share'), findsNothing);
      final Rect card = tester.getRect(key('today-saintle'));
      final Rect calendar = tester.getRect(key('today-calendar-card'));
      expect(card.width, calendar.width);
      expect(card.height, greaterThan(120));
      final LiturgicalPalette p = LiturgicalTheme.paletteFor(now, dark: dark);
      expect(
        tester.widget<LookCard>(key('today-saintle')).palette.accent,
        p.accent,
      );
      expectNoNumber(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('solved card shows the saint and allows sharing, dark: $dark', (
      WidgetTester tester,
    ) async {
      AppColors.dark = dark;
      await show(tester);
      solveInThree();
      await tester.pump();
      final String saint = daily.saintFor(now).localizedName('en');
      expect(tester.widget<Text>(key('today-saintle-title')).data, saint);
      expect(find.text('Solved in 3 clues. Well done!'), findsOneWidget);
      expect(key('today-saintle-play'), findsNothing);
      expect(find.text('See today’s result'), findsOneWidget);
      expect(find.text('Share result'), findsOneWidget);
      expect(find.text('A new Saintle arrives tomorrow.'), findsOneWidget);
      final LiturgicalPalette p = LiturgicalTheme.paletteFor(now, dark: dark);
      final List<Color?> bars = tester
          .widgetList<Container>(
            find.descendant(
              of: key('today-saintle-progress'),
              matching: find.byType(Container),
            ),
          )
          .map((Container e) => (e.decoration! as BoxDecoration).color)
          .toList();
      expect(bars, <Color>[
        p.accent,
        p.accent,
        p.accent,
        p.line,
        p.line,
        p.line,
      ]);

      await tester.ensureVisible(key('today-saintle-share'));
      await tester.tap(key('today-saintle-share'));
      await tester.pumpAndSettle();
      expect(shares, hasLength(1));
      final String shared = (shares.single.arguments as Map)['text'] as String;
      expect(shared, startsWith('Saintle · 30 Dec 3/6'));
      expect(shared, isNot(contains(saint)));
      expect(RegExp(r'#\s*\d+').hasMatch(shared), isFalse);
      expect(find.byType(SaintleScreen), findsNothing);
      expectNoNumber(tester);

      await tester.tap(key('today-saintle-result'));
      await tester.pumpAndSettle();
      expect(key('saintle-result'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('Play today’s Saintle opens the puzzle', (
    WidgetTester tester,
  ) async {
    await show(tester);
    await tester.ensureVisible(find.text('Play today’s Saintle'));
    await tester.tap(find.text('Play today’s Saintle'));
    await tester.pumpAndSettle();
    expect(find.byType(SaintleScreen), findsOneWidget);
    expect(key('saintle-clue-century'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Today’s Saintle · 30 Dec'),
      ),
      findsOneWidget,
    );
    expectNoNumber(tester);

    await tester.tap(key('saintle-next'));
    await tester.pump();
    c.reveal(c.game!.day);
    c.guess(c.game!.day, c.game!.answer.id);
    await tester.pumpAndSettle();
    expectNoNumber(tester);
    await back(tester);
    expect(find.byType(SaintleScreen), findsNothing);
    expect(key('today-saintle-result'), findsOneWidget);
    expect(find.text('Solved in 3 clues. Well done!'), findsOneWidget);
  });

  testWidgets('tapping the card itself opens the puzzle', (
    WidgetTester tester,
  ) async {
    await show(tester);
    await tester.ensureVisible(key('today-saintle-title'));
    await tester.tap(key('today-saintle-title'));
    await tester.pumpAndSettle();
    expect(find.byType(SaintleScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Pray tab and home use the date instead of a puzzle number', (
    WidgetTester tester,
  ) async {
    await show(tester, home: PrayScreen(now: now));
    await tester.pump(const Duration(milliseconds: 300));
    expect(key('pray-saintle'), findsOneWidget);
    expect(
      find.descendant(
        of: key('pray-saintle'),
        matching: find.text('Today’s Saintle · 30 Dec'),
      ),
      findsOneWidget,
    );
    expectNoNumber(tester);
    await tester.ensureVisible(key('pray-saintle'));
    await tester.tap(key('pray-saintle'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Today’s Saintle · 30 Dec'),
      ),
      findsOneWidget,
    );
    expectNoNumber(tester);

    now = DateTime.utc(2026, 12, 31);
    c.refresh();
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Today’s Saintle · 31 Dec'),
      ),
      findsOneWidget,
    );
    expectNoNumber(tester);
    await back(tester);
    expect(
      find.descendant(
        of: key('pray-saintle'),
        matching: find.text('Today’s Saintle · 31 Dec'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('first-clue win and revealed saint have their own states', (
    WidgetTester tester,
  ) async {
    c.guess(c.game!.day, c.game!.answer.id);
    await show(tester);
    expect(find.text('Solved in 1 clue. Well done!'), findsOneWidget);

    now = DateTime.utc(2026, 12, 31, 0, 1);
    c.refresh();
    await tester.pump();
    expect(find.text('Today’s Saintle · 31 Dec'), findsOneWidget);
    expect(find.text('Play today’s Saintle'), findsOneWidget);
    expect(find.text('Which saint is it?'), findsOneWidget);

    final String day = c.game!.day;
    c.reveal(day);
    await tester.pump();
    expect(find.text('Continue today’s Saintle'), findsOneWidget);
    expect(find.text(c.game!.answer.name), findsNothing);

    final List<String> wrong = daily.saints
        .map((SaintleSaint s) => s.id)
        .where((String id) => id != c.game!.answer.id)
        .take(6)
        .toList();
    for (final String id in wrong) {
      if (!c.game!.finished) c.guess(day, id);
    }
    await tester.pump();
    expect(c.game!.finished, isTrue);
    expect(
      tester.widget<Text>(key('today-saintle-title')).data,
      c.game!.answer.localizedName('en'),
    );
    expect(find.text('Today’s saint is revealed.'), findsOneWidget);
    expect(key('today-saintle-share'), findsOneWidget);
    expect(key('today-saintle-play'), findsNothing);
  });

  testWidgets('saved result appears when the card loads the puzzle itself', (
    WidgetTester tester,
  ) async {
    solveInThree();
    c.debugSet(null);
    await tester.runAsync(() async {
      await show(tester, home: const Scaffold(body: SaintleEntry.today()));
      await c.load();
    });
    await tester.pumpAndSettle();
    expect(find.text('Solved in 3 clues. Well done!'), findsOneWidget);
  });

  for (final String lang in <String>['en', 'es', 'fr', 'pt', 'it']) {
    testWidgets('both Saintle states fit with large text: $lang', (
      WidgetTester tester,
    ) async {
      UiCopy.debugSystemCode = lang;
      Widget card() => const Scaffold(
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            children: <Widget>[SaintleEntry(), SaintleEntry.today()],
          ),
        ),
      );
      await show(tester, home: card(), size: const Size(320, 900), scale: 2);
      expect(
        find.text(S171.t('saintleToday', <Object>[S171.shortDate(now)])),
        findsNWidgets(2),
      );
      expect(find.text(S171.t('playSaintle')), findsOneWidget);
      expectNoNumber(tester);
      expect(tester.takeException(), isNull);

      solveInThree();
      await tester.pump();
      expect(
        tester.widget<Text>(key('today-saintle-title')).data,
        c.game!.answer.localizedName(lang),
      );
      expect(tester.takeException(), isNull);

      await show(tester, home: card());
      expect(tester.takeException(), isNull);
      for (final String k in <String>[
        'today-saintle-result',
        'today-saintle-share',
      ]) {
        expect(key(k), findsOneWidget);
      }
      expectNoNumber(tester);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
