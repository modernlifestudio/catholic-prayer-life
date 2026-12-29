import 'dart:io';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/strings_trial.dart';
import 'package:catholic_prayer/core/trial.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/free_tier.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/reminder_plan.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:catholic_prayer/screens/trial_ended_screen.dart';
import 'package:catholic_prayer/screens/trial_welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const MethodChannel channel = MethodChannel('prayerlife/entitlement');

/// A fake StoreKit and Keychain. [flags], [strings] and [trialPurchasedAt]
/// outlive an "app reinstall" (the tests reset the app, not this object), as
/// the real Keychain and the App Store account do.
class FakeStore {
  final Map<String, bool> flags = <String, bool>{};
  final Map<String, String> strings = <String, String>{};
  bool trialProductExists = true;
  DateTime? trialPurchasedAt;
  bool trialRevoked = false;
  String trialResult = 'success';
  int trialPurchaseCalls = 0;
  String? price = '£4.99';
  bool owns = false;
  String purchaseResult = 'success';
  int syncCalls = 0;
  DateTime Function() now = DateTime.now;

  void wipeKeychain() {
    flags.clear();
    strings.clear();
  }

  Future<Object?> handle(MethodCall call) async {
    final Map<Object?, Object?> args =
        (call.arguments as Map<Object?, Object?>?) ?? <Object?, Object?>{};
    switch (call.method) {
      case 'cacheGet':
        return flags[args['key']] ?? false;
      case 'cacheSet':
        flags[args['key']! as String] = args['value']! as bool;
        return null;
      case 'cacheGetString':
        return strings[args['key']];
      case 'cacheSetString':
        strings[args['key']! as String] = args['value']! as String;
        return null;
      case 'appTransaction':
        return null;
      case 'ownership':
        return <String, Object?>{'owns': owns, 'revoked': false};
      case 'product':
        return price == null ? null : <String, Object?>{'displayPrice': price};
      case 'purchase':
        if (purchaseResult == 'success') owns = true;
        return purchaseResult;
      case 'sync':
        syncCalls++;
        return null;
      case 'trialProduct':
        return trialProductExists
            ? <String, Object?>{'id': Trial.productId, 'displayPrice': 'Free'}
            : null;
      case 'trialPurchase':
        trialPurchaseCalls++;
        if (trialResult == 'success') trialPurchasedAt ??= now().toUtc();
        return trialResult;
      case 'trialOwnership':
        final DateTime? d = trialPurchasedAt;
        return <String, Object?>{
          'owns': d != null && !trialRevoked,
          'revoked': trialRevoked,
          if (d != null && !trialRevoked)
            'purchaseDateMs': d.millisecondsSinceEpoch.toDouble(),
        };
    }
    return null;
  }
}

/// A fresh app launch: everything held in memory is gone; the store object
/// (Keychain and App Store account) is kept.
Future<void> launch(FakeStore store, {DateTime? now}) async {
  Entitlement.instance.debugReset();
  Trial.instance.debugReset();
  if (now != null) Trial.instance.clock = () => now;
  await Entitlement.instance.init();
  await Future<void>.delayed(Duration.zero);
}

Future<void> pumpApp(WidgetTester tester, Widget home, {Size? size}) async {
  if (size != null) {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  await tester.pumpWidget(MaterialApp(home: home));
  await tester.pump();
}

Widget opener(Future<void> Function(BuildContext) go) => Builder(
  builder: (BuildContext context) =>
      TextButton(onPressed: () => go(context), child: const Text('open')),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeStore store;

  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
  });

  tearDownAll(PrayerRepository.resetInstalled);

  setUp(() {
    store = FakeStore();
    AppStorage.debugClearMemory();
    NotificationService.instance.debugReset();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, store.handle);
    Entitlement.instance.debugReset();
    Trial.instance.debugReset();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    Entitlement.instance.debugReset();
    Trial.instance.debugReset();
    UiCopy.debugSystemCode = null;
  });

  final DateTime t0 = DateTime.utc(2026, 12, 14, 10, 30);

  group('trial window maths', () {
    test('7 days exactly from the purchase date', () {
      expect(TrialRules.days, 7);
      expect(TrialRules.end(t0), DateTime.utc(2026, 12, 21, 10, 30));
      expect(TrialRules.phase(start: null, now: t0), TrialPhase.none);
      expect(TrialRules.phase(start: t0, now: t0), TrialPhase.active);
      expect(
        TrialRules.phase(
          start: t0,
          now: t0.add(const Duration(days: 7, seconds: -1)),
        ),
        TrialPhase.active,
      );
      expect(
        TrialRules.phase(start: t0, now: t0.add(const Duration(days: 7))),
        TrialPhase.ended,
      );
      expect(
        TrialRules.phase(start: t0, now: t0.add(const Duration(days: 30))),
        TrialPhase.ended,
      );
    });

    test('a revoked trial counts as ended', () {
      expect(
        TrialRules.phase(start: t0, now: t0, revoked: true),
        TrialPhase.ended,
      );
    });

    test('days left count a part day as a day, 7 down to 1', () {
      expect(TrialRules.daysLeft(start: t0, now: t0), 7);
      expect(
        TrialRules.daysLeft(start: t0, now: t0.add(const Duration(hours: 25))),
        6,
      );
      expect(
        TrialRules.daysLeft(
          start: t0,
          now: t0.add(const Duration(days: 6, hours: 1)),
        ),
        1,
      );
      expect(
        TrialRules.daysLeft(start: t0, now: t0.add(const Duration(days: 7))),
        0,
      );
    });

    test(
      'the reminder is on day 5, two days before the end, in waking hours',
      () {
        final DateTime start = DateTime(2026, 12, 14, 10, 30);
        final DateTime at = TrialRules.reminderAt(start);
        expect(at, DateTime(2026, 12, 19, 10, 30));
        expect(TrialRules.end(start).difference(at), const Duration(days: 2));
        // Bought at 02:10: moved to 09:00. Bought at 23:40: moved to 20:00.
        expect(
          TrialRules.reminderAt(DateTime(2026, 12, 14, 2, 10)),
          DateTime(2026, 12, 19, 9, 0),
        );
        expect(
          TrialRules.reminderAt(DateTime(2026, 12, 14, 23, 40)),
          DateTime(2026, 12, 19, 20, 0),
        );
        for (final int h in <int>[0, 3, 9, 14, 20, 23]) {
          final DateTime s = DateTime(2026, 12, 14, h, 5);
          expect(TrialRules.reminderAt(s).isBefore(TrialRules.end(s)), isTrue);
        }
      },
    );
  });

  group('shown only once', () {
    test('the offer rule', () {
      bool due({
        bool seen = false,
        DateTime? start,
        bool owns = false,
        bool product = true,
      }) => TrialRules.offerDue(
        offerSeen: seen,
        start: start,
        ownsForGood: owns,
        productAvailable: product,
      );
      expect(due(), isTrue);
      expect(due(seen: true), isFalse);
      expect(due(start: t0), isFalse);
      expect(due(owns: true), isFalse);
      expect(due(product: false), isFalse, reason: 'no product, no screen');
    });

    test(
      'once the screen has been on show it is never offered again',
      () async {
        await launch(store);
        expect(await TrialWelcomeScreen.shouldOffer(), isTrue);
        await Trial.instance.markOfferSeen();
        expect(await TrialWelcomeScreen.shouldOffer(), isFalse);
        // The next launch still remembers (Keychain).
        await launch(store);
        expect(await TrialWelcomeScreen.shouldOffer(), isFalse);
      },
    );

    test('not offered while the store has no trial product', () async {
      store.trialProductExists = false;
      await launch(store);
      expect(await TrialWelcomeScreen.shouldOffer(), isFalse);
    });

    testWidgets('showing the screen counts it as seen', (
      WidgetTester tester,
    ) async {
      await tester.runAsync(() => launch(store));
      await pumpApp(tester, const TrialWelcomeScreen());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      expect(Trial.instance.offerSeen, isTrue);
      expect(store.flags['trial_offer_seen'], isTrue);
    });
  });

  group('entitlement and fallback', () {
    test('inside the trial everything is open, but it is not owned', () async {
      final DateTime now = t0.add(const Duration(days: 2));
      store.trialPurchasedAt = t0;
      await launch(store, now: now);
      expect(Trial.instance.isActive, isTrue);
      expect(Entitlement.instance.isComplete, isTrue);
      expect(Entitlement.instance.ownsForGood, isFalse);
      expect(Entitlement.instance.inFreeTrial, isTrue);
      expect(Trial.instance.daysLeft, 5);
    });

    test('after day 7 the app falls back to the free tier', () async {
      store.trialPurchasedAt = t0;
      await launch(store, now: t0.add(const Duration(days: 7, minutes: 1)));
      expect(Trial.instance.phase, TrialPhase.ended);
      expect(Entitlement.instance.isComplete, isFalse);
      final List<Section> library = PrayerRepository.activeSections;
      final locked = PrayerRepository.allPrayers
          .where((p) => !FreeTier.isFree(p, library: library))
          .toList();
      expect(locked, isNotEmpty);
    });

    test('the unlock keeps everything after the trial ends', () async {
      store.trialPurchasedAt = t0;
      store.owns = true;
      await launch(store, now: t0.add(const Duration(days: 9)));
      await Entitlement.instance.refresh();
      expect(Entitlement.instance.isComplete, isTrue);
      expect(Entitlement.instance.ownsForGood, isTrue);
      expect(Entitlement.instance.inFreeTrial, isFalse);
    });

    test(
      'the end of the trial reaches listeners when the clock passes day 7',
      () async {
        store.trialPurchasedAt = t0;
        DateTime now = t0.add(const Duration(days: 6));
        await launch(store, now: now);
        Trial.instance.clock = () => now;
        int heard = 0;
        Entitlement.instance.addListener(() => heard++);
        Trial.instance.checkClock();
        expect(heard, 0);
        now = t0.add(const Duration(days: 7, seconds: 1));
        Trial.instance.checkClock();
        expect(heard, 1);
        expect(Entitlement.instance.isComplete, isFalse);
      },
    );

    test(
      'starting the trial buys the £0 item and counts from the purchase date',
      () async {
        final DateTime now = DateTime.utc(2026, 12, 14, 9);
        store.now = () => now;
        await launch(store, now: now);
        final PurchaseOutcome o = await Trial.instance.startTrial();
        expect(o, PurchaseOutcome.success);
        expect(store.trialPurchaseCalls, 1);
        expect(Trial.instance.start, now);
        expect(Trial.instance.endsAt, now.add(const Duration(days: 7)));
        expect(Entitlement.instance.isComplete, isTrue);
        expect(Trial.productId, 'com.modernlife.catholicPrayer.trial7day');
      },
    );

    test('cancelled, pending and failed purchases start nothing', () async {
      await launch(store);
      for (final String r in <String>['cancelled', 'pending', 'failed']) {
        store.trialResult = r;
        final PurchaseOutcome o = await Trial.instance.startTrial();
        expect(o, isNot(PurchaseOutcome.success), reason: r);
        expect(Trial.instance.start, isNull, reason: r);
        expect(Entitlement.instance.isComplete, isFalse, reason: r);
      }
    });

    test('restore brings the trial back', () async {
      store.trialPurchasedAt = t0;
      final DateTime now = t0.add(const Duration(days: 1));
      await launch(store, now: now);
      store.wipeKeychain();
      Trial.instance.debugReset();
      Trial.instance.clock = () => now;
      expect(Trial.instance.start, isNull);
      final bool ok = await Entitlement.instance.restore();
      expect(store.syncCalls, 1);
      expect(ok, isTrue);
      expect(Trial.instance.start, t0);
    });
  });

  group('a reinstall does not reset the trial', () {
    test('Keychain keeps the dates and the "already shown" flags', () async {
      final DateTime now = t0.add(const Duration(days: 3));
      store.now = () => t0;
      await launch(store, now: t0);
      await Trial.instance.markOfferSeen();
      await Trial.instance.startTrial();
      expect(store.strings['trial_start_ms'], '${t0.millisecondsSinceEpoch}');

      // Delete and reinstall: memory and preferences gone, Keychain kept,
      // and StoreKit unreachable (offline).
      store.trialPurchasedAt = null;
      AppStorage.debugClearMemory();
      await launch(store, now: now);
      expect(Trial.instance.start, t0, reason: 'from the Keychain');
      expect(Trial.instance.daysLeft, 4);
      expect(await TrialWelcomeScreen.shouldOffer(), isFalse);
    });

    test(
      'a new phone: no Keychain, but StoreKit knows the purchase date',
      () async {
        store.trialPurchasedAt = t0;
        store.wipeKeychain();
        await launch(store, now: t0.add(const Duration(days: 2)));
        await Trial.instance.refresh();
        expect(
          Trial.instance.start,
          t0,
          reason: 'the date is the first purchase',
        );
        expect(Trial.instance.isActive, isTrue);
        expect(await TrialWelcomeScreen.shouldOffer(), isFalse);
      },
    );

    test('a finished trial stays finished after a reinstall', () async {
      store.trialPurchasedAt = t0;
      await launch(store, now: t0.add(const Duration(days: 20)));
      expect(Trial.instance.phase, TrialPhase.ended);
      AppStorage.debugClearMemory();
      await launch(store, now: t0.add(const Duration(days: 21)));
      expect(Trial.instance.phase, TrialPhase.ended);
      expect(Entitlement.instance.isComplete, isFalse);
      expect(await TrialWelcomeScreen.shouldOffer(), isFalse);
    });
  });

  group('day-5 reminder', () {
    const String body =
        'Your free trial of Catholic Prayer Life ends in 2 days.';

    test('the plan holds one trial reminder at day 5 with the exact words', () {
      final DateTime start = DateTime(2026, 12, 14, 10, 30);
      final DateTime now = start.add(const Duration(minutes: 1));
      final ReminderSettings s = ReminderSettings(
        trialReminder: TrialRules.reminderAt(start),
      );
      final List<PlannedReminder> plan = ReminderPlanner.build(s, now);
      final List<PlannedReminder> trial = plan
          .where((PlannedReminder r) => r.kind == ReminderKind.trial)
          .toList();
      expect(trial, hasLength(1));
      expect(trial.single.when, DateTime(2026, 12, 19, 10, 30));
      expect(trial.single.body, body);
      expect(trial.single.title, 'Catholic Prayer Life');
      expect(ReminderIds.kindOf(trial.single.id), ReminderKind.trial);
    });

    test('quiet hours and a full schedule never drop it', () {
      final DateTime now = DateTime(2026, 12, 14, 10, 31);
      final ReminderSettings s = ReminderSettings(
        morningMinute: 7 * 60,
        middayMinute: 12 * 60,
        mealLunch: true,
        mealDinner: true,
        eveningMinute: 21 * 60,
        feastsOn: true,
        gentleOn: true,
        quiet: const QuietHours(
          startMinute: 9 * 60,
          endMinute: 21 * 60,
          mode: QuietMode.skip,
        ),
        trialReminder: DateTime(2026, 12, 19, 10, 30),
      );
      final List<PlannedReminder> plan = ReminderPlanner.build(s, now);
      expect(plan.length, lessThanOrEqualTo(ReminderPlanner.maxPending));
      final List<PlannedReminder> trial = plan
          .where((PlannedReminder r) => r.kind == ReminderKind.trial)
          .toList();
      expect(trial, hasLength(1));
      expect(trial.single.when, DateTime(2026, 12, 19, 10, 30));
    });

    test('no reminder when the time has passed or there is no trial', () {
      final DateTime now = DateTime(2026, 12, 14, 10, 31);
      final List<PlannedReminder> plan = ReminderPlanner.build(
        ReminderSettings(trialReminder: DateTime(2026, 12, 10, 10, 30)),
        now,
      );
      expect(
        plan.where((PlannedReminder r) => r.kind == ReminderKind.trial),
        isEmpty,
      );
      expect(ReminderPlanner.build(const ReminderSettings(), now), isEmpty);
    });

    test('the notification text exists in all five languages', () {
      for (final String l in UiCopy.supported) {
        final String text = STrial.inLanguage(l, 'notifBody');
        expect(text.trim(), isNotEmpty, reason: l);
        expect(text, contains('Catholic Prayer Life'), reason: l);
        expect(text, contains('2'), reason: l);
      }
      expect(STrial.inLanguage('en', 'notifBody'), body);
    });

    test('the schedule follows the trial and the unlock', () async {
      final DateTime now = DateTime(2026, 12, 14, 10, 31);
      store.trialPurchasedAt = DateTime(2026, 12, 14, 10, 30).toUtc();
      await launch(store, now: now);
      NotificationService.instance.debugFakePlatform(granted: true);
      NotificationService.instance.debugNow = now;
      AppStorage.setDailyOn(false);
      await NotificationService.instance.reschedule(now: now);
      expect(
        NotificationService.instance.debugPending.values.where(
          (PlannedReminder r) => r.kind == ReminderKind.trial,
        ),
        hasLength(1),
      );
      // Buying the unlock cancels it.
      store.owns = true;
      await Entitlement.instance.refresh();
      await NotificationService.instance.reschedule(now: now);
      expect(
        NotificationService.instance.debugPending.values.where(
          (PlannedReminder r) => r.kind == ReminderKind.trial,
        ),
        isEmpty,
      );
    });
  });

  group('first-open screen', () {
    testWidgets('start buys the trial, asks about the reminder, then closes', (
      WidgetTester tester,
    ) async {
      await tester.runAsync(() => launch(store));
      TrialWelcomeResult? result;
      await pumpApp(
        tester,
        opener((BuildContext c) async {
          result = await TrialWelcomeScreen.show(c);
        }),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Try everything free for 7 days'), findsOneWidget);
      expect(find.text('Start 7-Day Free Trial'), findsOneWidget);
      expect(find.text('Continue with Free'), findsOneWidget);
      expect(find.text('Terms'), findsOneWidget);
      expect(find.text('Privacy'), findsOneWidget);
      expect(find.text('Restore purchases'), findsOneWidget);
      await tester.tap(find.byKey(const Key('trial-start')));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(store.trialPurchaseCalls, 1);
      expect(find.byKey(const Key('trial-remind-dialog')), findsOneWidget);
      await tester.tap(find.byKey(const Key('trial-remind-no')));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(result, TrialWelcomeResult.started);
      expect(Entitlement.instance.isComplete, isTrue);
    });

    testWidgets('Continue with Free never touches the App Store', (
      WidgetTester tester,
    ) async {
      await tester.runAsync(() => launch(store));
      TrialWelcomeResult? result;
      await pumpApp(
        tester,
        opener((BuildContext c) async {
          result = await TrialWelcomeScreen.show(c);
        }),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('trial-free')));
      await tester.pumpAndSettle();
      expect(result, TrialWelcomeResult.free);
      expect(store.trialPurchaseCalls, 0);
      expect(store.syncCalls, 0);
      expect(Entitlement.instance.isComplete, isFalse);
    });

    testWidgets('restore with nothing to restore says so', (
      WidgetTester tester,
    ) async {
      await tester.runAsync(() => launch(store));
      await pumpApp(tester, const TrialWelcomeScreen());
      await tester.tap(find.byKey(const Key('trial-restore')));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      expect(store.syncCalls, 1);
      expect(find.text(AppStrings.restoreNothing), findsOneWidget);
    });

    testWidgets(
      'the small print says free, nothing charged, one-time optional',
      (WidgetTester tester) async {
        await tester.runAsync(() => launch(store));
        await tester.runAsync(() => Entitlement.instance.loadProduct());
        await pumpApp(tester, const TrialWelcomeScreen());
        final String locks =
            (tester.widget(find.byKey(const Key('trial-small-locks'))) as Text)
                .data!;
        final String free =
            (tester.widget(find.byKey(const Key('trial-small-free'))) as Text)
                .data!;
        expect(free, contains('free'));
        expect(free, contains('nothing is charged'));
        expect(free, contains('£4.99'));
        expect(free, contains('lifetime purchase'));
        expect(free, contains('monthly subscription'));
        // Guideline 3.1.1: say what stops being available when it ends.
        expect(locks, contains('After 7 days'));
        expect(locks, contains('lock again'));
        expect(locks, contains('novenas'));
      },
    );

    for (final String lang in UiCopy.supported) {
      for (final Size size in const <Size>[Size(390, 844), Size(375, 667)]) {
        testWidgets(
          '[$lang] ${size.width.toInt()}x${size.height.toInt()}: builds without overflow, with every control',
          (WidgetTester tester) async {
            UiCopy.debugSystemCode = lang;
            await tester.runAsync(() => launch(store));
            await tester.runAsync(() => Entitlement.instance.loadProduct());
            await pumpApp(tester, const TrialWelcomeScreen(), size: size);
            expect(tester.takeException(), isNull);
            for (final String k in <String>[
              'trial-start',
              'trial-free',
              'trial-plan',
            ]) {
              expect(find.byKey(Key(k)), findsOneWidget, reason: k);
            }
            expect(find.text(STrial.t('cta')), findsOneWidget);
            expect(find.text(STrial.t('free')), findsOneWidget);
          },
        );
      }
    }
  });

  group('day-8 unlock screen', () {
    testWidgets('shown once, price from the store, Continue with Free', (
      WidgetTester tester,
    ) async {
      store.trialPurchasedAt = t0;
      await tester.runAsync(
        () => launch(store, now: t0.add(const Duration(days: 8))),
      );
      await tester.runAsync(() => Entitlement.instance.loadProduct());
      expect(TrialEndedScreen.due, isTrue);
      await pumpApp(tester, opener(TrialEndedScreen.maybeShow));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('trial-ended')), findsOneWidget);
      expect(find.text('Your 7-day free trial has ended'), findsOneWidget);
      expect(find.text('Unlock everything · £4.99 once'), findsOneWidget);
      expect(find.byKey(const Key('trial-ended-restore')), findsOneWidget);
      expect(Trial.instance.endedPromptShown, isTrue);
      expect(store.flags['trial_end_prompt_shown'], isTrue);
      // Continue with Free: back to the free tier, never asked again.
      await tester.ensureVisible(find.byKey(const Key('trial-ended-free')));
      await tester.tap(find.byKey(const Key('trial-ended-free')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('trial-ended')), findsNothing);
      expect(Entitlement.instance.isComplete, isFalse);
      expect(TrialEndedScreen.due, isFalse);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('trial-ended')),
        findsNothing,
        reason: 'once only',
      );
    });

    testWidgets('Unlock everything buys the one-time unlock', (
      WidgetTester tester,
    ) async {
      store.trialPurchasedAt = t0;
      await tester.runAsync(
        () => launch(store, now: t0.add(const Duration(days: 8))),
      );
      await tester.runAsync(() => Entitlement.instance.loadProduct());
      await pumpApp(tester, opener(TrialEndedScreen.maybeShow));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('trial-ended-buy')));
      await tester.tap(find.byKey(const Key('trial-ended-buy')));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(store.owns, isTrue);
      expect(Entitlement.instance.ownsForGood, isTrue);
      expect(find.byKey(const Key('trial-ended')), findsNothing);
    });

    testWidgets(
      'restore with nothing to restore keeps the screen and says so',
      (WidgetTester tester) async {
        store.trialPurchasedAt = t0;
        await tester.runAsync(
          () => launch(store, now: t0.add(const Duration(days: 8))),
        );
        await tester.runAsync(() => Entitlement.instance.loadProduct());
        await pumpApp(tester, const TrialEndedScreen());
        await tester.ensureVisible(
          find.byKey(const Key('trial-ended-restore')),
        );
        await tester.tap(find.byKey(const Key('trial-ended-restore')));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
        expect(find.text(AppStrings.restoreNothing), findsOneWidget);
      },
    );

    test('not due for an owner, before the end, or without a trial', () async {
      await launch(store, now: t0);
      expect(TrialEndedScreen.due, isFalse, reason: 'no trial');
      store.trialPurchasedAt = t0;
      await launch(store, now: t0.add(const Duration(days: 2)));
      expect(TrialEndedScreen.due, isFalse, reason: 'still running');
      store.owns = true;
      await launch(store, now: t0.add(const Duration(days: 9)));
      await Entitlement.instance.refresh();
      expect(TrialEndedScreen.due, isFalse, reason: 'owner');
    });

    testWidgets('no price from the store: the button waits, nothing invented', (
      WidgetTester tester,
    ) async {
      store.price = null;
      store.trialPurchasedAt = t0;
      await tester.runAsync(
        () => launch(store, now: t0.add(const Duration(days: 8))),
      );
      await tester.runAsync(() => Entitlement.instance.loadProduct());
      await pumpApp(tester, const TrialEndedScreen());
      expect(find.text('Unlock everything'), findsOneWidget);
      expect(find.textContaining('£'), findsNothing);
    });
  });

  group('Settings', () {
    testWidgets('shows days left in the trial', (WidgetTester tester) async {
      store.trialPurchasedAt = t0;
      await tester.runAsync(
        () => launch(store, now: t0.add(const Duration(days: 2, hours: 3))),
      );
      await pumpApp(tester, const SettingsScreen());
      expect(find.byKey(const Key('settings-trial-card')), findsOneWidget);
      expect(find.text('Free trial: 5 days left'), findsOneWidget);
      expect(find.byKey(const Key('settings-unlock')), findsOneWidget);
    });
  });

  group('copy rules', () {
    test('every language has every key, with the same placeholders', () {
      final Set<String> keys = stringsTrial['en']!.keys.toSet();
      final RegExp ph = RegExp(r'\{\d\}');
      for (final String l in UiCopy.supported) {
        expect(stringsTrial[l]!.keys.toSet(), keys, reason: l);
        for (final String k in keys) {
          final Set<String> a = ph
              .allMatches(stringsTrial['en']![k]!)
              .map((RegExpMatch m) => m.group(0)!)
              .toSet();
          final Set<String> b = ph
              .allMatches(stringsTrial[l]![k]!)
              .map((RegExpMatch m) => m.group(0)!)
              .toSet();
          expect(b, a, reason: '$l $k');
        }
      }
    });

    test('the word AI never appears, and English is British', () {
      for (final MapEntry<String, Map<String, String>> lang
          in stringsTrial.entries) {
        for (final MapEntry<String, String> e in lang.value.entries) {
          expect(
            RegExp(r'\bA\.?I\.?\b').hasMatch(e.value),
            isFalse,
            reason: '${lang.key} ${e.key}',
          );
        }
      }
      final String en = stringsTrial['en']!.values.join(' ').toLowerCase();
      for (final String us in <String>[
        'favorite',
        'color',
        'center',
        'program ',
      ]) {
        expect(en, isNot(contains(us)), reason: us);
      }
      expect(stringsTrial['en']!['b_keep'], contains('Favourites'));
    });

    test('the trial promises nothing it does not do', () {
      final Map<String, String> en = stringsTrial['en']!;
      expect(en['cta'], 'Start 7-Day Free Trial');
      expect(en['free'], 'Continue with Free');
      expect(en['title'], 'Try everything free for 7 days');
      expect(en['endBuy'], contains('Unlock everything'));
      for (final String k in <String>['smallFree', 'endSmall']) {
        expect(en[k], isNot(contains('/month')));
        expect(en[k], isNot(contains('renews')));
      }
      expect(en['smallFree'], contains('lifetime purchase'));
      expect(en['smallFree'], contains('monthly subscription'));
    });
  });
}
