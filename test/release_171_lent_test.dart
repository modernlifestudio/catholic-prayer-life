import 'dart:io';

import 'package:catholic_prayer/core/app_colors.dart';
import 'package:catholic_prayer/core/day_clock.dart';
import 'package:catholic_prayer/core/day_math.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/lent_journey.dart';
import 'package:catholic_prayer/core/liturgical_theme.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/church_calendar.dart';
import 'package:catholic_prayer/data/journeys.dart';
import 'package:catholic_prayer/data/lent_practices.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/prayer_chain.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/reminder_plan.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/screens/prayer_chain_detail_screen.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:catholic_prayer/screens/today_screen.dart';
import 'package:catholic_prayer/widgets/app_switch.dart';
import 'package:catholic_prayer/widgets/lent_daily.dart';
import 'package:catholic_prayer/widgets/liturgical_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder key(String k) => find.byKey(Key(k));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime now;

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
    now = DateTime(2027, 2, 10, 6);
    DayClock.instance.clock = () => now;
    Entitlement.instance.debugSet(complete: false);
    NotificationService.instance.debugFakePlatform(granted: true);
    NotificationService.instance.debugNow = now;
  });

  tearDown(() {
    UiCopy.debugSystemCode = null;
    AppColors.dark = false;
    DayClock.instance.clock = DateTime.now;
    Entitlement.instance.debugReset();
    NotificationService.instance.debugReset();
  });

  Future<void> show(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(430, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(MaterialApp(home: child));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  List<PlannedReminder> friday([DateTime? at]) {
    final DateTime t = at ?? now;
    return ReminderPlanner.build(
      NotificationService.currentSettings(now: t),
      t,
    ).where((PlannedReminder r) => r.kind == ReminderKind.lentFriday).toList();
  }

  test('Lent card uses the existing journey dates through Easter', () {
    final JourneyDefinition d = LentJourney.lent;
    expect(d.availableFrom, DateTime(2027, 2, 10));
    expect(
      LentPractices.inSeason(DayMath.addDays(d.availableFrom!, -1)),
      isFalse,
    );
    expect(LentPractices.inSeason(DateTime(2027, 2, 10)), isTrue);
    expect(LentPractices.inSeason(DateTime(2027, 3, 28, 23, 59)), isTrue);
    expect(LentPractices.inSeason(DateTime(2027, 3, 29)), isFalse);
    expect(
      identical(
        LentPractices.content(DateTime(2027, 2, 14)),
        d.restContent(DateTime(2027, 2, 14)),
      ),
      isTrue,
    );
  });

  testWidgets('home shows one Lent card before and after starting', (
    WidgetTester tester,
  ) async {
    now = DateTime(2027, 2, 9, 12);
    AppStorage.setOnboardSeen();
    debugResetWelcomeBack();
    await show(tester, TodayScreen(now: now));
    expect(key('today-lent-daily'), findsNothing);
    expect(key('today-lent-offer'), findsOneWidget);

    now = DateTime(2027, 2, 11, 12);
    for (final bool dark in <bool>[false, true]) {
      AppColors.dark = dark;
      await show(tester, TodayScreen(now: now));
      expect(key('today-lent-daily'), findsOneWidget);
      expect(key('today-lent-start'), findsNothing);
      final LookCard card = tester.widget<LookCard>(key('today-lent-daily'));
      expect(
        card.palette.accent,
        LiturgicalTheme.paletteFor(now, dark: dark).accent,
      );
    }
    AppColors.dark = false;

    final JourneyDay day = LentPractices.content(now);
    expect(find.text('Lent · Day 2 of 40'), findsOneWidget);
    await tester.ensureVisible(key('today-lent-daily'));
    await tester.tap(key('today-lent-daily'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(key('journey-reflection')).data,
      JourneyText.resolve(day.reflection),
    );
    // Reading does not start the journey or record a prayer.
    expect(Journeys.progress('lent'), isNull);
    expect(SpiritualDays.load(), isEmpty);

    await tester.ensureVisible(key('journey-option-prayer'));
    await tester.tap(key('journey-option-prayer'));
    await tester.pump();
    await tester.ensureVisible(key('journey-start'));
    await tester.tap(key('journey-start'));
    await tester.pumpAndSettle();
    expect(Journeys.progress('lent'), isNotNull);
    expect(key('journey-reflection'), findsOneWidget);

    await show(tester, TodayScreen(now: now));
    expect(key('today-lent-daily'), findsOneWidget);
    expect(key('today-continue-journey'), findsNothing);

    Journeys.start('novena', optionId: 'family', remindersOn: false);
    Journeys.focus('novena');
    // Starting the novena makes it the most recent journey.
    await show(tester, TodayScreen(now: now));
    expect(key('today-lent-daily'), findsOneWidget);
    expect(key('today-continue-journey'), findsOneWidget);
    Journeys.end('novena');

    now = DateTime(2027, 3, 28, 12);
    await show(tester, TodayScreen(now: now));
    expect(key('today-lent-daily'), findsOneWidget);
    expect(
      find.descendant(
        of: key('today-lent-daily'),
        matching: find.text('Easter Sunday'),
      ),
      findsOneWidget,
    );

    now = DateTime(2027, 3, 29, 12);
    await show(tester, TodayScreen(now: now));
    expect(key('today-lent-daily'), findsNothing);

    // The last home screen can start the trial product lookup after the
    // earlier pumps. Let its 20-second timeout finish before the test ends.
    await tester.pump(const Duration(seconds: 21));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 21));
  });

  testWidgets('an unstarted locked day keeps the existing paywall', (
    WidgetTester tester,
  ) async {
    expect(
      Journeys.start('lent', optionId: 'prayer', remindersOn: false),
      isTrue,
    );
    for (int count = 0; count < 7;) {
      if (Journeys.markPrayed('lent')) count++;
      now = DayMath.addDays(now, 1);
    }
    Journeys.end('lent');
    expect(Journeys.isLocked('lent'), isTrue);
    await show(
      tester,
      Scaffold(
        body: SingleChildScrollView(child: HomeJourneyCards(now: now)),
      ),
    );
    await tester.tap(key('today-lent-daily'));
    await tester.pumpAndSettle();
    expect(key('journey-locked'), findsOneWidget);
    expect(key('journey-reflection'), findsNothing);
    expect(key('lent-tracker'), findsOneWidget);
  });

  testWidgets('fasting and almsgiving count once in the prayer chain', (
    WidgetTester tester,
  ) async {
    SpiritualDays.record(DateTime(2027, 2, 9));
    await show(tester, const Scaffold(body: LentPracticesTracker()));
    expect(LentPractices.count(LentPractice.fasting), 0);

    await tester.tap(key('lent-track-fasting'));
    await tester.pump();
    expect(LentPractices.done(LentPractice.fasting, now), isTrue);
    expect(SpiritualDays.prayedOn(now), isTrue);

    await tester.tap(key('lent-track-almsgiving'));
    await tester.pump();
    expect(LentPractices.done(LentPractice.almsgiving, now), isTrue);
    expect(SpiritualDays.load().length, 2);
    expect(PrayerChain.compute(now).days, 2);
    expect(
      tester.widget<Text>(key('lent-track-totals')).data,
      'This Lent: 1 fasting · 1 almsgiving',
    );

    await tester.tap(key('lent-track-fasting'));
    await tester.pump();
    expect(LentPractices.done(LentPractice.fasting, now), isFalse);
    expect(SpiritualDays.load(), hasLength(2));

    await tester.tap(key('lent-track-chain'));
    await tester.pumpAndSettle();
    expect(find.byType(PrayerChainDetailScreen), findsOneWidget);

    now = DateTime(2027, 2, 14, 12);
    await show(tester, const Scaffold(body: LentPracticesTracker()));
    expect(key('lent-track-fasting'), findsNothing);
    expect(key('lent-track-almsgiving'), findsOneWidget);
    expect(LentPractices.set(LentPractice.fasting, true), isFalse);

    for (final DateTime outside in <DateTime>[
      DateTime(2027, 2, 9),
      DateTime(2027, 3, 29),
    ]) {
      expect(
        LentPractices.set(LentPractice.almsgiving, true, now: outside),
        isFalse,
      );
    }
    expect(SpiritualDays.prayedOn(DateTime(2027, 3, 29)), isFalse);
  });

  test('Friday reminders are off by default and cover only Lent Fridays', () {
    expect(LentPractices.fridayReminderOn, isFalse);
    expect(friday(), isEmpty);

    AppStorage.setFlag(LentPractices.fridayReminderKey, true);
    final List<PlannedReminder> first = friday();
    expect(first.map((PlannedReminder r) => r.when), <DateTime>[
      DateTime(2027, 2, 12, 8),
      DateTime(2027, 2, 12, 15),
      DateTime(2027, 2, 19, 8),
      DateTime(2027, 2, 19, 15),
    ]);
    for (final PlannedReminder r in first) {
      expect(r.id, inInclusiveRange(18000, 18099));
      expect(ReminderIds.kindOf(r.id), ReminderKind.lentFriday);
      expect(r.payload, LentJourney.lent.payload);
    }

    // Enabled early, before Lent begins.
    final List<PlannedReminder> early = friday(DateTime(2026, 12, 30, 9));
    expect(early, hasLength(2));
    expect(early.first.when, DateTime(2027, 2, 12, 8));

    // Saint Joseph is a solemnity: no abstinence reminder.
    final List<PlannedReminder> joseph = friday(DateTime(2027, 3, 19, 6));
    expect(
      joseph
          .where((PlannedReminder r) => r.when.day == 19)
          .map((PlannedReminder r) => r.when.hour),
      <int>[15],
    );

    expect(friday(DateTime(2027, 3, 26, 16)), isEmpty);
    expect(friday(DateTime(2027, 3, 28)), isEmpty);

    final List<PlannedReminder> paused = ReminderPlanner.build(
      ReminderSettings(lentFridayOn: true, pausedUntil: DateTime(2027, 2, 20)),
      now,
    ).where((PlannedReminder r) => r.kind == ReminderKind.lentFriday).toList();
    expect(paused, isEmpty);

    ReminderStore.setMasterOn(false);
    expect(friday(), isEmpty);
    ReminderStore.setMasterOn(true);

    ReminderStore.allOff();
    expect(LentPractices.fridayReminderOn, isFalse);
    expect(friday(), isEmpty);
  });

  testWidgets('Settings turns the Friday reminders on and off', (
    WidgetTester tester,
  ) async {
    await show(tester, const SettingsScreen());
    await tester.ensureVisible(key('lent-friday-switch'));
    expect(tester.widget<AppSwitch>(key('lent-friday-switch')).value, isFalse);

    await tester.tap(key('lent-friday-switch'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(LentPractices.fridayReminderOn, isTrue);
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pump();
    expect(tester.widget<AppSwitch>(key('lent-friday-switch')).value, isTrue);
    expect(
      NotificationService.instance.debugPending.values.where(
        (PlannedReminder r) => r.kind == ReminderKind.lentFriday,
      ),
      hasLength(4),
    );

    await tester.tap(key('lent-friday-switch'));
    await tester.pumpAndSettle();
    expect(LentPractices.fridayReminderOn, isFalse);
    expect(
      NotificationService.instance.debugPending.values.where(
        (PlannedReminder r) => r.kind == ReminderKind.lentFriday,
      ),
      isEmpty,
    );

    NotificationService.instance.debugFakePlatform(granted: false);
    await tester.tap(key('lent-friday-switch'));
    await tester.pumpAndSettle();
    expect(LentPractices.fridayReminderOn, isFalse);
  });

  test('new Lent text is translated into all five languages', () {
    for (final MapEntry<String, List<String>> e
        in LentPractices.texts.entries) {
      expect(e.value, hasLength(5), reason: e.key);
      for (final String s in e.value) {
        expect(s.trim(), isNotEmpty, reason: e.key);
      }
    }
  });
}
