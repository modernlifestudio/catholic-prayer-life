import 'package:flutter/foundation.dart';

import '../core/entitlement.dart';
import '../core/strings_128.dart';
import 'app_storage.dart';

/// What the person just reached for when the unlock sheet opens, so the
/// sheet can lead with that one benefit.
enum UnlockReason {
  prayer,
  novena,
  saint,
  prayWithMe,
  favourites,
  intentions,
  journal,
  notes,
  scripture,
  calendar,
  music,
  feature,
}

/// 1.2.3 contextual unlock moments.
///
/// A locked tap always opens the sheet (the person asked for it). The
/// gentle "third saved" moment for favourites and intentions shows at most
/// once per kind, never to Complete owners, and not again within
/// [cooldownDays] of any dismissed moment. No counters are ever shown.
class UnlockMoments {
  const UnlockMoments._();

  static const int milestone = 3;
  static const int cooldownDays = 14;
  static const String dismissedDayKey = 'unlock_moment_dismissed_day';
  static String shownKey(UnlockReason kind) => 'unlock_moment_shown_${kind.name}';

  /// The one benefit line for [reason], in the app language.
  static String benefit(UnlockReason reason) => S128.t('why_${reason.name}');

  /// "Pay once £4.99. No subscription, no ads." Uses the App Store price;
  /// when StoreKit has not answered it falls back to £4.99 in the UK and
  /// \$4.99 in the US, and to no figure anywhere else, so a price is never
  /// shown in the wrong currency.
  static String payOnceLine(String? storePrice, {String? region}) {
    final String? price = priceOrFallback(storePrice, region: region);
    return price == null ? S128.t('payOnceNoPrice') : S128.t('payOnce', <Object>[price]);
  }

  static String? priceOrFallback(String? storePrice, {String? region}) {
    if (storePrice != null && storePrice.trim().isNotEmpty) return storePrice;
    return fallbackPrice(region ?? deviceRegion);
  }

  static String? fallbackPrice(String? region) {
    switch (region?.toUpperCase()) {
      case 'GB':
      case 'UK':
        return '£4.99';
      case 'US':
        return '\$4.99';
      default:
        return null;
    }
  }

  static String? get deviceRegion {
    if (debugRegion != null) return debugRegion;
    try {
      return PlatformDispatcher.instance.locale.countryCode;
    } catch (_) {
      return null;
    }
  }

  @visibleForTesting
  static String? debugRegion;

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Pure rule, unit-tested.
  static bool shouldOfferMilestone({
    required bool isComplete,
    required int savedCount,
    required bool alreadyShown,
    required String? lastDismissedDay,
    required DateTime now,
  }) {
    if (isComplete || alreadyShown || savedCount != milestone) return false;
    if (lastDismissedDay != null) {
      final DateTime? d = DateTime.tryParse(lastDismissedDay);
      if (d != null) {
        final DateTime today = DateTime(now.year, now.month, now.day);
        if (today.difference(DateTime(d.year, d.month, d.day)).inDays < cooldownDays) {
          return false;
        }
      }
    }
    return true;
  }

  /// Call after a favourite or intention was saved. True (and marked
  /// shown) when the gentle moment should appear now.
  static bool takeMilestone(UnlockReason kind, int savedCount, DateTime now) {
    final bool offer = shouldOfferMilestone(
      isComplete: Entitlement.instance.isComplete,
      savedCount: savedCount,
      alreadyShown: AppStorage.getFlag(shownKey(kind)),
      lastDismissedDay: AppStorage.getStr(dismissedDayKey),
      now: now,
    );
    if (offer) AppStorage.setFlag(shownKey(kind), true);
    return offer;
  }

  static void recordDismissed(DateTime now) => AppStorage.setStr(dismissedDayKey, dayKey(now));

  @visibleForTesting
  static void debugReset() {
    debugRegion = null;
    AppStorage.setStr(dismissedDayKey, null);
    for (final UnlockReason r in UnlockReason.values) {
      AppStorage.setFlag(shownKey(r), false);
    }
  }
}
