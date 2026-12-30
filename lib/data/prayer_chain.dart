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

/// How one calendar day sits in the prayer chain history.
enum ChainDayKind {
  /// A day of prayer.
  prayed,

  /// A missed day that a mercy day covered, so the chain went on.
  mercy,

  /// A missed day outside any chain (before the first prayer, or after a
  /// chain ended).
  missed,

  /// Today, not yet prayed. Today is never counted as missed.
  open,

  /// A day still to come.
  future,
}

/// 1.7.1: the whole prayer-chain history, from the same walk that gives
/// today's chain, so Home, the chain detail and Journey always agree.
class PrayerChainHistory {
  const PrayerChainHistory({
    required this.today,
    required this.state,
    required this.best,
    required this.total,
    required this.prayed,
    required this.mercy,
  });

  final DateTime today;
  final PrayerChainState state;

  /// The longest chain ever reached, in days of prayer.
  final int best;

  /// Every day of prayer so far.
  final int total;

  final Set<DateTime> prayed;

  /// Missed days that mercy days covered.
  final Set<DateTime> mercy;

  int get current => state.days;

  bool get prayedToday => prayed.contains(today);

  ChainDayKind kindOf(DateTime day) {
    final DateTime d = DayMath.dateOnly(day);
    if (d.isAfter(today)) return ChainDayKind.future;
    if (prayed.contains(d)) return ChainDayKind.prayed;
    if (mercy.contains(d)) return ChainDayKind.mercy;
    if (d == today) return ChainDayKind.open;
    return ChainDayKind.missed;
  }

  /// The [count] days ending today, oldest first.
  List<DateTime> lastDays(int count) => <DateTime>[
    for (int i = count - 1; i >= 0; i--) DayMath.addDays(today, -i),
  ];

  /// Milestones are counted in total days prayed.
  static const List<int> milestones = <int>[7, 30, 100, 365];

  /// The next milestone not yet reached, or null when all are reached.
  int? get nextMilestone {
    for (final int m in milestones) {
      if (total < m) return m;
    }
    return null;
  }
}

/// 1.3.0: a gentle prayer chain with mercy days.
///
/// Built on the prayed days the Candle sanctuary already stores
/// ([SpiritualDays]). A missed day uses a mercy day instead of ending the
/// chain, as long as no more than [mercyPerWeek] mercy days fall in any
/// rolling seven days. Today never counts as missed: the day is still open.
/// Nothing is ever wiped; after a longer gap the chain simply begins again.
///
/// 1.7.1: the best chain is kept in [bestKey] and synced with the other
/// settings in iCloud. It is always at least the best chain found in the
/// stored history, so existing users keep what they have already reached.
class PrayerChain {
  const PrayerChain._();

  static const int mercyPerWeek = 2;
  static const int weekLength = 7;

  static const String hiddenKey = 'prayer_chain_hidden';

  /// 1.7.1: the best prayer chain, in days of prayer.
  static const String bestKey = 'prayer_chain_best';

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
    final DateTime day = DateTime(y, m, d);
    // Ignore damaged dates rather than rolling them into another month.
    if (day.year != y || day.month != m || day.day != d) return null;
    return day;
  }

  /// The prayed days as local calendar dates.
  static Set<DateTime> prayedDays([Set<String>? keys]) => <DateTime>{
    for (final String k in keys ?? SpiritualDays.load())
      if (_parse(k) case final DateTime d) d,
  };

  static PrayerChainState compute(DateTime now, {Set<DateTime>? prayed}) =>
      history(now, prayed: prayed).state;

  /// The stored best chain (0 when none is stored yet).
  static int get storedBest {
    final Object? v = AppStorage.typedValue(bestKey);
    if (v is int && v > 0) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  /// The best chain: the larger of the stored value and the best chain in
  /// the history. When the history holds more, the stored value is raised.
  static int bestChain(PrayerChainHistory h, {bool save = true}) {
    final int stored = storedBest;
    final int best = h.best > stored ? h.best : stored;
    if (save && best > stored) AppStorage.setInt(bestKey, best);
    return best;
  }

  static PrayerChainHistory history(DateTime now, {Set<DateTime>? prayed}) {
    final DateTime today = DayMath.dateOnly(now);
    final Set<DateTime> days = <DateTime>{
      for (final DateTime d in prayed ?? prayedDays())
        if (!DayMath.dateOnly(d).isAfter(today)) DayMath.dateOnly(d),
    };
    if (days.isEmpty) {
      return PrayerChainHistory(
        today: today,
        state: const PrayerChainState(
          days: 0,
          mercyUsedRecently: false,
          mercyLeft: mercyPerWeek,
          welcomeBack: false,
          everPrayed: false,
        ),
        best: 0,
        total: 0,
        prayed: days,
        mercy: const <DateTime>{},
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
    int best = 0;
    List<DateTime> mercy = <DateTime>[];
    final Set<DateTime> mercyDays = <DateTime>{};
    DateTime? lastPrayed;
    for (
      DateTime d = sorted.first;
      !d.isAfter(end);
      d = DayMath.addDays(d, 1)
    ) {
      if (days.contains(d)) {
        count++;
        if (count > best) best = count;
        lastPrayed = d;
      } else if (count > 0 || mercy.isNotEmpty) {
        final List<DateTime> next = <DateTime>[...mercy, d];
        if (_fits(next)) {
          mercy = next;
          mercyDays.add(d);
        } else {
          count = 0;
          mercy = <DateTime>[];
        }
      }
    }

    if (count == 0) {
      return PrayerChainHistory(
        today: today,
        state: const PrayerChainState(
          days: 0,
          mercyUsedRecently: false,
          mercyLeft: mercyPerWeek,
          welcomeBack: true,
          everPrayed: true,
        ),
        best: best,
        total: days.length,
        prayed: days,
        mercy: mercyDays,
      );
    }

    // Mercy days after the last prayed day still keep the chain alive.
    final List<DateTime> kept = mercy;
    final DateTime weekStart = DayMath.addDays(today, -(weekLength - 1));
    final int usedThisWeek = kept
        .where((DateTime m) => !m.isBefore(weekStart) && !m.isAfter(today))
        .length;
    final DateTime recentStart = DayMath.addDays(today, -weekLength);
    return PrayerChainHistory(
      today: today,
      state: PrayerChainState(
        days: count,
        mercyUsedRecently: kept.any(
          (DateTime m) => !m.isBefore(recentStart) && lastPrayed != null,
        ),
        mercyLeft: (mercyPerWeek - usedThisWeek).clamp(0, mercyPerWeek),
        welcomeBack: false,
        everPrayed: true,
      ),
      best: best,
      total: days.length,
      prayed: days,
      mercy: mercyDays,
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
