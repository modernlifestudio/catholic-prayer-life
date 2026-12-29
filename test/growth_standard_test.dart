import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_analytics.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/growth_session.dart';
import 'package:catholic_prayer/data/notification_prompts.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/review_prompt.dart';
import 'package:catholic_prayer/data/saints_catalog.dart';
import 'package:catholic_prayer/data/store_links.dart';
import 'package:catholic_prayer/main.dart';
import 'package:catholic_prayer/models/intention.dart';
import 'package:catholic_prayer/screens/onboarding_screen.dart';
import 'package:catholic_prayer/screens/programmes_screen.dart';
import 'package:catholic_prayer/screens/rosary_screen.dart';
import 'package:catholic_prayer/screens/pray_with_me_screen.dart';
import 'package:catholic_prayer/screens/saint_screen.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:catholic_prayer/v12/extras.dart';
import 'package:catholic_prayer/widgets/contextual_notification_banner.dart';
import 'package:catholic_prayer/data/personalisation.dart';
import 'helpers/onboarding_130.dart';

Future<void> pushLink(WidgetTester tester, String location) async {
  final ByteData message = const JSONMethodCodec().encodeMethodCall(
    MethodCall('pushRouteInformation', <String, Object?>{
      'location': location,
      'state': null,
    }),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    message,
    (_) {},
  );
  await tester.pumpAndSettle();
}

/// Cross-app growth standard for Catholic Prayer Life (Dec 2026).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync()),
    );
  });
  tearDownAll(PrayerRepository.resetInstalled);

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    AppStorage.debugClearMemory();
    Entitlement.instance.debugReset();
    NotificationService.instance.debugReset();
    AppAnalytics.clearAll();
    GrowthSession.debugReset();
    reviewPending = false;
    StoreLinks.debugProductPageIds = null;
    MoreFromModernLife.debugOpen = null;
    UiCopy.debugSystemCode = 'en';
  });

  tearDown(() {
    GrowthSession.debugReset();
    StoreLinks.debugProductPageIds = null;
    MoreFromModernLife.debugOpen = null;
    UiCopy.debugSystemCode = null;
  });

  final DateTime now = DateTime(2026, 12, 27, 9);

  group('review prompt: 3rd distinct day and 3 per rolling 365 days', () {
    bool ask({
      int completed = 3,
      int days = 3,
      bool speaking = false,
      DateTime? last,
      List<DateTime>? requests,
      bool firstSession = false,
      bool onboarding = false,
      bool warm = false,
    }) => reviewShouldAsk(
      completedPrayers: completed,
      distinctDays: days,
      speaking: speaking,
      lastAsked: last,
      now: now,
      warmMoment: warm,
      requests: requests,
      firstSession: firstSession,
      onboarding: onboarding,
    );

    test('needs the 3rd distinct day', () {
      expect(ask(days: 2), isFalse);
      expect(ask(days: 3), isTrue);
    });

    test('never in the first session, during onboarding or while speaking', () {
      expect(ask(firstSession: true), isFalse);
      expect(ask(onboarding: true), isFalse);
      expect(ask(speaking: true), isFalse);
    });

    test('120-day gap between requests', () {
      expect(ask(last: now.subtract(const Duration(days: 119))), isFalse);
      expect(ask(last: now.subtract(const Duration(days: 120))), isTrue);
    });

    test('at most 3 requests in any rolling 365 days', () {
      final List<DateTime> three = <DateTime>[
        now.subtract(const Duration(days: 360)),
        now.subtract(const Duration(days: 240)),
        now.subtract(const Duration(days: 120)),
      ];
      expect(ask(requests: three), isFalse);
      final List<DateTime> oldOne = <DateTime>[
        now.subtract(const Duration(days: 366)),
        now.subtract(const Duration(days: 240)),
        now.subtract(const Duration(days: 120)),
      ];
      expect(ask(requests: oldOne), isTrue);
    });

    test('recording: first session and onboarding never set it pending', () {
      AppStorage.setInt(GrowthSession.countKey, 1);
      for (int i = 0; i < 3; i++) {
        recordCompletion(now.add(Duration(days: i)), speaking: false);
      }
      expect(reviewPending, isFalse);

      AppStorage.debugClearMemory();
      AppStorage.setInt(GrowthSession.countKey, 3);
      GrowthSession.onboardingVisible = true;
      for (int i = 0; i < 3; i++) {
        recordCompletion(now.add(Duration(days: i)), speaking: false);
      }
      expect(reviewPending, isFalse);
    });

    test('recording: 3rd distinct day after the first session sets it pending', () {
      AppStorage.setInt(GrowthSession.countKey, 2);
      recordCompletion(now, speaking: false);
      recordCompletion(now.add(const Duration(days: 1)), speaking: false);
      expect(reviewPending, isFalse);
      recordCompletion(now.add(const Duration(days: 2)), speaking: false);
      expect(reviewPending, isTrue);
    });

    test('a paywall session never sets it pending', () {
      AppStorage.setInt(GrowthSession.countKey, 2);
      Entitlement.instance.paywallSeenThisSession = true;
      for (int i = 0; i < 3; i++) {
        recordCompletion(now.add(Duration(days: i)), speaking: false);
      }
      expect(reviewPending, isFalse);
    });

    test('a reminder invitation in this session defers the review', () async {
      AppStorage.setInt(GrowthSession.countKey, 2);
      reviewPending = true;
      GrowthSession.markNotificationPromptShown();
      await maybeAskOnHome(now);
      expect(reviewPending, isTrue);
      expect(AppStorage.reviewAskedAt, isNull);
    });

    test('requesting records history and the on-device review events', () async {
      await requestNativeReview(now);
      expect(reviewRequests().length, 1);
      expect(GrowthSession.reviewPromptShown, isTrue);
      expect(AppAnalytics.countOf('review_prompt_requested'), 1);
      expect(AppAnalytics.countOf('review_prompt_shown'), 1);
    });

    test('the write-review link is unchanged', () {
      expect(
        File('lib/core/app_strings.dart').readAsStringSync(),
        contains('https://apps.apple.com/app/id6820480958?action=write-review'),
      );
    });
  });

  group('notification invitation: global cooldown, limits, onboarding permission', () {
    const NotificationPromptPlacement a =
        NotificationPromptPlacement.firstPrayerCompleted;
    const NotificationPromptPlacement b =
        NotificationPromptPlacement.programmeStarted;

    test('"Not now" on one placement hides every placement for 14 days', () {
      NotificationPrompts.dismissPlacement(a, now: now);
      expect(
        NotificationPrompts.shouldShow(b, permissionGranted: false,
            now: now.add(const Duration(days: 13))),
        isFalse,
      );
      expect(
        NotificationPrompts.shouldShow(b, permissionGranted: false,
            now: now.add(const Duration(days: 14))),
        isTrue,
      );
    });

    test('at most two automatic offers', () {
      NotificationPrompts.recordOfferShown(a, now: now);
      expect(NotificationPrompts.automaticOffers, 1);
      GrowthSession.debugReset();
      NotificationPrompts.recordOfferShown(b, now: now);
      expect(NotificationPrompts.automaticOffers, 2);
      GrowthSession.debugReset();
      expect(
        NotificationPrompts.shouldShow(a, permissionGranted: false, now: now),
        isFalse,
      );
    });

    test('only one prompt per session', () {
      GrowthSession.markReviewPromptShown();
      expect(
        NotificationPrompts.shouldShow(a, permissionGranted: false, now: now),
        isFalse,
      );
    });

    test('never during onboarding, never once granted', () {
      GrowthSession.onboardingVisible = true;
      expect(
        NotificationPrompts.shouldShow(a, permissionGranted: false, now: now),
        isFalse,
      );
      GrowthSession.onboardingVisible = false;
      expect(
        NotificationPrompts.shouldShow(a, permissionGranted: true, now: now),
        isFalse,
      );
      expect(
        NotificationPrompts.shouldShow(
          NotificationPromptPlacement.firstLaunch,
          permissionGranted: false,
          now: now,
        ),
        isFalse,
      );
    });

    test('offer records notification_prompt_shown on device', () {
      NotificationPrompts.recordOfferShown(a, now: now);
      expect(AppAnalytics.countOf('notification_prompt_shown'), 1);
    });

    testWidgets('banner respects the global cooldown from another placement', (
      WidgetTester tester,
    ) async {
      NotificationService.instance.debugFakePlatform(granted: false);
      NotificationPrompts.dismissPlacement(b);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ContextualNotificationBanner(placement: a)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('contextual-notif-firstPrayerCompleted')),
          findsNothing);
    });

    testWidgets('onboarding "Remind me" saves the time and asks iOS then', (
      WidgetTester tester,
    ) async {
      NotificationService.instance.debugFakePlatform(granted: false);
      await openOnboarding(tester);
      await goToOnboardingReminder(
        tester,
        onStep: (String step) {
          expect(NotificationPrompts.lastAskedAt, isNull, reason: step);
          expect(NotificationPrompts.recordedState,
              NotificationPermissionState.notDetermined, reason: step);
        },
      );
      await tapOnboarding(tester, 'onboarding-when-lunch');
      // Choosing a time only selects it; saving asks for permission.
      expect(NotificationPrompts.lastAskedAt, isNull);
      await tapOnboarding(tester, 'onboarding-remind');
      expect(AppStorage.reminderTime, const TimeOfDay(hour: 12, minute: 30));
      expect(Personalisation.prayWhen, 'lunch');
      // Declining the system permission keeps the time but leaves it off.
      expect(AppStorage.dailyOn, isFalse);
      expect(NotificationPrompts.reminderOptedInAtOnboarding, isTrue);
      expect(NotificationPrompts.lastAskedAt, isNotNull);
      expect(NotificationPrompts.recordedState,
          NotificationPermissionState.denied);
      expect(AppAnalytics.countOf('notification_permission_requested'), 1);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.pump(const Duration(seconds: 21));
      await dismissOnboardingOffer(tester);
      expect(find.byType(OnboardingFlow), findsNothing);
    });

    test('onboarding source asks permission only when saving the reminder time', () {
      final String src =
          File('lib/screens/onboarding_screen.dart').readAsStringSync();
      final int start = src.indexOf('Future<void> _saveWhen()');
      final int end = src.indexOf('Future<void> _notNow()');
      expect(start, greaterThanOrEqualTo(0));
      expect(end, greaterThan(start));
      expect('requestPermission'.allMatches(src).length, 1);
      expect(src.substring(start, end).contains('requestPermission'), isTrue);
      expect(src.contains('ensurePermission'), isFalse);
    });
  });

  group('deep links', () {
    test('new planned routes parse', () {
      expect(DeepLinks.parseRoute('catholicprayerlife://find'),
          const DeepLink(LinkKind.find));
      expect(DeepLinks.parseRoute('catholicprayerlife://journal'),
          const DeepLink(LinkKind.journal));
      expect(DeepLinks.parseRoute('catholicprayerlife://rosary'),
          const DeepLink(LinkKind.rosary));
      expect(DeepLinks.parseRoute('catholicprayerlife://pray-with-me'),
          const DeepLink(LinkKind.prayWithMe));
      expect(DeepLinks.parseRoute('catholicprayerlife://paywall'),
          const DeepLink(LinkKind.paywall));
      expect(DeepLinks.parseRoute('catholicprayerlife://saint/st-joseph'),
          const DeepLink(LinkKind.saint, 'st-joseph'));
      expect(DeepLinks.parseRoute('catholicprayerlife://saint'),
          const DeepLink(LinkKind.page, 'saint'));
    });

    test('every existing route still parses as before', () {
      const Map<String, DeepLink> existing = <String, DeepLink>{
        'advent': DeepLink(LinkKind.advent),
        'lent': DeepLink(LinkKind.lent),
        'today': DeepLink(LinkKind.today),
        'saved': DeepLink(LinkKind.saved),
        'intentions': DeepLink(LinkKind.intentions),
        'church': DeepLink(LinkKind.page, 'church'),
        'hub/pray': DeepLink(LinkKind.page, 'pray'),
        'hub/prepare': DeepLink(LinkKind.page, 'prepare'),
        'hub/family': DeepLink(LinkKind.page, 'family'),
        'hub/remember': DeepLink(LinkKind.page, 'remember'),
        'need/healing': DeepLink(LinkKind.need, 'healing'),
        'novena/pd-novena-immaculate':
            DeepLink(LinkKind.novena, 'pd-novena-immaculate'),
        'prayer/cpl-0077': DeepLink(LinkKind.prayer, 'cpl-0077'),
        'daily': DeepLink(LinkKind.page, 'daily'),
        'morning': DeepLink(LinkKind.page, 'morning'),
        'midday': DeepLink(LinkKind.page, 'midday'),
        'evening': DeepLink(LinkKind.page, 'evening'),
        'scripture': DeepLink(LinkKind.page, 'scripture'),
        'programmes': DeepLink(LinkKind.page, 'programmes'),
        'programme/seven-days-with-jesus':
            DeepLink(LinkKind.programme, 'seven-days-with-jesus'),
        'journey': DeepLink(LinkKind.page, 'journey'),
        'intention/Mum': DeepLink(LinkKind.intention, 'mum'),
      };
      existing.forEach((String path, DeepLink want) {
        expect(DeepLinks.parseRoute('catholicprayerlife://$path'), want,
            reason: path);
      });
      expect(
        DeepLinks.parseRoute('https://modernlife.studio/need/grief'),
        const DeepLink(LinkKind.need, 'grief'),
      );
      expect(DeepLinks.parseRoute('catholicprayerlife://nowhere'), isNull);
    });

    testWidgets('warm start opens rosary, pray with me and a saint', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const CatholicPrayerApp());
      await tester.pumpAndSettle();

      await pushLink(tester, 'catholicprayerlife://rosary');
      expect(find.byType(RosaryScreen), findsOneWidget);

      await pushLink(tester, 'catholicprayerlife://pray-with-me');
      expect(find.byType(PrayWithMeScreen), findsOneWidget);

      final String saintId = SaintsCatalog.entries.first.id;
      await pushLink(tester, 'catholicprayerlife://saint/$saintId');
      expect(find.byType(SaintScreen), findsOneWidget);
      expect(AppAnalytics.countOf('deep_link_open'), 3);
    });

    testWidgets('unknown programme id falls back to the programmes list', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const CatholicPrayerApp());
      await tester.pumpAndSettle();
      await pushLink(tester, 'catholicprayerlife://programme/not-a-programme');
      expect(find.byType(ProgrammesScreen), findsOneWidget);
      expect(find.byType(ProgrammeDetailScreen), findsNothing);
    });

    testWidgets('journal link opens the Journal segment with its unlock', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const CatholicPrayerApp());
      await tester.pumpAndSettle();
      await pushLink(tester, 'catholicprayerlife://journal');
      expect(find.byKey(const Key('journal-unlock')), findsOneWidget);
    });

    testWidgets('paywall link shows the unlock sheet for a free user', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const CatholicPrayerApp());
      await tester.pumpAndSettle();
      await pushLink(tester, 'catholicprayerlife://paywall');
      expect(find.byKey(const Key('paywall')), findsOneWidget);
      // Let the product-load timeout (20 s) finish so no timer is left.
      await tester.pump(const Duration(seconds: 21));
      await tester.pumpAndSettle();
    });
  });

  group('cross-links and separation', () {
    test('Pontifex and Spread the Gospel are listed, Catholic Family hidden', () {
      expect(MoreFromModernLife.showCatholicFamily, isFalse);
      expect(
        MoreFromModernLife.appLinks.map((e) => e.id).toList(),
        <String>['6846537971', '6846736972'],
      );
    });

    test('no President Sim or Housekeeping Club anywhere in the app', () {
      final RegExp banned = RegExp(
        r'6846552727|president.?sim|housekeeping',
        caseSensitive: false,
      );
      final List<String> hits = <String>[];
      for (final FileSystemEntity f in Directory('lib').listSync(recursive: true)) {
        if (f is File && f.path.endsWith('.dart')) {
          if (banned.hasMatch(f.readAsStringSync())) hits.add(f.path);
        }
      }
      final String swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();
      expect(banned.hasMatch(swift), isFalse);
      expect(hits, isEmpty);
    });

    testWidgets('Settings shows the two apps and opens them', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 8000);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final List<Uri> opened = <Uri>[];
      MoreFromModernLife.debugOpen = (Uri uri) async {
        opened.add(uri);
        return true;
      };
      await tester.pumpWidget(
        IntentionsScope(
          controller: IntentionsController(initial: <Intention>[]),
          child: const MaterialApp(home: SettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('settings-more-from-footer')),
        300,
      );
      expect(find.text('Pontifex'), findsOneWidget);
      expect(find.text('Spread the Gospel'), findsOneWidget);
      expect(find.text('Catholic Family'), findsNothing);
      await tester.tap(find.byKey(const Key('settings-app-link-6846537971')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('settings-app-link-6846736972')));
      await tester.pump();
      expect(opened, <Uri>[
        MoreFromModernLife.pontifexUri,
        MoreFromModernLife.spreadTheGospelUri,
      ]);
      expect(AppAnalytics.countOf('cross_link_tap'), 2);
    });
  });

  group('share links and on-device analytics', () {
    test('plain App Store link unless a Custom Product Page is set', () {
      expect(StoreLinks.shareUrl('prayer'),
          'https://apps.apple.com/app/id6820480958');
      StoreLinks.debugProductPageIds = <String, String>{'prayer': 'abc-123'};
      expect(StoreLinks.shareUrl('prayer'),
          'https://apps.apple.com/app/id6820480958?ppid=abc-123');
      expect(StoreLinks.shareUrl('saint'),
          'https://apps.apple.com/app/id6820480958');
      expect(
        StoreLinks.applyTo('Shared\nhttps://apps.apple.com/app/id6820480958'),
        'Shared\nhttps://apps.apple.com/app/id6820480958?ppid=abc-123',
      );
    });

    test('share tap is recorded on device', () {
      StoreLinks.recordShareTap('daily');
      expect(AppAnalytics.countOf('share_tap'), 1);
    });

    test('standard event names are recorded beside existing ones', () {
      AppAnalytics.recordSession(now);
      AppAnalytics.trackOnce('onboarding_completed', AnalyticsCategory.acquisition);
      AppAnalytics.track('paywall_viewed', AnalyticsCategory.revenue);
      AppAnalytics.track('purchase_completed', AnalyticsCategory.revenue);
      for (final String name in <String>[
        'first_launch',
        'first_open',
        'onboarding_completed',
        'onboarding_complete',
        'paywall_viewed',
        'paywall_view',
        'purchase_completed',
        'purchase',
      ]) {
        expect(AppAnalytics.countOf(name), 1, reason: name);
      }
      expect(AppAnalytics.events().length, lessThanOrEqualTo(500));
    });
  });

  group('zero AI wording', () {
    test('no AI, artificial intelligence or chatbot in UI, copy or metadata', () {
      const List<String> allowedPrayerIntention = <String>[
        'For the good use of artificial intelligence',
        'That artificial intelligence serves human dignity and is used wisely.',
      ];
      final RegExp ai = RegExp(
        r'\bAI\b|artificial intelligence|chatbot',
        caseSensitive: false,
      );
      final RegExp aiWord = RegExp(r'\bAI\b');
      final List<String> hits = <String>[];
      final List<String> roots = <String>['lib', 'assets', 'ios/Runner'];
      for (final String root in roots) {
        for (final FileSystemEntity f
            in Directory(root).listSync(recursive: true)) {
          if (f is! File) continue;
          if (!RegExp(r'\.(dart|json|plist|strings|swift|xcstrings)$')
              .hasMatch(f.path)) {
            continue;
          }
          final String text = f.readAsStringSync();
          for (final String line in text.split('\n')) {
            // Pre-existing Catholic prayer intention in lib/v12/extras.dart,
            // not a claim about how the app is made. Allowed as is.
            if (f.path == 'lib/v12/extras.dart' &&
                allowedPrayerIntention.any(line.contains)) {
              continue;
            }
            if (aiWord.hasMatch(line) ||
                RegExp(r'artificial intelligence|chatbot', caseSensitive: false)
                    .hasMatch(line)) {
              hits.add('${f.path}: ${line.trim()}');
            }
          }
        }
      }
      expect(ai.pattern.isNotEmpty, isTrue);
      expect(hits, isEmpty);
    });
  });
}
