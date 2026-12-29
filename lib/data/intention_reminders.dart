import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'app_storage.dart';
import '../models/intention.dart';

/// A per-intention daily reminder (Phase 5).
@immutable
class IntentionReminderItem {
  const IntentionReminderItem({required this.name, required this.minuteOfDay});

  final String name;
  final int minuteOfDay;

  Map<String, Object> toJson() => <String, Object>{'n': name, 'm': minuteOfDay};

  static IntentionReminderItem? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? n = raw['n'];
    final Object? m = raw['m'];
    if (n is! String || m is! int) return null;
    if (m < 0 || m >= 24 * 60) return null;
    return IntentionReminderItem(name: n, minuteOfDay: m);
  }
}

/// Persists optional reminders attached to specific personal prayer intentions.
class IntentionReminders {
  const IntentionReminders._();

  static const String storageKey = 'cpl_intention_specific_rem_v1';
  static const int defaultMinute = 19 * 60; // 7:00 PM

  static List<IntentionReminderItem> loadAll() {
    final String? raw = AppStorage.getStr(storageKey);
    if (raw == null) return <IntentionReminderItem>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <IntentionReminderItem>[];
      return <IntentionReminderItem>[
        for (final Object? item in decoded)
          if (IntentionReminderItem.fromJson(item)
              case final IntentionReminderItem r)
            r,
      ];
    } catch (_) {
      return <IntentionReminderItem>[];
    }
  }

  static void _saveAll(List<IntentionReminderItem> items) {
    AppStorage.setStr(
      storageKey,
      jsonEncode(<Map<String, Object>>[
        for (final IntentionReminderItem r in items) r.toJson(),
      ]),
    );
  }

  /// Reminders for intentions that still exist and are not yet answered.
  static List<IntentionReminderItem> active() {
    final List<IntentionReminderItem> all = loadAll();
    if (!AppStorage.isReady) return all;
    final Set<String> open = <String>{
      for (final Intention i in AppStorage.loadIntentions())
        if (!i.answered) i.name.trim().toLowerCase(),
    };
    return <IntentionReminderItem>[
      for (final IntentionReminderItem r in all)
        if (open.contains(r.name.trim().toLowerCase())) r,
    ];
  }

  static IntentionReminderItem? forName(String name) {
    final String lower = name.trim().toLowerCase();
    for (final IntentionReminderItem r in loadAll()) {
      if (r.name.toLowerCase() == lower) return r;
    }
    return null;
  }

  static bool isEnabled(String name) => forName(name) != null;

  static void set(String name, {int minuteOfDay = defaultMinute}) {
    final String clean = name.trim();
    if (clean.isEmpty) return;
    final List<IntentionReminderItem> list = loadAll()
      ..removeWhere(
        (IntentionReminderItem r) =>
            r.name.toLowerCase() == clean.toLowerCase(),
      )
      ..add(IntentionReminderItem(name: clean, minuteOfDay: minuteOfDay));
    _saveAll(list);
  }

  static void remove(String name) {
    final String lower = name.trim().toLowerCase();
    final List<IntentionReminderItem> list = loadAll()
      ..removeWhere((IntentionReminderItem r) => r.name.toLowerCase() == lower);
    _saveAll(list);
  }
}
