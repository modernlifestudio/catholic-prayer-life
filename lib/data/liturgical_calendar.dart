import '../core/app_strings.dart';

enum LiturgicalSeason {
  advent('advent', 'seasonAdvent'),

  gaudete('gaudete', 'seasonAdvent'),

  christmas('christmas', 'seasonChristmas'),
  lent('lent', 'seasonLent'),
  easter('easter', 'seasonEaster'),
  pentecost('pentecost', 'seasonPentecost'),
  ordinaryTime('ordinary_time', 'seasonOrdinary');

  const LiturgicalSeason(this.key, this._labelKey);

  final String key;

  final String _labelKey;

  String get label => switch (_labelKey) {
    'seasonAdvent' => AppStrings.seasonAdvent,
    'seasonChristmas' => AppStrings.seasonChristmas,
    'seasonLent' => AppStrings.seasonLent,
    'seasonEaster' => AppStrings.seasonEaster,
    'seasonPentecost' => AppStrings.seasonPentecost,
    _ => AppStrings.seasonOrdinary,
  };
}

class LiturgicalCalendar {
  const LiturgicalCalendar._();

  static DateTime easterFor(int year) {
    final int a = year % 19;
    final int b = year ~/ 100;
    final int c = year % 100;
    final int d = b ~/ 4;
    final int e = b % 4;
    final int f = (b + 8) ~/ 25;
    final int g = (b - f + 1) ~/ 3;
    final int h = (19 * a + b - d - g + 15) % 30;
    final int i = c ~/ 4;
    final int k = c % 4;
    final int l = (32 + 2 * e + 2 * i - h - k) % 7;
    final int m = (a + 11 * h + 22 * l) ~/ 451;
    final int month = (h + l - 7 * m + 114) ~/ 31;
    final int day = ((h + l - 7 * m + 114) % 31) + 1;
    return DateTime(year, month, day);
  }

  static DateTime adventFor(int year) {
    final DateTime christmas = DateTime(year, 12, 25);
    final int back = christmas.weekday % 7 == 0 ? 7 : christmas.weekday % 7;
    final DateTime sundayBefore = DateTime(year, 12, christmas.day - back);
    return DateTime(year, 12, sundayBefore.day - 21);
  }

  static LiturgicalSeason seasonFor(DateTime date) {
    final DateTime day = DateTime(date.year, date.month, date.day);
    final int year = day.year;

    if (!day.isBefore(DateTime(year, 12, 25))) {
      return LiturgicalSeason.christmas;
    }
    if (!day.isAfter(DateTime(year, 1, 6))) return LiturgicalSeason.christmas;

    final DateTime advent = adventFor(year);
    if (!day.isBefore(advent)) {
      final DateTime gaudete = DateTime(year, advent.month, advent.day + 14);
      return day == gaudete
          ? LiturgicalSeason.gaudete
          : LiturgicalSeason.advent;
    }

    final DateTime easter = easterFor(year);
    final DateTime ashWednesday = DateTime(year, easter.month, easter.day - 46);
    final DateTime pentecost = DateTime(year, easter.month, easter.day + 49);

    if (!day.isBefore(ashWednesday) && day.isBefore(easter)) {
      return LiturgicalSeason.lent;
    }
    if (day == pentecost) return LiturgicalSeason.pentecost;
    if (!day.isBefore(easter) && day.isBefore(pentecost)) {
      return LiturgicalSeason.easter;
    }

    return LiturgicalSeason.ordinaryTime;
  }
}
