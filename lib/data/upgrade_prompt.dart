import 'package:flutter/foundation.dart';

import '../core/entitlement.dart';
import 'app_storage.dart';

/// A gentle, dismissible upgrade prompt. It appears after the third locked
/// prayer tap, or the third finished prayer, and never to someone who
/// already has Prayer Life Complete.
///
/// 1.2.1 cap: counting the first day it is shown as day 1, it can show
/// again on day 3 and day 7, then at most once a week (7 days after the
/// last time). Never twice on one calendar day.
class UpgradePrompt {
  const UpgradePrompt._();

  static const int threshold = 3;

  static const String lockedTapsKey = 'upgrade_locked_taps';
  static const String prayersReadKey = 'upgrade_prayers_read';
  static const String shownDayKey = 'upgrade_shown_day';
  static const String firstShownDayKey = 'upgrade_first_day';
  static const String shownCountKey = 'upgrade_shown_count';

  /// Set when a record qualifies; the dialog is shown on the return to
  /// Today, never mid-prayer and never on top of the paywall.
  static bool pending = false;

  @visibleForTesting
  static void debugReset() {
    pending = false;
    AppStorage.setInt(lockedTapsKey, 0);
    AppStorage.setInt(prayersReadKey, 0);
    AppStorage.setStr(shownDayKey, null);
    AppStorage.setStr(firstShownDayKey, null);
    AppStorage.setInt(shownCountKey, 0);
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
    String? firstShownDay,
    int shownCount = 0,
  }) {
    if (isComplete) return false;
    if (paywallSeenThisSession) return false;
    if (lockedTaps < threshold && prayersRead < threshold) return false;
    if (lastShownDay != null && lastShownDay == today) return false;
    return capAllows(
      firstShownDay: firstShownDay,
      lastShownDay: lastShownDay,
      shownCount: shownCount,
      today: today,
    );
  }

  /// Days 1, 3 and 7 (day 1 = the first day shown), then weekly.
  static bool capAllows({
    required String? firstShownDay,
    required String? lastShownDay,
    required int shownCount,
    required String today,
  }) {
    String? first = firstShownDay;
    int count = shownCount;
    // Shown under 1.2.0, before the cap was kept: count that as day 1.
    if (count <= 0 && lastShownDay != null) {
      count = 1;
      first ??= lastShownDay;
    }
    if (count <= 0) return true;
    final DateTime? t = _day(today);
    final DateTime? f = _day(first ?? lastShownDay);
    if (t == null || f == null) return true;
    final int dayNumber = t.difference(f).inDays + 1;
    if (count == 1) return dayNumber >= 3;
    if (count == 2) return dayNumber >= 7;
    final DateTime? last = _day(lastShownDay);
    if (last == null) return true;
    return t.difference(last).inDays >= 7;
  }

  static DateTime? _day(String? key) {
    if (key == null) return null;
    final DateTime? d = DateTime.tryParse(key);
    return d == null ? null : DateTime.utc(d.year, d.month, d.day);
  }

  static bool get _isComplete => Entitlement.instance.isComplete;

  static int get lockedTaps => AppStorage.getInt(lockedTapsKey);
  static int get prayersRead => AppStorage.getInt(prayersReadKey);
  static String? get lastShownDay => AppStorage.getStr(shownDayKey);
  static String? get firstShownDay => AppStorage.getStr(firstShownDayKey);
  static int get shownCount => AppStorage.getInt(shownCountKey);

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
      firstShownDay: firstShownDay,
      shownCount: shownCount,
    )) {
      pending = true;
    }
  }

  static void markShown(DateTime now) {
    pending = false;
    final String? previous = lastShownDay;
    int count = shownCount;
    if (count <= 0 && previous != null) count = 1; // shown under 1.2.0
    if (firstShownDay == null) {
      AppStorage.setStr(firstShownDayKey, previous ?? dayKey(now));
    }
    AppStorage.setInt(shownCountKey, count + 1);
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
          firstShownDay: firstShownDay,
          shownCount: shownCount,
        )) {
      return false;
    }
    if (_isComplete || Entitlement.instance.paywallSeenThisSession) {
      pending = false;
      return false;
    }
    if (lastShownDay == dayKey(now) ||
        !capAllows(
          firstShownDay: firstShownDay,
          lastShownDay: lastShownDay,
          shownCount: shownCount,
          today: dayKey(now),
        )) {
      pending = false;
      return false;
    }
    markShown(now);
    Entitlement.instance.paywallSeenThisSession = true;
    return true;
  }
}
