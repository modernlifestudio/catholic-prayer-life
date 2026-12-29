import '../core/day_math.dart';
import 'app_storage.dart';
import 'spiritual_days.dart';

/// What the prayer chain shows today.
class PrayerChainState {
  const PrayerChainState({
    required this.days,
    required this.mercyUsedRecently,
    required this.mercyLeft,
    required this.welcomeBack,
    required this.everPrayed,
  });

  /// Days of prayer in the current chain (mercy days are not counted).
  final int days;

  /// A mercy day within the last rolling week kept the chain.
  final bool mercyUsedRecently;

  /// Mercy days still available in the rolling week ending today.
  final int mercyLeft;

  /// The chain has ended after a longer gap: a kind fresh-start note.
  final bool welcomeBack;

  /// The person has prayed on at least one day.
  final bool everPrayed;
}

/// 1.3.0: a gentle prayer chain with mercy days.
///
/// Built on the prayed days the Candle sanctuary already stores
/// ([SpiritualDays]). A missed day uses a mercy day instead of ending the
/// chain, as long as no more than [mercyPerWeek] mercy days fall in any
/// rolling seven days. Today never counts as missed: the day is still open.
/// Nothing is ever wiped; after a longer gap the chain simply begins again.
class PrayerChain {
  const PrayerChain._();

  static const int mercyPerWeek = 2;
  static const int weekLength = 7;

  static const String hiddenKey = 'prayer_chain_hidden';

  /// Shown by default; the Settings toggle hides it.
  static bool get shown => !AppStorage.getFlag(hiddenKey);
  static void setShown(bool shown) => AppStorage.setFlag(hiddenKey, !shown);

  static DateTime? _parse(String key) {
    final List<String> p = key.split('-');
    if (p.length != 3) return null;
    final int? y = int.tryParse(p[0]);
    final int? m = int.tryParse(p[1]);
    final int? d = int.tryParse(p[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  /// The prayed days as local calendar dates.
  static Set<DateTime> prayedDays([Set<String>? keys]) => <DateTime>{
    for (final String k in keys ?? SpiritualDays.load())
      if (_parse(k) case final DateTime d) d,
  };

  static PrayerChainState compute(DateTime now, {Set<DateTime>? prayed}) {
    final DateTime today = DayMath.dateOnly(now);
    final Set<DateTime> days = <DateTime>{
      for (final DateTime d in prayed ?? prayedDays())
        if (!DayMath.dateOnly(d).isAfter(today)) DayMath.dateOnly(d),
    };
    if (days.isEmpty) {
      return const PrayerChainState(
        days: 0,
        mercyUsedRecently: false,
        mercyLeft: mercyPerWeek,
        welcomeBack: false,
        everPrayed: false,
      );
    }

    final List<DateTime> sorted = days.toList()
      ..sort((DateTime a, DateTime b) => a.compareTo(b));
    // Today is still open, so an unprayed today is not a missed day.
    final DateTime end = days.contains(today)
        ? today
        : DayMath.addDays(today, -1);

    // Walk forward from the first prayed day. A missed day that would put
    // more than [mercyPerWeek] mercy days in a rolling week ends the chain;
    // the next prayed day starts a new one.
    int count = 0;
    List<DateTime> mercy = <DateTime>[];
    DateTime? lastPrayed;
    for (
      DateTime d = sorted.first;
      !d.isAfter(end);
      d = DayMath.addDays(d, 1)
    ) {
      if (days.contains(d)) {
        count++;
        lastPrayed = d;
      } else if (count > 0 || mercy.isNotEmpty) {
        final List<DateTime> next = <DateTime>[...mercy, d];
        if (_fits(next)) {
          mercy = next;
        } else {
          count = 0;
          mercy = <DateTime>[];
        }
      }
    }

    if (count == 0) {
      return const PrayerChainState(
        days: 0,
        mercyUsedRecently: false,
        mercyLeft: mercyPerWeek,
        welcomeBack: true,
        everPrayed: true,
      );
    }

    // Mercy days after the last prayed day still keep the chain alive.
    final List<DateTime> kept = mercy;
    final DateTime weekStart = DayMath.addDays(today, -(weekLength - 1));
    final int usedThisWeek = kept
        .where((DateTime m) => !m.isBefore(weekStart) && !m.isAfter(today))
        .length;
    final DateTime recentStart = DayMath.addDays(today, -weekLength);
    return PrayerChainState(
      days: count,
      mercyUsedRecently: kept.any(
        (DateTime m) => !m.isBefore(recentStart) && lastPrayed != null,
      ),
      mercyLeft: (mercyPerWeek - usedThisWeek).clamp(0, mercyPerWeek),
      welcomeBack: false,
      everPrayed: true,
    );
  }

  /// True when no rolling seven days holds more than [mercyPerWeek] of
  /// [mercy].
  static bool _fits(List<DateTime> mercy) {
    if (mercy.length <= mercyPerWeek) return true;
    for (final DateTime a in mercy) {
      final DateTime end = DayMath.addDays(a, weekLength - 1);
      int inWindow = 0;
      for (final DateTime m in mercy) {
        if (!m.isBefore(a) && !m.isAfter(end)) inWindow++;
      }
      if (inWindow > mercyPerWeek) return false;
    }
    return true;
  }
}
