import 'dart:io';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/strings_123.dart';
import 'package:catholic_prayer/core/strings_128.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/free_tier.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/reminder_plan.dart';
import 'package:catholic_prayer/screens/onboarding_screen.dart';
import 'package:catholic_prayer/widgets/save_heart_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/strings_130.dart';
import 'package:catholic_prayer/data/notification_prompts.dart';
import 'package:catholic_prayer/data/personalisation.dart';
import 'helpers/onboarding_130.dart';

const List<String> _langs = <String>['en', 'es', 'fr', 'pt', 'it'];

const List<String> _banned = <String>[
  'streak',
  'missed',
  'miss ',
  'unlock',
  '£',
  r'$',
  'complete',
  'hurry',
  'don\'t forget',
  'racha',
  'série',
  'sequência',
  'serie',
  'sblocc',
  'débloqu',
  'desbloque',
  'completa',
  'complète',
  'manqu',
  'perdiste',
];

void main() {
  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
  });

  setUp(() {
    AppStorage.debugClearMemory();
    NotificationService.instance.debugReset();
  });

  tearDown(() => UiCopy.debugSystemCode = null);

  group('onboarding', () {
    for (final String lang in _langs) {
      testWidgets(
        '[$lang] a prayer leads, then three questions and a chosen reminder time',
        (WidgetTester tester) async {
          UiCopy.debugSystemCode = lang;
          final int count = PrayerRepository.uniquePrayerCount;
          await tester.pumpWidget(
            MaterialApp(home: OnboardingFlow(count: count)),
          );
          await tester.pumpAndSettle();

          expect(find.byKey(const Key('onboarding-page-1')), findsOneWidget);
          // 1.3.0: a guided prayer and the first candle lead; offers wait.
          expect(find.byKey(const Key('onboarding-pray')), findsOneWidget);
          expect(find.byKey(const Key('onboarding-continue')), findsNothing);
          expect(find.byKey(const Key('onboarding-lit')), findsNothing);
          expect(find.text(S128.t('obPrayer')), findsOneWidget);
          expect(AppStrings.onboardBody(count), contains('$count'));
          expect(find.textContaining('£'), findsNothing);
          expect(find.byKey(const Key('onboarding-skip')), findsOneWidget);
          expect(find.byKey(const Key('onboarding-dots')), findsOneWidget);

          const Map<String, String> titles = <String, String>{
            'onboarding-page-1': 'firstTitle',
            'onboarding-heart': 'heartTitle',
            'onboarding-time-of-day': 'timeTitle',
            'onboarding-prayer-type': 'typeTitle',
            'onboarding-when': 'whenTitle',
          };
          final List<String> seen = <String>[];
          await goToOnboardingReminder(
            tester,
            onStep: (String step) {
              seen.add(step);
              expect(find.byKey(Key(step)), findsOneWidget, reason: step);
              expect(find.text(strings130[lang]![titles[step]!]!), findsOneWidget,
                  reason: '$lang $step');
              expect(find.textContaining('£'), findsNothing, reason: step);
              expect(find.byKey(const Key('onboarding-skip')), findsOneWidget);
              expectNoOnboardingOffer(step);
              expect(NotificationPrompts.lastAskedAt, isNull, reason: step);
            },
          );
          expect(seen, titles.keys.toList());
          expect(Personalisation.firstPrayerDone, isTrue);
          expect(Personalisation.heart, 'peace');
          expect(Personalisation.timeOfDay, 'morning');
          expect(Personalisation.prayerType, 'short');
          expect(
            find.byKey(const Key('onboarding-reminder-explainer')),
            findsOneWidget,
          );
          expect(find.byKey(const Key('onboarding-remind')), findsOneWidget);
          expect(find.byKey(const Key('onboarding-not-now')), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    test('every new string exists in all 5 languages', () {
      final Set<String> en = strings123['en']!.keys.toSet();
      for (final String lang in _langs) {
        expect(strings123[lang]!.keys.toSet(), en, reason: lang);
        for (final String v in strings123[lang]!.values) {
          expect(v.trim(), isNotEmpty, reason: lang);
        }
      }
    });

    testWidgets('Not now leaves reminders off', (WidgetTester tester) async {
      NotificationService.instance.debugFakePlatform(granted: true);
      Entitlement.instance.debugSet(complete: false, price: '£4.99');
      addTearDown(Entitlement.instance.debugReset);
      await openOnboarding(tester);
      await goToOnboardingReminder(tester);
      await tapOnboarding(tester, 'onboarding-not-now');
      expect(AppStorage.dailyOn, isFalse);
      expect(NotificationPrompts.reminderOptedInAtOnboarding, isFalse);
      expect(NotificationPrompts.lastAskedAt, isNull);
      expect(NotificationService.instance.debugScheduled, isEmpty);
      await dismissOnboardingOffer(tester);
      expect(find.byType(OnboardingFlow), findsNothing);
      expect(AppStorage.dailyOn, isFalse);
    });
  });

  group('paid indicators', () {
    test('favourites stay Complete-only', () {
      expect(FreeTier.freeFavourites, 0);
      expect(FreeTier.canAddFavourite(current: 0, complete: false), isFalse);
      expect(FreeTier.canAddFavourite(current: 0, complete: true), isTrue);
    });

    testWidgets('heart shows a quiet lock only when locked', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SaveHeartButton(isSaved: false, locked: true)),
        ),
      );
      expect(find.byKey(const Key('heart-lock')), findsOneWidget);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SaveHeartButton(isSaved: false)),
        ),
      );
      expect(find.byKey(const Key('heart-lock')), findsNothing);
    });
  });

  group('reminder budget', () {
    List<OneOffReminder> twelve(DateTime now) => <OneOffReminder>[
      for (int i = 0; i < 12; i++)
        OneOffReminder(
          payload: 'cpl:book:$i',
          title: 'P$i',
          when: DateTime(now.year, now.month, now.day + 1 + i, 8),
        ),
    ];
    for (final DateTime now in <DateTime>[
      DateTime(2026, 12, 11, 6),
      DateTime(2026, 12, 24, 23, 50),
      DateTime(2027, 3, 1, 12),
      DateTime(2027, 6, 30, 20),
    ]) {
      test('everything on stays within the 60 cap (iOS limit 64) at $now', () {
        final List<PlannedReminder> plan = ReminderPlanner.build(
          ReminderSettings.everything(
            novenaStart: now,
            oneOffs: twelve(now),
            quiet: const QuietHours(
              startMinute: 21 * 60 + 30,
              endMinute: 7 * 60,
              mode: QuietMode.move,
            ),
          ),
          now,
        );
        expect(plan.length, lessThanOrEqualTo(ReminderPlanner.maxPending));
        expect(
          ReminderPlanner.maxPending,
          lessThan(ReminderPlanner.iosPendingLimit),
        );
        expect(
          plan.map((PlannedReminder r) => r.id).toSet().length,
          plan.length,
        );
        expect(
          plan
              .where((PlannedReminder r) => r.kind == ReminderKind.oneOff)
              .length,
          12,
        );
        expect(plan.every((PlannedReminder r) => r.when.isAfter(now)), isTrue);
        for (final PlannedReminder r in plan) {
          expect(ReminderIds.kindOf(r.id), r.kind);
        }
      });
    }

    test('a smaller budget (legacy one-offs pending) is respected', () {
      final DateTime now = DateTime(2026, 12, 11, 6);
      final plan = ReminderPlanner.build(
        ReminderSettings.everything(novenaStart: now),
        now,
        budget: 40,
      );
      expect(plan.length, lessThanOrEqualTo(40));
    });

    test('no day carries more than the per-day cap of repeating reminders', () {
      final DateTime now = DateTime(2026, 12, 11, 6);
      final plan = ReminderPlanner.build(
        ReminderSettings.everything(novenaStart: now),
        now,
      );
      final Map<String, int> perDay = <String, int>{};
      for (final r in plan.where(
        (PlannedReminder r) => r.kind != ReminderKind.oneOff,
      )) {
        final String k = '${r.when.year}-${r.when.month}-${r.when.day}';
        perDay[k] = (perDay[k] ?? 0) + 1;
      }
      expect(
        perDay.values.every((int n) => n <= ReminderPlanner.maxPerDay),
        isTrue,
      );
    });
  });

  group('quiet hours, frequency, opt-out', () {
    test('quiet hours across midnight skip or move', () {
      const QuietHours skip = QuietHours(
        startMinute: 22 * 60,
        endMinute: 7 * 60,
      );
      expect(skip.contains(23 * 60), isTrue);
      expect(skip.contains(6 * 60 + 59), isTrue);
      expect(skip.contains(7 * 60), isFalse);
      expect(skip.adjust(DateTime(2026, 12, 11, 23)), isNull);
      expect(
        skip.adjust(DateTime(2026, 12, 11, 12)),
        DateTime(2026, 12, 11, 12),
      );
      const QuietHours move = QuietHours(
        startMinute: 22 * 60,
        endMinute: 7 * 60,
        mode: QuietMode.move,
      );
      expect(
        move.adjust(DateTime(2026, 12, 11, 23)),
        DateTime(2026, 12, 12, 7),
      );
      expect(move.adjust(DateTime(2026, 12, 12, 5)), DateTime(2026, 12, 12, 7));
    });

    test('the evening reminder disappears inside quiet hours (skip)', () {
      final DateTime now = DateTime(2026, 12, 11, 6);
      const ReminderSettings s = ReminderSettings(
        eveningMinute: 22 * 60 + 30,
        quiet: QuietHours(startMinute: 22 * 60, endMinute: 7 * 60),
      );
      expect(ReminderPlanner.build(s, now), isEmpty);
    });

    test('weekdays and Sundays frequency', () {
      final DateTime now = DateTime(2026, 12, 11, 6);
      // Frequency governs midday, meals and intentions; morning and evening
      // keep the times the person set for every day.
      final wk = ReminderPlanner.build(
        const ReminderSettings(
          middayMinute: 12 * 60,
          frequency: ReminderFrequency.weekdays,
        ),
        now,
      );
      expect(wk, isNotEmpty);
      expect(
        wk.every((PlannedReminder r) => r.when.weekday <= DateTime.friday),
        isTrue,
      );
      final sun = ReminderPlanner.build(
        const ReminderSettings(
          middayMinute: 12 * 60,
          mealLunch: true,
          frequency: ReminderFrequency.sundays,
        ),
        now,
      );
      expect(sun, isNotEmpty);
      expect(
        sun.every((PlannedReminder r) => r.when.weekday == DateTime.sunday),
        isTrue,
      );
    });

    test('turning one type off removes only its id range', () {
      final DateTime now = DateTime(2026, 12, 11, 6);
      final all = ReminderPlanner.build(
        const ReminderSettings(morningMinute: 8 * 60, middayMinute: 12 * 60),
        now,
      );
      final noMidday = ReminderPlanner.build(
        const ReminderSettings(morningMinute: 8 * 60),
        now,
      );
      expect(
        all.any((PlannedReminder r) => r.kind == ReminderKind.midday),
        isTrue,
      );
      expect(
        noMidday.any((PlannedReminder r) => r.kind == ReminderKind.midday),
        isFalse,
      );
      expect(
        noMidday.map((PlannedReminder r) => r.id).toSet(),
        all
            .where((PlannedReminder r) => r.kind == ReminderKind.morning)
            .map((PlannedReminder r) => r.id)
            .toSet(),
      );
    });

    test('nothing switched on plans nothing', () {
      expect(
        ReminderPlanner.build(const ReminderSettings(), DateTime(2026, 12, 11)),
        isEmpty,
      );
    });

    testWidgets('turn all off empties the schedule', (
      WidgetTester tester,
    ) async {
      NotificationService.instance.debugFakePlatform(granted: true);
      await NotificationService.instance.scheduleEvening(
        const TimeOfDay(hour: 21, minute: 0),
      );
      await NotificationService.instance.reschedule(
        now: DateTime(2026, 12, 11, 6),
      );
      expect(NotificationService.instance.debugPending, isNotEmpty);
      await NotificationService.instance.turnAllOff();
      expect(NotificationService.instance.debugPending, isEmpty);
    });

    testWidgets('permission denied schedules nothing', (
      WidgetTester tester,
    ) async {
      NotificationService.instance.debugFakePlatform(granted: false);
      await NotificationService.instance.scheduleEvening(
        const TimeOfDay(hour: 21, minute: 0),
      );
      final int n = await NotificationService.instance.reschedule(
        now: DateTime(2026, 12, 11, 6),
      );
      expect(n, 0);
      expect(NotificationService.instance.debugPending, isEmpty);
    });
  });

  group('reminder copy', () {
    test('rotates by day and stays calm in every language', () {
      for (final String lang in _langs) {
        UiCopy.debugSystemCode = lang;
        for (final String prefix in <String>[
          'nMorning',
          'nMidday',
          'nMeal',
          'nEvening',
          'nIntention',
        ]) {
          final List<String> all = S123.all(prefix);
          expect(all.toSet().length, S123.variants, reason: '$lang $prefix');
          expect(S123.rotate(prefix, 0), isNot(S123.rotate(prefix, 1)));
          for (final String line in <String>[...all, S123.t('nGentle')]) {
            final String l = line.toLowerCase();
            for (final String b in _banned) {
              expect(
                l.contains(b),
                isFalse,
                reason: '$lang "$line" contains "$b"',
              );
            }
            expect(l.contains('!'), isFalse, reason: '$lang "$line"');
          }
        }
      }
    });
  });

  group('deep links', () {
    test('payloads open the right place; unknown falls back to Today', () {
      expect(
        NotificationService.linkForPayload(
          ReminderPayloads.novena('pd-novena-immaculate'),
        ),
        const DeepLink(LinkKind.novena, 'pd-novena-immaculate'),
      );
      expect(
        NotificationService.linkForPayload('open:today'),
        const DeepLink(LinkKind.today),
      );
      expect(
        NotificationService.linkForPayload('open:intentions'),
        const DeepLink(LinkKind.intentions),
      );
      expect(
        NotificationService.linkForPayload('open:routine')?.kind,
        LinkKind.page,
      );
      expect(
        NotificationService.linkForPayload('open:calendar')?.kind,
        LinkKind.page,
      );
      expect(
        NotificationService.linkForPayload('open:nonsense'),
        const DeepLink(LinkKind.today),
      );
    });

    test('every planned reminder carries a payload the app can open', () {
      final DateTime now = DateTime(2026, 12, 11, 6);
      for (final r in ReminderPlanner.build(
        ReminderSettings.everything(novenaStart: now),
        now,
      )) {
        if (r.payload.startsWith('cpl:')) continue;
        expect(
          NotificationService.linkForPayload(r.payload),
          isNotNull,
          reason: r.payload,
        );
      }
    });
  });
}
