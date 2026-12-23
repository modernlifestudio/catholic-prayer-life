import 'package:flutter/foundation.dart';

import 'app_storage.dart';
import 'daily_use_l10n.dart';

/// Activity-based inactivity tier (Phase 12).
enum ReengagementTier {
  none,
  day3,
  day7,
  day14,
  day30,
}

@immutable
class ReengagementMessage {
  const ReengagementMessage({
    required this.tier,
    required this.daysAway,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.payload,
  });

  final ReengagementTier tier;
  final int daysAway;
  final String title;
  final String body;
  final String actionLabel;
  final String payload;
}

/// Compassionate, guilt-free activity-based re-engagement (3 / 7 / 14 / 30 days).
class ReengagementService {
  const ReengagementService._();

  static const String lastActiveMsKey = 'cpl_reengage_last_active_ms_v1';
  static const String prevActiveMsKey = 'cpl_reengage_prev_active_ms_v1';
  static const String dismissedDayKey = 'cpl_reengage_dismissed_ms_v1';

  static const List<int> scheduleDays = <int>[3, 7, 14, 30];

  /// Call on app launch/resume. Snapshots the previous active timestamp so an
  /// in-app welcome-back message can be shown for the session if away >= 3 days.
  static void recordActivity(DateTime now) {
    final int prev = AppStorage.getInt(lastActiveMsKey, fallback: 0);
    if (prev > 0) {
      final DateTime prevDt = DateTime.fromMillisecondsSinceEpoch(prev);
      final int gap = now.difference(prevDt).inDays;
      if (gap >= 3) {
        AppStorage.setInt(prevActiveMsKey, prev);
      }
    }
    AppStorage.setInt(lastActiveMsKey, now.millisecondsSinceEpoch);
  }

  static DateTime? lastActive() {
    final int ms = AppStorage.getInt(lastActiveMsKey, fallback: 0);
    return ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  static DateTime? previousActiveBeforeReturn() {
    final int ms = AppStorage.getInt(prevActiveMsKey, fallback: 0);
    return ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  static ReengagementTier tierForDays(int daysAway) {
    if (daysAway >= 30) return ReengagementTier.day30;
    if (daysAway >= 14) return ReengagementTier.day14;
    if (daysAway >= 7) return ReengagementTier.day7;
    if (daysAway >= 3) return ReengagementTier.day3;
    return ReengagementTier.none;
  }

  static ReengagementMessage messageForTier(
    ReengagementTier tier, {
    required int daysAway,
  }) => switch (tier) {
    ReengagementTier.day3 => ReengagementMessage(
      tier: tier,
      daysAway: daysAway,
      title: DailyUseL10n.t('A quiet moment awaits'),
      body: DailyUseL10n.t('We’re here whenever you need a calm moment of prayer today.'),
      actionLabel: DailyUseL10n.t('Open Daily Prayer'),
      payload: 'open:daily',
    ),
    ReengagementTier.day7 => ReengagementMessage(
      tier: tier,
      daysAway: daysAway,
      title: DailyUseL10n.t('A prayer for today'),
      body: DailyUseL10n.t('Take two peaceful minutes to reconnect with God through today’s prayer and Scripture.'),
      actionLabel: DailyUseL10n.t('Pray Today’s Prayer'),
      payload: 'open:daily',
    ),
    ReengagementTier.day14 => ReengagementMessage(
      tier: tier,
      daysAway: daysAway,
      title: DailyUseL10n.t('Begin a gentle guided journey'),
      body: DailyUseL10n.t('Whenever you are ready, a short seven-day guided prayer programme can help you ease back into daily prayer.'),
      actionLabel: DailyUseL10n.t('Explore Programmes'),
      payload: 'open:programmes',
    ),
    ReengagementTier.day30 => ReengagementMessage(
      tier: tier,
      daysAway: daysAway,
      title: DailyUseL10n.t('Welcome back'),
      body: DailyUseL10n.t('It is always a good day to return to prayer. Begin calmly wherever you are today.'),
      actionLabel: DailyUseL10n.t('Open Daily Prayer'),
      payload: 'open:daily',
    ),
    ReengagementTier.none => ReengagementMessage(
      tier: ReengagementTier.none,
      daysAway: 0,
      title: DailyUseL10n.t(''),
      body: DailyUseL10n.t(''),
      actionLabel: DailyUseL10n.t(''),
      payload: 'open:today',
    ),
  };

  /// Returns an unobtrusive in-app welcome-back message when the user returned
  /// after >= 3 days and hasn't dismissed it today.
  static ReengagementMessage? inAppBanner(DateTime now) {
    final DateTime? prev = previousActiveBeforeReturn();
    if (prev == null) return null;
    final int dismissed = AppStorage.getInt(dismissedDayKey, fallback: 0);
    if (dismissed > 0) {
      final DateTime d = DateTime.fromMillisecondsSinceEpoch(dismissed);
      if (d.year == now.year && d.month == now.month && d.day == now.day) {
        return null;
      }
    }
    final int daysAway = now.difference(prev).inDays;
    final ReengagementTier tier = tierForDays(daysAway);
    if (tier == ReengagementTier.none) return null;
    return messageForTier(tier, daysAway: daysAway);
  }

  static void dismissBanner(DateTime now) {
    AppStorage.setInt(dismissedDayKey, now.millisecondsSinceEpoch);
    AppStorage.setInt(prevActiveMsKey, 0);
  }

  /// Planned future inactivity notifications from [now] (3, 7, 14, 30 days out).
  /// Every app open cancels and reschedules these forward so active users never
  /// receive an inactivity reminder.
  static List<({DateTime when, String title, String body, String payload})>
      plannedNotifications(DateTime now, {int minuteOfDay = 10 * 60}) {
    final List<({DateTime when, String title, String body, String payload})> out =
        <({DateTime when, String title, String body, String payload})>[];
    for (final int d in scheduleDays) {
      final DateTime target = DateTime(
        now.year,
        now.month,
        now.day + d,
        minuteOfDay ~/ 60,
        minuteOfDay % 60,
      );
      final ReengagementMessage msg = messageForTier(
        tierForDays(d),
        daysAway: d,
      );
      out.add((
        when: target,
        title: msg.title,
        body: msg.body,
        payload: msg.payload,
      ));
    }
    return out;
  }
}
