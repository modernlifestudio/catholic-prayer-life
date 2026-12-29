import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/growth_session.dart';
import 'package:catholic_prayer/data/review_prompt.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:catholic_prayer/v12/extras.dart';
import 'package:catholic_prayer/v12/hubs.dart';
import 'package:catholic_prayer/v12/strings.dart';

import 'entitlement_test.dart' show FakeStore, channel;

/// 1.2.2: two more good moments for the native review prompt (a lit candle, a
/// prayed novena day) and a shorter "Rate Prayer Life" row. No incentives,
/// no analytics, no pre-prompt.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeStore store;

  setUp(() async {
    store = FakeStore();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) => store.handle(call));
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    AppStorage.debugClearMemory();
    Entitlement.instance.debugReset();
    NotificationService.instance.debugReset();
    UiCopy.debugSystemCode = 'en';
    reviewPending = false;
    GrowthSession.debugReset();
    // Past the first session, where the review prompt may be requested.
    AppStorage.setInt(GrowthSession.countKey, 2);
  });
  tearDown(() {
    Entitlement.instance.debugReset();
    NotificationService.instance.debugReset();
    UiCopy.debugSystemCode = null;
    reviewPending = false;
  });

  final DateTime d1 = DateTime(2026, 12, 20, 9);
  final DateTime d2 = DateTime(2026, 12, 21, 9);
  final DateTime d3 = DateTime(2026, 12, 22, 9);

  bool ask({
    required int completed,
    required int days,
    bool warm = false,
    bool speaking = false,
    DateTime? last,
    DateTime? now,
  }) => reviewShouldAsk(
    completedPrayers: completed,
    distinctDays: days,
    speaking: speaking,
    lastAsked: last,
    now: now ?? d2,
    warmMoment: warm,
  );

  group('reviewShouldAsk', () {
    test('ordinary prayers need 3 completions on 3 distinct days', () {
      expect(ask(completed: 2, days: 2), isFalse);
      expect(ask(completed: 3, days: 1), isFalse);
      expect(ask(completed: 3, days: 2), isFalse);
      expect(ask(completed: 3, days: 3), isTrue);
    });

    test('a candle moment asks with 2 completions, but only on the 3rd day', () {
      expect(ask(completed: 2, days: 2, warm: true), isFalse);
      expect(ask(completed: 2, days: 3, warm: true), isTrue);
    });

    test('a candle moment does not ask on 1 day, or with 1 completion', () {
      expect(ask(completed: 2, days: 1, warm: true), isFalse);
      expect(ask(completed: 5, days: 1, warm: true), isFalse);
      expect(ask(completed: 1, days: 2, warm: true), isFalse);
    });

    test('never while speech is playing, never within 120 days', () {
      expect(ask(completed: 2, days: 3, warm: true, speaking: true), isFalse);
      expect(
        ask(completed: 2, days: 3, warm: true, last: d2.subtract(const Duration(days: 119))),
        isFalse,
      );
      expect(
        ask(completed: 2, days: 3, warm: true, last: d2.subtract(const Duration(days: 120))),
        isTrue,
      );
    });
  });

  group('recording moments', () {
    test('a candle on the second day does not; the third day does', () {
      recordCompletion(d1, speaking: false);
      expect(reviewPending, isFalse);
      recordCandleLit(d2);
      expect(reviewPending, isFalse);
      recordCandleLit(d3);
      expect(reviewPending, isTrue);
    });

    test('a candle on the same day as the only other completion does not', () {
      recordCompletion(d1, speaking: false);
      recordCandleLit(d1.add(const Duration(hours: 2)));
      expect(reviewPending, isFalse);
    });

    test('a candle in a paywall or purchase session never sets it', () {
      recordCompletion(d1, speaking: false);
      Entitlement.instance.paywallSeenThisSession = true;
      recordCandleLit(d2);
      expect(reviewPending, isFalse);
    });

    test('a candle within 120 days of the last ask does not', () {
      recordCompletion(d1, speaking: false);
      AppStorage.setReviewAskedAt(d2.subtract(const Duration(days: 30)));
      recordCandleLit(d2);
      expect(reviewPending, isFalse);
    });

    test('the pending flag is only cleared on home, and the paywall blocks it', () async {
      reviewPending = true;
      Entitlement.instance.paywallSeenThisSession = true;
      await maybeAskOnHome(d2);
      expect(reviewPending, isFalse);
      expect(AppStorage.reviewAskedAt, isNull);
    });

    test('novena days need the 3rd distinct day, day 9 included', () {
      recordCompletion(d1, speaking: false);
      recordNovenaDayPrayed(d2, day: 4);
      expect(reviewPending, isFalse); // 2 completions on 2 days: not enough
      reviewPending = false;
      recordNovenaDayPrayed(d2, day: 9);
      expect(reviewPending, isFalse); // 3 completions, but only 2 days
      recordNovenaDayPrayed(d3, day: 9);
      expect(reviewPending, isTrue); // 3rd distinct day
    });

    test('novena day 9 does not ask with 2 completions on 2 days', () {
      recordCompletion(d1, speaking: false);
      recordNovenaDayPrayed(d2, day: 9);
      expect(reviewPending, isFalse);
    });
  });

  group('novena "I prayed today\'s novena" button', () {
    const String id = 'pd-novena-immaculate';

    Future<void> tall(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 2600);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
    }

    Future<void> pump(WidgetTester tester, DateTime now) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: NovenaCompanion(id: id, title: 'Novena', now: now)),
      ),
    );

    testWidgets('one tap per day, stored on the device, counts one completion', (
      WidgetTester tester,
    ) async {
      await tall(tester);
      await pump(tester, DateTime(2026, 12, 20, 9));
      expect(find.byKey(const Key('novena-prayed')), findsNothing);
      await tester.tap(find.byKey(const Key('novena-start')));
      await tester.pump();
      expect(find.text("I prayed today's novena"), findsOneWidget);
      await tester.tap(find.byKey(const Key('novena-prayed')));
      await tester.pump();
      expect(find.byKey(const Key('novena-prayed')), findsNothing);
      expect(find.byKey(const Key('novena-prayed-done')), findsOneWidget);
      expect(NovenaProgress.prayedDays(id), <int>{1});
      expect(AppStorage.reviewCompleted, 1);
      expect(reviewPending, isFalse); // never in the moment, never with 1 completion
      expect(NovenaProgress.markPrayed(id, 1), isFalse); // no second count for day 1
      expect(AppStorage.reviewCompleted, 1);
    });

    testWidgets('the button comes back the next day, and not after day 9', (
      WidgetTester tester,
    ) async {
      await tall(tester);
      await pump(tester, DateTime(2026, 12, 20, 9));
      await tester.tap(find.byKey(const Key('novena-start')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('novena-prayed')));
      await tester.pump();
      await pump(tester, DateTime(2026, 12, 21, 9));
      expect(find.text('Day 2 of 9'), findsOneWidget);
      expect(find.byKey(const Key('novena-prayed')), findsOneWidget);
      await tester.tap(find.byKey(const Key('novena-prayed')));
      await tester.pump();
      expect(reviewPending, isFalse); // 2 completions on 2 days, but day 2 uses the normal gate
      await pump(tester, DateTime(2026, 12, 29, 9));
      expect(find.text('Day 10 of 9'), findsNothing);
      expect(find.text('Novena complete'), findsOneWidget);
      expect(find.byKey(const Key('novena-prayed')), findsNothing);
    });

    testWidgets('day 9 tap sets the prompt pending only on the 3rd distinct day', (
      WidgetTester tester,
    ) async {
      await tall(tester);
      recordCompletion(DateTime(2026, 12, 19, 9), speaking: false);
      await pump(tester, DateTime(2026, 12, 20, 9));
      await tester.tap(find.byKey(const Key('novena-start')));
      await tester.pump();
      await pump(tester, DateTime(2026, 12, 28, 9));
      expect(find.text('Day 9 of 9'), findsOneWidget);
      await tester.tap(find.byKey(const Key('novena-prayed')));
      await tester.pump();
      expect(reviewPending, isFalse); // 2 distinct days only
      recordCompletion(DateTime(2026, 12, 29, 9), speaking: false);
      expect(reviewPending, isTrue); // 3rd distinct day
    });

    testWidgets('stopping or restarting clears the prayed days', (WidgetTester tester) async {
      await tall(tester);
      await pump(tester, DateTime(2026, 12, 20, 9));
      await tester.tap(find.byKey(const Key('novena-start')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('novena-prayed')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('novena-stop')));
      await tester.pumpAndSettle();
      expect(NovenaProgress.prayedDays(id), isEmpty);
    });

    test('the button is translated in es, fr, pt and it, with no reward wording', () {
      for (final String code in <String>['en', 'es', 'fr', 'pt', 'it']) {
        UiCopy.debugSystemCode = code;
        final String a = V12.t('novenaPrayed');
        final String b = V12.t('novenaPrayedDone');
        expect(a, isNot('novenaPrayed'), reason: code);
        expect(b, isNot('novenaPrayedDone'), reason: code);
        if (code != 'en') expect(a, isNot("I prayed today's novena"), reason: code);
        expect(a.toLowerCase(), isNot(contains('rate')));
        expect(a.toLowerCase(), isNot(contains('unlock')));
      }
      UiCopy.debugSystemCode = 'en';
    });
  });

  group('Settings "Rate Prayer Life"', () {
    testWidgets('label, key and URL; sits right next to Share, above News', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 6000);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await Entitlement.instance.init();
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Rate Prayer Life'), findsOneWidget);
      expect(find.textContaining('Rate Catholic'), findsNothing);
      expect(find.byKey(const Key('rate-row')), findsOneWidget);
      expect(find.byKey(const Key('share-app-row')), findsOneWidget);
      final double rateY = tester.getTopLeft(find.byKey(const Key('rate-row'))).dy;
      final double shareY = tester.getTopLeft(find.byKey(const Key('share-app-row'))).dy;
      final double iCloudY = tester.getTopLeft(find.byKey(const Key('icloud-row'))).dy;
      expect(rateY, greaterThan(iCloudY));
      expect(shareY - rateY, lessThan(80)); // adjacent rows
      expect(
        AppStrings.writeReviewUrl,
        'https://apps.apple.com/app/id6820480958?action=write-review',
      );
    });

    test('es, fr, pt, it labels are consistent and short', () {
      const Map<String, String> want = <String, String>{
        'en': 'Rate Prayer Life',
        'es': 'Valorar Prayer Life',
        'fr': 'Noter Prayer Life',
        'pt': 'Avaliar o Prayer Life',
        'it': 'Valuta Prayer Life',
      };
      want.forEach((String code, String label) {
        UiCopy.debugSystemCode = code;
        expect(AppStrings.rateRow, label, reason: code);
        expect(AppStrings.rateRow, isNot(contains('Catholic')), reason: code);
      });
      UiCopy.debugSystemCode = 'en';
    });
  });
}
