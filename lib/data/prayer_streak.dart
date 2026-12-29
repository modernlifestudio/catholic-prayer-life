import 'spiritual_days.dart';

/// Days prayed in the current run. One day away is allowed; seven further
/// days of prayer make that grace day available again. Only days actually
/// prayed are counted.
class PrayerStreak {
  const PrayerStreak({
    required this.days,
    required this.prayedToday,
    required this.graceRecent,
    required this.hasPrayed,
  });

  static const int renewGraceAfter = 7;

  final int days;
  final bool prayedToday;

  /// True when yesterday was a grace day and the run continues.
  final bool graceRecent;
  final bool hasPrayed;

  static DateTime? _parse(String s) {
    final RegExpMatch? m = RegExp(r'^(d{4})-(d{2})-(d{2})$').firstMatch(s);
    if (m == null) return null;
    final int y = int.parse(m.group(1)!);
    final int mo = int.parse(m.group(2)!);
    final int d = int.parse(m.group(3)!);
    final DateTime day = DateTime.utc(y, mo, d);
    if (day.year != y || day.month != mo || day.day != d) return null;
    return day;
  }

  static int _between(DateTime a, DateTime b) => b.difference(a).inDays;

  static PrayerStreak current(DateTime now) =>
      fromDays(SpiritualDays.load(), now);

  static PrayerStreak fromDays(Iterable<String> stored, DateTime now) {
    final DateTime today = DateTime.utc(now.year, now.month, now.day);
    final Set<DateTime> unique = <DateTime>{};
    for (final String s in stored) {
      final DateTime? d = _parse(s);
      if (d != null && !d.isAfter(today)) unique.add(d);
    }
    final List<DateTime> days = unique.toList()..sort();
    if (days.isEmpty) {
      return const PrayerStreak(
        days: 0,
        prayedToday: false,
        graceRecent: false,
        hasPrayed: false,
      );
    }

    int count = 0;
    bool graceUsed = false;
    int sinceGrace = 0;

    void prayed() {
      count++;
      if (graceUsed) {
        sinceGrace++;
        if (sinceGrace >= renewGraceAfter) {
          graceUsed = false;
          sinceGrace = 0;
        }
      }
    }

    for (int i = 0; i < days.length; i++) {
      if (i == 0) {
        prayed();
        continue;
      }
      final int gap = _between(days[i - 1], days[i]) - 1;
      if (gap == 0) {
        prayed();
      } else if (gap == 1 && !graceUsed) {
        graceUsed = true;
        sinceGrace = 0;
        prayed();
      } else {
        count = 0;
        graceUsed = false;
        sinceGrace = 0;
        prayed();
      }
    }

    final int sinceLast = _between(days.last, today);
    bool graceRecent = false;
    if (sinceLast == 2) {
      if (graceUsed) {
        count = 0;
      } else {
        graceRecent = true;
      }
    } else if (sinceLast > 2) {
      count = 0;
    } else if (sinceLast == 1 && days.length >= 2) {
      // Prayed yesterday after using grace the day before.
    } else if (sinceLast == 0 && days.length >= 2) {
      graceRecent = _between(days[days.length - 2], days.last) == 2;
    }
    if (sinceLast == 1 && days.length >= 2 && count > 0) {
      graceRecent = _between(days[days.length - 2], days.last) == 2;
    }

    return PrayerStreak(
      days: count,
      prayedToday: sinceLast == 0,
      graceRecent: graceRecent && count > 0,
      hasPrayed: true,
    );
  }
}
