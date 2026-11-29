import 'package:flutter/foundation.dart';

import '../core/entitlement.dart';
import 'app_storage.dart';

/// A gentle, dismissible upgrade prompt. It appears after the third locked
/// prayer tap, or the third finished prayer, at most once a calendar day,
/// and never to someone who already has Prayer Life Complete.
class UpgradePrompt {
  const UpgradePrompt._();

  static const int threshold = 3;

  static const String lockedTapsKey = 'upgrade_locked_taps';
  static const String prayersReadKey = 'upgrade_prayers_read';
  static const String shownDayKey = 'upgrade_shown_day';

  /// Set when a record qualifies; the dialog is shown on the return to
  /// Today, never mid-prayer and never on top of the paywall.
  static bool pending = false;

  @visibleForTesting
  static void debugReset() {
    pending = false;
    AppStorage.setInt(lockedTapsKey, 0);
    AppStorage.setInt(prayersReadKey, 0);
    AppStorage.setStr(shownDayKey, null);
  }

  static String dayKey(DateTime now) =>
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

  static bool shouldShow({
    required bool isComplete,
    required int lockedTaps,
    required int prayersRead,
    required String? lastShownDay,
    required String today,
    required bool paywallSeenThisSession,
  }) {
    if (isComplete) return false;
    if (paywallSeenThisSession) return false;
    if (lockedTaps < threshold && prayersRead < threshold) return false;
    if (lastShownDay != null && lastShownDay == today) return false;
    return true;
  }

  static bool get _isComplete => Entitlement.instance.isComplete;

  static int get lockedTaps => AppStorage.getInt(lockedTapsKey);
  static int get prayersRead => AppStorage.getInt(prayersReadKey);
  static String? get lastShownDay => AppStorage.getStr(shownDayKey);

  /// A locked prayer was opened. Counts once per call; the screen should
  /// avoid counting the same prayer twice in one visit.
  static void recordLockedTap(DateTime now) {
    if (_isComplete) return;
    AppStorage.setInt(lockedTapsKey, lockedTaps + 1);
    _maybeMarkPending(now);
  }

  /// A prayer was finished (Amen, or the end of the detail view). Lighting
  /// a candle does not count.
  static void recordPrayerRead(DateTime now) {
    if (_isComplete) return;
    AppStorage.setInt(prayersReadKey, prayersRead + 1);
    _maybeMarkPending(now);
  }

  static void _maybeMarkPending(DateTime now) {
    if (shouldShow(
      isComplete: _isComplete,
      lockedTaps: lockedTaps,
      prayersRead: prayersRead,
      lastShownDay: lastShownDay,
      today: dayKey(now),
      paywallSeenThisSession: Entitlement.instance.paywallSeenThisSession,
    )) {
      pending = true;
    }
  }

  static void markShown(DateTime now) {
    pending = false;
    AppStorage.setStr(shownDayKey, dayKey(now));
  }

  /// Synchronous decision, so the review prompt can see the session flag
  /// in the same turn. Does not present the dialog.
  static bool prepareToShow(DateTime now) {
    if (!pending &&
        !shouldShow(
          isComplete: _isComplete,
          lockedTaps: lockedTaps,
          prayersRead: prayersRead,
          lastShownDay: lastShownDay,
          today: dayKey(now),
          paywallSeenThisSession: Entitlement.instance.paywallSeenThisSession,
        )) {
      return false;
    }
    if (_isComplete || Entitlement.instance.paywallSeenThisSession) {
      pending = false;
      return false;
    }
    if (lastShownDay == dayKey(now)) {
      pending = false;
      return false;
    }
    markShown(now);
    Entitlement.instance.paywallSeenThisSession = true;
    return true;
  }
}
