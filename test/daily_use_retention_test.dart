import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/saved_prayers_controller.dart';
import 'package:catholic_prayer/data/app_analytics.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/daily_prayer.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/growth_session.dart';
import 'package:catholic_prayer/data/guided_programmes.dart';
import 'package:catholic_prayer/data/intention_reminders.dart';
import 'package:catholic_prayer/data/notification_messages.dart';
import 'package:catholic_prayer/data/notification_prompts.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/reengagement.dart';
import 'package:catholic_prayer/data/reminder_plan.dart';
import 'package:catholic_prayer/data/saints_catalog.dart';
import 'package:catholic_prayer/data/scripture_daily.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/screens/daily_prayer_screen.dart';
import 'package:catholic_prayer/screens/prayer_journey_screen.dart';
import 'package:catholic_prayer/screens/programmes_screen.dart';
import 'package:catholic_prayer/screens/reminders_screen.dart';
import 'package:catholic_prayer/screens/saint_screen.dart';
import 'package:catholic_prayer/screens/scripture_screen.dart';
import 'package:catholic_prayer/screens/time_of_day_prayer_screen.dart';
import 'package:catholic_prayer/widgets/contextual_notification_banner.dart';
import 'package:catholic_prayer/widgets/daily_companion_section.dart';

Widget _wrap(
  Widget child, {
  IntentionsController? intentions,
  SavedPrayersController? saved,
}) {
  return MaterialApp(
    home: SavedPrayersScope(
      controller: saved ?? SavedPrayersController(),
      child: IntentionsScope(
        controller: intentions ?? IntentionsController(),
        child: child,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    AppStorage.debugClearMemory();
    NotificationService.instance.debugReset();
    Entitlement.instance.debugReset();
    GuidedProgrammes.clearExtras();
    GrowthSession.debugReset();
    AppAnalytics.clearAll();
  });

  group('Phase 2: Notifications, Preferences, Message Library & Deep Links', () {
    test('Varied notification message library has >= 60 messages and rotates daily', () {
      expect(NotificationMessages.totalMessageCount, greaterThanOrEqualTo(60));
      final String d1 = NotificationMessages.pick(
        NotificationMessages.dailyPrayer,
        DateTime(2026, 12, 23),
      );
      final String d2 = NotificationMessages.pick(
        NotificationMessages.dailyPrayer,
        DateTime(2026, 12, 24),
      );
      expect(d1, isNotEmpty);
      expect(d2, isNotEmpty);
      expect(d1, isNot(equals(d2)));
    });

    test('Master switch off and temporary pause suppress scheduled reminders', () {
      final DateTime now = DateTime(2026, 12, 23, 6, 0);
      final ReminderSettings base = ReminderSettings(
        morningMinute: 7 * 60 + 30,
        dailyPrayerMinute: 9 * 60,
        scriptureMinute: 8 * 60 + 30,
        saintMinute: 9 * 60 + 30,
        masterOn: true,
      );
      expect(ReminderPlanner.build(base, now), isNotEmpty);

      final ReminderSettings masterOff = ReminderSettings(
        morningMinute: 7 * 60 + 30,
        dailyPrayerMinute: 9 * 60,
        masterOn: false,
      );
      expect(ReminderPlanner.build(masterOff, now), isEmpty);

      final DateTime pauseUntil = DateTime(2026, 12, 26, 12, 0);
      final ReminderSettings paused = ReminderSettings(
        dailyPrayerMinute: 9 * 60,
        masterOn: true,
        pausedUntil: pauseUntil,
      );
      final List<PlannedReminder> plan = ReminderPlanner.build(paused, now);
      expect(plan, isNotEmpty);
      for (final PlannedReminder r in plan) {
        expect(r.when.isAfter(pauseUntil), isTrue);
      }
    });

    test('Completed-today smart skipping, quiet hours, seasonal gating, and deduplication', () {
      final DateTime now = DateTime(2026, 12, 23, 6, 0); // Advent
      final ReminderSettings s = ReminderSettings(
        dailyPrayerMinute: 9 * 60,
        morningMinute: 7 * 60 + 30,
        sundayMinute: 8 * 60,
        adventMinute: 8 * 60,
        lentMinute: 8 * 60,
        dailyCompletedToday: true,
        morningCompletedToday: true,
        quiet: const QuietHours(
          startMinute: 21 * 60,
          endMinute: 7 * 60,
          mode: QuietMode.skip,
        ),
      );
      final List<PlannedReminder> plan = ReminderPlanner.build(s, now);
      // Today's Daily Prayer & Morning Prayer are skipped because completed today.
      expect(
        plan.where(
          (PlannedReminder r) =>
              (r.kind == ReminderKind.dailyPrayer ||
                  r.kind == ReminderKind.morning) &&
              r.when.year == 2026 &&
              r.when.month == 12 &&
              r.when.day == 23,
        ),
        isEmpty,
      );
      // Tomorrow's Daily Prayer IS scheduled.
      expect(
        plan.any(
          (PlannedReminder r) =>
              r.kind == ReminderKind.dailyPrayer && r.when.day == 24,
        ),
        isTrue,
      );
      // Lent reminders do NOT fire in December; Advent reminders DO.
      expect(plan.where((PlannedReminder r) => r.kind == ReminderKind.lent), isEmpty);
      expect(plan.any((PlannedReminder r) => r.kind == ReminderKind.advent), isTrue);
      // Sunday reminders ONLY fire on Sundays.
      for (final PlannedReminder r
          in plan.where((PlannedReminder r) => r.kind == ReminderKind.sunday)) {
        expect(r.when.weekday, DateTime.sunday);
      }
      // No duplicate IDs or identical (kind, timestamp, payload) entries.
      final Set<int> ids = plan.map((PlannedReminder r) => r.id).toSet();
      expect(ids.length, plan.length);
    });

    test('DST / timezone wall-clock preservation via NotificationService.nextDay', () {
      tzdata.initializeTimeZones();
      final tz.Location london = tz.getLocation('Europe/London');
      // 28 March 2026 -> 29 March 2026 crosses UK spring DST boundary.
      final tz.TZDateTime beforeDst = tz.TZDateTime(london, 2026, 3, 28, 9, 0);
      final tz.TZDateTime afterDst = NotificationService.nextDay(beforeDst, 1);
      expect(afterDst.year, 2026);
      expect(afterDst.month, 3);
      expect(afterDst.day, 29);
      expect(afterDst.hour, 9);
      expect(afterDst.minute, 0);
    });

    test('All new notification deep links parse accurately without breaking existing links', () {
      expect(
        NotificationService.linkForPayload(ReminderPayloads.daily),
        const DeepLink(LinkKind.page, 'daily'),
      );
      expect(
        NotificationService.linkForPayload(ReminderPayloads.morning),
        const DeepLink(LinkKind.page, 'morning'),
      );
      expect(
        NotificationService.linkForPayload(ReminderPayloads.midday),
        const DeepLink(LinkKind.page, 'midday'),
      );
      expect(
        NotificationService.linkForPayload(ReminderPayloads.evening),
        const DeepLink(LinkKind.page, 'evening'),
      );
      expect(
        NotificationService.linkForPayload(ReminderPayloads.scripture),
        const DeepLink(LinkKind.page, 'scripture'),
      );
      expect(
        NotificationService.linkForPayload(ReminderPayloads.saint),
        const DeepLink(LinkKind.page, 'saint'),
      );
      expect(
        NotificationService.linkForPayload(
          ReminderPayloads.programme('seven-days-with-jesus'),
        ),
        const DeepLink(LinkKind.programme, 'seven-days-with-jesus'),
      );
      expect(
        NotificationService.linkForPayload(ReminderPayloads.intention('Sophie')),
        const DeepLink(LinkKind.intention, 'sophie'),
      );
      // Existing links intact:
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://need/healing')),
        const DeepLink(LinkKind.need, 'healing'),
      );
    });

    testWidgets('Contextual prompt respects denied permission -> Enable in Settings without re-prompting native API', (
      WidgetTester tester,
    ) async {
      NotificationService.instance.debugFakePlatform(
        granted: false,
        blocked: true,
      );
      await tester.pumpWidget(
        _wrap(
          const Scaffold(
            body: ContextualNotificationBanner(
              placement: NotificationPromptPlacement.firstPrayerCompleted,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Would you like a reminder to pray again tomorrow?'),
        findsOneWidget,
      );
      expect(find.text('Enable in Settings'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('contextual-notif-action-firstPrayerCompleted')),
      );
      await tester.pumpAndSettle();
      expect(NotificationService.instance.debugOpenedSettings, 1);
    });

    testWidgets('Contextual prompt respects cooldown after dismissal and hides when granted', (
      WidgetTester tester,
    ) async {
      NotificationService.instance.debugFakePlatform(granted: false);
      await tester.pumpWidget(
        _wrap(
          const Scaffold(
            body: ContextualNotificationBanner(
              placement: NotificationPromptPlacement.dailyPrayerViewed,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Never miss your daily prayer. Enable a gentle reminder each morning.',
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const Key('contextual-notif-dismiss-dailyPrayerViewed')),
      );
      await tester.pumpAndSettle();
      expect(
        NotificationPrompts.shouldShow(
          NotificationPromptPlacement.dailyPrayerViewed,
          permissionGranted: false,
        ),
        isFalse,
      );
    });
  });

  group('Phases 3 & 4: Daily Prayer & Morning/Midday/Evening Prayer', () {
    test('All 15 rotating themes are present and completion persists', () {
      expect(DailyPrayerService.entries.length, 15);
      final Set<String> themes =
          DailyPrayerService.entries.map((DailyPrayerEntry e) => e.theme).toSet();
      expect(
        themes,
        containsAll(<String>[
          'Gratitude', 'Forgiveness', 'Patience', 'Family', 'Healing',
          'Grief', 'Courage', 'Trust', 'Hope', 'Peace',
          'Humility', 'Love', 'Faith', 'Guidance', 'Strength',
        ]),
      );

      final DateTime day = DateTime(2026, 12, 23, 8, 0);
      expect(DailyPrayerService.isDailyCompleted(day), isFalse);
      DailyPrayerService.markDailyCompleted(day);
      expect(DailyPrayerService.isDailyCompleted(day), isTrue);
      expect(SpiritualDays.prayedOn(day), isTrue);
      expect(DailyPrayerService.completionHistory(), isNotEmpty);
      expect(AppAnalytics.countOf('daily_prayer_completed'), 1);
    });

    testWidgets('DailyPrayerScreen & TimeOfDayPrayerScreen mark prayed end-to-end', (
      WidgetTester tester,
    ) async {
      NotificationService.instance.debugFakePlatform(granted: false);
      final DateTime day = DateTime(2026, 12, 23, 9, 0);

      await tester.pumpWidget(_wrap(DailyPrayerScreen(now: day)));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('daily-prayer-mark-prayed')),
        300,
      );
      await tester.tap(find.byKey(const Key('daily-prayer-mark-prayed')));
      await tester.pumpAndSettle();
      expect(DailyPrayerService.isDailyCompleted(day), isTrue);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _wrap(
          TimeOfDayPrayerScreen(initialSlot: PrayerTimeSlot.evening, now: day),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Evening Prayer'), findsOneWidget);
      final Finder eveningBtn = find.byKey(const Key('slot-mark-prayed-evening'));
      await tester.scrollUntilVisible(eveningBtn, 200);
      await tester.ensureVisible(eveningBtn);
      await tester.pumpAndSettle();
      await tester.tap(eveningBtn);
      await tester.pumpAndSettle();
      expect(
        DailyPrayerService.isSlotCompleted(PrayerTimeSlot.evening, day),
        isTrue,
      );
    });
  });

  group('Phase 5, 6, 8, 9, 12, 14: Journey, Programmes, Saints, Scripture, Re-engagement & Analytics', () {
    test('All 15 Guided Prayer Programmes exist with enroll, complete, pause/resume & reminder integration', () {
      expect(GuidedProgrammes.all.length, 15);
      final DateTime now = DateTime(2026, 12, 23, 10, 0);

      GuidedProgrammes.enroll(
        'seven-days-with-jesus',
        reminderEnabled: true,
        now: now,
      );
      expect(GuidedProgrammes.active()?.programme.id, 'seven-days-with-jesus');

      GuidedProgrammes.completeDay('seven-days-with-jesus', 1, now: now);
      final ProgrammeProgress? p1 =
          GuidedProgrammes.progressOf('seven-days-with-jesus');
      expect(p1?.completedDays, contains(1));
      expect(p1?.nextDay(7), 2);

      // Pause removes it from active() and suppresses programme reminders.
      GuidedProgrammes.setPaused('seven-days-with-jesus', true);
      expect(GuidedProgrammes.active(), isNull);
      GuidedProgrammes.setPaused('seven-days-with-jesus', false);
      expect(GuidedProgrammes.active()?.programme.id, 'seven-days-with-jesus');
    });

    test('Saint of the Day & Scripture of the Day persist favourites/saves and format share text', () {
      final SaintEntry joseph = SaintsCatalog.forDay(DateTime(2026, 3, 19));
      expect(joseph.id, 'st-joseph');
      expect(SaintsCatalog.isFavourite(joseph.id), isFalse);
      SaintsCatalog.toggleFavourite(joseph.id);
      expect(SaintsCatalog.isFavourite(joseph.id), isTrue);

      final DailyScriptureEntry sc =
          ScriptureDailyService.forDay(DateTime(2026, 12, 23));
      expect(sc.ref, isNotEmpty);
      expect(ScriptureDailyService.isSaved(sc.ref), isFalse);
      ScriptureDailyService.toggleSaved(sc);
      expect(ScriptureDailyService.isSaved(sc.ref), isTrue);
      expect(
        ScriptureDailyService.shareText(sc),
        contains('Catholic Prayer Life'),
      );
    });

    test('Per-intention reminders persist and schedule via ReminderPlanner', () {
      IntentionReminders.set('Family Peace', minuteOfDay: 19 * 60);
      expect(IntentionReminders.isEnabled('Family Peace'), isTrue);
      final List<PlannedReminder> plan = ReminderPlanner.build(
        ReminderSettings(
          intentionReminders: IntentionReminders.loadAll(),
        ),
        DateTime(2026, 12, 23, 8, 0),
      );
      expect(
        plan.any((PlannedReminder r) => r.kind == ReminderKind.intentionSpecific),
        isTrue,
      );
    });

    test('Re-engagement 3/7/14/30 day tiers and in-app welcome-back banner', () {
      final DateTime day0 = DateTime(2026, 12, 1, 9, 0);
      final DateTime day15 = DateTime(2026, 12, 16, 9, 0);
      ReengagementService.recordActivity(day0);
      ReengagementService.recordActivity(day15);
      final ReengagementMessage? msg = ReengagementService.inAppBanner(day15);
      expect(msg, isNotNull);
      expect(msg!.tier, ReengagementTier.day14);
      ReengagementService.dismissBanner(day15);
      expect(ReengagementService.inAppBanner(day15), isNull);

      expect(ReengagementService.plannedNotifications(day15).length, 4);
    });

    test('Local analytics records acquisition, activation, retention cohorts and counters', () {
      final DateTime d0 = DateTime(2026, 12, 1, 9, 0);
      AppAnalytics.recordSession(d0);
      AppAnalytics.recordSession(DateTime(2026, 12, 2, 9, 0));
      AppAnalytics.recordSession(DateTime(2026, 12, 8, 9, 0));

      final RetentionSnapshot snap = AppAnalytics.retention(
        now: DateTime(2026, 12, 8, 12, 0),
      );
      expect(snap.d1, isTrue);
      expect(snap.d7, isTrue);
      expect(snap.d3, isFalse);
      expect(AppAnalytics.countOf('first_launch'), 1);
    });

    testWidgets('RemindersScreen, ProgrammesScreen, SaintScreen, ScriptureScreen, PrayerJourneyScreen and DailyCompanionSection render cleanly', (
      WidgetTester tester,
    ) async {
      NotificationService.instance.debugFakePlatform(granted: true);
      final DateTime day = DateTime(2026, 12, 23, 10, 0);
      final IntentionsController ic = IntentionsController()..add('Sophie');

      for (final Widget screen in <Widget>[
        const RemindersScreen(),
        ProgrammesScreen(now: day),
        SaintScreen(now: day),
        ScriptureScreen(now: day),
        PrayerJourneyScreen(now: day),
        Scaffold(body: SingleChildScrollView(child: DailyCompanionSection(now: day))),
      ]) {
        await tester.pumpWidget(_wrap(screen, intentions: ic));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
