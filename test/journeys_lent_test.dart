import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/day_clock.dart';
import 'package:catholic_prayer/core/day_math.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/lent_journey.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/journeys.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/reminder_plan.dart';
import 'package:catholic_prayer/screens/journey_screen.dart';
import 'package:catholic_prayer/widgets/continue_journey_card.dart';
import 'package:catholic_prayer/widgets/journeys_section.dart';
import 'package:catholic_prayer/widgets/lent_offer_card.dart';
import 'package:catholic_prayer/widgets/paywall_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime now;

  void clear() {
    for (final String key in <String>[
      Journeys.storageKey,
      'prayer_journey_prayed_v1_lent',
    ]) {
      AppStorage.setStrQuiet(key, null);
    }
  }

  setUp(() {
    clear();
    now = DateTime(2027, 2, 10, 6);
    DayClock.instance.clock = () => now;
    Entitlement.instance.debugSet(complete: false);
  });

  tearDown(() {
    clear();
    DayClock.instance.clock = DateTime.now;
    Entitlement.instance.debugReset();
  });

  bool startLent() =>
      Journeys.start('lent', optionId: 'prayer', remindersOn: true);
  bool startNovena() =>
      Journeys.start('novena', optionId: 'family', remindersOn: true);

  List<PlannedReminder> plan() => ReminderPlanner.build(
    ReminderSettings(journeys: Journeys.reminders()),
    now,
  ).where((PlannedReminder r) => r.kind == ReminderKind.journey).toList();

  Future<void> show(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: child));
    await tester.pumpAndSettle();
  }

  Future<void> home(WidgetTester tester) => show(
    tester,
    Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            ContinueJourneyCard(now: now),
            LentOfferCard(now: now),
            JourneysSection(now: now),
          ],
        ),
      ),
    ),
  );

  test('novena advances once a day and completes after nine prayers', () {
    expect(Journeys.start('novena'), isFalse);
    expect(Journeys.start('novena', customText: '  Peace at home  '), isTrue);
    expect(Journeys.progress('novena')!.customText, 'Peace at home');
    expect(startNovena(), isFalse, reason: 'an active novena is kept');

    for (int day = 1; day <= 9; day++) {
      expect(Journeys.canPray('novena'), isTrue);
      expect(Journeys.markPrayed('novena', day: day + 1), isFalse);
      expect(Journeys.markPrayed('novena', day: day), isTrue);
      expect(Journeys.markPrayed('novena', day: day), isFalse);
      expect(Journeys.progress('novena')!.completed, day);
      // A missed day does not reset the novena.
      now = DayMath.addDays(now, day == 3 ? 2 : 1);
    }
    final JourneyDefinition d = Journeys.byId('novena')!;
    expect(Journeys.progress('novena')!.isComplete(d), isTrue);
    expect(Journeys.active, isEmpty);
    expect(Journeys.reminders(), isEmpty);
    expect(startNovena(), isTrue);
    expect(Journeys.progress('novena')!.completed, 0);
  });

  test('novena and Lent reminders use separate id ranges', () {
    Entitlement.instance.debugSet(complete: true);
    expect(startNovena(), isTrue);
    expect(startLent(), isTrue);
    final List<PlannedReminder> all = plan();
    final List<PlannedReminder> n = all
        .where((PlannedReminder r) => r.payload == 'open:journeys/novena')
        .toList();
    final List<PlannedReminder> l = all
        .where((PlannedReminder r) => r.payload == 'open:journeys/lent')
        .toList();
    expect(n.map((PlannedReminder r) => r.id), <int>[
      for (int i = 0; i < 9; i++) 9900 + i,
    ]);
    expect(l, isNotEmpty);
    expect(l.first.id, 9920);
    for (final PlannedReminder r in l) {
      expect(r.id, inInclusiveRange(9920, 9959));
      expect(r.when.weekday, isNot(DateTime.sunday));
      expect(r.when.isBefore(DateTime(2027, 3, 28)), isTrue);
    }
    expect(<int>{for (final PlannedReminder r in all) r.id}.length, all.length);

    Journeys.markPrayed('novena');
    expect(
      plan().any(
        (PlannedReminder r) =>
            r.payload == 'open:journeys/novena' && DayMath.sameDay(r.when, now),
      ),
      isFalse,
    );
    Journeys.setReminders('novena', false);
    Journeys.setReminders('lent', false);
    expect(plan(), isEmpty);
  });

  test('Lent links open the new journey and old routes stay unchanged', () {
    const DeepLink lent = DeepLink(LinkKind.prayerJourney, 'lent');
    expect(DeepLinks.parseRoute('catholicprayerlife://journeys/lent'), lent);
    expect(DeepLinks.parseRoute('/journeys/lent/'), lent);
    expect(
      DeepLinks.parseRoute('https://www.modernlife.studio/journeys/lent'),
      lent,
    );
    expect(NotificationService.linkForPayload(LentJourney.lent.payload), lent);
    expect(
      NotificationService.linkForPayload('open:journeys/novena'),
      const DeepLink(LinkKind.prayerJourney, 'novena'),
    );
    expect(
      NotificationService.linkForPayload('open:journey'),
      const DeepLink(LinkKind.page, 'journey'),
    );
    for (final String route in <String>[
      'catholicprayerlife://lent',
      '/lent',
      'https://modernlife.studio/lent',
      'catholicprayerlife://easter',
    ]) {
      expect(DeepLinks.parseRoute(route), const DeepLink(LinkKind.lent));
    }
    expect(
      DeepLinks.parseRoute('https://modernlife.studio/open/prayer/cpl-0077'),
      const DeepLink(LinkKind.prayer, 'cpl-0077'),
    );
    expect(
      DeepLinks.parseRoute('https://modernlife.studio/need/healing'),
      const DeepLink(LinkKind.need, 'healing'),
    );
    expect(
      DeepLinks.parseRoute('https://modernlife.studio/advent'),
      const DeepLink(LinkKind.advent),
    );
    expect(DeepLinks.parseRoute('https://example.com/journeys/lent'), isNull);
    expect(DeepLinks.parseRoute('/journeys/lent/extra'), isNull);
  });

  test('Lent 2027 has forty prayer days and Sunday rest', () {
    final JourneyDefinition d = Journeys.byId('lent')!;
    expect(d.availableFrom, DateTime(2027, 2, 10));
    expect(d.availableUntil, DateTime(2027, 3, 28));
    expect(d.length, 40);
    expect(d.restDays.length, 7);
    expect(d.restWeekdays, <int>{DateTime.sunday});

    now = DateTime(2027, 2, 9, 23, 59);
    expect(startLent(), isTrue, reason: 'people may prepare during the offer');
    expect(Journeys.markPrayed('lent'), isFalse);
    expect(
      plan().every(
        (PlannedReminder r) => !r.when.isBefore(DateTime(2027, 2, 10)),
      ),
      isTrue,
    );
    Journeys.end('lent');

    Entitlement.instance.debugSet(complete: true);
    now = DateTime(2027, 2, 10, 8);
    expect(startLent(), isTrue);
    int prayed = 0;
    for (
      DateTime day = d.availableFrom!;
      !day.isAfter(DateTime(2027, 3, 27));
      day = DayMath.addDays(day, 1)
    ) {
      now = DateTime(day.year, day.month, day.day, 8);
      final JourneyDay content = d.days[d.calendarIndex(now)];
      expect(content.reflection!['en'], isNotEmpty);
      expect(content.source!.url, startsWith('https://www.vatican.va/'));
      if (now.weekday == DateTime.sunday) {
        expect(Journeys.canPray('lent'), isFalse);
        expect(Journeys.markPrayed('lent'), isFalse);
        expect(d.restContent(now), isNotNull);
        expect(Journeys.progress('lent')!.completed, prayed);
      } else {
        final String label = content.label?['en'] ?? '';
        if (now.weekday == DateTime.friday && now.month == 3 && now.day == 19) {
          expect(label, contains('Saint Joseph'));
        } else if (now.weekday == DateTime.friday) {
          expect(label, contains('Stations'));
          expect(label.toLowerCase(), contains('abstinence'));
        }
        if (!now.isBefore(DateTime(2027, 3, 22))) {
          expect(label, contains('Holy Week'));
        }
        expect(Journeys.markPrayed('lent', day: prayed + 1), isTrue);
        prayed++;
      }
    }
    expect(prayed, 40);
    expect(Journeys.progress('lent')!.isComplete(d), isTrue);
    now = DateTime(2027, 3, 28, 8);
    expect(d.restContent(now)!.title['en'], 'Easter Sunday');
    expect(Journeys.canPray('lent'), isFalse);
    now = DateTime(2027, 3, 29, 8);
    expect(Journeys.canPray('lent'), isFalse);
    expect(Journeys.active, isEmpty);
  });

  test('Lent is hidden before its offer and cannot be started then', () {
    now = DateTime(2027, 2, 2, 23, 59);
    expect(startLent(), isFalse);
    expect(LentOfferCard.visible(now), isFalse);
  });

  test('seven free prayer days, then Complete unlocks Lent', () {
    expect(startLent(), isTrue);
    int count = 0;
    while (count < 7) {
      if (now.weekday != DateTime.sunday) {
        expect(Journeys.isLocked('lent'), isFalse);
        expect(Journeys.markPrayed('lent'), isTrue);
        expect(
          Journeys.isLocked('lent'),
          isFalse,
          reason: 'today’s free prayer remains readable',
        );
        count++;
      }
      expect(
        plan()
            .where((PlannedReminder r) => r.payload == 'open:journeys/lent')
            .length,
        7 - count,
      );
      now = DateTime(now.year, now.month, now.day + 1, 6);
    }
    expect(now, DateTime(2027, 2, 18, 6));
    expect(Journeys.isLocked('lent'), isTrue);
    expect(Journeys.markPrayed('lent'), isFalse);
    expect(plan(), isEmpty);

    Journeys.end('lent');
    expect(startLent(), isTrue);
    expect(
      Journeys.isLocked('lent'),
      isTrue,
      reason: 'restarting does not reset the free days',
    );

    Entitlement.instance.debugSet(complete: true);
    expect(Journeys.isLocked('lent'), isFalse);
    expect(Journeys.markPrayed('lent'), isTrue);
    Entitlement.instance.debugSet(complete: false);
    now = DateTime(2027, 2, 19, 6);
    expect(Journeys.isLocked('lent'), isTrue);
  });

  testWidgets('Today and Lent screens follow the seasonal dates', (
    WidgetTester tester,
  ) async {
    now = DateTime(2027, 2, 2, 12);
    await home(tester);
    expect(find.byKey(const Key('today-lent-offer')), findsNothing);
    expect(find.byKey(const Key('today-lent-start')), findsNothing);
    expect(find.byKey(const Key('pray-journey-lent')), findsNothing);

    for (final int day in <int>[3, 9]) {
      now = DateTime(2027, 2, day, 12);
      await tester.pumpWidget(const SizedBox.shrink());
      await home(tester);
      expect(find.byKey(const Key('today-lent-offer')), findsOneWidget);
    }

    now = DateTime(2027, 2, 10, 12);
    await tester.pumpWidget(const SizedBox.shrink());
    await home(tester);
    expect(find.byKey(const Key('today-lent-offer')), findsNothing);
    expect(find.byKey(const Key('today-lent-start')), findsOneWidget);

    await tester.tap(find.byKey(const Key('today-lent-start')));
    await tester.pumpAndSettle();
    expect(find.byType(JourneyScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('journey-option-prayer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('journey-start')));
    await tester.pumpAndSettle();
    expect(find.text('A change of heart'), findsOneWidget);
    await tester.tap(find.byKey(const Key('journey-prayed')));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await home(tester);
    expect(find.byKey(const Key('today-continue-journey')), findsOneWidget);
    expect(find.byKey(const Key('today-lent-start')), findsNothing);

    Journeys.end('lent');
    await tester.pumpWidget(const SizedBox.shrink());
    await home(tester);
    expect(find.byKey(const Key('today-continue-journey')), findsNothing);

    now = DateTime(2027, 3, 29, 12);
    await tester.pumpWidget(const SizedBox.shrink());
    await home(tester);
    expect(find.byKey(const Key('today-lent-start')), findsNothing);
  });

  testWidgets('Sunday shows a rest reflection and Easter remains available', (
    WidgetTester tester,
  ) async {
    expect(startLent(), isTrue);
    now = DateTime(2027, 2, 14, 12);
    await show(tester, const JourneyScreen(journeyId: 'lent'));
    expect(find.text('Sunday rest'), findsOneWidget);
    expect(find.text('The first Sunday of Lent'), findsOneWidget);
    expect(find.byKey(const Key('journey-prayed')), findsNothing);
    expect(Journeys.progress('lent')!.completed, 0);

    Entitlement.instance.debugSet(complete: true);
    now = DateTime(2027, 3, 27, 12);
    expect(Journeys.markPrayed('lent', day: 40), isTrue);
    now = DateTime(2027, 3, 28, 12);
    await tester.pumpWidget(const SizedBox.shrink());
    await show(tester, const JourneyScreen(journeyId: 'lent'));
    expect(find.text('Easter Sunday'), findsWidgets);
  });

  testWidgets('locked Lent day hides its content and opens the paywall', (
    WidgetTester tester,
  ) async {
    expect(startLent(), isTrue);
    for (int count = 0; count < 7;) {
      if (Journeys.markPrayed('lent')) count++;
      now = DateTime(now.year, now.month, now.day + 1, 12);
    }
    Entitlement.instance.debugSet(complete: false, price: '£4.99');
    await show(tester, const JourneyScreen(journeyId: 'lent'));
    expect(find.byKey(const Key('journey-locked')), findsOneWidget);
    expect(find.byKey(const Key('journey-reflection')), findsNothing);
    expect(find.byKey(const Key('journey-prayed')), findsNothing);
    await tester.tap(find.byKey(const Key('journey-unlock')));
    await tester.pumpAndSettle();
    expect(find.byType(PaywallSheet), findsOneWidget);
    Entitlement.instance.debugSet(complete: true);
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(PaywallSheet))).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('journey-locked')), findsNothing);
    expect(find.byKey(const Key('journey-reflection')), findsOneWidget);
  });

  testWidgets('completed novena shows its completion screen', (
    WidgetTester tester,
  ) async {
    expect(startNovena(), isTrue);
    for (int i = 0; i < 9; i++) {
      expect(Journeys.markPrayed('novena'), isTrue);
      now = DateTime(now.year, now.month, now.day + 1, 6);
    }
    await show(tester, const JourneyScreen());
    expect(find.byKey(const Key('journey-completed')), findsOneWidget);
  });
}
