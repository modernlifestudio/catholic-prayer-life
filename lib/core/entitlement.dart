import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'trial.dart';

/// Prayer Life Complete: who has it, and how to buy or restore it.
///
/// Source of truth is StoreKit 2 on the device, reached through the native
/// bridge in ios/Runner/AppDelegate.swift (channel "prayerlife/entitlement"):
///  * people who bought the app while it was paid are granted Complete from
///    the App Store's AppTransaction (see [EntitlementRules.isLegacyBuyer]);
///  * anyone else gets it from a verified, non-revoked purchase of
///    [productId] in Transaction.currentEntitlements.
///
/// A grant is cached in the Keychain so the offline-first app unlocks straight
/// away on launch. A cached legacy grant is never removed because a check
/// failed; a cached purchase grant is removed only when StoreKit reports a
/// verified refund/revocation of the purchase itself.
class Entitlement extends ChangeNotifier {
  Entitlement._();

  static final Entitlement instance = Entitlement._();

  static const String productId = 'com.modernlife.catholicPrayer.complete';
  static const String monthlyProductId =
      'com.modernlife.catholicPrayer.complete.monthly';

  static const MethodChannel _channel = MethodChannel('prayerlife/entitlement');

  static const String _cacheLegacy = 'complete_legacy';
  static const String _cachePurchase = 'complete_purchase';
  static const String _legacyNoteShown = 'legacy_note_shown';
  static const String _cacheSubscription = 'complete_monthly_expires_ms';

  bool _legacy = false;
  bool _purchased = false;
  DateTime? _subscriptionExpires;
  String? _subscriptionPrice;
  bool _subscriptionUnavailable = false;
  Timer? _subscriptionTimer;

  /// The clock for subscription expiry; tests replace it.
  DateTime Function() subscriptionClock = DateTime.now;
  String? _displayPrice;
  bool _productUnavailable = false;
  bool _ready = false;

  /// Set when a paywall or purchase sheet was seen this session, so the
  /// rating prompt never appears in the same session.
  bool paywallSeenThisSession = false;

  /// True while everything is open: an earlier paid buyer, a purchaser, or
  /// someone inside the 7-day free trial (see [Trial]).
  bool get isComplete =>
      _debugComplete ??
      (_legacy ||
          _purchased ||
          hasActiveSubscription ||
          Trial.instance.isActive);

  /// An active monthly subscription. It is never a permanent grant.
  bool get hasActiveSubscription =>
      _subscriptionExpires != null &&
      subscriptionClock().isBefore(_subscriptionExpires!);

  DateTime? get subscriptionExpires => _subscriptionExpires;

  /// Lifetime owner or current subscriber.
  bool get hasPaidAccess => ownsForGood || hasActiveSubscription;

  String? get subscriptionPrice => _subscriptionPrice;
  bool get subscriptionUnavailable => _subscriptionUnavailable;

  /// True for a person who keeps everything for good: earlier paid buyer or
  /// purchaser. The free trial does not count.
  bool get ownsForGood => _debugComplete ?? (_legacy || _purchased);

  /// Inside the free trial and not an owner.
  bool get inFreeTrial =>
      !ownsForGood &&
      !(_debugComplete == null && hasActiveSubscription) &&
      Trial.instance.isActive;

  bool get isLegacyBuyer => _legacy;

  bool get hasPurchase => _purchased;

  /// The App Store's localised price string, never hard-coded.
  String? get displayPrice => _displayPrice;

  bool get productUnavailable => _productUnavailable;

  bool get ready => _ready;

  bool? _debugComplete;

  /// Tests and screenshots only.
  @visibleForTesting
  void debugSet({
    bool? complete,
    bool legacy = false,
    String? price,
    DateTime? subscriptionExpires,
    String? subscriptionPrice,
    bool setSubscription = false,
  }) {
    if (setSubscription) {
      _subscriptionExpires = subscriptionExpires;
      _subscriptionPrice = subscriptionPrice;
    }
    _debugComplete = complete;
    _legacy = legacy;
    _purchased = false;
    _displayPrice = price;
    _ready = true;
    notifyListeners();
  }

  @visibleForTesting
  void debugReset() {
    _debugComplete = null;
    _subscriptionExpires = null;
    _subscriptionPrice = null;
    _subscriptionUnavailable = false;
    _subscriptionTimer?.cancel();
    _subscriptionTimer = null;
    subscriptionClock = DateTime.now;
    _legacy = false;
    _purchased = false;
    _displayPrice = null;
    // ignore: invalid_use_of_visible_for_testing_member
    Trial.instance.debugReset();
    _productUnavailable = false;
    _ready = false;
    paywallSeenThisSession = false;
  }

  bool _listening = false;

  /// Reads the Keychain cache (fast, offline), then re-checks in the
  /// background. Never throws.
  Future<void> init() async {
    if (!_listening) {
      _listening = true;
      _channel.setMethodCallHandler((MethodCall call) async {
        if (call.method == 'entitlementsChanged') {
          unawaited(refresh());
        } else if (call.method == 'promotedPurchase') {
          await handlePromotedPurchase(call.arguments as String?);
        }
        return null;
      });
    }
    try {
      _legacy = await _readFlag(_cacheLegacy);
      _purchased = await _readFlag(_cachePurchase);
    } catch (_) {}
    try {
      final String? cached = await _channel.invokeMethod<String>(
        'cacheGetString',
        <String, dynamic>{'key': _cacheSubscription},
      );
      final int? ms = int.tryParse(cached ?? '');
      _subscriptionExpires = ms == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
      _watchSubscription();
    } catch (_) {}
    // 1.2.5: the 7-day free trial. Its changes reach every listener of
    // Entitlement, since the trial opens everything.
    Trial.instance.removeListener(notifyListeners);
    Trial.instance.addListener(notifyListeners);
    try {
      await Trial.instance.init();
    } catch (_) {}
    _ready = true;
    notifyListeners();
    unawaited(refresh());
    unawaited(loadProduct());
  }

  /// Re-checks AppTransaction and current entitlements.
  Future<void> refresh({bool forceAppTransaction = false}) async {
    await _checkLegacy(refresh: forceAppTransaction);
    await _checkPurchase();
    await _checkSubscription();
    await Trial.instance.refresh();
  }

  /// StoreKit reports the current subscription separately. A failed check
  /// keeps the previous expiry; an authoritative inactive answer ends it.
  Future<void> _checkSubscription() async {
    final Map<String, dynamic>? sub = await _invokeMap(
      'subscriptionOwnership',
      null,
    );
    if (sub == null) {
      checkSubscriptionClock();
      return;
    }
    DateTime? next;
    final Object? ms = sub['expiresMs'];
    if (sub['active'] == true &&
        sub['productId'] == monthlyProductId &&
        ms is num) {
      next = DateTime.fromMillisecondsSinceEpoch(ms.toInt(), isUtc: true);
    }
    final bool changed = next != _subscriptionExpires;
    _subscriptionExpires = next;
    _watchSubscription();
    if (changed) {
      try {
        await _channel.invokeMethod<void>('cacheSetString', <String, dynamic>{
          'key': _cacheSubscription,
          'value': next == null ? '' : "${next.millisecondsSinceEpoch}",
        });
      } catch (_) {}
      notifyListeners();
    }
  }

  void _watchSubscription() {
    _subscriptionTimer?.cancel();
    _subscriptionTimer = null;
    if (!hasActiveSubscription) return;
    Duration wait = _subscriptionExpires!.difference(subscriptionClock());
    // Check periodically for long periods, keeping each timer bounded.
    if (wait > const Duration(days: 1)) wait = const Duration(days: 1);
    _subscriptionTimer = Timer(wait, () {
      _subscriptionTimer = null;
      if (!hasActiveSubscription) notifyListeners();
      if (_listening) {
        unawaited(_checkSubscription());
      } else {
        _watchSubscription();
      }
    });
  }

  /// On resume: ends an expired subscription and clears its state.
  void checkSubscriptionClock() {
    final DateTime? end = _subscriptionExpires;
    if (end != null && !subscriptionClock().isBefore(end)) {
      _subscriptionExpires = null;
      _subscriptionTimer?.cancel();
      _subscriptionTimer = null;
      notifyListeners();
    }
  }

  Future<void> loadSubscriptionProduct() async {
    // No timeout: an unanswered store call must not leave a timer behind
    // after a paywall closes. A missing price simply disables the button.
    Map<String, dynamic>? product;
    try {
      final Map<Object?, Object?>? raw = await _channel
          .invokeMethod<Map<Object?, Object?>>('subscriptionProduct');
      if (raw != null) {
        product = raw.map((Object? k, Object? v) => MapEntry(k.toString(), v));
      }
    } catch (_) {
      product = null;
    }
    final String? price = product?['displayPrice'] as String?;
    _subscriptionPrice = price;
    _subscriptionUnavailable = price == null;
    notifyListeners();
  }

  /// Buys the auto-renewing monthly subscription. Only a verified current
  /// subscription from StoreKit grants access.
  Future<PurchaseOutcome> buySubscription() async {
    paywallSeenThisSession = true;
    String? result;
    try {
      result = await _channel.invokeMethod<String>('subscriptionPurchase');
    } catch (_) {
      return PurchaseOutcome.failed;
    }
    switch (result) {
      case 'success':
        await _checkSubscription();
        return hasActiveSubscription
            ? PurchaseOutcome.success
            : PurchaseOutcome.failed;
      case 'pending':
        return PurchaseOutcome.pending;
      case 'cancelled':
        return PurchaseOutcome.cancelled;
      default:
        return PurchaseOutcome.failed;
    }
  }

  Future<void> _checkLegacy({required bool refresh}) async {
    if (_legacy) return; // a legacy grant is for good
    final Map<String, dynamic>? tx = await _invokeMap(
      'appTransaction',
      <String, dynamic>{'refresh': refresh},
    );
    if (tx == null) return; // could not tell: keep whatever we had
    final bool granted = EntitlementRules.isLegacyBuyer(
      verified: tx['verified'] == true,
      originalAppVersion: (tx['originalAppVersion'] as String?) ?? '',
      originalPurchaseDate: _date(tx['originalPurchaseDateMs']),
      environment: (tx['environment'] as String?) ?? '',
    );
    if (granted) {
      _legacy = true;
      await _writeFlag(_cacheLegacy, true);
      notifyListeners();
    }
  }

  Future<void> _checkPurchase() async {
    final Map<String, dynamic>? owned = await _invokeMap('ownership', null);
    if (owned == null) return;
    final bool owns = owned['owns'] == true;
    final bool revoked = owned['revoked'] == true;
    final bool next = EntitlementRules.purchaseGrant(
      cached: _purchased,
      owns: owns,
      verifiedRevocation: revoked,
    );
    if (next != _purchased) {
      _purchased = next;
      await _writeFlag(_cachePurchase, next);
      notifyListeners();
    }
  }

  Future<void> loadProduct() async {
    final Map<String, dynamic>? product = await _invokeMap('product', null);
    final String? price = product?['displayPrice'] as String?;
    _displayPrice = price;
    _productUnavailable = price == null;
    notifyListeners();
  }

  /// Buys Prayer Life Complete. Returns the outcome for the UI.
  Future<PurchaseOutcome> buy() async {
    paywallSeenThisSession = true;
    String? result;
    try {
      result = await _channel.invokeMethod<String>('purchase');
    } catch (_) {
      result = 'failed';
    }
    switch (result) {
      case 'success':
        _purchased = true;
        await _writeFlag(_cachePurchase, true);
        notifyListeners();
        return PurchaseOutcome.success;
      case 'pending':
        return PurchaseOutcome.pending;
      case 'cancelled':
        return PurchaseOutcome.cancelled;
      default:
        return PurchaseOutcome.failed;
    }
  }

  /// 1.2.3: the outcome of a Promoted In-App Purchase started from the
  /// App Store product page (StoreKit 2 PurchaseIntent, iOS 16.4+).
  Future<PurchaseOutcome> handlePromotedPurchase(String? result) async {
    paywallSeenThisSession = true;
    switch (result) {
      case 'success':
        _purchased = true;
        await _writeFlag(_cachePurchase, true);
        notifyListeners();
        return PurchaseOutcome.success;
      case 'pending':
        return PurchaseOutcome.pending;
      case 'cancelled':
        return PurchaseOutcome.cancelled;
      default:
        await _checkPurchase();
        return PurchaseOutcome.failed;
    }
  }

  /// Restore Purchases: AppStore.sync(), then both checks again.
  Future<bool> restore() async {
    paywallSeenThisSession = true;
    try {
      await _channel.invokeMethod<void>('sync');
    } catch (_) {}
    await _checkLegacy(refresh: true);
    await _checkPurchase();
    await _checkSubscription();
    await Trial.instance.refresh();
    return isComplete;
  }

  /// The one-time thank-you for earlier buyers.
  Future<bool> shouldShowLegacyNote() async {
    if (!_legacy) return false;
    return !(await _readFlag(_legacyNoteShown));
  }

  Future<void> markLegacyNoteShown() => _writeFlag(_legacyNoteShown, true);

  static DateTime? _date(Object? ms) {
    if (ms is num) {
      return DateTime.fromMillisecondsSinceEpoch(ms.toInt(), isUtc: true);
    }
    return null;
  }

  final Set<Timer> _storeTimeouts = <Timer>{};

  /// Stops store-call timeouts that are still waiting, so closing the app
  /// (or a widget test ending) does not leave a pending timer.
  void cancelStoreTimeouts() {
    for (final Timer timer in _storeTimeouts) {
      timer.cancel();
    }
    _storeTimeouts.clear();
  }

  Future<Map<String, dynamic>?> _invokeMap(String method, Object? args) async {
    try {
      final Map<Object?, Object?>? raw = await _timeout(
        _channel.invokeMethod<Map<Object?, Object?>>(method, args),
      );
      if (raw == null) return null;
      return raw.map((Object? k, Object? v) => MapEntry(k.toString(), v));
    } catch (_) {
      return null;
    }
  }

  /// Like [Future.timeout], but the timer can be cancelled from outside.
  Future<T> _timeout<T>(Future<T> future) {
    final Completer<T> done = Completer<T>();
    late final Timer timer;
    timer = Timer(const Duration(seconds: 20), () {
      _storeTimeouts.remove(timer);
      if (!done.isCompleted) {
        done.completeError(TimeoutException('store'));
      }
    });
    _storeTimeouts.add(timer);
    future.then(
      (T value) {
        timer.cancel();
        _storeTimeouts.remove(timer);
        if (!done.isCompleted) done.complete(value);
      },
      onError: (Object error, StackTrace stack) {
        timer.cancel();
        _storeTimeouts.remove(timer);
        if (!done.isCompleted) done.completeError(error, stack);
      },
    );
    return done.future;
  }

  Future<bool> _readFlag(String key) async {
    try {
      final bool? value = await _channel.invokeMethod<bool>(
        'cacheGet',
        <String, dynamic>{'key': key},
      );
      return value ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _writeFlag(String key, bool value) async {
    try {
      await _channel.invokeMethod<void>('cacheSet', <String, dynamic>{
        'key': key,
        'value': value,
      });
    } catch (_) {}
  }
}

enum PurchaseOutcome { success, pending, cancelled, failed }

/// Pure rules, unit-tested in test/entitlement_rules_test.dart.
class EntitlementRules {
  const EntitlementRules._();

  /// Highest CFBundleVersion ever released while the app was paid.
  /// 1.0.2 is build 8. Every build of this version must be greater.
  static const int lastPaidBuild = 8;

  /// Anyone whose original App Store download was before this moment paid
  /// for the app. The price went Free at 11:45 GMT on 23 Nov 2026.
  static final DateTime switchDate = DateTime.parse('2026-11-23T11:45:00Z');

  /// Grant Complete to an earlier paid buyer.
  ///
  /// In production, originalAppVersion is the CFBundleVersion (build number)
  /// first downloaded, so build <= [lastPaidBuild] means they paid.
  /// The date rule covers anyone who paid for a later build before the price
  /// switch. In Sandbox/TestFlight/Xcode originalAppVersion is "1.0", and the
  /// date rule is not applied, so testers and App Review see the free tier.
  static bool isLegacyBuyer({
    required bool verified,
    required String originalAppVersion,
    required DateTime? originalPurchaseDate,
    required String environment,
    int lastPaidBuild = lastPaidBuild,
    DateTime? switchDate,
  }) {
    if (!verified) return false;
    final int? build = int.tryParse(originalAppVersion.trim());
    if (build != null && build <= lastPaidBuild) return true;
    if (environment.toLowerCase() != 'production') return false;
    if (originalPurchaseDate == null) return false;
    return originalPurchaseDate.isBefore(
      switchDate ?? EntitlementRules.switchDate,
    );
  }

  /// A purchase grant stays until StoreKit reports a verified revocation.
  static bool purchaseGrant({
    required bool cached,
    required bool owns,
    required bool verifiedRevocation,
  }) {
    if (owns) return true;
    if (verifiedRevocation) return false;
    return cached;
  }
}
