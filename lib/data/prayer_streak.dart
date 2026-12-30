import '../core/day_math.dart';
import 'prayer_chain.dart';
import 'spiritual_days.dart';

/// Days prayed in the current run, as shown on the Journey screen.
///
/// 1.7.1: uses the same rules as the home prayer chain ([PrayerChain]):
/// any SpiritualDays day counts, Saintle does not, and up to two mercy days
/// are allowed in any rolling seven days. The third miss ends the chain.
class PrayerStreak {
  const PrayerStreak({
    required this.days,
    required this.prayedToday,
    required this.graceRecent,
    required this.hasPrayed,
  });

  final int days;
  final bool prayedToday;

  /// True when a recent mercy day kept the chain going.
  final bool graceRecent;
  final bool hasPrayed;

  static PrayerStreak current(DateTime now) =>
      fromDays(SpiritualDays.load(), now);

  static PrayerStreak fromDays(Iterable<String> stored, DateTime now) {
    final DateTime today = DayMath.dateOnly(now);
    final PrayerChainHistory h = PrayerChain.history(
      now,
      prayed: PrayerChain.prayedDays(stored.toSet()),
    );
    return PrayerStreak(
      days: h.current,
      prayedToday: h.prayed.contains(today),
      graceRecent: h.state.mercyUsedRecently,
      hasPrayed: h.state.everPrayed,
    );
  }
}
