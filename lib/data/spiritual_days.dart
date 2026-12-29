import 'dart:convert';

import 'app_storage.dart';
import 'usage_counts.dart';

/// The calendar days on which the person prayed (a finished prayer, a lit
/// candle, a prayed novena day, or "Light a candle for today"). Only the set
/// of days is kept: never a run of days, never a total shown to anyone.
class SpiritualDays {
  const SpiritualDays._();

  static const String key = 'candle_days_v1';

  /// About ten years of lit days (88 chapel bays of 42). Older days are let
  /// go only after that, so the sanctuary practically never runs out of
  /// space while the synced store stays small (about 18 bytes a day).
  static const int keep = 3660;

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static Set<String> load() {
    final String? raw = AppStorage.rawPref(key) ?? AppStorage.getStr(key);
    if (raw == null) return <String>{};
    try {
      final Object? list = jsonDecode(raw);
      if (list is! List) return <String>{};
      return <String>{
        for (final Object? o in list)
          if (o is Map && o['day'] is String) o['day'] as String,
      };
    } catch (_) {
      return <String>{};
    }
  }

  static bool prayedOn(DateTime day) => load().contains(dayKey(day));

  /// Records [now]'s day; returns false when it was already there.
  static bool record(DateTime now) {
    final Set<String> days = load();
    if (!days.add(dayKey(now))) return false;
    final List<String> sorted = days.toList()..sort();
    final List<String> kept = sorted.length > keep
        ? sorted.sublist(sorted.length - keep)
        : sorted;
    AppStorage.setStr(
      key,
      jsonEncode(<Object>[
        for (final String d in kept) <String, String>{'day': d},
      ]),
    );
    UsageCounts.recordPrayerChainDay();
    return true;
  }
}
