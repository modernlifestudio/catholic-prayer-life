import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/trial.dart';

const MethodChannel channel = MethodChannel('prayerlife/entitlement');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final Entitlement e = Entitlement.instance;
  late DateTime now;
  late Map<String, bool> flags;
  late Map<String, String> strings;
  DateTime? storeEnd;
  bool lifetime = false;
  bool revoked = false;
  bool offline = false;
  String purchaseResult = 'success';
  int restores = 0;
  DateTime? restorableEnd;
  DateTime? trialStart;
  String? reportedProduct;

  setUp(() {
    e.debugReset();
    now = DateTime.fromMillisecondsSinceEpoch(
      DateTime.now().millisecondsSinceEpoch,
      isUtc: true,
    );
    flags = <String, bool>{};
    strings = <String, String>{};
    storeEnd = null;
    lifetime = false;
    revoked = false;
    offline = false;
    purchaseResult = 'success';
    restores = 0;
    restorableEnd = null;
    trialStart = null;
    reportedProduct = Entitlement.monthlyProductId;
    e.subscriptionClock = () => now;
    Trial.instance.clock = () => now;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          final Map<Object?, Object?> args =
              (call.arguments as Map<Object?, Object?>?) ??
              <Object?, Object?>{};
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
            case 'ownership':
              if (offline) throw PlatformException(code: 'offline');
              return <String, Object?>{'owns': lifetime, 'revoked': revoked};
            case 'purchase':
              lifetime = true;
              return 'success';
            case 'subscriptionOwnership':
              if (offline) throw PlatformException(code: 'offline');
              final DateTime? end = storeEnd;
              if (end == null || !now.isBefore(end)) {
                return <String, Object?>{'active': false};
              }
              return <String, Object?>{
                'active': true,
                'productId': reportedProduct,
                'expiresMs': end.millisecondsSinceEpoch.toDouble(),
              };
            case 'subscriptionProduct':
              return <String, Object?>{
                'id': Entitlement.monthlyProductId,
                'displayPrice': '1,19 €',
              };
            case 'subscriptionPurchase':
              if (purchaseResult == 'success') {
                storeEnd = now.add(const Duration(days: 30));
              }
              return purchaseResult;
            case 'sync':
              restores++;
              if (restorableEnd != null) storeEnd = restorableEnd;
              return null;
            case 'trialOwnership':
              return trialStart == null
                  ? null
                  : <String, Object?>{
                      'owns': true,
                      'purchaseDateMs': trialStart!.millisecondsSinceEpoch,
                    };
          }
          return null;
        });
  });

  tearDown(() {
    e.debugReset();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('monthly purchase grants Complete without a lifetime grant', () async {
    await e.loadSubscriptionProduct();
    expect(e.subscriptionPrice, '1,19 €');
    expect(await e.buySubscription(), PurchaseOutcome.success);
    expect(e.isComplete, isTrue);
    expect(e.hasActiveSubscription, isTrue);
    expect(e.hasPaidAccess, isTrue);
    expect(e.ownsForGood, isFalse);
    expect(e.hasPurchase, isFalse);
    expect(flags['complete_purchase'], isNot(true));
    expect(flags['complete_legacy'], isNot(true));
    expect(
      strings['complete_monthly_expires_ms'],
      storeEnd!.millisecondsSinceEpoch.toString(),
    );
  });

  test('subscription ends exactly at expiry', () async {
    storeEnd = now.add(const Duration(days: 30));
    await e.refresh();
    now = storeEnd!.subtract(const Duration(milliseconds: 1));
    expect(e.isComplete, isTrue);
    int changes = 0;
    void listener() => changes++;
    e.addListener(listener);
    now = storeEnd!;
    expect(e.isComplete, isFalse);
    e.checkSubscriptionClock();
    e.removeListener(listener);
    expect(changes, greaterThan(0));
    expect(e.hasActiveSubscription, isFalse);
  });

  test('launch refreshes subscription and renewal extends access', () async {
    storeEnd = now.add(const Duration(days: 30));
    await e.init();
    await e.refresh();
    expect(e.hasActiveSubscription, isTrue);
    final DateTime first = storeEnd!;
    now = first.subtract(const Duration(hours: 1));
    storeEnd = first.add(const Duration(days: 30));
    await e.refresh();
    now = first.add(const Duration(days: 1));
    expect(e.isComplete, isTrue);
    expect(e.subscriptionExpires, storeEnd);
  });

  test('offline launch keeps cached subscription only until expiry', () async {
    final DateTime end = now.add(const Duration(days: 2));
    strings['complete_monthly_expires_ms'] = end.millisecondsSinceEpoch
        .toString();
    offline = true;
    await e.init();
    await e.refresh();
    expect(e.isComplete, isTrue);
    now = end;
    await e.refresh();
    expect(e.isComplete, isFalse);
    expect(e.hasPaidAccess, isFalse);
  });

  test('revoked subscription ends on refresh', () async {
    storeEnd = now.add(const Duration(days: 30));
    await e.refresh();
    expect(e.isComplete, isTrue);
    storeEnd = null;
    await e.refresh();
    expect(e.isComplete, isFalse);
    expect(strings['complete_monthly_expires_ms'], '');
  });

  test('other products do not grant the subscription', () async {
    storeEnd = now.add(const Duration(days: 30));
    reportedProduct = 'com.example.other';
    await e.refresh();
    expect(e.isComplete, isFalse);
  });

  test('cancelled, pending and failed purchases grant nothing', () async {
    for (final MapEntry<String, PurchaseOutcome> c in <String, PurchaseOutcome>{
      'cancelled': PurchaseOutcome.cancelled,
      'pending': PurchaseOutcome.pending,
      'failed': PurchaseOutcome.failed,
    }.entries) {
      purchaseResult = c.key;
      expect(await e.buySubscription(), c.value);
      expect(e.isComplete, isFalse);
    }
  });

  test(
    'restore recovers an active subscription but not an expired one',
    () async {
      restorableEnd = now.subtract(const Duration(days: 1));
      expect(await e.restore(), isFalse);
      restorableEnd = now.add(const Duration(days: 10));
      expect(await e.restore(), isTrue);
      expect(e.hasActiveSubscription, isTrue);
      expect(restores, 2);
    },
  );

  test('lifetime survives offline checks and subscription expiry', () async {
    storeEnd = now.add(const Duration(days: 30));
    await e.refresh();
    expect(await e.buy(), PurchaseOutcome.success);
    expect(e.ownsForGood, isTrue);
    expect(flags['complete_purchase'], isTrue);
    now = now.add(const Duration(days: 400));
    offline = true;
    e.debugReset();
    e.subscriptionClock = () => now;
    await e.init();
    await e.refresh();
    expect(e.hasActiveSubscription, isFalse);
    expect(e.ownsForGood, isTrue);
    expect(e.isComplete, isTrue);
  });

  test('trial and subscription keep their separate lifetimes', () async {
    trialStart = now;
    storeEnd = now.add(const Duration(days: 2));
    await e.refresh();
    expect(e.isComplete, isTrue);
    expect(e.inFreeTrial, isFalse);
    now = now.add(const Duration(days: 3));
    await e.refresh();
    expect(e.hasActiveSubscription, isFalse);
    expect(e.inFreeTrial, isTrue);
    expect(e.isComplete, isTrue);
    now = now.add(const Duration(days: 6));
    await e.refresh();
    expect(e.isComplete, isFalse);
  });

  test('native transaction updates recheck the subscription', () async {
    await e.init();
    await e.refresh();
    storeEnd = now.add(const Duration(days: 30));
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          channel.name,
          channel.codec.encodeMethodCall(
            const MethodCall('entitlementsChanged'),
          ),
          (_) {},
        );
    await Future<void>.delayed(Duration.zero);
    await e.refresh();
    expect(e.hasActiveSubscription, isTrue);
  });
}
