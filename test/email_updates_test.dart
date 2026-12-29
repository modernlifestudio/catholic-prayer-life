import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/email_strings.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_analytics.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/email_updates.dart';
import 'package:catholic_prayer/data/growth_session.dart';
import 'package:catholic_prayer/data/review_prompt.dart';
import 'package:catholic_prayer/widgets/email_updates.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final DateTime first = DateTime(2026, 12, 20, 9);
  final DateTime second = DateTime(2026, 12, 22, 9);
  final DateTime third = DateTime(2026, 12, 25, 9);
  final DateTime fourth = DateTime(2026, 12, 26, 9);
  const String address = 'reader+test&one@example.com';

  late List<Uri> opened;
  late bool canOpen;

  void threeDays() {
    for (final DateTime d in <DateTime>[first, second, third]) {
      AppAnalytics.recordSession(d);
    }
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    AppStorage.debugClearMemory();
    Entitlement.instance.debugReset();
    AppAnalytics.clearAll();
    GrowthSession.debugReset();
    AppStorage.setOnboardSeen();
    AppStorage.setInt(GrowthSession.countKey, 3);
    reviewPending = false;
    EmailUpdates.todayTabVisible = true;
    UiCopy.debugSystemCode = 'en';
    opened = <Uri>[];
    canOpen = true;
    EmailUpdates.debugOpen = (Uri uri) async {
      opened.add(uri);
      return canOpen;
    };
  });

  tearDown(() {
    EmailUpdates.debugOpen = null;
    EmailUpdates.todayTabVisible = true;
    GrowthSession.debugReset();
    reviewPending = false;
    UiCopy.debugSystemCode = null;
  });

  group('eligibility', () {
    test('starts on the third distinct day of use', () {
      expect(EmailUpdates.canShow(first), isFalse);
      AppAnalytics.recordSession(first);
      AppAnalytics.recordSession(first.add(const Duration(hours: 5)));
      AppStorage.setReviewDays(<String>[GrowthSession.dayKey(first)]);
      expect(EmailUpdates.canShow(first), isFalse);

      AppAnalytics.recordSession(second);
      expect(EmailUpdates.canShow(second), isFalse);
      expect(EmailUpdates.useDays().length, 2);

      AppAnalytics.recordSession(third);
      expect(EmailUpdates.canShow(third), isTrue);
      expect(EmailUpdates.canShow(fourth), isTrue);
    });

    test('prayer days and usage days combine without duplicates', () {
      AppAnalytics.recordSession(first);
      AppAnalytics.recordSession(second);
      AppStorage.setReviewDays(<String>[
        GrowthSession.dayKey(second),
        GrowthSession.dayKey(third),
      ]);
      expect(EmailUpdates.useDays().length, 3);
      expect(EmailUpdates.canShow(second), isFalse);
      expect(EmailUpdates.canShow(third), isTrue);
    });

    test('never during onboarding or the first session', () {
      threeDays();
      GrowthSession.onboardingVisible = true;
      expect(EmailUpdates.canShow(third), isFalse);
      GrowthSession.onboardingVisible = false;
      AppStorage.setInt(GrowthSession.countKey, 1);
      expect(EmailUpdates.canShow(third), isFalse);
    });

    test('Not now snoozes for 30 days', () {
      threeDays();
      EmailUpdates.recordShown(third);
      EmailUpdates.dismiss(third);
      expect(EmailUpdates.canShow(third), isFalse);
      final DateTime almost = third
          .add(const Duration(days: 30))
          .subtract(const Duration(milliseconds: 1));
      expect(EmailUpdates.canShow(almost), isFalse);
      final DateTime end = third.add(const Duration(days: 30));
      expect(EmailUpdates.canShow(end), isTrue);
    });

    test('subscribed users never see the card again', () async {
      threeDays();
      expect(
        await EmailUpdates.subscribe(address, placement: 'settings'),
        EmailSubscribeResult.success,
      );
      expect(EmailUpdates.subscribed, isTrue);
      await AppStorage.init();
      for (final int days in <int>[0, 1, 30, 90, 365]) {
        GrowthSession.start();
        expect(
          EmailUpdates.canShow(third.add(Duration(days: days))),
          isFalse,
          reason: 'day +$days',
        );
      }
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(EmailUpdates.subscribedKey), isTrue);
      for (final String key in prefs.getKeys()) {
        expect(prefs.get(key).toString(), isNot(contains('example.com')));
      }
      final String events = jsonEncode(
        AppAnalytics.events().map((AnalyticsEvent e) => e.toJson()).toList(),
      );
      expect(events, isNot(contains('example.com')));
    });

    test('a review prompt blocks the card for the rest of that day', () async {
      threeDays();
      await requestNativeReview(third);
      expect(EmailUpdates.canShow(third), isFalse);
      GrowthSession.start();
      expect(EmailUpdates.canShow(DateTime(2026, 12, 25, 23, 59)), isFalse);
      expect(EmailUpdates.canShow(fourth), isTrue);
    });

    test('a previous version review record also blocks the same day', () {
      threeDays();
      AppStorage.setReviewAskedAt(third);
      expect(EmailUpdates.canShow(third), isFalse);
      expect(EmailUpdates.canShow(fourth), isTrue);
    });

    test('a pending review takes precedence', () {
      threeDays();
      reviewPending = true;
      expect(EmailUpdates.canShow(third), isFalse);
    });

    test('showing the card defers the review to another day', () async {
      for (final DateTime d in <DateTime>[first, second, third]) {
        recordCompletion(d, speaking: false);
      }
      reviewPending = false;
      EmailUpdates.recordShown(third);
      expect(GrowthSession.emailShownOn(third), isTrue);

      GrowthSession.start();
      reviewPending = true;
      await maybeAskOnHome(DateTime(2026, 12, 25, 20));
      expect(AppStorage.reviewAskedAt, isNull);

      await requestNativeReview(DateTime(2026, 12, 25, 21));
      expect(AppStorage.reviewAskedAt, isNull);

      expect(EmailUpdates.canShow(fourth), isFalse);
      GrowthSession.start();
      reviewPending = false;
      await maybeAskOnHome(fourth);
      expect(AppStorage.reviewAskedAt, fourth);
      expect(EmailUpdates.canShow(fourth), isFalse);
      GrowthSession.start();
      expect(EmailUpdates.canShow(DateTime(2026, 12, 27, 9)), isTrue);
    });

    test('subscribing opens Substack with the encoded address', () async {
      final EmailSubscribeResult result = await EmailUpdates.subscribe(
        '  $address  ',
        placement: 'today',
      );
      expect(result, EmailSubscribeResult.success);
      expect(opened, hasLength(1));
      expect(
        opened.single.toString(),
        'https://modernlifemagazine.substack.com/subscribe'
        '?email=reader%2Btest%26one%40example.com',
      );
      expect(opened.single.queryParameters['email'], address);
      expect(EmailUpdates.subscribed, isTrue);
    });

    test(
      'invalid addresses and failed browser launches do not subscribe',
      () async {
        threeDays();
        for (final String bad in <String>[
          '',
          'hello',
          'a@b',
          'a@@b.com',
          'a b@c.com',
        ]) {
          expect(
            await EmailUpdates.subscribe(bad, placement: 'today'),
            EmailSubscribeResult.invalid,
          );
        }
        expect(opened, isEmpty);
        canOpen = false;
        expect(
          await EmailUpdates.subscribe(address, placement: 'today'),
          EmailSubscribeResult.failed,
        );
        EmailUpdates.debugOpen = (Uri uri) async => throw Exception('offline');
        expect(
          await EmailUpdates.subscribe(address, placement: 'today'),
          EmailSubscribeResult.failed,
        );
        expect(EmailUpdates.subscribed, isFalse);
        expect(EmailUpdates.canShow(third), isTrue);
      },
    );

    test('double submission opens only one browser', () async {
      final Completer<bool> pending = Completer<bool>();
      int calls = 0;
      EmailUpdates.debugOpen = (Uri uri) {
        calls++;
        return pending.future;
      };
      final Future<EmailSubscribeResult> one = EmailUpdates.subscribe(
        address,
        placement: 'today',
      );
      final Future<EmailSubscribeResult> two = EmailUpdates.subscribe(
        address,
        placement: 'today',
      );
      expect(await two, EmailSubscribeResult.failed);
      pending.complete(true);
      expect(await one, EmailSubscribeResult.success);
      expect(calls, 1);
    });
  });

  Widget host(Widget child, {double scale = 1}) => MaterialApp(
    home: MediaQuery.withNoTextScaling(
      child: Builder(
        builder: (BuildContext context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );

  const Key card = Key('email-updates-card');
  const Key field = Key('email-updates-field');

  group('card', () {
    testWidgets('is hidden before the third day', (WidgetTester tester) async {
      AppAnalytics.recordSession(first);
      AppAnalytics.recordSession(second);
      await tester.pumpWidget(host(EmailUpdatesPrompt(now: second)));
      await tester.pumpAndSettle();
      expect(find.byKey(card), findsNothing);
      expect(GrowthSession.emailShownOn(second), isFalse);
    });

    testWidgets('validates, opens Substack and hides after subscribing', (
      WidgetTester tester,
    ) async {
      threeDays();
      await tester.pumpWidget(host(EmailUpdatesPrompt(now: third)));
      await tester.pumpAndSettle();
      expect(find.byKey(card), findsOneWidget);
      expect(find.text('Email updates (optional)'), findsOneWidget);
      expect(GrowthSession.emailShownOn(third), isTrue);

      await tester.enterText(find.byKey(field), 'not-an-email');
      await tester.tap(find.byKey(const Key('email-updates-subscribe')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(opened, isEmpty);

      await tester.enterText(find.byKey(field), address);
      await tester.tap(find.byKey(const Key('email-updates-subscribe')));
      await tester.pumpAndSettle();
      expect(opened.single.queryParameters['email'], address);
      expect(find.byKey(const Key('email-updates-success')), findsOneWidget);
      expect(EmailUpdates.subscribed, isTrue);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.byKey(card), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(host(EmailUpdatesPrompt(now: fourth)));
      await tester.pumpAndSettle();
      expect(find.byKey(card), findsNothing);
    });

    testWidgets('Not now dismisses the card for 30 days', (
      WidgetTester tester,
    ) async {
      threeDays();
      await tester.pumpWidget(host(EmailUpdatesPrompt(now: third)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('email-updates-dismiss')));
      await tester.pumpAndSettle();
      expect(find.byKey(card), findsNothing);
      expect(opened, isEmpty);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(host(EmailUpdatesPrompt(now: fourth)));
      await tester.pumpAndSettle();
      expect(find.byKey(card), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        host(EmailUpdatesPrompt(now: third.add(const Duration(days: 30)))),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(card), findsOneWidget);
    });

    testWidgets('keeps the address when the browser cannot open', (
      WidgetTester tester,
    ) async {
      threeDays();
      canOpen = false;
      await tester.pumpWidget(host(EmailUpdatesPrompt(now: third)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(field), address);
      await tester.tap(find.byKey(const Key('email-updates-subscribe')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('email-updates-error')), findsOneWidget);
      expect(find.text(address), findsOneWidget);
      expect(EmailUpdates.subscribed, isFalse);
    });

    testWidgets('does not appear on a review prompt day', (
      WidgetTester tester,
    ) async {
      threeDays();
      await tester.runAsync(() => requestNativeReview(third));
      expect(GrowthSession.reviewShownOn(third), isTrue);
      GrowthSession.start();
      await tester.pumpWidget(host(EmailUpdatesPrompt(now: third)));
      await tester.pumpAndSettle();
      expect(find.byKey(card), findsNothing);
      expect(GrowthSession.emailShownOn(third), isFalse);
    });

    testWidgets('waits while a root screen covers Today', (
      WidgetTester tester,
    ) async {
      AppAnalytics.recordSession(first);
      AppAnalytics.recordSession(second);
      final GlobalKey<NavigatorState> root = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: root,
          home: Scaffold(
            body: Navigator(
              onGenerateRoute: (RouteSettings settings) =>
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      body: SingleChildScrollView(
                        child: EmailUpdatesPrompt(now: third),
                      ),
                    ),
                  ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(card), findsNothing);

      unawaited(
        root.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('Prayer')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      AppAnalytics.recordSession(third);
      EmailUpdates.changed();
      await tester.pumpAndSettle();
      expect(GrowthSession.emailShownOn(third), isFalse);

      root.currentState!.pop();
      await tester.pumpAndSettle();
      EmailUpdates.changed();
      await tester.pumpAndSettle();
      expect(find.byKey(card), findsOneWidget);
      expect(GrowthSession.emailShownOn(third), isTrue);
    });

    testWidgets('Settings offers sign-up and shows the saved state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: EmailUpdatesScreen()));
      await tester.enterText(find.byKey(field), address);
      await tester.tap(find.byKey(const Key('email-updates-subscribe')));
      await tester.pumpAndSettle();
      expect(EmailUpdates.subscribed, isTrue);
      expect(opened, hasLength(1));

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const MaterialApp(home: EmailUpdatesScreen()));
      expect(find.text(EmailStrings.t('subscribed')), findsOneWidget);
      expect(find.byKey(field), findsNothing);
    });

    testWidgets('fits a small screen with large text in every language', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      threeDays();
      expect(emailStrings.keys.toSet(), UiCopy.supported.toSet());
      for (final String lang in UiCopy.supported) {
        await tester.pumpWidget(const SizedBox());
        UiCopy.debugSystemCode = lang;
        expect(
          emailStrings[lang]!.keys.toSet(),
          emailStrings['en']!.keys.toSet(),
          reason: lang,
        );
        for (final String value in emailStrings[lang]!.values) {
          expect(value.trim(), isNotEmpty, reason: lang);
        }
        await tester.pumpWidget(host(EmailUpdatesPrompt(now: third), scale: 2));
        await tester.pumpAndSettle();
        expect(find.byKey(card), findsOneWidget, reason: lang);
        await tester.enterText(find.byKey(field), 'bad');
        // The invalid message is rendered inside the field.
        await tester.ensureVisible(
          find.byKey(const Key('email-updates-subscribe')),
        );
        await tester.tap(find.byKey(const Key('email-updates-subscribe')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: lang);

        expect(AppStrings.summaryText, contains(EmailStrings.t('privacy')));
        expect(AppStrings.informationText, contains('Substack'));
        expect(AppStrings.thirdPartyText, contains('Substack'));
        expect(AppStrings.childrenPrivacyText, EmailStrings.t('children'));
        expect(AppStrings.date, contains('29'));
      }
    });
  });
}
