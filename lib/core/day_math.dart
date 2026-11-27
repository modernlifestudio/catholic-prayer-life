/// Calendar-day arithmetic that ignores daylight-saving changes.
///
/// `DateTime.add(Duration(days: n))` on a local time adds 24-hour blocks,
/// so across a clock change it lands an hour off (and on the day the clocks
/// go back, still on the same date). Differences between local midnights
/// are likewise 23 or 25 hours, which `inDays` rounds down. These helpers
/// work on the calendar date only.
class DayMath {
  const DayMath._();

  /// The local calendar date of [t] at midnight.
  static DateTime dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);

  /// The calendar date [days] after [t] (negative for before), at midnight.
  static DateTime addDays(DateTime t, int days) =>
      DateTime(t.year, t.month, t.day + days);

  /// Whole calendar days from [from] to [to] (negative if [to] is earlier).
  static int daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day)
          .difference(DateTime.utc(from.year, from.month, from.day))
          .inDays;

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
