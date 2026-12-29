import 'dart:io';

import 'package:catholic_prayer/screens/candles_tab_screen.dart';
import 'package:catholic_prayer/core/strings_125.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/church_calendar.dart';
import 'package:catholic_prayer/data/content_l10n.dart';
import 'package:catholic_prayer/data/devotions.dart';
import 'package:catholic_prayer/data/personal_dates.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/reminder_plan.dart';
import 'package:catholic_prayer/data/review_prompt.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/screens/candle_sanctuary_screen.dart';
import 'package:catholic_prayer/screens/church_calendar_screen.dart';
import 'package:catholic_prayer/screens/devotions_screen.dart';
import 'package:catholic_prayer/screens/today_screen.dart';
import 'package:catholic_prayer/v12/hubs.dart';
import 'package:catholic_prayer/v12/extras.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const List<String> _langs = <String>['en', 'es', 'fr', 'pt', 'it'];
const List<String> _saints = <String>[
  'saint-joseph',
  'saint-michael-archangel',
  'saint-francis-of-assisi',
  'saint-anthony-of-padua',
  'saint-therese-of-lisieux',
  'saint-jude',
  'saint-padre-pio',
  'saint-nicholas',
  'saint-carlo-acutis',
];
const List<String> _newNovenas = <String>[
  'pd-novena-st-andrew',
  'pd-novena-passion',
];

Future<void> _tall(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 24000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

String _text(Devotion d) => d.sections
    .expand((DevotionSection s) => <String>[s.heading, ...s.paragraphs])
    .join('\n');

final RegExp _aiWords = RegExp(
  r'\b(AI|A\.I\.|artificial intelligence|intelligence artificielle|inteligencia artificial|intelligenza artificiale|inteligência artificial|chatbot|GPT)\b',
);
final RegExp _guiltWords = RegExp(
  r'streak|missed|don.t forget|hurry|last chance|in a row',
  caseSensitive: false,
);

/// 1.2.5: month calendar and Holy Days, personal dates, Saints and Novenas,
/// and the Candle Sanctuary.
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
  });
  tearDown(() => UiCopy.debugSystemCode = null);

  group('strings', () {
    test('every 1.2.5 string exists, non-empty, in all 5 languages', () {
      final Set<String> en = strings125['en']!.keys.toSet();
      for (final String l in _langs) {
        expect(strings125[l]!.keys.toSet(), en, reason: l);
        for (final String v in strings125[l]!.values) {
          expect(v.trim(), isNotEmpty, reason: l);
        }
      }
      for (final String l in _langs.skip(1)) {
        expect(
          strings125[l]!['sanctuaryLine'],
          isNot(strings125['en']!['sanctuaryLine']),
        );
        expect(
          strings125[l]!['calTabHolyDays'],
          isNot(strings125['en']!['calTabHolyDays']),
        );
      }
    });

    test('no AI mentions and no guilt or urgency in new copy and content', () {
      for (final String l in _langs) {
        for (final String v in strings125[l]!.values) {
          expect(_aiWords.hasMatch(v), isFalse, reason: v);
          expect(_guiltWords.hasMatch(v), isFalse, reason: v);
        }
      }
      for (final String l in _langs) {
        UiCopy.debugSystemCode = l;
        for (final String id in <String>[..._saints, ..._newNovenas]) {
          final Devotion d = Devotions.byId(id)!;
          expect(
            _aiWords.hasMatch(_text(d) + d.title + d.note),
            isFalse,
            reason: '$l $id',
          );
        }
      }
    });

    test('every holy day has history, Scripture and meaning', () {
      for (final String id in ChurchCalendar.universalHolyDays) {
        for (final String l in _langs) {
          for (final String p in <String>['hdH_', 'hdS_', 'hdM_']) {
            expect(strings125[l]!['$p$id'], isNotNull, reason: '$l $p$id');
          }
        }
        expect(strings125['en']!['hdM_$id'], contains('CCC'));
      }
    });
  });

  group('calendar', () {
    test('ten universal holy days are found in every year 2026–2032', () {
      for (int y = 2026; y <= 2032; y++) {
        final List<({DateTime date, Celebration celebration})> days =
            ChurchCalendarScreen.holyDaysIn(y);
        expect(
          days.map((e) => e.celebration.id).toSet(),
          ChurchCalendar.universalHolyDays,
          reason: '$y',
        );
        expect(
          days
              .firstWhere((e) => e.celebration.id == 'nativity_of_the_lord')
              .date,
          DateTime(y, 12, 25),
        );
      }
    });

    test('there is a day for every date from 2026 to 2032', () {
      for (
        DateTime d = DateTime(2026);
        d.year <= 2032;
        d = DateTime(d.year, d.month, d.day + 1)
      ) {
        expect(ChurchCalendar.principal(d), isNotNull, reason: '$d');
      }
    });

    testWidgets('month navigation, Today jump, month picker and day details', (
      WidgetTester tester,
    ) async {
      await _tall(tester);
      await tester.pumpWidget(
        MaterialApp(home: ChurchCalendarScreen(now: DateTime(2026, 12, 11, 9))),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('calendar-grid-2026-12')), findsOneWidget);
      expect(find.byKey(const Key('calendar-detail')), findsOneWidget);
      expect(find.text(S125.t('calUpcoming')), findsOneWidget);
      expect(find.byKey(const Key('calendar-today')), findsNothing);

      await tester.tap(find.byKey(const Key('calendar-next')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('calendar-grid-2027-1')), findsOneWidget);
      await tester.tap(find.byKey(const Key('calendar-today')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('calendar-grid-2026-12')), findsOneWidget);

      await tester.tap(find.byKey(const Key('day-2026-12-25')));
      await tester.pumpAndSettle();
      expect(find.text(S125.t('hdH_nativity_of_the_lord')), findsOneWidget);

      await tester.tap(find.byKey(const Key('calendar-month-title')));
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.byKey(const Key('pick-2030-6')),
        find.byKey(const Key('calendar-month-picker')),
        const Offset(0, -200),
      );
      await tester.tap(find.byKey(const Key('pick-2030-6')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('calendar-grid-2030-6')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the range stops cleanly at January 2026 and December 2032', (
      WidgetTester tester,
    ) async {
      await _tall(tester);
      await tester.pumpWidget(
        MaterialApp(home: ChurchCalendarScreen(now: DateTime(2032, 12, 20, 9))),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('calendar-next')))
            .onPressed,
        isNull,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: ChurchCalendarScreen(
            key: UniqueKey(),
            now: DateTime(2026, 1, 3, 9),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('calendar-prev')))
            .onPressed,
        isNull,
      );
    });

    for (final String lang in _langs) {
      testWidgets(
        '[$lang] Holy Days tab: dates, history, Scripture and the local note',
        (WidgetTester tester) async {
          UiCopy.debugSystemCode = lang;
          await _tall(tester);
          await tester.pumpWidget(
            MaterialApp(
              home: ChurchCalendarScreen(now: DateTime(2026, 12, 11, 9)),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('tab-holy-days')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('holy-local-note')), findsOneWidget);
          expect(find.text(S125.t('hdLocalNote')), findsOneWidget);
          for (final String id in ChurchCalendar.universalHolyDays) {
            expect(find.byKey(Key('holy-$id')), findsOneWidget, reason: id);
          }
          expect(find.text(S125.t('hdS_nativity_of_the_lord')), findsOneWidget);
          await tester.tap(find.byKey(const Key('holy-next-year')));
          await tester.pumpAndSettle();
          expect(find.text('2027'), findsWidgets);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('personal dates', () {
    test('add, change, remove and keep across reads', () {
      expect(PersonalDates.load(), isEmpty);
      PersonalDates.upsert(
        const PersonalDate(
          id: 'a',
          kind: PersonalDateKind.baptism,
          month: 4,
          day: 12,
          year: 1994,
          remind: true,
        ),
      );
      PersonalDates.upsert(
        const PersonalDate(
          id: 'b',
          kind: PersonalDateKind.remembrance,
          month: 2,
          day: 3,
          title: 'Grandma',
        ),
      );
      expect(PersonalDates.load().map((PersonalDate d) => d.id), <String>[
        'b',
        'a',
      ]);
      PersonalDates.upsert(PersonalDates.load().last.copyWith(remind: false));
      expect(
        PersonalDates.load().firstWhere((PersonalDate d) => d.id == 'a').remind,
        isFalse,
      );
      expect(PersonalDates.load().first.label, 'Grandma');
      PersonalDates.remove('b');
      expect(PersonalDates.load().map((PersonalDate d) => d.id), <String>['a']);
      expect(PersonalDates.load().single.year, 1994);
    });

    test(
      'a note of thanks at 9am on the day; 29 February falls on the 28th',
      () {
        final List<PersonalDate> dates = <PersonalDate>[
          const PersonalDate(
            id: 'm',
            kind: PersonalDateKind.marriage,
            month: 12,
            day: 20,
            remind: true,
          ),
          const PersonalDate(
            id: 'x',
            kind: PersonalDateKind.custom,
            month: 12,
            day: 22,
            title: 'Quiet',
            remind: false,
          ),
          const PersonalDate(
            id: 'l',
            kind: PersonalDateKind.custom,
            month: 2,
            day: 29,
            title: 'Leap',
            remind: true,
          ),
        ];
        final List<({DateTime when, String body})> p = PersonalDates.plan(
          dates,
          DateTime(2026, 12, 11, 8),
        );
        expect(p.map((e) => e.when), <DateTime>[DateTime(2026, 12, 20, 9)]);
        final List<({DateTime when, String body})> q = PersonalDates.plan(
          dates,
          DateTime(2027, 2, 1, 8),
        );
        expect(q.map((e) => e.when), <DateTime>[DateTime(2027, 2, 28, 9)]);
        expect(q.single.body, contains('Leap'));
      },
    );

    test(
      'scheduled with everything else on, under 60, quiet hours respected, Turn all off',
      () {
        final List<PersonalDate> many = <PersonalDate>[
          for (int i = 0; i < 20; i++)
            PersonalDate(
              id: 'p$i',
              kind: PersonalDateKind.values[i % 6],
              month: 12,
              day: 12 + (i % 15),
              title: 'T$i',
              remind: true,
            ),
        ];
        final ReminderSettings all = ReminderSettings.everything(
          novenaStart: DateTime(2026, 12, 11),
        );
        final ReminderSettings s = ReminderSettings(
          morningMinute: all.morningMinute,
          middayMinute: all.middayMinute,
          mealLunch: true,
          mealDinner: true,
          eveningMinute: all.eveningMinute,
          intentionOn: true,
          hasIntention: true,
          feastsOn: true,
          gentleOn: true,
          novena: all.novena,
          personal: many,
        );
        final List<PlannedReminder> plan = ReminderPlanner.build(
          s,
          DateTime(2026, 12, 11, 8),
        );
        expect(plan.length, lessThanOrEqualTo(ReminderPlanner.maxPending));
        final List<PlannedReminder> personal = plan
            .where((PlannedReminder r) => r.kind == ReminderKind.personal)
            .toList();
        expect(personal, isNotEmpty);
        expect(personal.length, lessThanOrEqualTo(PersonalDates.capacity));
        for (final PlannedReminder r in personal) {
          expect(ReminderIds.kindOf(r.id), ReminderKind.personal);
          expect(_guiltWords.hasMatch(r.body), isFalse);
          expect(r.title, S125.t('pdNotifTitle'));
        }
        final ReminderSettings quiet = ReminderSettings(
          personal: many,
          quiet: const QuietHours(
            startMinute: 8 * 60,
            endMinute: 10 * 60,
            mode: QuietMode.skip,
          ),
        );
        expect(
          ReminderPlanner.build(
            quiet,
            DateTime(2026, 12, 11, 8),
          ).where((PlannedReminder r) => r.kind == ReminderKind.personal),
          isEmpty,
        );

        PersonalDates.save(many);
        ReminderStore.allOff();
        expect(
          PersonalDates.load().every((PersonalDate d) => !d.remind),
          isTrue,
        );
        expect(PersonalDates.load().length, 20);
      },
    );

    for (final String lang in _langs) {
      test('[$lang] gratitude notes for every kind', () {
        UiCopy.debugSystemCode = lang;
        for (final PersonalDateKind k in PersonalDateKind.values) {
          final String body = PersonalDate(
            id: 'z',
            kind: k,
            month: 1,
            day: 1,
            title: 'Anna',
          ).notificationBody;
          expect(body, isNotEmpty);
          expect(body, isNot(contains('{0}')));
        }
      });
    }
  });

  group('saints and novenas', () {
    test(
      'nine saints, each with a life and 2–3 prayers with their history',
      () {
        UiCopy.debugSystemCode = 'en';
        expect(
          Devotions.ofKind(DevotionKind.saint).map((Devotion d) => d.id),
          _saints,
        );
        for (final String id in _saints) {
          final Devotion d = Devotions.byId(id)!;
          expect(d.url, startsWith('https://'), reason: id);
          expect(d.note, contains('Feast day'), reason: id);
          expect(
            d.sections.first.paragraphs.join().length,
            greaterThan(200),
            reason: id,
          );
          final List<DevotionSection> prayers = d.sections
              .skip(1)
              .where((DevotionSection s) => s.paragraphs.length >= 2)
              .toList();
          expect(prayers.length, inInclusiveRange(2, 3), reason: id);
          for (final DevotionSection s in prayers) {
            final String h = s.heading;
            expect(s.paragraphs.last.length, greaterThan(30), reason: '$id $h');
            if (h.toLowerCase().contains('suggested')) {
              expect(s.paragraphs.last, contains('not an official prayer'));
            }
          }
        }
        expect(
          _text(Devotions.byId('saint-francis-of-assisi')!),
          contains('Not written by St Francis'),
        );
        expect(
          _text(Devotions.byId('saint-michael-archangel')!),
          contains('1886'),
        );
        expect(
          _text(Devotions.byId('saint-joseph')!),
          contains('To thee, O blessed Joseph'),
        );
      },
    );

    for (final String lang in _langs.skip(1)) {
      test(
        '[$lang] saints and the new novenas are translated with the same shape',
        () {
          UiCopy.debugSystemCode = lang;
          for (final String id in <String>[..._saints, ..._newNovenas]) {
            expect(Devotions.byId(id)!.translated, isTrue, reason: '$lang $id');
          }
          expect(Devotions.allTranslated, isTrue);
        },
      );
    }

    test('novenas: Christmas, Lent, Easter, St Joseph and Our Lady', () {
      UiCopy.debugSystemCode = 'en';
      final Set<String> ids = Devotions.ofKind(
        DevotionKind.novena,
      ).map((Devotion d) => d.id).toSet();
      expect(
        ids,
        containsAll(<String>[
          'pd-novena-christmas',
          'pd-novena-st-andrew',
          'pd-novena-passion',
          'pd-novena-holy-ghost',
          'pd-novena-st-joseph',
          'pd-novena-immaculate',
        ]),
      );
      expect(
        Devotions.byId('pd-novena-holy-ghost')!.note,
        contains('Ascension'),
      );
      final Devotion passion = Devotions.byId('pd-novena-passion')!;
      final List<String> days = passion.sections[1].paragraphs;
      expect(days.length, 9);
      for (int i = 0; i < 9; i++) {
        final int n = i + 1;
        expect(days[i], startsWith('Day $n:'));
      }
    });

    testWidgets('a new novena runs on the 9-day tracker', (
      WidgetTester tester,
    ) async {
      await _tall(tester);
      final Devotion d = Devotions.byId('pd-novena-passion')!;
      await tester.pumpWidget(
        MaterialApp(home: DevotionDetailScreen(devotion: d)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NovenaCompanion), findsOneWidget);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NovenaCompanion(
              id: d.id,
              title: d.title,
              now: DateTime(2027, 3, 17, 9),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('novena-start')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('novena-prayed')));
      await tester.pump();
      expect(NovenaProgress.prayedDays(d.id), <int>{1});
      expect(SpiritualDays.prayedOn(DateTime(2027, 3, 17)), isTrue);
    });

    testWidgets('Saints and Novenas lists show only their own kind', (
      WidgetTester tester,
    ) async {
      await _tall(tester);
      await tester.pumpWidget(
        const MaterialApp(home: DevotionsScreen(kind: DevotionKind.saint)),
      );
      expect(find.byKey(const Key('devotion-saint-joseph')), findsOneWidget);
      expect(find.byKey(const Key('devotion-pd-stations')), findsNothing);
      await tester.pumpWidget(
        const MaterialApp(home: DevotionsScreen(kind: DevotionKind.novena)),
      );
      expect(
        find.byKey(const Key('devotion-pd-novena-st-andrew')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('devotion-saint-joseph')), findsNothing);
    });

    test(
      'prayer counts in the app come from the library, never a fixed number',
      () {
        for (final FileSystemEntity f in Directory(
          'lib',
        ).listSync(recursive: true)) {
          if (f is! File || !f.path.endsWith('.dart')) continue;
          final String src = f.readAsStringSync();
          expect(
            RegExp(
              r'\b7[0-9]{2} (prayers|oraciones|prières|orações|preghiere)',
            ).hasMatch(src),
            isFalse,
            reason: f.path,
          );
          expect(
            src.contains("'729'") || src.contains(' 729 '),
            isFalse,
            reason: f.path,
          );
        }
        expect(PrayerRepository.uniquePrayerCount, greaterThan(0));
      },
    );
  });

  group('candle sanctuary', () {
    test('records each prayed day once', () {
      expect(SpiritualDays.record(DateTime(2026, 12, 11, 8)), isTrue);
      expect(SpiritualDays.record(DateTime(2026, 12, 11, 20)), isFalse);
      recordCompletion(DateTime(2026, 12, 12, 9), speaking: false);
      expect(SpiritualDays.load(), <String>{'2026-12-11', '2026-12-12'});
    });

    for (final String lang in _langs) {
      testWidgets(
        '[$lang] visual only: a candle per day, no numbers, no streaks',
        (WidgetTester tester) async {
          UiCopy.debugSystemCode = lang;
          await _tall(tester);
          for (int i = 1; i <= 5; i++) {
            SpiritualDays.record(DateTime(2026, 12, i));
          }
          await tester.pumpWidget(
            MaterialApp(
              home: CandleSanctuaryScreen(now: DateTime(2026, 12, 11, 9)),
            ),
          );
          await tester.pumpAndSettle();
          SanctuaryPainter painter() =>
              tester
                      .widget<CustomPaint>(
                        find.byKey(const Key('sanctuary-scene')),
                      )
                      .painter!
                  as SanctuaryPainter;
          expect(painter().lights, 5);
          expect(find.text(S125.t('sanctuaryLine')), findsOneWidget);
          await tester.tap(find.byKey(const Key('sanctuary-light')));
          await tester.pumpAndSettle();
          expect(painter().lights, 6);
          expect(find.byKey(const Key('sanctuary-lit')), findsOneWidget);
          for (final Text t in tester.widgetList<Text>(find.byType(Text))) {
            final String s = t.data ?? '';
            expect(RegExp(r'\d').hasMatch(s), isFalse, reason: s);
            expect(_guiltWords.hasMatch(s), isFalse, reason: s);
          }
        },
      );
    }

    test('the scene is capped so it always stays calm', () {
      expect(
        SanctuaryPainter.places.length,
        greaterThanOrEqualTo(CandleSanctuaryScreen.maxCandles),
      );
    });

    testWidgets('Candles has one link to the sanctuary', (
      WidgetTester tester,
    ) async {
      await _tall(tester);
      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(now: DateTime(2026, 12, 11, 9))),
      );
      await tester.pump();
      expect(find.byKey(const Key('today-sanctuary')), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(home: CandlesScreen(now: DateTime(2026, 12, 11, 9))),
      );
      await tester.pump();
      expect(find.byKey(const Key('today-sanctuary')), findsOneWidget);
      await tester.tap(find.byKey(const Key('today-sanctuary')));
      await tester.pumpAndSettle();
      expect(find.byType(CandleSanctuaryScreen), findsOneWidget);
    });
  });
}
