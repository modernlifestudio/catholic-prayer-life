import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/screens/candles_tab_screen.dart';
import 'package:catholic_prayer/screens/pray_tab_screen.dart';
import 'package:catholic_prayer/core/app_colors.dart';
import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/s12.dart';
import 'package:catholic_prayer/core/strings_v12.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/church_calendar.dart';
import 'package:catholic_prayer/data/daily_routine.dart';
import 'package:catholic_prayer/data/intention_extras.dart';
import 'package:catholic_prayer/data/journal.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_notes.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/rosary.dart';
import 'package:catholic_prayer/models/intention.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/screens/candle_screen.dart';
import 'package:catholic_prayer/screens/prayer_detail_screen.dart';
import 'package:catholic_prayer/screens/rosary_screen.dart';
import 'package:catholic_prayer/screens/routine_screen.dart';
import 'package:catholic_prayer/screens/saved_screen.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:catholic_prayer/screens/today_screen.dart';

import 'package:catholic_prayer/v12/extras.dart';
import 'package:catholic_prayer/v12/strings.dart';
import 'package:catholic_prayer/v12/church_today_screen.dart';
import 'entitlement_test.dart' show FakeStore, channel;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Section> library;
  late FakeStore store;

  setUpAll(() {
    library = BookCorpus.parse(
      File('assets/data/book_prayers.json').readAsStringSync(),
    );
    PrayerRepository.install(library);
    PrayerL10n.install(
      File('assets/data/prayers_l10n.json').readAsStringSync(),
    );
    ChurchCalendar.install(
      File('assets/data/liturgical_calendar.json').readAsStringSync(),
    );
  });

  tearDownAll(PrayerRepository.resetInstalled);

  setUp(() {
    store = FakeStore();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          channel,
          (MethodCall call) => store.handle(call),
        );
    Entitlement.instance.debugReset();
    AppStorage.debugClearMemory();
    Journal.instance.debugReset();
    NotificationService.instance.debugReset();
    ChurchCalendar.debugCountry = null;
    UiCopy.debugSystemCode = 'en';
    AppColors.sanctuary = false;
    AppColors.dark = false;
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    Entitlement.instance.debugReset();
    NotificationService.instance.debugReset();
    UiCopy.debugSystemCode = null;
  });

  Prayer byId(String id) => library
      .expand((Section s) => s.needs)
      .expand((Need n) => n.prayers)
      .firstWhere((Prayer p) => p.bookId == id);

  Need needOf(String id) => library
      .expand((Section s) => s.needs)
      .firstWhere((Need n) => n.prayers.any((Prayer p) => p.bookId == id));

  Future<void> tall(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  group('§8 liturgical calendar', () {
    test('24 Nov 2026: memorial of St Andrew Dũng-Lạc and Companions', () {
      final Celebration c = ChurchCalendar.principal(
        DateTime(2026, 11, 24),
        inRegion: 'general',
      )!;
      expect(c.id, 'andrew_dung_lac_priest_and_companions_martyrs');
      expect(c.rank, CelebrationRank.memorial);
      expect(c.colour, 'r');
    });

    test(
      '8 Dec 2026: Immaculate Conception, solemnity and universal holy day',
      () {
        final Celebration c = ChurchCalendar.principal(
          DateTime(2026, 12, 8),
          inRegion: 'general',
        )!;
        expect(c.rank, CelebrationRank.solemnity);
        expect(c.isUniversalHolyDay, isTrue);
      },
    );

    test(
      '12 Dec: an optional memorial never displaces the weekday; Mexico keeps a solemnity',
      () {
        final DateTime d = DateTime(2026, 12, 12);
        final Celebration general = ChurchCalendar.principal(
          d,
          inRegion: 'general',
        )!;
        expect(general.rank, CelebrationRank.weekday);
        expect(
          ChurchCalendar.optionalOn(
            d,
            inRegion: 'general',
          ).map((Celebration c) => c.id),
          contains('our_lady_of_guadalupe'),
        );
        final Celebration mx = ChurchCalendar.principal(d, inRegion: 'mexico')!;
        expect(mx.id, 'our_lady_of_guadalupe');
        expect(mx.rank, CelebrationRank.solemnity);
        expect(
          ChurchCalendar.principal(d, inRegion: 'us')!.rank,
          CelebrationRank.feast,
        );
      },
    );

    test('region follows the device country until one is chosen', () {
      ChurchCalendar.debugCountry = 'GB';
      expect(ChurchCalendar.region, 'england');
      ChurchCalendar.debugCountry = 'NZ';
      expect(ChurchCalendar.region, 'general');
      ChurchCalendar.setRegion('ireland');
      expect(ChurchCalendar.region, 'ireland');
    });

    test('names are localised (Spanish)', () {
      UiCopy.debugSystemCode = 'es';
      final Celebration c = ChurchCalendar.principal(
        DateTime(2026, 12, 25),
        inRegion: 'general',
      )!;
      expect(c.name.toLowerCase(), contains('navidad'));
    });

    test('feast reminders: weekday holy days, two days before at 6pm', () {
      ChurchCalendar.setRegion('general');
      final List<({DateTime when, String body})> plan =
          NotificationService.feastPlan(DateTime(2026, 11, 25, 9));
      expect(plan.first.when, DateTime(2026, 12, 6, 18));
      expect(plan.first.body, contains('Immaculate'));
      expect(plan.first.body, contains('some countries'));
      expect(plan.map((e) => e.when), contains(DateTime(2026, 12, 23, 18)));
      expect(plan.every((e) => e.when.hour == 18), isTrue);
      expect(plan.length, lessThanOrEqualTo(NotificationService.feastCapacity));
    });
  });

  group('Guided Rosary', () {
    test('75 steps for every set; RVM 38 weekday mysteries', () {
      for (final MysterySet s in MysterySet.values) {
        expect(Rosary.steps(s).length, 7 + 5 * 13 + 3);
      }
      expect(Rosary.forDay(DateTime(2026, 11, 23)), MysterySet.joyful); // Mon
      expect(
        Rosary.forDay(DateTime(2026, 11, 24)),
        MysterySet.sorrowful,
      ); // Tue
      expect(Rosary.forDay(DateTime(2026, 11, 25)), MysterySet.glorious); // Wed
      expect(Rosary.forDay(DateTime(2026, 11, 26)), MysterySet.luminous); // Thu
      expect(Rosary.forDay(DateTime(2026, 11, 28)), MysterySet.joyful); // Sat
      expect(Rosary.forDay(DateTime(2026, 11, 29)), MysterySet.glorious); // Sun
    });

    test('Hail, Holy Queen is found in every language', () {
      for (final String code in <String>['en', 'es', 'fr', 'pt', 'it']) {
        UiCopy.debugSystemCode = code;
        final ({String text, bool inEnglish})? s = Rosary.salve();
        expect(s, isNotNull, reason: code);
        expect(s!.text.length, greaterThan(80), reason: code);
      }
    });

    testWidgets('step forward and back, then finish', (
      WidgetTester tester,
    ) async {
      await tall(tester);
      await tester.pumpWidget(
        MaterialApp(home: RosaryScreen(now: DateTime(2026, 11, 23))),
      );
      expect(find.text(S12.t('stepSign')), findsOneWidget);
      await tester.tap(find.byKey(const Key('rosary-next')));
      await tester.pump();
      expect(find.text(S12.t('stepCreed')), findsOneWidget);
      await tester.tap(find.byKey(const Key('rosary-back')));
      await tester.pump();
      expect(find.text(S12.t('stepSign')), findsOneWidget);
      for (int i = 0; i < 75; i++) {
        await tester.tap(find.byKey(const Key('rosary-next')));
        await tester.pump();
      }
      expect(find.byKey(const Key('rosary-done')), findsOneWidget);
    });
  });

  group('§5 daily routine', () {
    test('lengths come out close to 2, 5, 10 and 15 minutes (Complete)', () {
      final DateTime morning = DateTime(2026, 11, 25, 8);
      for (final int m in DailyRoutine.lengths) {
        final List<RoutineStep> steps = DailyRoutine.build(
          m,
          now: morning,
          complete: true,
        ).steps;
        final int est = DailyRoutine.estimateMinutes(steps);
        expect(
          est,
          inInclusiveRange((m * 0.6).floor(), (m * 1.4).ceil()),
          reason: '$m min -> $est',
        );
        expect(steps.first.bookId, 'cpl-0001');
        expect(steps.last.bookId, 'cpl-0001');
      }
    });

    test(
      'morning offering before 2pm, Compline aspiration after; intentions listed',
      () {
        final List<RoutineStep> am = DailyRoutine.build(
          5,
          now: DateTime(2026, 11, 25, 8),
          complete: true,
          intentions: <String>['Mum'],
        ).steps;
        expect(am.map((RoutineStep s) => s.bookId), contains('cpl-0077'));
        expect(
          am
              .firstWhere((RoutineStep s) => s.kind == RoutineKind.intentions)
              .text,
          contains('• Mum'),
        );
        final List<RoutineStep> pm = DailyRoutine.build(
          5,
          now: DateTime(2026, 11, 25, 21),
          complete: true,
        ).steps;
        expect(pm.map((RoutineStep s) => s.bookId), contains('cpl-0132'));
      },
    );

    test(
      'free users: prayers outside the free tier are left out and it says so',
      () {
        final ({List<RoutineStep> steps, bool skipped}) r = DailyRoutine.build(
          2,
          now: DateTime(2026, 11, 25, 8),
          complete: false,
        );
        expect(r.skipped, isTrue);
        expect(
          r.steps.map((RoutineStep s) => s.bookId),
          isNot(contains('cpl-0077')),
        );
      },
    );

    testWidgets('choose 15 minutes, walk to the silence step and back', (
      WidgetTester tester,
    ) async {
      await tall(tester);
      Entitlement.instance.debugSet(complete: true);
      await tester.pumpWidget(
        MaterialApp(home: RoutineScreen(now: DateTime(2026, 11, 25, 8))),
      );
      await tester.tap(find.byKey(const Key('routine-len-15')));
      await tester.pump();
      expect(AppStorage.getStr('routine_minutes'), '15');
      expect(find.byKey(const Key('routine-estimate')), findsOneWidget);
      await tester.tap(find.byKey(const Key('routine-next')));
      await tester.pump();
      int guard = 0;
      while (find.byKey(const Key('silence-start')).evaluate().isEmpty &&
          guard++ < 30) {
        await tester.tap(find.byKey(const Key('routine-next')));
        await tester.pump();
      }
      expect(find.byKey(const Key('silence-start')), findsOneWidget);
      await tester.tap(find.byKey(const Key('silence-start')));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byKey(const Key('silence-left')), findsOneWidget);
      while (find.byKey(const Key('routine-done')).evaluate().isEmpty &&
          guard++ < 60) {
        await tester.tap(find.byKey(const Key('routine-next')));
        await tester.pump();
      }
      expect(find.byKey(const Key('routine-done')), findsOneWidget);
    });
  });

  group('Today', () {
    testWidgets('shows Today in the Church, the routine and the Rosary in Pray', (
      WidgetTester tester,
    ) async {
      await tall(tester);
      ChurchCalendar.setRegion('general');
      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(now: DateTime(2026, 12, 8, 9))),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('today-focus-card')), findsOneWidget);
      expect(find.byKey(const Key('church-today')), findsNothing);
      expect(find.byKey(const Key('today-intentions')), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(home: PrayScreen(now: DateTime(2026, 12, 8, 9))),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('church-today')), findsOneWidget);
      // 1.3.0: the need chips lead Pray; intentions are one box in Candles,
      // with no names listed in Pray itself.
      expect(find.text('What do you need today?'), findsOneWidget);
      expect(find.byKey(const Key('today-intentions')), findsNothing);
      expect(find.text('Tap a name to light a candle.'), findsNothing);
      expect(
        tester.getTopLeft(find.text('What do you need today?')).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('church-today'))).dy),
      );
      // The feast's invocation, Scripture and the Pope's intention are one tap away.
      expect(find.text('Holy Mary, Mother of God, pray for us.'), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('church-today')));
      await tester.tap(find.byKey(const Key('church-today')));
      await tester.pumpAndSettle();
      expect(
        find.text('Holy Mary, Mother of God, pray for us.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('pope-intention')), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      // 1.2.0 consolidation: the routine and the Rosary live in the Pray hub.
      for (final String h in <String>[
        'pray',
        'prepare',
        'family',
        'remember',
      ]) {
        expect(find.byKey(Key('today-hub-$h')), findsOneWidget);
      }
      await tester.ensureVisible(find.byKey(const Key('today-hub-pray')));
      await tester.tap(find.byKey(const Key('today-hub-pray')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('routine-card')), findsOneWidget);
      expect(find.byKey(const Key('rosary-card')), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(home: CandlesScreen(now: DateTime(2026, 12, 8, 9))),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('today-intentions')), findsOneWidget);
      expect(find.byKey(const Key('today-intentions-count')), findsNothing);
    });
    testWidgets('a month with no published Pope intention shows no intention', (
      WidgetTester tester,
    ) async {
      await tall(tester);
      ChurchCalendar.setRegion('general');
      // 2028 intentions are not published yet (checked 27 Nov 2026).
      final DateTime day = DateTime(2028, 3, 5, 9);
      expect(PopeIntention.forMonth(day), isNull);
      await tester.pumpWidget(MaterialApp(home: TodayScreen(now: day)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(V12.t('churchTodaySub')), findsNothing);
      await tester.pumpWidget(MaterialApp(home: ChurchTodayScreen(now: day)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('pope-intention')), findsNothing);
      expect(find.byKey(const Key('pope-link')), findsNothing);
      expect(find.text(V12.t('popeIntention')), findsNothing);
      // A published month still shows it.
      await tester.pumpWidget(
        MaterialApp(home: ChurchTodayScreen(now: DateTime(2027, 6, 2, 9))),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('For the good use of artificial intelligence'),
        findsOneWidget,
      );
    });
  });

  group('§4 prayer tools', () {
    testWidgets('copy puts the words on the clipboard', (
      WidgetTester tester,
    ) async {
      await tall(tester);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final Need need = needOf('cpl-0004');
      await tester.pumpWidget(
        MaterialApp(
          home: PrayerDetailScreen(
            need: need,
            initialIndex: need.prayers.indexWhere(
              (Prayer p) => p.bookId == 'cpl-0004',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('copy-prayer')),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.byKey(const Key('copy-prayer')));
      await tester.pump();
      expect(copied, contains('Hail Mary'));
      expect(find.text(S12.t('copied')), findsOneWidget);
    });

    test(
      'notes are kept per prayer; related prayers are stable and exclude the prayer',
      () {
        final Prayer p = byId('cpl-0077');
        expect(PrayerNotes.note(p), isNull);
        PrayerNotes.setNote(p, '  for Dad  ');
        expect(PrayerNotes.note(p), 'for Dad');
        PrayerNotes.setNote(p, '');
        expect(PrayerNotes.note(p), isNull);
        final List<({Need need, int index})> a = PrayerNotes.related(p);
        final List<({Need need, int index})> b = PrayerNotes.related(p);
        expect(a.length, 3);
        expect(
          a.map((e) => e.need.prayers[e.index].title),
          b.map((e) => e.need.prayers[e.index].title),
        );
        expect(
          a.map((e) => e.need.prayers[e.index].title),
          isNot(contains(p.title)),
        );
      },
    );

    testWidgets('free user: adding a note asks for Complete', (
      WidgetTester tester,
    ) async {
      await tall(tester);
      final Need need = needOf('cpl-0004');
      await tester.pumpWidget(
        MaterialApp(
          home: PrayerDetailScreen(
            need: need,
            initialIndex: need.prayers.indexWhere(
              (Prayer p) => p.bookId == 'cpl-0004',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('prayer-note')),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.byKey(const Key('prayer-note')));
      await tester.pumpAndSettle();
      expect(find.text(S12.t('notesLocked')), findsOneWidget);
      expect(find.byKey(const Key('note-field')), findsNothing);
    });
  });

  group('§11 search', () {
    test('grief finds prayers for the departed and eternal rest', () {
      final List<String> titles = PrayerRepository.search(
        'grief',
      ).map((r) => r.prayer.title.toLowerCase()).toList();
      expect(titles, isNotEmpty);
      expect(
        titles.any(
          (String t) =>
              t.contains('departed') ||
              t.contains('eternal') ||
              t.contains('grief'),
        ),
        isTrue,
      );
    });

    test(
      'Spanish, French, Portuguese and Italian words find English prayers',
      () {
        for (final String q in <String>[
          'grief',
          'anxiety',
          'surgery',
          'duelo',
          'ansiedad',
          'cirugía',
          'deuil',
          'anxiété',
          'opération',
          'malade',
          'luto',
          'ansiedade',
          'cirurgia',
          'lutto',
          'ansia',
          'intervento',
          'enfermo',
        ]) {
          expect(PrayerRepository.search(q), isNotEmpty, reason: q);
        }
      },
    );
  });

  group('§6 intentions and §7 candles', () {
    test('category and reflection are stored and forgotten', () {
      IntentionExtras.setCategory('Gran', 'catDeparted');
      IntentionExtras.setReflection('Gran', ' Thank you for her ');
      expect(IntentionExtras.category('Gran'), 'catDeparted');
      expect(IntentionExtras.reflection('Gran'), 'Thank you for her');
      IntentionExtras.forget('Gran');
      expect(IntentionExtras.category('Gran'), isNull);
      expect(IntentionExtras.reflection('Gran'), isNull);
    });

    testWidgets('options: set a category, write a reflection, delete', (
      WidgetTester tester,
    ) async {
      await tall(tester);
      final IntentionsController c = IntentionsController(
        initial: <Intention>[
          Intention(name: 'Gran', addedAt: DateTime(2026, 11, 1)),
        ],
      );
      await tester.pumpWidget(
        IntentionsScope(
          controller: c,
          child: const MaterialApp(home: SavedScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Intentions'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('intention-options-Gran')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('opt-category')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cat-catDeparted')));
      await tester.pumpAndSettle();
      expect(IntentionExtras.category('Gran'), 'catDeparted');
      expect(find.textContaining(S12.t('catDeparted')), findsOneWidget);

      await tester.tap(find.byKey(const Key('intention-options-Gran')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('opt-reflection')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('reflection-field')),
        'She taught me to pray',
      );
      await tester.tap(find.byKey(const Key('reflection-save')));
      await tester.pumpAndSettle();
      expect(IntentionExtras.reflection('Gran'), 'She taught me to pray');

      await tester.tap(find.byKey(const Key('intention-options-Gran')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('opt-delete')));
      await tester.pumpAndSettle();
      expect(c.items, isEmpty);
      expect(IntentionExtras.reflection('Gran'), isNull);
    });

    testWidgets(
      'candle says it is a sign, and for the departed shows Eternal Rest',
      (WidgetTester tester) async {
        await tall(tester);
        IntentionExtras.setCategory('Gran', 'catDeparted');
        await tester.pumpWidget(
          const MaterialApp(home: CandleScreen(name: 'Gran')),
        );
        await tester.pump();
        expect(find.byKey(const Key('candle-note')), findsOneWidget);
        expect(find.textContaining('not a sacramental'), findsOneWidget);
        expect(find.byKey(const Key('candle-eternal-rest')), findsOneWidget);
        expect(
          find.textContaining('Eternal rest grant unto them'),
          findsOneWidget,
        );

        await tester.pumpWidget(
          const MaterialApp(home: CandleScreen(name: 'Tom')),
        );
        await tester.pump();
        expect(find.byKey(const Key('candle-eternal-rest')), findsNothing);
        expect(find.byKey(const Key('candle-note')), findsOneWidget);
      },
    );
  });

  group('Journal', () {
    test('add, order newest first, remove, survives a reload', () {
      Journal.instance.add(
        'kThankful',
        'A good day',
        at: DateTime(2026, 11, 20),
      );
      Journal.instance.add(
        'kStruggle',
        'Hard news',
        at: DateTime(2026, 11, 24),
      );
      Journal.instance.add('kMoment', '   ');
      expect(Journal.instance.entries.map((JournalEntry e) => e.text), <String>[
        'Hard news',
        'A good day',
      ]);
      Journal.instance.debugReset();
      expect(Journal.instance.entries.length, 2);
      Journal.instance.remove(Journal.instance.entries.first);
      expect(Journal.instance.entries.single.kind, 'kThankful');
    });

    testWidgets('locked for free users; Complete can write an entry', (
      WidgetTester tester,
    ) async {
      await tall(tester);
      await tester.pumpWidget(const MaterialApp(home: SavedScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S12.t('journalTitle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('journal-unlock')), findsOneWidget);
      expect(find.byKey(const Key('journal-new')), findsNothing);

      Entitlement.instance.debugSet(complete: true);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('journal-new')), findsOneWidget);
      await tester.tap(find.byKey(const Key('journal-new')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('journal-kind-kThankful')));
      await tester.enterText(
        find.byKey(const Key('journal-field')),
        'Thank you for today',
      );
      await tester.tap(find.byKey(const Key('journal-save')));
      await tester.pumpAndSettle();
      expect(find.text('Thank you for today'), findsOneWidget);
      expect(Journal.instance.entries.single.kind, 'kThankful');
    });
  });

  group('§13 reminders in Settings', () {
    testWidgets('evening and feast switches schedule and cancel', (
      WidgetTester tester,
    ) async {
      await tall(tester);
      NotificationService.instance.debugFakePlatform(granted: true);
      ChurchCalendar.setRegion('general');
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();
      // 1.2.3: every reminder lives on the one Reminders page.
      await tester.tap(find.byKey(const Key('reminders-row')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('evening-row')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('evening-row')));
      await tester.pumpAndSettle();
      expect(NotificationService.eveningOn, isTrue);
      expect(NotificationService.instance.debugEvening, <TimeOfDay>[
        NotificationService.defaultEveningTime,
      ]);

      await tester.tap(find.byKey(const Key('feast-row')));
      await tester.pumpAndSettle();
      expect(NotificationService.feastsOn, isTrue);
      expect(NotificationService.instance.debugFeasts, isNotEmpty);

      await tester.tap(find.byKey(const Key('feast-row')));
      await tester.pumpAndSettle();
      expect(NotificationService.feastsOn, isFalse);
      expect(NotificationService.instance.debugFeasts, isEmpty);

      await tester.tap(find.byKey(const Key('evening-row')));
      await tester.pumpAndSettle();
      expect(NotificationService.eveningOn, isFalse);
      expect(NotificationService.instance.debugEvening, isEmpty);
      expect(find.byKey(const Key('calendar-row')), findsOneWidget);
      await tester.tap(find.text(AppStrings.settingsTitle).first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('share-app-row')), findsOneWidget);
    });
  });

  group('1.2.0 strings', () {
    test(
      'every key has non-empty text in en, es, fr, pt and it, with the same placeholders',
      () {
        final RegExp ph = RegExp(r'\{\d\}');
        final Map<String, String> en = v12Strings['en']!;
        for (final String code in <String>['es', 'fr', 'pt', 'it']) {
          final Map<String, String> other = v12Strings[code]!;
          expect(other.keys.toSet(), en.keys.toSet(), reason: code);
          for (final MapEntry<String, String> e in en.entries) {
            final String t = other[e.key]!;
            expect(t.trim(), isNotEmpty, reason: '${e.key}/$code');
            expect(
              ph.allMatches(t).map((Match m) => m[0]!).toSet(),
              ph.allMatches(e.value).map((Match m) => m[0]!).toSet(),
              reason: '${e.key}/$code',
            );
          }
        }
      },
    );
  });
}
