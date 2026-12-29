import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/strings_128.dart';
import 'package:catholic_prayer/core/strings_130.dart';
import 'package:catholic_prayer/core/trial.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/growth_session.dart';
import 'package:catholic_prayer/data/notification_prompts.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/personalisation.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/main.dart';
import 'package:catholic_prayer/screens/candles_tab_screen.dart';
import 'package:catholic_prayer/screens/find_screen.dart';
import 'package:catholic_prayer/screens/main_shell.dart';
import 'package:catholic_prayer/screens/onboarding_screen.dart';
import 'package:catholic_prayer/screens/pray_tab_screen.dart';
import 'package:catholic_prayer/screens/saved_find_screen.dart';
import 'package:catholic_prayer/screens/saved_screen.dart';
import 'package:catholic_prayer/screens/today_screen.dart';
import 'package:catholic_prayer/screens/trial_welcome_screen.dart';
import 'package:catholic_prayer/widgets/app_segmented_control.dart';
import 'package:catholic_prayer/widgets/app_tab_bar.dart';
import 'package:catholic_prayer/widgets/candle_sanctuary_hero.dart';
import 'package:catholic_prayer/widgets/journal_panel.dart';
import 'package:catholic_prayer/widgets/paywall_sheet.dart';

import 'helpers/onboarding_130.dart';

const MethodChannel _store = MethodChannel('prayerlife/entitlement');
bool _trialAvailable = true;
bool _notificationsStarted = false;

Future<void> _initStore([Map<String, Object> values = const {}]) async {
  AppStorage.debugClearMemory();
  SharedPreferences.setMockInitialValues(<String, Object>{...values});
  await AppStorage.init();
}

Future<void> _launch(WidgetTester tester, {String? link}) async {
  if (link != null) {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = link;
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
  }
  // Start the notification queue in this widget test's fake clock.
  if (!_notificationsStarted) {
    NotificationService.instance.debugFakePlatform(granted: true);
    _notificationsStarted = true;
  }
  await tester.pumpWidget(CatholicPrayerApp(key: UniqueKey()));
  await tester.pumpAndSettle();
}

Future<void> _pushLink(WidgetTester tester, String link) async {
  final ByteData message = const JSONMethodCodec().encodeMethodCall(
    MethodCall('pushRouteInformation', <String, Object?>{
      'location': 'catholicprayerlife://$link',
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

Future<void> _close(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 21));
  await tester.pumpWidget(const SizedBox());
  await tester.pumpAndSettle();
}

int _tab(WidgetTester tester) =>
    tester.widget<AppTabBar>(find.byType(AppTabBar)).currentIndex;

Future<void> _openOnboarding(WidgetTester tester) async {
  // Start the notification queue in this widget test's fake clock.
  NotificationService.instance.debugFakePlatform(granted: true);
  await openOnboarding(tester);
}

void _expectTab(WidgetTester tester, int tab) {
  expect(_tab(tester), tab);
  final List<Finder> screens = <Finder>[
    find.byType(TodayScreen),
    find.byType(PrayScreen),
    find.byType(CandlesScreen),
    find.byType(SavedFindScreen),
  ];
  for (int i = 0; i < screens.length; i++) {
    expect(
      screens[i],
      i == tab ? findsOneWidget : findsNothing,
      reason: 'tab $tab, screen $i',
    );
  }
}

void _expectLink(WidgetTester tester, String link) {
  switch (link) {
    case 'find':
    case 'saved':
      _expectTab(tester, 3);
      final bool library = link == 'find';
      expect(
        tester
            .widget<AppSegmentedControl>(
              find.byKey(const Key('saved-find-switch')),
            )
            .selectedIndex,
        library ? 1 : 0,
      );
      expect(find.byType(FindScreen), library ? findsOneWidget : findsNothing);
      final Finder saved = find.byWidgetPredicate(
        (Widget w) => w is SavedScreen && w.mode == SavedScreenMode.savedOnly,
      );
      expect(saved, library ? findsNothing : findsOneWidget);
      if (!library) {
        expect(
          find.descendant(
            of: saved,
            matching: find.text(AppStrings.emptyPrayersLead),
          ),
          findsOneWidget,
        );
      }
    case 'intentions':
    case 'candles':
    case 'journal':
      _expectTab(tester, 2);
      expect(find.byType(CandleSanctuaryHero), findsOneWidget);
      final AppSegmentedControl segments = tester.widget<AppSegmentedControl>(
        find.descendant(
          of: find.byKey(const Key('candles-tab-screen')),
          matching: find.byType(AppSegmentedControl),
        ),
      );
      expect(segments.selectedIndex, link == 'journal' ? 2 : 1);
      expect(
        find.byType(JournalPanel),
        link == 'journal' ? findsOneWidget : findsNothing,
      );
      expect(
        find.text(AppStrings.emptyIntentionsLead),
        link == 'journal' ? findsNothing : findsOneWidget,
      );
  }
  expect(tester.takeException(), isNull);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
  });
  tearDownAll(PrayerRepository.resetInstalled);

  setUp(() async {
    await _initStore();
    Entitlement.instance.debugReset();
    Trial.instance.debugReset();
    Entitlement.instance.debugSet(complete: false, price: '£4.99');
    NotificationService.instance.debugReset();
    NotificationService.instance.debugFakePlatform(granted: true);
    GrowthSession.debugReset();
    debugResetWelcomeBack();
    UiCopy.debugSystemCode = 'en';
    _trialAvailable = true;
    _notificationsStarted = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_store, (MethodCall call) async {
          switch (call.method) {
            case 'cacheGet':
              return false;
            case 'ownership':
              return <String, Object?>{'owns': false, 'revoked': false};
            case 'product':
              return <String, Object?>{'displayPrice': '£4.99'};
            case 'trialProduct':
              return _trialAvailable
                  ? <String, Object?>{
                      'id': Trial.productId,
                      'displayPrice': 'Free',
                    }
                  : null;
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_store, null);
    Entitlement.instance.debugReset();
    Trial.instance.debugReset();
    NotificationService.instance.debugReset();
    GrowthSession.debugReset();
    debugResetWelcomeBack();
    UiCopy.debugSystemCode = null;
    MainShell.tabRequest.value = null;
    SavedScreen.segmentRequest.value = null;
  });

  group('first open', () {
    for (final bool trial in <bool>[true, false]) {
      final String offer = trial ? 'trial' : 'upgrade';

      testWidgets('the first prayer appears before the $offer offer', (
        WidgetTester tester,
      ) async {
        _trialAvailable = trial;
        await _launch(tester);

        expect(find.byType(OnboardingFlow), findsOneWidget);
        expect(find.byKey(const Key('onboarding-prayer')), findsOneWidget);
        expect(find.text(S128.t('obPrayer')), findsOneWidget);
        expect(Personalisation.firstPrayerDone, isFalse);
        expectNoOnboardingOffer('first screen');

        final List<String> steps = <String>[];
        await goToOnboardingReminder(
          tester,
          onStep: (String step) {
            steps.add(step);
            expectNoOnboardingOffer(step);
          },
        );
        expect(steps, <String>[
          'onboarding-page-1',
          'onboarding-heart',
          'onboarding-time-of-day',
          'onboarding-prayer-type',
          'onboarding-when',
        ]);
        expect(Personalisation.firstPrayerDone, isTrue);
        expect(SpiritualDays.load().length, 1);

        await tapOnboarding(tester, 'onboarding-remind');
        expect(AppStorage.dailyOn, isTrue);
        expect(
          find.byType(trial ? TrialWelcomeScreen : PaywallSheet),
          findsOneWidget,
        );
        await tester.pump(const Duration(seconds: 21));
        await dismissOnboardingOffer(tester, trial: trial);
        expect(find.byType(OnboardingFlow), findsNothing);
        expect(find.byKey(const Key('today-focus-card')), findsOneWidget);
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('onboard_seen'), isTrue);
        expect(tester.takeException(), isNull);
        await _close(tester);
      });

      testWidgets('skipping before the first prayer shows no $offer offer', (
        WidgetTester tester,
      ) async {
        _trialAvailable = trial;
        await _launch(tester);
        expect(find.byKey(const Key('onboarding-prayer')), findsOneWidget);
        await tapOnboarding(tester, 'onboarding-skip');
        expect(find.byType(OnboardingFlow), findsNothing);
        expectNoOnboardingOffer();
        expect(Personalisation.firstPrayerDone, isFalse);
        expect(find.byKey(const Key('today-focus-card')), findsOneWidget);
        await _close(tester);
      });
    }

    testWidgets('existing users with onboard_seen skip onboarding', (
      WidgetTester tester,
    ) async {
      await _initStore(<String, Object>{'onboard_seen': true});
      await _launch(tester);
      expect(AppStorage.onboardSeen, isTrue);
      expect(find.byType(OnboardingFlow), findsNothing);
      expectNoOnboardingOffer();
      expect(find.byKey(const Key('today-focus-card')), findsOneWidget);
      expect(Personalisation.firstPrayerDone, isFalse);
      expect(NotificationPrompts.lastAskedAt, isNull);
      expect(tester.takeException(), isNull);
      await _close(tester);
    });

    testWidgets('onboarding does not return after the first open', (
      WidgetTester tester,
    ) async {
      await _launch(tester);
      await goToOnboardingReminder(tester);
      await tapOnboarding(tester, 'onboarding-remind');
      await dismissOnboardingOffer(tester, trial: true);
      await _close(tester);

      debugResetWelcomeBack();
      await AppStorage.init();
      await _launch(tester);
      expect(find.byType(OnboardingFlow), findsNothing);
      expectNoOnboardingOffer();
      expect(find.byKey(const Key('today-focus-card')), findsOneWidget);
      expect(AppStorage.reminderTime, const TimeOfDay(hour: 8, minute: 0));
      await _close(tester);
    });
  });

  group('chosen reminder time', () {
    const List<(String, TimeOfDay)> choices = <(String, TimeOfDay)>[
      ('breakfast', TimeOfDay(hour: 8, minute: 0)),
      ('lunch', TimeOfDay(hour: 12, minute: 30)),
      ('bed', TimeOfDay(hour: 21, minute: 0)),
    ];
    for (final (String choice, TimeOfDay time) in choices) {
      testWidgets('$choice is saved and scheduled', (
        WidgetTester tester,
      ) async {
        await _openOnboarding(tester);
        await goToOnboardingReminder(tester);
        expect(AppStorage.reminderTime, isNull);
        await tapOnboarding(tester, 'onboarding-when-$choice');
        expectNoOnboardingOffer();
        await tapOnboarding(tester, 'onboarding-remind');

        final SharedPreferences prefs = await SharedPreferences.getInstance();
        expect(AppStorage.reminderTime, time);
        expect(prefs.getInt('reminder_hour'), time.hour);
        expect(prefs.getInt('reminder_minute'), time.minute);
        expect(prefs.getBool('daily_on'), isTrue);
        expect(prefs.getString(Personalisation.prayWhenKey), choice);
        expect(
          NotificationPrompts.recordedState,
          NotificationPermissionState.authorized,
        );
        expect(
          NotificationService.instance.debugPending.values.any(
            (r) => r.when.hour == time.hour && r.when.minute == time.minute,
          ),
          isTrue,
          reason: NotificationService.instance.debugPending.values
              .map((r) => r.when.toString())
              .join(', '),
        );
        await tester.pump(const Duration(seconds: 21));
        await dismissOnboardingOffer(tester);
        expect(find.byType(OnboardingFlow), findsNothing);
      });
    }

    testWidgets('a custom time is saved', (WidgetTester tester) async {
      await _openOnboarding(tester);
      await goToOnboardingReminder(tester);
      await tapOnboarding(tester, 'onboarding-when-custom');
      expect(find.byType(TimePickerDialog), findsOneWidget);

      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      final Finder fields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(TextField),
      );
      expect(fields, findsNWidgets(2));
      await tester.enterText(fields.at(0), '6');
      await tester.enterText(fields.at(1), '45');
      await tester.tap(find.text('AM'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.byType(TimePickerDialog), findsNothing);
      await tapOnboarding(tester, 'onboarding-remind');
      expect(AppStorage.reminderTime, const TimeOfDay(hour: 6, minute: 45));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('reminder_hour'), 6);
      expect(prefs.getInt('reminder_minute'), 45);
      expect(Personalisation.prayWhen, 'custom');
      expect(AppStorage.dailyOn, isTrue);
      await tester.pump(const Duration(seconds: 21));
      await dismissOnboardingOffer(tester);
    });
  });

  testWidgets('the four tabs render and can be opened', (
    WidgetTester tester,
  ) async {
    await _initStore(<String, Object>{'onboard_seen': true});
    tester.view.physicalSize = const Size(375, 667) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _launch(tester);

    final List<String> labels = <String>[
      AppStrings.tabToday,
      S130.t('tabPray'),
      S130.t('tabCandles'),
      [AppStrings.tabSaved, AppStrings.tabFind].join('/'),
    ];
    for (int i = 0; i < 4; i++) {
      expect(
        find.descendant(
          of: find.byKey(Key('tab-$i')),
          matching: find.text(labels[i]),
        ),
        findsOneWidget,
      );
    }
    expect(find.byKey(const Key('tab-4')), findsNothing);
    _expectTab(tester, 0);

    for (final int i in <int>[1, 2, 3, 0]) {
      await tester.tap(find.byKey(Key('tab-$i')));
      await tester.pumpAndSettle();
      _expectTab(tester, i);
      if (i == 1) {
        expect(find.byKey(const Key('pray-search')), findsOneWidget);
      } else if (i == 2) {
        expect(find.byType(CandleSanctuaryHero), findsOneWidget);
      } else if (i == 3) {
        expect(find.byKey(const Key('saved-find-switch')), findsOneWidget);
      } else {
        expect(find.byKey(const Key('today-focus-card')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
    await _close(tester);
  });

  group('deep links', () {
    for (final String link in <String>[
      'find',
      'saved',
      'intentions',
      'journal',
      'candles',
    ]) {
      testWidgets('$link opens the right tab from a cold start', (
        WidgetTester tester,
      ) async {
        await _initStore(<String, Object>{'onboard_seen': true});
        await _launch(tester, link: 'catholicprayerlife://$link');
        _expectLink(tester, link);
        await _close(tester);
      });

      testWidgets('$link opens the right tab while the app is open', (
        WidgetTester tester,
      ) async {
        await _initStore(<String, Object>{'onboard_seen': true});
        await _launch(tester);
        // Start from a different view inside the same family of tabs.
        await _pushLink(tester, link == 'journal' ? 'intentions' : 'journal');
        await _pushLink(tester, 'today');
        _expectTab(tester, 0);
        await _pushLink(tester, link);
        _expectLink(tester, link);

        if (link == 'saved') {
          await _pushLink(tester, 'find');
          _expectLink(tester, 'find');
          await _pushLink(tester, 'saved');
          _expectLink(tester, 'saved');
        }
        await _close(tester);
      });
    }
  });
}
