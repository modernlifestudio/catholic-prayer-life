import '../models/prayer.dart';
import 'dart:convert';

import 'app_storage.dart';
import 'daily_prayer.dart';
import 'spiritual_days.dart';

enum YearActivity { prayer, daily, chaplet, rosary, holyHour, candle, novena }

/// Private, on-device counts for each calendar year. These keys are never
/// synced or sent to analytics.
class PrayerYear {
  const PrayerYear._();

  static const String prefix = 'private_prayer_year_v1_';
  static const String _startedKey = 'private_prayer_year_started_v1';
  static const int _maxTitles = 200;

  static String key(int year) => '$prefix$year';

  static Map<String, int> _ints(Object? o) {
    if (o is! Map) return <String, int>{};
    return <String, int>{
      for (final MapEntry<dynamic, dynamic> e in o.entries)
        if (e.key is String && e.value is int && (e.value as int) >= 0)
          e.key as String: e.value as int,
    };
  }

  static ({Map<String, int> counts, Map<String, int> prayers, int holySeconds})
  _read(int year) {
    final String? raw = AppStorage.getStr(key(year));
    try {
      if (raw != null) {
        final Object? o = jsonDecode(raw);
        if (o is Map) {
          return (
            counts: _ints(o['counts']),
            prayers: _ints(o['prayers']),
            holySeconds: o['holySeconds'] is int ? o['holySeconds'] as int : 0,
          );
        }
      }
    } on FormatException {
      // A damaged record is treated as empty.
    }
    return (counts: <String, int>{}, prayers: <String, int>{}, holySeconds: 0);
  }

  static void _write(
    DateTime at,
    YearActivity activity, {
    String? prayerId,
    int seconds = 0,
  }) {
    final d = _read(at.year);
    d.counts[activity.name] = (d.counts[activity.name] ?? 0) + 1;
    if (prayerId != null &&
        (d.prayers.containsKey(prayerId) || d.prayers.length < _maxTitles)) {
      d.prayers[prayerId] = (d.prayers[prayerId] ?? 0) + 1;
    }
    AppStorage.setStrQuiet(
      key(at.year),
      jsonEncode(<String, Object>{
        'counts': d.counts,
        'prayers': d.prayers,
        'holySeconds': d.holySeconds + seconds,
      }),
    );
  }

  /// Carries over the recent daily prayers and routines that earlier versions
  /// kept (at most 120). Runs once.
  static void ensureStarted(DateTime now) {
    if (AppStorage.getStr(_startedKey) != null) return;
    AppStorage.setStrQuiet(_startedKey, SpiritualDays.dayKey(now));
    for (final PrayerCompletionRecord r
        in DailyPrayerService.completionHistory()) {
      final bool daily = r.kind != 'prayer' && r.kind != 'programme';
      _write(r.at, daily ? YearActivity.daily : YearActivity.prayer);
    }
  }

  static String prayerId(Prayer p) => p.bookId ?? 'title:${p.title}';

  static void record(
    YearActivity activity,
    DateTime at, {
    String? prayerId,
    int seconds = 0,
  }) {
    ensureStarted(at);
    _write(at, activity, prayerId: prayerId, seconds: seconds);
  }

  static List<int> years(DateTime now) {
    ensureStarted(now);
    final Set<int> out = <int>{now.year};
    void add(String s) {
      if (s.length < 4) return;
      final int? y = int.tryParse(s.substring(0, 4));
      if (y != null && y <= now.year && y >= 2000) out.add(y);
    }

    for (final String d in SpiritualDays.load()) {
      add(d);
    }
    for (final String k in AppStorage.keysWithPrefix(prefix)) {
      add(k.substring(prefix.length));
    }
    return out.toList()..sort((int a, int b) => b.compareTo(a));
  }

  static YearSummary summary(int year, DateTime now) {
    ensureStarted(now);
    final List<DateTime> days = <DateTime>[];
    final DateTime today = DateTime.utc(now.year, now.month, now.day);
    for (final String s in SpiritualDays.load()) {
      final DateTime? p = DateTime.tryParse(s);
      if (p == null) continue;
      final DateTime d = DateTime.utc(p.year, p.month, p.day);
      if (SpiritualDays.dayKey(d) != s || d.year != year || d.isAfter(today)) {
        continue;
      }
      days.add(d);
    }
    days.sort();
    final List<int> months = List<int>.filled(12, 0);
    int longest = 0;
    int run = 0;
    DateTime? previous;
    for (final DateTime d in days) {
      months[d.month - 1]++;
      run = previous != null && d.difference(previous).inDays == 1
          ? run + 1
          : 1;
      if (run > longest) longest = run;
      previous = d;
    }
    final d = _read(year);
    return YearSummary(
      year: year,
      days: days.length,
      longestRun: longest,
      months: months,
      counts: d.counts,
      prayers: d.prayers,
      holySeconds: d.holySeconds,
    );
  }

  static DateTime? get started =>
      DateTime.tryParse(AppStorage.getStr(_startedKey) ?? '');
}

class YearSummary {
  const YearSummary({
    required this.year,
    required this.days,
    required this.longestRun,
    required this.months,
    required this.counts,
    required this.prayers,
    required this.holySeconds,
  });

  final int year;
  final int days;
  final int longestRun;
  final List<int> months;
  final Map<String, int> counts;
  final Map<String, int> prayers;
  final int holySeconds;

  int count(YearActivity a) => counts[a.name] ?? 0;

  bool get isEmpty => days == 0 && counts.values.every((int v) => v == 0);

  String? get mostPrayed {
    String? best;
    int n = 0;
    prayers.forEach((String id, int c) {
      if (c > n) {
        best = id;
        n = c;
      }
    });
    return best;
  }
}
