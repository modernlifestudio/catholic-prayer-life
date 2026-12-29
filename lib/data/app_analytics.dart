import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'app_storage.dart';
import 'spiritual_days.dart';

/// Event categories matching the retention & engagement instrumentation spec.
enum AnalyticsCategory {
  acquisition,
  activation,
  retention,
  engagement,
  notifications,
  revenue,
}

/// One recorded on-device analytics event. Never leaves the device.
@immutable
class AnalyticsEvent {
  const AnalyticsEvent({
    required this.name,
    required this.category,
    required this.at,
    this.properties = const <String, Object>{},
  });

  final String name;
  final AnalyticsCategory category;
  final DateTime at;
  final Map<String, Object> properties;

  Map<String, Object> toJson() => <String, Object>{
    'n': name,
    'c': category.name,
    't': at.millisecondsSinceEpoch,
    if (properties.isNotEmpty) 'p': properties,
  };

  static AnalyticsEvent? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? n = raw['n'];
    final Object? c = raw['c'];
    final Object? t = raw['t'];
    if (n is! String || c is! String || t is! int) return null;
    AnalyticsCategory cat = AnalyticsCategory.engagement;
    for (final AnalyticsCategory v in AnalyticsCategory.values) {
      if (v.name == c) {
        cat = v;
        break;
      }
    }
    final Map<String, Object> props = <String, Object>{};
    if (raw['p'] is Map) {
      (raw['p'] as Map<dynamic, dynamic>).forEach((dynamic k, dynamic v) {
        if (k is String && v != null) props[k] = v as Object;
      });
    }
    return AnalyticsEvent(
      name: n,
      category: cat,
      at: DateTime.fromMillisecondsSinceEpoch(t),
      properties: props,
    );
  }
}

/// Local retention cohort snapshot derived from active calendar days.
@immutable
class RetentionSnapshot {
  const RetentionSnapshot({
    required this.installDay,
    required this.activeDaysCount,
    required this.d1,
    required this.d3,
    required this.d7,
    required this.d14,
    required this.d30,
    required this.activeLast1Day,
    required this.activeLast7Days,
    required this.activeLast30Days,
  });

  final String? installDay;
  final int activeDaysCount;
  final bool d1;
  final bool d3;
  final bool d7;
  final bool d14;
  final bool d30;
  final bool activeLast1Day;
  final bool activeLast7Days;
  final bool activeLast30Days;
}

/// Privacy-first, 100% on-device analytics instrumentation.
///
/// Tracks acquisition, activation, retention cohorts, engagement,
/// notifications and revenue milestones locally in [AppStorage] without
/// third-party trackers or transmitting personal data off the device.
class AppAnalytics {
  const AppAnalytics._();

  static const String eventsKey = 'cpl_analytics_events_v1';
  static const String countersKey = 'cpl_analytics_counters_v1';
  static const String activeDaysKey = 'cpl_analytics_active_days_v1';
  static const String installMsKey = 'cpl_analytics_install_ms_v1';
  static const String milestonesKey = 'cpl_analytics_milestones_v1';
  static const int maxStoredEvents = 500;

  /// Optional test observer hook.
  static void Function(AnalyticsEvent event)? onEvent;

  static void recordSession(DateTime now) {
    if (AppStorage.getInt(installMsKey, fallback: 0) == 0) {
      AppStorage.setInt(installMsKey, now.millisecondsSinceEpoch);
      trackOnce(
        'first_launch',
        AnalyticsCategory.acquisition,
        now: now,
      );
    }
    final Set<String> days = activeDays();
    final String key = SpiritualDays.dayKey(now);
    if (days.add(key)) {
      final List<String> sorted = days.toList()..sort();
      final List<String> trimmed = sorted.length > 365
          ? sorted.sublist(sorted.length - 365)
          : sorted;
      AppStorage.setStr(activeDaysKey, jsonEncode(trimmed));
    }
  }

  static DateTime? installDate() {
    final int ms = AppStorage.getInt(installMsKey, fallback: 0);
    return ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  static Set<String> activeDays() {
    final String? raw = AppStorage.getStr(activeDaysKey);
    if (raw == null) return <String>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <String>{};
      return <String>{
        for (final Object? item in decoded)
          if (item is String) item,
      };
    } catch (_) {
      return <String>{};
    }
  }

  /// Tracks an event once per install (for activation & acquisition milestones).
  static bool trackOnce(
    String name,
    AnalyticsCategory category, {
    Map<String, Object> properties = const <String, Object>{},
    DateTime? now,
  }) {
    final Set<String> seen = _milestones();
    if (!seen.add(name)) return false;
    AppStorage.setStr(milestonesKey, jsonEncode(seen.toList()..sort()));
    track(name, category, properties: properties, now: now);
    return true;
  }

  static bool hasMilestone(String name) => _milestones().contains(name);

  static Set<String> _milestones() {
    final String? raw = AppStorage.getStr(milestonesKey);
    if (raw == null) return <String>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <String>{};
      return <String>{
        for (final Object? item in decoded)
          if (item is String) item,
      };
    } catch (_) {
      return <String>{};
    }
  }

  /// Standard cross-app event names, recorded on the device next to the
  /// app's existing event names.
  static const Map<String, String> standardNames = <String, String>{
    'first_launch': 'first_open',
    'onboarding_completed': 'onboarding_complete',
    'paywall_viewed': 'paywall_view',
    'purchase_completed': 'purchase',
    'review_prompt_requested': 'review_prompt_shown',
  };

  static void track(
    String name,
    AnalyticsCategory category, {
    Map<String, Object> properties = const <String, Object>{},
    DateTime? now,
  }) {
    _record(name, category, properties: properties, now: now);
    final String? standard = standardNames[name];
    if (standard != null) {
      _record(standard, category, properties: properties, now: now);
    }
  }

  static void _record(
    String name,
    AnalyticsCategory category, {
    Map<String, Object> properties = const <String, Object>{},
    DateTime? now,
  }) {
    final DateTime at = now ?? DateTime.now();
    final AnalyticsEvent event = AnalyticsEvent(
      name: name,
      category: category,
      at: at,
      properties: properties,
    );

    final List<AnalyticsEvent> list = events()..add(event);
    final List<AnalyticsEvent> trimmed = list.length > maxStoredEvents
        ? list.sublist(list.length - maxStoredEvents)
        : list;
    AppStorage.setStr(
      eventsKey,
      jsonEncode(<Map<String, Object>>[
        for (final AnalyticsEvent e in trimmed) e.toJson(),
      ]),
    );

    final Map<String, int> c = counters();
    c[name] = (c[name] ?? 0) + 1;
    AppStorage.setStr(countersKey, jsonEncode(c));

    onEvent?.call(event);
  }

  static List<AnalyticsEvent> events() {
    final String? raw = AppStorage.getStr(eventsKey);
    if (raw == null) return <AnalyticsEvent>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <AnalyticsEvent>[];
      return <AnalyticsEvent>[
        for (final Object? item in decoded)
          if (AnalyticsEvent.fromJson(item) case final AnalyticsEvent e) e,
      ];
    } catch (_) {
      return <AnalyticsEvent>[];
    }
  }

  static Map<String, int> counters() {
    final String? raw = AppStorage.getStr(countersKey);
    if (raw == null) return <String, int>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, int>{};
      final Map<String, int> out = <String, int>{};
      decoded.forEach((dynamic k, dynamic v) {
        if (k is String && v is int) out[k] = v;
      });
      return out;
    } catch (_) {
      return <String, int>{};
    }
  }

  static int countOf(String name) => counters()[name] ?? 0;

  static RetentionSnapshot retention({DateTime? now}) {
    final DateTime ref = now ?? DateTime.now();
    final DateTime? install = installDate();
    final Set<String> days = activeDays();
    final DateTime refDay = DateTime(ref.year, ref.month, ref.day);

    bool activeWithin(int windowDays) {
      for (int i = 0; i < windowDays; i++) {
        if (days.contains(SpiritualDays.dayKey(refDay.subtract(Duration(days: i))))) {
          return true;
        }
      }
      return false;
    }

    bool retainedAt(int offsetDays) {
      if (install == null) return false;
      final DateTime base = DateTime(install.year, install.month, install.day);
      final DateTime target = base.add(Duration(days: offsetDays));
      return days.contains(SpiritualDays.dayKey(target));
    }

    return RetentionSnapshot(
      installDay: install == null ? null : SpiritualDays.dayKey(install),
      activeDaysCount: days.length,
      d1: retainedAt(1),
      d3: retainedAt(3),
      d7: retainedAt(7),
      d14: retainedAt(14),
      d30: retainedAt(30),
      activeLast1Day: activeWithin(1),
      activeLast7Days: activeWithin(7),
      activeLast30Days: activeWithin(30),
    );
  }

  static void clearAll() {
    AppStorage.setStr(eventsKey, null);
    AppStorage.setStr(countersKey, null);
    AppStorage.setStr(activeDaysKey, null);
    AppStorage.setInt(installMsKey, 0);
    AppStorage.setStr(milestonesKey, null);
  }
}
