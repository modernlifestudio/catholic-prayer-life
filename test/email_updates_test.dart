import 'dart:async';
import 'dart:io';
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
import 'package:catholic_prayer/data/newsletter.dart';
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
  late List<Map<String, dynamic>> requests;
  late bool canOpen;
  late NewsletterResponse response;

  const NewsletterResponse pendingResponse = NewsletterResponse(
    200,
    '{"ok":true,"status":"pending"}',
  );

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
    requests = <Map<String, dynamic>>[];
    canOpen = true;
    response = pendingResponse;
    EmailUpdates.newsletter.debugReset();
    EmailUpdates.newsletter.debugTransport =
        (Uri uri, Map<String, String> headers, String body) async {
          expect(headers['Content-Type'], 'application/json');
          opened.add(uri);
          requests.add((jsonDecode(body) as Map).cast<String, dynamic>());
          if (!canOpen) return const NewsletterResponse(503, '');
          return response;
        };
  });

  tearDown(() {
    EmailUpdates.newsletter.debugReset();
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

    test('subscribing posts the address to the Modern Life website', () async {
      final EmailSubscribeResult result = await EmailUpdates.subscribe(
        '  $address  ',
        placement: 'today',
      );
      expect(result, EmailSubscribeResult.success);
      expect(opened, <Uri>[
        Uri.parse('https://modernlife.studio/api/subscribe.php'),
      ]);
      expect(requests.single, <String, dynamic>{
        'email': address,
        'source': 'prayer-life-app',
        'list': 'modernlife',
        'website': '',
      });
      expect(EmailUpdates.subscribed, isTrue);
    });

    test('optional first name is limited to 80 characters', () async {
      await EmailUpdates.subscribe(
        address,
        placement: 'settings',
        firstName: 'A' * 90,
      );
      expect(requests.single['first_name'], 'A' * 80);
    });

    test('invalid addresses and failed requests do not subscribe', () async {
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
      EmailUpdates.newsletter.debugTransport =
          (Uri uri, Map<String, String> headers, String body) async =>
              throw const SocketException('offline');
      expect(
        await EmailUpdates.subscribe(address, placement: 'today'),
        EmailSubscribeResult.failed,
      );
      expect(EmailUpdates.subscribed, isFalse);
      expect(EmailUpdates.canShow(third), isTrue);
    });

    test('double submission sends only one request', () async {
      final Completer<NewsletterResponse> pending =
          Completer<NewsletterResponse>();
      int calls = 0;
      EmailUpdates.newsletter.debugTransport =
          (Uri uri, Map<String, String> headers, String body) {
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
      pending.complete(pendingResponse);
      expect(await one, EmailSubscribeResult.success);
      expect(calls, 1);
    });

    test('failed sign-up survives a restart and retries only once', () async {
      canOpen = false;
      await EmailUpdates.subscribe(address, placement: 'settings');
      expect(EmailUpdates.newsletter.savedEmail, address);
      expect(EmailUpdates.newsletter.retryPending, isTrue);

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final Map<String, Object> stored = <String, Object>{
        for (final String k in prefs.getKeys()) k: prefs.get(k)!,
      };
      SharedPreferences.setMockInitialValues(stored);
      await AppStorage.init();
      AppStorage.debugClearMemory();

      await EmailUpdates.newsletter.start();
      expect(requests, hasLength(2));
      expect(requests.last['email'], address);
      expect(EmailUpdates.newsletter.retryPending, isFalse);
      expect(EmailUpdates.newsletter.savedEmail, address);

      await EmailUpdates.newsletter.opened();
      await EmailUpdates.newsletter.checkConnectivity();
      expect(requests, hasLength(2));
      expect(EmailUpdates.subscribed, isFalse);

      canOpen = true;
      expect(
        await EmailUpdates.subscribe(address, placement: 'settings'),
        EmailSubscribeResult.success,
      );
      expect(requests, hasLength(3));
      expect(EmailUpdates.newsletter.savedEmail, isNull);
    });

    test('offline sign-up retries when connectivity returns', () async {
      final Newsletter n = EmailUpdates.newsletter;
      int calls = 0;
      bool online = false;
      n.debugConnectivity = () async => online;
      n.debugTransport =
          (Uri uri, Map<String, String> headers, String body) async {
            calls++;
            if (!online) throw const SocketException('offline');
            return pendingResponse;
          };
      await n.start();
      expect(
        await EmailUpdates.subscribe(address, placement: 'today'),
        EmailSubscribeResult.failed,
      );
      await n.checkConnectivity();
      expect(calls, 1);
      online = true;
      await n.checkConnectivity();
      expect(calls, 2);
      expect(EmailUpdates.subscribed, isTrue);
      expect(n.savedEmail, isNull);
      for (final String key
          in (await SharedPreferences.getInstance()).getKeys()) {
        expect(
          (await SharedPreferences.getInstance()).get(key).toString(),
          isNot(contains('example.com')),
        );
      }
      await n.opened();
      expect(calls, 2);
    });

    test(
      'server failure retries after connectivity drops and returns',
      () async {
        final Newsletter n = EmailUpdates.newsletter;
        bool online = true;
        n.debugConnectivity = () async => online;
        canOpen = false;
        await EmailUpdates.subscribe(address, placement: 'settings');
        await n.checkConnectivity();
        expect(requests, hasLength(1));
        online = false;
        await n.checkConnectivity();
        online = true;
        canOpen = true;
        await n.checkConnectivity();
        expect(requests, hasLength(2));
        expect(EmailUpdates.subscribed, isTrue);
      },
    );

    test(
      'cancelling, editing or dismissing removes the automatic retry',
      () async {
        canOpen = false;
        final Newsletter n = EmailUpdates.newsletter;
        await EmailUpdates.subscribe(address, placement: 'settings');
        await n.cancel();
        expect(n.savedEmail, isNull);
        await n.opened();

        await EmailUpdates.subscribe(address, placement: 'settings');
        await n.edited('other@example.com');
        await n.opened();

        await EmailUpdates.subscribe(address, placement: 'today');
        EmailUpdates.dismiss(third);
        await n.opened();
        expect(requests, hasLength(3));
      },
    );

    test('rate limit waits for Retry-After in seconds or as a date', () async {
      final Newsletter n = EmailUpdates.newsletter;
      DateTime now = DateTime.utc(2026, 12, 30, 10);
      n.clock = () => now;
      response = const NewsletterResponse(429, '', retryAfter: '120');
      expect(
        await EmailUpdates.subscribe(address, placement: 'settings'),
        EmailSubscribeResult.rateLimited,
      );
      response = pendingResponse;
      now = now.add(const Duration(seconds: 119));
      await n.opened();
      expect(
        await EmailUpdates.subscribe(address, placement: 'settings'),
        EmailSubscribeResult.rateLimited,
      );
      expect(requests, hasLength(1));
      now = now.add(const Duration(seconds: 1));
      response = NewsletterResponse(
        429,
        '',
        retryAfter: HttpDate.format(now.add(const Duration(minutes: 5))),
      );
      expect(
        await EmailUpdates.subscribe(address, placement: 'settings'),
        EmailSubscribeResult.rateLimited,
      );
      expect(
        n.retryAfter!.isAtSameMomentAs(now.add(const Duration(minutes: 5))),
        isTrue,
      );
      response = pendingResponse;
      now = now.add(const Duration(minutes: 5));
      expect(
        await EmailUpdates.subscribe(address, placement: 'settings'),
        EmailSubscribeResult.success,
      );
      expect(requests, hasLength(3));
    });

    test('unexpected responses are not treated as subscriptions', () async {
      for (final NewsletterResponse bad in <NewsletterResponse>[
        const NewsletterResponse(200, '<html>Not available</html>'),
        const NewsletterResponse(200, '{"ok":false,"status":"pending"}'),
        const NewsletterResponse(200, '{"ok":true,"status":"unknown"}'),
        const NewsletterResponse(302, ''),
        const NewsletterResponse(400, '{"ok":false,"error":"invalid_list"}'),
      ]) {
        response = bad;
        expect(
          await EmailUpdates.subscribe(address, placement: 'settings'),
          EmailSubscribeResult.rejected,
        );
        expect(EmailUpdates.subscribed, isFalse);
        expect(EmailUpdates.newsletter.retryPending, isFalse);
      }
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

    testWidgets('validates, subscribes and hides after subscribing', (
      WidgetTester tester,
    ) async {
      threeDays();
      await tester.pumpWidget(host(EmailUpdatesPrompt(now: third)));
      await tester.pumpAndSettle();
      expect(find.byKey(card), findsOneWidget);
      expect(find.text('Email updates (optional)'), findsOneWidget);
      expect(GrowthSession.emailShownOn(third), isTrue);
      expect(
        find.text(
          "We'll only email you about Modern Life. Unsubscribe anytime.",
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byKey(field), 'not-an-email');
      await tester.tap(find.byKey(const Key('email-updates-subscribe')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(opened, isEmpty);

      await tester.enterText(find.byKey(field), address);
      await tester.tap(find.byKey(const Key('email-updates-subscribe')));
      await tester.pumpAndSettle();
      expect(requests.single['email'], address);
      expect(find.byKey(const Key('email-updates-success')), findsOneWidget);
      expect(
        find.text('Check your email to confirm your subscription'),
        findsOneWidget,
      );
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

    testWidgets('keeps the address when the request fails', (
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
      expect(find.text(EmailStrings.t('success')), findsOneWidget);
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
        expect(AppStrings.informationText, contains('modernlife.studio'));
        expect(AppStrings.thirdPartyText, contains('modernlife.studio'));
        expect(AppStrings.childrenPrivacyText, EmailStrings.t('children'));
        expect(AppStrings.date, contains('29'));
      }
    });
  });

  for (final String placement in <String>['today', 'settings']) {
    testWidgets('$placement shows server responses in place', (
      WidgetTester tester,
    ) async {
      threeDays();
      await tester.pumpWidget(
        placement == 'today'
            ? host(EmailUpdatesPrompt(now: third))
            : const MaterialApp(home: EmailUpdatesScreen()),
      );
      await tester.pumpAndSettle();
      const Key button = Key('email-updates-subscribe');
      await tester.enterText(find.byKey(field), address);

      response = const NewsletterResponse(
        400,
        '{"ok":false,"error":"invalid_email"}',
      );
      await tester.tap(find.byKey(button));
      await tester.pumpAndSettle();
      final TextField input = tester.widget<TextField>(find.byKey(field));
      expect(input.decoration!.errorText, 'Enter a valid email address.');

      DateTime now = DateTime(2026, 12, 30, 10);
      EmailUpdates.newsletter.clock = () => now;
      response = const NewsletterResponse(429, '', retryAfter: '60');
      await tester.tap(find.byKey(button));
      await tester.pumpAndSettle();
      expect(
        find.text('Too many tries, please try again later'),
        findsOneWidget,
      );
      expect(find.text(address), findsOneWidget);

      now = now.add(const Duration(seconds: 61));
      response = const NewsletterResponse(500, '');
      await tester.tap(find.byKey(button));
      await tester.pumpAndSettle();
      expect(find.text(EmailStrings.t('error')), findsOneWidget);
      expect(find.text(address), findsOneWidget);

      response = const NewsletterResponse(
        200,
        '{"ok":true,"status":"already_subscribed"}',
      );
      await EmailUpdates.newsletter.opened();
      await tester.pumpAndSettle();
      expect(find.text("You're already subscribed"), findsOneWidget);
      expect(find.byKey(field), findsNothing);
    });
  }

  testWidgets(
    'earlier subscribers keep their state and can use another address',
    (WidgetTester tester) async {
      AppStorage.setFlag(EmailUpdates.subscribedKey, true);
      await tester.pumpWidget(const MaterialApp(home: EmailUpdatesScreen()));
      expect(find.text(EmailStrings.t('subscribed')), findsOneWidget);
      await tester.tap(find.byKey(const Key('email-updates-another')));
      await tester.pumpAndSettle();
      expect(find.byKey(field), findsOneWidget);
      expect(requests, isEmpty);
    },
  );

  test('app contains no links to the former newsletter service', () {
    final String old = <String>['sub', 'stack'].join();
    for (final File file in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      final String content = file.readAsStringSync().toLowerCase();
      expect(content, isNot(contains(old)), reason: file.path);
      expect(content, isNot(contains('/go/newsletter')), reason: file.path);
    }
  });
}
