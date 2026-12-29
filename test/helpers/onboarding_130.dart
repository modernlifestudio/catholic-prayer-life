import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/data/personalisation.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/screens/onboarding_screen.dart';
import 'package:catholic_prayer/screens/trial_welcome_screen.dart';
import 'package:catholic_prayer/widgets/paywall_sheet.dart';

Future<void> tapOnboarding(WidgetTester tester, String key) async {
  final Finder f = find.byKey(Key(key));
  expect(f, findsOneWidget, reason: key);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// Prays the first prayer, answers the three questions and stops at
/// "When will you pray?".
Future<void> goToOnboardingReminder(
  WidgetTester tester, {
  void Function(String step)? onStep,
}) async {
  onStep?.call('onboarding-page-1');
  await tapOnboarding(tester, 'onboarding-pray');
  await tapOnboarding(tester, 'onboarding-continue');
  const List<(String, String)> steps = <(String, String)>[
    ('onboarding-heart', 'onboarding-heart-peace'),
    ('onboarding-time-of-day', 'onboarding-time-morning'),
    ('onboarding-prayer-type', 'onboarding-type-short'),
  ];
  for (final (String page, String choice) in steps) {
    expect(find.byKey(Key(page)), findsOneWidget, reason: page);
    onStep?.call(page);
    await tapOnboarding(tester, choice);
  }
  expect(find.byKey(const Key('onboarding-when')), findsOneWidget);
  onStep?.call('onboarding-when');
}

void expectNoOnboardingOffer([String? step]) {
  expect(find.byType(TrialWelcomeScreen), findsNothing, reason: step);
  expect(find.byType(PaywallSheet), findsNothing, reason: step);
}

/// Opens onboarding on its own route, as the app does.
Future<void> openOnboarding(
  WidgetTester tester, {
  bool offerTrial = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (BuildContext context) => Scaffold(
          body: TextButton(
            key: const Key('test-open-onboarding'),
            onPressed: () => OnboardingFlow.show(
              context,
              count: PrayerRepository.uniquePrayerCount,
              offerTrial: offerTrial,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('test-open-onboarding')));
  await tester.pumpAndSettle();
  expect(find.byType(OnboardingFlow), findsOneWidget);
}

/// Checks that the expected offer is showing, then dismisses it.
Future<void> dismissOnboardingOffer(
  WidgetTester tester, {
  bool trial = false,
}) async {
  expect(
    find.byType(trial ? TrialWelcomeScreen : PaywallSheet),
    findsOneWidget,
  );
  expect(Personalisation.firstPrayerDone, isTrue);
  await tapOnboarding(tester, trial ? 'trial-free' : 'paywall-dismiss');
}
