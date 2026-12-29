import 'dart:convert';

import 'package:catholic_prayer/core/day_clock.dart';
import 'package:catholic_prayer/core/day_math.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/journeys.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/reminder_plan.dart';
import 'package:catholic_prayer/novenas/novena_catalogue.dart';
import 'package:catholic_prayer/novenas/novena_en.dart';
import 'package:catholic_prayer/novenas/novena_es.dart';
import 'package:catholic_prayer/novenas/novena_fr.dart';
import 'package:catholic_prayer/novenas/novena_it.dart';
import 'package:catholic_prayer/novenas/novena_pt.dart';
import 'package:catholic_prayer/novenas/novena_strings.dart';
import 'package:catholic_prayer/screens/journey_screen.dart';
import 'package:catholic_prayer/screens/novena_catalogue_screen.dart';
import 'package:catholic_prayer/widgets/continue_journey_card.dart';
import 'package:catholic_prayer/widgets/journeys_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime now;

  void clear() {
    AppStorage.setStrQuiet(Journeys.storageKey, null);
    AppStorage.setStrQuiet(NovenaCatalogue.storageKey, null);
  }

  setUp(() {
    clear();
    now = DateTime(2027, 3, 1, 8);
    DayClock.instance.clock = () => now;
    UiCopy.debugSystemCode = 'en';
  });

  tearDown(() {
    clear();
    DayClock.instance.clock = DateTime.now;
    UiCopy.debugSystemCode = null;
  });

  NovenaEntry entry(String key) =>
      NovenaCatalogue.entries.singleWhere((NovenaEntry n) => n.key == key);

  List<PlannedReminder> plan(Set<String> chosen, {bool masterOn = true}) =>
      ReminderPlanner.build(
        ReminderSettings(
          masterOn: masterOn,
          journeys: Journeys.reminders(),
          novenaFeastStarts: chosen,
        ),
        now,
      );

  bool inRange(int id, int a, int b) => id >= a && id <= b;

  Future<void> show(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(900, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: child));
    await tester.pumpAndSettle();
  }

  test('34 novenas use the existing journey framework', () {
    final List<NovenaEntry> all = NovenaCatalogue.entries;
    expect(all.length, 34);
    expect(all.map((NovenaEntry n) => n.journey.id).toSet().length, 34);
    expect(Journeys.all.map((JourneyDefinition d) => d.id), <String>[
      'novena',
      'lent',
    ]);
    for (final NovenaEntry n in all) {
      final JourneyDefinition d = n.journey;
      expect(Journeys.byId(d.id), same(d));
      expect(d.id, startsWith('novena-'));
      expect(d.days.length, 9);
      expect(d.title['en'], isNotEmpty);
      expect(d.summary['en'], isNotEmpty);
      expect(Uri.parse(d.source!.url).scheme, 'https');
      expect(n.intentions, isNotEmpty);
      for (final String i in n.intentions) {
        expect(NovenaCatalogue.intentions, contains(i));
      }
      for (final JourneyDay day in d.days) {
        expect(day.title['en']!.trim(), isNotEmpty);
        expect(day.prayer['en']!.trim(), isNotEmpty);
      }
      expect(
        NotificationService.linkForPayload(d.payload),
        DeepLink(LinkKind.prayerJourney, d.id),
      );
    }
    expect(
      DeepLinks.parseRoute('/journeys/catalogue'),
      const DeepLink(LinkKind.prayerJourney, 'catalogue'),
    );
    expect(DeepLinks.parseRoute('/journeys/novena-unknown'), isNull);
    for (final String i in NovenaCatalogue.intentions) {
      expect(all.any((NovenaEntry n) => n.intentions.contains(i)), isTrue);
    }
  });

  test('catalogue novenas keep separate progress for nine days', () {
    expect(Journeys.start('novena-st-joseph', remindersOn: false), isTrue);
    expect(Journeys.start('novena-st-jude', remindersOn: false), isTrue);
    for (int i = 1; i <= 9; i++) {
      expect(Journeys.markPrayed('novena-st-joseph', day: i), isTrue);
      expect(Journeys.markPrayed('novena-st-joseph'), isFalse);
      now = DayMath.addDays(now, 1);
    }
    expect(
      Journeys.progress(
        'novena-st-joseph',
      )!.isComplete(Journeys.byId('novena-st-joseph')!),
      isTrue,
    );
    expect(Journeys.progress('novena-st-jude')!.completed, 0);
    expect(Journeys.start('novena-st-joseph', remindersOn: false), isTrue);
    Journeys.end('novena-st-joseph');
    expect(Journeys.progress('novena-st-joseph'), isNull);
    expect(Journeys.progress('novena-st-jude'), isNotNull);
  });

  test('feasts and suggested starts handle fixed and movable dates', () {
    // Easter 2027 is 28 March.
    expect(entry('holy-spirit').feast!.inYear(2027), DateTime(2027, 5, 16));
    expect(entry('divine-mercy').feast!.inYear(2027), DateTime(2027, 4, 4));
    expect(entry('divine-mercy').feast!.nextStart(now), DateTime(2027, 3, 26));
    expect(entry('sacred-heart').feast!.inYear(2027), DateTime(2027, 6, 4));
    expect(entry('holy-family').feast!.inYear(2027), DateTime(2027, 12, 26));
    expect(entry('holy-family').feast!.inYear(2033), DateTime(2033, 12, 30));
    expect(entry('undoer-of-knots').feast, isNull);

    final List<NovenaEntry> sorted = NovenaCatalogue.byFeast(now);
    expect(sorted.first.key, 'st-joseph');
    expect(sorted.last.key, 'undoer-of-knots');
    for (int i = 1; i < sorted.length - 1; i++) {
      expect(
        sorted[i - 1].feast!
            .nextFeast(now)
            .isAfter(sorted[i].feast!.nextFeast(now)),
        isFalse,
      );
    }
    expect(
      entry('st-joseph').feast!.nextFeast(DateTime(2027, 3, 19)),
      DateTime(2028, 3, 19),
    );
  });

  test('feast reminders are optional and arrive nine days before at 9:00', () {
    expect(plan(<String>{}), isEmpty);
    final List<PlannedReminder> r = plan(<String>{'st-joseph'});
    expect(r.length, 1);
    expect(r.single.kind, ReminderKind.novenaStart);
    expect(r.single.when, DateTime(2027, 3, 10, 9));
    expect(r.single.payload, 'open:journeys/novena-st-joseph');
    expect(r.single.id, inInclusiveRange(9900, 9919));

    now = DateTime(2027, 3, 10, 9);
    expect(plan(<String>{'st-joseph'}).single.when, DateTime(2028, 3, 10, 9));
    expect(plan(<String>{'*'}, masterOn: false), isEmpty);
    expect(plan(<String>{'undoer-of-knots'}), isEmpty);
  });

  test('every feast novena schedules exactly nine days beforehand', () {
    for (final NovenaEntry n in NovenaCatalogue.entries) {
      final NovenaFeast? f = n.feast;
      if (f == null) continue;
      final List<NovenaStartReminder> r = NovenaCatalogue.startReminders(
        now: DateTime(2027, 1, 1),
        chosen: <String>{n.key},
      );
      expect(r.length, 1, reason: n.key);
      final DateTime feast = f.nextFeast(r.single.when);
      expect(DayMath.daysBetween(r.single.when, feast), 9, reason: n.key);
      expect(r.single.when.hour, 9);
    }
  });

  test('novenas starting on the same day share one reminder', () {
    now = DateTime(2027, 12, 1, 8);
    final List<PlannedReminder> r = plan(<String>{
      'infant-of-prague',
      'christmas-st-andrew',
    });
    expect(r.length, 1);
    expect(r.single.when, DateTime(2027, 12, 16, 9));
    expect(r.single.payload, 'open:journeys/catalogue');
    expect(r.single.body, contains('Infant of Prague'));
    expect(r.single.body, contains('Christmas novena'));
  });

  JourneyDefinition customJourney(String id, int base, int capacity) =>
      JourneyDefinition(
        id: id,
        title: const <String, String>{'en': 'Custom'},
        summary: const <String, String>{'en': 'Custom'},
        intro: const <String, String>{'en': 'Custom'},
        completion: const <String, String>{'en': 'Custom'},
        days: List<JourneyDay>.filled(
          30,
          const JourneyDay(
            title: <String, String>{'en': 'Day'},
            prayer: <String, String>{'en': 'Prayer'},
          ),
        ),
        reminderBase: base,
        reminderCapacity: capacity,
      );

  test('existing novena, feast, Lent and catalogue reminders do not clash', () {
    expect(Journeys.start('novena', optionId: 'family'), isTrue);
    expect(Journeys.start('novena-st-jude'), isTrue);
    final List<PlannedReminder> r = ReminderPlanner.build(
      ReminderSettings(
        journeys: <JourneyReminder>[
          ...Journeys.reminders(),
          JourneyReminder(
            definition: customJourney('test-lent', 9920, 40),
            progress: Journeys.progress('novena')!,
            minute: 10 * 60,
          ),
        ],
        novenaFeastStarts: <String>{'*'},
      ),
      now,
    );
    expect(r.map((PlannedReminder p) => p.id).toSet().length, r.length);
    expect(r.length, lessThanOrEqualTo(ReminderPlanner.maxPending));
    final List<int> original = r
        .where((PlannedReminder p) => p.payload == 'open:journeys/novena')
        .map((PlannedReminder p) => p.id)
        .toList();
    expect(original, <int>[for (int i = 0; i < 9; i++) 9900 + i]);
    final List<PlannedReminder> starts = r
        .where((PlannedReminder p) => p.kind == ReminderKind.novenaStart)
        .toList();
    expect(starts, isNotEmpty);
    expect(starts.first.id, 9909);
    for (final PlannedReminder p in starts) {
      expect(inRange(p.id, 9900, 9919) || inRange(p.id, 13000, 13099), isTrue);
    }
    final List<PlannedReminder> daily = r
        .where(
          (PlannedReminder p) => p.payload == 'open:journeys/novena-st-jude',
        )
        .toList();
    expect(daily.length, 9);
    for (final PlannedReminder p in daily) {
      expect(p.id, inInclusiveRange(13100, 13199));
    }
    expect(
      r.where((PlannedReminder p) => p.payload == 'open:journeys/test-lent'),
      isNotEmpty,
    );
    expect(r.any((PlannedReminder p) => inRange(p.id, 9920, 9959)), isTrue);
    for (final PlannedReminder p in r) {
      expect(p.id, isNot(9999));
      expect(inRange(p.id, 12000, 12099), isFalse);
      // 9900 to 9919 is the shared journey range.
      expect(
        ReminderIds.kindOf(p.id),
        inRange(p.id, 9900, 9919) ? ReminderKind.journey : p.kind,
      );
    }
  });

  test('feast reminders use the overflow range when 9900 to 9919 is full', () {
    Journeys.start('novena', optionId: 'family');
    final List<JourneyReminder> journeys = <JourneyReminder>[];
    // The planner looks 14 days ahead. Two journeys modelled on the original
    // range fill all twenty identifiers.
    for (int i = 0; i < 2; i++) {
      journeys.add(
        JourneyReminder(
          definition: customJourney(
            i == 0 ? 'novena' : 'second',
            i == 0 ? 9900 : 9910,
            i == 0 ? 10 : 10,
          ),
          progress: Journeys.progress('novena')!,
          minute: 7 * 60,
        ),
      );
    }
    final List<PlannedReminder> r = ReminderPlanner.build(
      ReminderSettings(
        journeys: journeys,
        novenaFeastStarts: <String>{'st-joseph'},
      ),
      now,
    );
    final Set<int> occupied = <int>{
      for (final PlannedReminder p in r)
        if (p.kind != ReminderKind.novenaStart) p.id,
    };
    for (int i = 9900; i <= 9919; i++) {
      expect(occupied, contains(i));
    }
    final PlannedReminder feast = r.singleWhere(
      (PlannedReminder p) => p.kind == ReminderKind.novenaStart,
    );
    expect(feast.id, 13000);
    expect(ReminderIds.kindOf(feast.id), ReminderKind.novenaStart);
  });

  test('saved feast reminder choices can be changed and cleared', () {
    NovenaCatalogue.setAll(true);
    expect(NovenaCatalogue.reminderOn('st-joseph'), isTrue);
    NovenaCatalogue.setReminder('st-joseph', false);
    expect(NovenaCatalogue.allReminders, isFalse);
    expect(NovenaCatalogue.reminderOn('st-joseph'), isFalse);
    expect(NovenaCatalogue.reminderOn('st-jude'), isTrue);

    final List<PlannedReminder> r = plan(NovenaCatalogue.selected);
    expect(
      r.any(
        (PlannedReminder p) => p.payload == 'open:journeys/novena-st-joseph',
      ),
      isFalse,
    );

    ReminderStore.allOff();
    expect(NovenaCatalogue.selected, isEmpty);
    AppStorage.setStrQuiet(NovenaCatalogue.storageKey, 'not json');
    expect(NovenaCatalogue.selected, isEmpty);
  });

  test('missing translations fall back to English for each novena', () {
    final Map<String, dynamic> en =
        jsonDecode(novenaDataEn) as Map<String, dynamic>;
    final Map<String, String> raw = <String, String>{
      'es': novenaDataEs,
      'fr': novenaDataFr,
      'pt': novenaDataPt,
      'it': novenaDataIt,
    };
    for (final String lang in raw.keys) {
      UiCopy.debugSystemCode = lang;
      final Map<String, dynamic> translated =
          jsonDecode(raw[lang]!) as Map<String, dynamic>;
      for (final NovenaEntry n in NovenaCatalogue.entries) {
        final dynamic source = translated[n.key] ?? en[n.key];
        expect(
          JourneyText.resolve(n.journey.title),
          source['title'],
          reason: '$lang ${n.key}',
        );
        expect(JourneyText.resolve(n.journey.summary), source['summary']);
        for (int i = 0; i < 9; i++) {
          expect(
            JourneyText.resolve(n.journey.days[i].title),
            source['days'][i][0],
          );
          final String prayer = JourneyText.resolve(n.journey.days[i].prayer);
          expect(prayer, source['days'][i][1]);
          expect(prayer.trim(), isNotEmpty);
        }
        for (final String key in NovenaStrings.all.keys) {
          expect(NovenaStrings.t(key).trim(), isNotEmpty, reason: key);
        }
      }
    }
    for (final String lang in <String>['es', 'fr', 'pt', 'it']) {
      expect(
        JourneyText.resolve(const <String, String>{
          'en': 'English prayer',
        }, language: lang),
        'English prayer',
      );
      expect(
        JourneyText.resolve(<String, String>{
          'en': 'English prayer',
          lang: '  ',
        }, language: lang),
        'English prayer',
      );
    }
  });

  testWidgets('catalogue browses by intention and by feast', (
    WidgetTester tester,
  ) async {
    await show(tester, const NovenaCatalogueScreen());
    expect(find.byKey(const Key('catalogue-divine-mercy')), findsOneWidget);

    await tester.tap(find.byKey(const Key('novena-intention')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Healing').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('catalogue-st-peregrine')), findsOneWidget);
    expect(find.byKey(const Key('catalogue-divine-mercy')), findsNothing);

    await tester.tap(find.text('By feast'));
    await tester.pumpAndSettle();
    final double joseph = tester
        .getTopLeft(find.byKey(const Key('catalogue-st-joseph')))
        .dy;
    final double anthony = tester
        .getTopLeft(find.byKey(const Key('catalogue-st-anthony')))
        .dy;
    expect(joseph, lessThan(anthony));
    expect(find.byKey(const Key('novena-intention')), findsNothing);
    expect(find.textContaining('Suggested start'), findsWidgets);

    await tester.tap(find.byKey(const Key('catalogue-st-joseph')));
    await tester.pumpAndSettle();
    expect(find.byType(JourneyScreen), findsOneWidget);
    expect(
      find.byKey(const Key('novena-feast-reminder-st-joseph')),
      findsOneWidget,
    );
    final Finder start = find.byKey(const Key('journey-start'));
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(Journeys.progress('novena-st-joseph'), isNotNull);
  });

  testWidgets('Pray tab and Today show an active catalogue novena', (
    WidgetTester tester,
  ) async {
    Journeys.start('novena-st-rita', remindersOn: false);
    await show(
      tester,
      const Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: <Widget>[ContinueJourneyCard(), JourneysSection()],
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('pray-all-novenas')), findsOneWidget);
    expect(
      find.byKey(const Key('pray-journey-novena-st-rita')),
      findsOneWidget,
    );
    expect(find.text('St Rita of Cascia'), findsNWidgets(2));
    await tester.ensureVisible(find.byKey(const Key('pray-all-novenas')));
    await tester.tap(find.byKey(const Key('pray-all-novenas')));
    await tester.pumpAndSettle();
    expect(find.byType(NovenaCatalogueScreen), findsOneWidget);
  });
}
