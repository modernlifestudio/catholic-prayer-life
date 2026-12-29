import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/subscription_strings.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/screens/complete_compare_screen.dart';
import 'package:catholic_prayer/screens/trial_ended_screen.dart';
import 'package:catholic_prayer/widgets/paywall_sheet.dart';
import 'package:catholic_prayer/widgets/primary_button.dart';
import 'package:catholic_prayer/widgets/subscription_purchase.dart';

const MethodChannel channel = MethodChannel('prayerlife/entitlement');
const MethodChannel launcher = MethodChannel('plugins.flutter.io/url_launcher');

class Store {
  String? lifetimePrice = '£4.99';
  String? monthlyPrice = '£0.99';
  String monthlyResult = 'success';
  bool monthlyActive = false;
  DateTime? monthlyEnd;
  bool lifetime = false;
  int restores = 0;
  bool restoreMonthly = false;
  final List<String> calls = <String>[];

  Future<Object?> handle(MethodCall call) async {
    calls.add(call.method);
    switch (call.method) {
      case 'product':
        return lifetimePrice == null
            ? null
            : <String, Object?>{'displayPrice': lifetimePrice};
      case 'subscriptionProduct':
        return monthlyPrice == null
            ? null
            : <String, Object?>{
                'id': Entitlement.monthlyProductId,
                'displayPrice': monthlyPrice,
              };
      case 'subscriptionPurchase':
        if (monthlyResult == 'success') {
          monthlyActive = true;
          monthlyEnd = DateTime.now().toUtc().add(const Duration(days: 30));
        }
        return monthlyResult;
      case 'subscriptionOwnership':
        if (!monthlyActive || monthlyEnd == null) {
          return <String, Object?>{'active': false};
        }
        return <String, Object?>{
          'active': true,
          'productId': Entitlement.monthlyProductId,
          'expiresMs': monthlyEnd!.millisecondsSinceEpoch.toDouble(),
        };
      case 'purchase':
        lifetime = true;
        return 'success';
      case 'ownership':
        return <String, Object?>{'owns': lifetime, 'revoked': false};
      case 'sync':
        restores++;
        if (restoreMonthly) {
          monthlyActive = true;
          monthlyEnd = DateTime.now().toUtc().add(const Duration(days: 12));
        }
        return null;
      case 'cacheGet':
        return false;
      case 'cacheGetString':
        return null;
    }
    return null;
  }
}

Future<void> openPaywall(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (BuildContext context) => Scaffold(
          body: TextButton(
            key: const Key('open-paywall'),
            onPressed: () => PaywallSheet.show(context),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open-paywall')));
  await tester.pumpAndSettle();
}

Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final Finder scrollable = find.byType(Scrollable);
    if (scrollable.evaluate().isNotEmpty) {
      await tester.scrollUntilVisible(
        finder,
        180,
        scrollable: scrollable.first,
      );
    }
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void clearSubscriptionTimer() {
  Entitlement.instance.debugReset();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Store store;
  late List<String> launched;

  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
  });

  setUp(() {
    store = Store();
    launched = <String>[];
    UiCopy.debugSystemCode = 'en';
    Entitlement.instance.debugReset();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, store.handle);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(launcher, (MethodCall call) async {
          if (call.method == 'launch' || call.method == 'launchUrl') {
            final Object? args = call.arguments;
            if (args is Map) launched.add(args['url'] as String);
            return true;
          }
          return true;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(launcher, null);
    Entitlement.instance.debugReset();
    UiCopy.debugSystemCode = null;
  });

  testWidgets(
    'paywall shows lifetime and monthly store prices, terms, links and restore',
    (WidgetTester tester) async {
      await openPaywall(tester);
      expect(find.byKey(const Key('paywall')), findsOneWidget);
      expect(find.byKey(const Key('paywall-buy')), findsOneWidget);
      expect(
        find.text(SubscriptionStrings.t('lifetime', '£4.99')),
        findsOneWidget,
      );
      await reveal(tester, find.byKey(const Key('paywall-monthly')));
      expect(
        find.text(SubscriptionStrings.t('monthly', '£0.99')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('paywall-renewal-terms')), findsOneWidget);
      expect(
        find.text(SubscriptionStrings.t('terms', '£0.99')),
        findsOneWidget,
      );
      await reveal(tester, find.byKey(const Key('paywall-restore')));
      expect(find.text(AppStrings.restorePurchases), findsOneWidget);
      await reveal(tester, find.byKey(const Key('paywall-eula')));
      expect(find.text(SubscriptionStrings.t('eula')), findsOneWidget);
      expect(find.text(SubscriptionStrings.t('privacy')), findsOneWidget);
      expect(find.byKey(const Key('paywall-manage')), findsNothing);
    },
  );

  testWidgets('monthly purchase unlocks Complete and closes the paywall', (
    WidgetTester tester,
  ) async {
    await openPaywall(tester);
    await reveal(tester, find.byKey(const Key('paywall-monthly')));
    await tester.tap(find.byKey(const Key('paywall-monthly')));
    await tester.pumpAndSettle();
    expect(store.calls, contains('subscriptionPurchase'));
    expect(Entitlement.instance.hasActiveSubscription, isTrue);
    expect(Entitlement.instance.isComplete, isTrue);
    expect(Entitlement.instance.ownsForGood, isFalse);
    expect(find.byKey(const Key('paywall')), findsNothing);
    clearSubscriptionTimer();
  });

  testWidgets('cancelled or failed monthly purchase leaves the paywall open', (
    WidgetTester tester,
  ) async {
    for (final String result in <String>['cancelled', 'failed', 'pending']) {
      store.monthlyResult = result;
      store.monthlyActive = false;
      Entitlement.instance.debugReset();
      await openPaywall(tester);
      await reveal(tester, find.byKey(const Key('paywall-monthly')));
      await tester.tap(find.byKey(const Key('paywall-monthly')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('paywall')), findsOneWidget, reason: result);
      expect(Entitlement.instance.isComplete, isFalse, reason: result);
      if (result == 'pending') {
        expect(find.text(AppStrings.purchasePending), findsOneWidget);
      }
      if (result == 'failed') {
        expect(find.text(AppStrings.purchaseFailed), findsOneWidget);
      }
      await tester.tap(find.byKey(const Key('paywall-dismiss')));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('restore recovers an active monthly subscription', (
    WidgetTester tester,
  ) async {
    store.restoreMonthly = true;
    await openPaywall(tester);
    await reveal(tester, find.byKey(const Key('paywall-restore')));
    await tester.tap(find.byKey(const Key('paywall-restore')));
    await tester.pumpAndSettle();
    expect(store.restores, 1);
    expect(Entitlement.instance.hasActiveSubscription, isTrue);
    expect(find.byKey(const Key('paywall')), findsNothing);
    clearSubscriptionTimer();
  });

  testWidgets('legal links open the Apple terms and the privacy policy', (
    WidgetTester tester,
  ) async {
    await openPaywall(tester);
    await reveal(tester, find.byKey(const Key('paywall-eula')));
    await tester.tap(find.byKey(const Key('paywall-eula')));
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('paywall-privacy')));
    await tester.tap(find.byKey(const Key('paywall-privacy')));
    await tester.pumpAndSettle();
    expect(launched, contains(PurchaseLegalLinks.termsUrl));
    expect(launched, contains(PurchaseLegalLinks.privacyUrl));
    expect(
      PurchaseLegalLinks.termsUrl,
      'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
    );
    expect(
      PurchaseLegalLinks.privacyUrl,
      'https://modernlife.studio/privacy-policy/',
    );
  });

  testWidgets('missing monthly price disables the monthly button', (
    WidgetTester tester,
  ) async {
    store.monthlyPrice = null;
    await openPaywall(tester);
    await reveal(tester, find.byKey(const Key('paywall-monthly')));
    final PrimaryButton button = tester.widget<PrimaryButton>(
      find.byKey(const Key('paywall-monthly')),
    );
    expect(button.onPressed, isNull);
    expect(
      find.byKey(const Key('paywall-monthly-unavailable')),
      findsOneWidget,
    );
    expect(find.textContaining('£0.99'), findsNothing);
  });

  testWidgets('localised monthly price is shown as the store returns it', (
    WidgetTester tester,
  ) async {
    store.monthlyPrice = '1,19 €';
    store.lifetimePrice = '5,99 €';
    await openPaywall(tester);
    expect(
      find.text(SubscriptionStrings.t('lifetime', '5,99 €')),
      findsOneWidget,
    );
    await reveal(tester, find.byKey(const Key('paywall-monthly')));
    expect(
      find.text(SubscriptionStrings.t('monthly', '1,19 €')),
      findsOneWidget,
    );
  });

  testWidgets(
    'an active subscriber sees the subscription status, not a second monthly offer',
    (WidgetTester tester) async {
      store.monthlyActive = true;
      store.monthlyEnd = DateTime.now().toUtc().add(const Duration(days: 8));
      await Entitlement.instance.refresh();
      await openPaywall(tester);
      await reveal(
        tester,
        find.byKey(const Key('paywall-subscription-active')),
      );
      expect(find.text(SubscriptionStrings.t('active')), findsOneWidget);
      expect(find.byKey(const Key('paywall-monthly')), findsNothing);
      await reveal(tester, find.byKey(const Key('paywall-manage')));
      expect(find.byKey(const Key('paywall-manage')), findsOneWidget);
      clearSubscriptionTimer();
    },
  );

  testWidgets('comparison and trial-ended screens offer the monthly option', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CompleteCompareScreen()));
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('compare-monthly')));
    expect(find.byKey(const Key('compare-monthly')), findsOneWidget);
    expect(find.byKey(const Key('compare-restore')), findsOneWidget);
    await reveal(tester, find.byKey(const Key('compare-eula')));
    expect(find.byKey(const Key('compare-privacy')), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: TrialEndedScreen()));
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('trial-ended-monthly')));
    expect(find.byKey(const Key('trial-ended-monthly')), findsOneWidget);
    expect(find.byKey(const Key('trial-ended-restore')), findsOneWidget);
    await reveal(tester, find.byKey(const Key('trial-ended-eula')));
    expect(find.byKey(const Key('trial-ended-privacy')), findsOneWidget);
  });

  test('purchase wording is present in every app language', () {
    const List<String> keys = <String>[
      'lifetime',
      'lifetimeNoPrice',
      'monthly',
      'monthlyNoPrice',
      'terms',
      'termsNoPrice',
      'eula',
      'privacy',
    ];
    for (final String lang in <String>['en', 'es', 'fr', 'pt', 'it']) {
      final Map<String, String>? copy = SubscriptionStrings.strings[lang];
      expect(copy, isNotNull, reason: lang);
      for (final String key in keys) {
        expect(copy![key], isNotEmpty, reason: '$lang $key');
      }
      expect(copy!['terms'], contains('24'), reason: lang);
    }
  });
}
