import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'entitlement.dart' show PurchaseOutcome;

/// Where the 7-day free trial stands.
enum TrialPhase { none, active, ended }

/// Pure rules for the trial, unit-tested in test/release_125_trial_test.dart.
///
/// The trial is a non-consumable in-app purchase at Price Tier 0 (App Review
/// Guideline 3.1.1, non-subscription apps). It lasts [days] days counted from
/// the purchase date StoreKit reports, so a reinstall or a new phone cannot
/// restart it.
class TrialRules {
  const TrialRules._();

  static const int days = 7;

  /// The reminder is for day 5, two days before the trial ends.
  static const int reminderDay = 5;

  static const Duration length = Duration(days: days);

  /// The reminder is moved into waking hours (09:00 to 20:00, local time).
  static const int earliestMinute = 9 * 60;
  static const int latestMinute = 20 * 60;

  static DateTime end(DateTime start) => start.add(length);

  static TrialPhase phase({
    required DateTime? start,
    required DateTime now,
    bool revoked = false,
  }) {
    if (start == null) return TrialPhase.none;
    if (revoked) return TrialPhase.ended;
    return now.isBefore(end(start)) ? TrialPhase.active : TrialPhase.ended;
  }

  /// Whole days left, counting a part day as a day (1 on the last day).
  static int daysLeft({required DateTime start, required DateTime now}) {
    final Duration left = end(start).difference(now);
    if (left.isNegative || left == Duration.zero) return 0;
    return (left.inMinutes / (24 * 60)).ceil();
  }

  /// When the day-5 reminder fires: five calendar days after the start, in
  /// the device's local time, moved into waking hours. Always before the
  /// trial ends.
  static DateTime reminderAt(DateTime start) {
    final DateTime s = start.toLocal();
    int minute = s.hour * 60 + s.minute;
    if (minute < earliestMinute) minute = earliestMinute;
    if (minute > latestMinute) minute = latestMinute;
    return DateTime(
      s.year,
      s.month,
      s.day + reminderDay,
      minute ~/ 60,
      minute % 60,
    );
  }

  /// The first-open screen is offered once: never again after it has been
  /// seen (kept in the Keychain, so a reinstall does not bring it back), never
  /// when a trial exists, never to an owner, and only when the store has the
  /// trial product.
  static bool offerDue({
    required bool offerSeen,
    required DateTime? start,
    required bool ownsForGood,
    required bool productAvailable,
  }) => !offerSeen && start == null && !ownsForGood && productAvailable;

  /// The unlock screen after the trial: once, only after the trial ended, and
  /// never to someone who already owns the unlock.
  static bool endedPromptDue({
    required TrialPhase phase,
    required bool promptShown,
    required bool ownsForGood,
  }) => phase == TrialPhase.ended && !promptShown && !ownsForGood;
}

/// The 7-day free trial: a StoreKit 2 non-consumable at £0, reached through
/// the existing "prayerlife/entitlement" bridge. The start date comes from
/// StoreKit (so it survives a reinstall) and is also cached in the Keychain
/// so the offline-first app knows it straight away on launch.
class Trial extends ChangeNotifier {
  Trial._();

  static final Trial instance = Trial._();

  /// App Store Connect product (non-consumable, Price Tier 0).
  static const String productId = 'com.modernlife.catholicPrayer.trial7day';

  static const MethodChannel _channel = MethodChannel('prayerlife/entitlement');

  static const String _startKey = 'trial_start_ms';
  static const String _offerSeenKey = 'trial_offer_seen';
  static const String _endedShownKey = 'trial_end_prompt_shown';
  static const String _revokedKey = 'trial_revoked';

  /// The clock; tests replace it.
  DateTime Function() clock = DateTime.now;

  DateTime? _start;
  bool _revoked = false;
  bool _offerSeen = false;
  bool _endedShown = false;
  bool _productAvailable = false;
  bool _productChecked = false;
  TrialPhase _lastPhase = TrialPhase.none;

  DateTime? get start => _start;

  bool get offerSeen => _offerSeen;

  bool get endedPromptShown => _endedShown;

  bool get productAvailable => _productAvailable;

  DateTime get _now => clock();

  TrialPhase get phase =>
      TrialRules.phase(start: _start, now: _now, revoked: _revoked);

  bool get isActive => phase == TrialPhase.active;

  DateTime? get endsAt => _start == null ? null : TrialRules.end(_start!);

  /// Whole days left while the trial runs, otherwise 0.
  int get daysLeft => (_start != null && isActive)
      ? TrialRules.daysLeft(start: _start!, now: _now)
      : 0;

  /// When the day-5 reminder is due, while the trial runs; otherwise null.
  DateTime? get reminderAt =>
      (_start != null && isActive) ? TrialRules.reminderAt(_start!) : null;

  @visibleForTesting
  void debugReset() {
    _start = null;
    _revoked = false;
    _offerSeen = false;
    _endedShown = false;
    _productAvailable = false;
    _productChecked = false;
    _lastPhase = TrialPhase.none;
    clock = DateTime.now;
  }

  /// Reads the Keychain cache, then re-checks StoreKit in the background.
  /// Never throws.
  Future<void> init() async {
    try {
      final String? raw = await _readString(_startKey);
      final int? ms = int.tryParse(raw ?? '');
      _start = ms == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
      _revoked = await _readFlag(_revokedKey);
      _offerSeen = await _readFlag(_offerSeenKey);
      _endedShown = await _readFlag(_endedShownKey);
    } catch (_) {}
    _lastPhase = phase;
    notifyListeners();
    unawaited(refresh());
  }

  /// StoreKit's view of the trial purchase. Keeps the cache if it cannot tell.
  Future<void> refresh() async {
    final Map<String, dynamic>? owned = await _invokeMap('trialOwnership');
    if (owned == null) {
      checkClock();
      return;
    }
    bool changed = false;
    final Object? ms = owned['purchaseDateMs'];
    if (owned['owns'] == true && ms is num) {
      final DateTime d = DateTime.fromMillisecondsSinceEpoch(
        ms.toInt(),
        isUtc: true,
      );
      if (_start != d) {
        _start = d;
        await _writeString(_startKey, '${d.millisecondsSinceEpoch}');
        changed = true;
      }
    }
    if (owned['revoked'] == true && !_revoked) {
      _revoked = true;
      await _writeFlag(_revokedKey, true);
      changed = true;
    }
    if (changed || phase != _lastPhase) {
      _lastPhase = phase;
      notifyListeners();
    }
  }

  /// Call on launch, resume and a new day: tells listeners when the trial has
  /// just ended.
  void checkClock() {
    if (phase != _lastPhase) {
      _lastPhase = phase;
      notifyListeners();
    }
  }

  /// Loads the trial product from the store. False when the store has none
  /// (the screen is then not offered).
  Future<bool> loadProduct() async {
    final Map<String, dynamic>? product = await _invokeMap('trialProduct');
    _productAvailable = product != null;
    _productChecked = true;
    return _productAvailable;
  }

  bool get productChecked => _productChecked;

  /// Buys the £0 trial. On success the trial starts from the purchase date.
  Future<PurchaseOutcome> startTrial() async {
    String? result;
    try {
      result = await _channel.invokeMethod<String>('trialPurchase');
    } catch (_) {
      result = 'failed';
    }
    switch (result) {
      case 'success':
        await refresh();
        if (_start == null) {
          // StoreKit could not report the date: count from now.
          _start = clock().toUtc();
          await _writeString(_startKey, '${_start!.millisecondsSinceEpoch}');
          _lastPhase = phase;
          notifyListeners();
        }
        await markOfferSeen();
        return PurchaseOutcome.success;
      case 'pending':
        return PurchaseOutcome.pending;
      case 'cancelled':
        return PurchaseOutcome.cancelled;
      default:
        return PurchaseOutcome.failed;
    }
  }

  Future<void> markOfferSeen() async {
    if (_offerSeen) return;
    _offerSeen = true;
    await _writeFlag(_offerSeenKey, true);
  }

  Future<void> markEndedPromptShown() async {
    if (_endedShown) return;
    _endedShown = true;
    await _writeFlag(_endedShownKey, true);
  }

  Future<Map<String, dynamic>?> _invokeMap(String method) async {
    try {
      final Map<Object?, Object?>? raw = await _channel
          .invokeMethod<Map<Object?, Object?>>(method)
          .timeout(const Duration(seconds: 20));
      if (raw == null) return null;
      return raw.map((Object? k, Object? v) => MapEntry(k.toString(), v));
    } catch (_) {
      return null;
    }
  }

  Future<String?> _readString(String key) async {
    try {
      return await _channel.invokeMethod<String>(
        'cacheGetString',
        <String, dynamic>{'key': key},
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeString(String key, String value) async {
    try {
      await _channel.invokeMethod<void>('cacheSetString', <String, dynamic>{
        'key': key,
        'value': value,
      });
    } catch (_) {}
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
