import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';

import '../core/s12.dart';
import '../core/ui_copy.dart';
import 'app_storage.dart';

/// Rank of a celebration, highest first.
enum CelebrationRank { solemnity, sunday, feast, memorial, optional, weekday }

class Celebration {
  const Celebration({
    required this.id,
    required this.name,
    required this.rank,
    required this.colour,
  });

  final String id;
  final String name;
  final CelebrationRank rank;

  /// Liturgical colour code: w white, r red, g green, p purple, o rose, k black.
  final String colour;

  String get rankLabel => switch (rank) {
    CelebrationRank.solemnity => S12.t('rankS'),
    CelebrationRank.sunday => S12.t('rankD'),
    CelebrationRank.feast => S12.t('rankF'),
    CelebrationRank.memorial => S12.t('rankM'),
    CelebrationRank.optional => S12.t('rankO'),
    CelebrationRank.weekday => S12.t('rankW'),
  };

  /// One of the ten days canon 1246 §1 lists as holy days of obligation.
  /// Bishops' conferences may transfer them or lift the obligation, so the
  /// app never states the obligation for a particular country.
  bool get isUniversalHolyDay => ChurchCalendar.universalHolyDays.contains(id);
}

/// The day's celebrations for the General Roman Calendar or a national
/// calendar, from assets/data/liturgical_calendar.json (generated with the
/// open-source romcal project, MIT licence; years 2026 to 2032).
class ChurchCalendar {
  const ChurchCalendar._();

  static const String assetPath = 'assets/data/liturgical_calendar.json';
  static const String _regionKey = 'church_calendar_region';

  /// Calendar keys in the data file, in the order shown in Settings.
  static const List<String> regions = <String>[
    'general', 'england', 'wales', 'scotland', 'ireland', 'us', 'canada',
    'australia', 'spain', 'mexico', 'france', 'brazil', 'portugal', 'italy',
  ];

  static const Map<String, String> _countryToRegion = <String, String>{
    'GB': 'england', 'IE': 'ireland', 'US': 'us', 'CA': 'canada',
    'AU': 'australia', 'ES': 'spain', 'MX': 'mexico', 'FR': 'france',
    'BR': 'brazil', 'PT': 'portugal', 'IT': 'italy',
  };

  /// Canon 1246 §1 (Code of Canon Law, 1983).
  static const Set<String> universalHolyDays = <String>{
    'nativity_of_the_lord',
    'epiphany_of_the_lord',
    'ascension_of_the_lord',
    'most_holy_body_and_blood_of_christ',
    'mary_mother_of_god',
    'immaculate_conception_of_the_blessed_virgin_mary',
    'assumption_of_the_blessed_virgin_mary',
    'joseph_spouse_of_mary',
    'peter_and_paul_apostles',
    'all_saints',
  };

  static Map<String, dynamic>? _data;
  static String? debugCountry;

  static bool get isLoaded => _data != null;

  static Future<void> load() async {
    try {
      install(await rootBundle.loadString(assetPath));
    } catch (_) {
      // The Today card simply hides if the calendar cannot be read.
    }
  }

  static void install(String raw) =>
      _data = jsonDecode(raw) as Map<String, dynamic>;

  static String regionLabel(String region) => S12.t(switch (region) {
    'england' => 'regionEngland',
    'wales' => 'regionWales',
    'scotland' => 'regionScotland',
    'ireland' => 'regionIreland',
    'us' => 'regionUs',
    'canada' => 'regionCanada',
    'australia' => 'regionAustralia',
    'spain' => 'regionSpain',
    'mexico' => 'regionMexico',
    'france' => 'regionFrance',
    'brazil' => 'regionBrazil',
    'portugal' => 'regionPortugal',
    'italy' => 'regionItaly',
    _ => 'regionGeneral',
  });

  /// The chosen calendar, or the device's country when it has one.
  static String get region {
    final String? chosen = AppStorage.getStr(_regionKey);
    if (chosen != null && regions.contains(chosen)) return chosen;
    final String? country = debugCountry ??
        PlatformDispatcher.instance.locale.countryCode?.toUpperCase();
    return _countryToRegion[country] ?? 'general';
  }

  static void setRegion(String region) => AppStorage.setStr(_regionKey, region);

  static String _key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static CelebrationRank _rank(String code) => switch (code) {
    'S' => CelebrationRank.solemnity,
    'D' => CelebrationRank.sunday,
    'F' => CelebrationRank.feast,
    'M' => CelebrationRank.memorial,
    'O' => CelebrationRank.optional,
    _ => CelebrationRank.weekday,
  };

  /// Every celebration on [date], highest rank first. Empty outside the
  /// years in the data file or before [load].
  static List<Celebration> on(DateTime date, {String? inRegion}) {
    final Map<String, dynamic>? data = _data;
    if (data == null) return const <Celebration>[];
    final String day = _key(date);
    final Map<String, dynamic> calendars =
        data['calendars'] as Map<String, dynamic>;
    final String r = inRegion ?? region;
    final List<dynamic>? rows =
        (calendars[r] as Map<String, dynamic>?)?[day] as List<dynamic>? ??
            (calendars['general'] as Map<String, dynamic>)[day] as List<dynamic>?;
    if (rows == null) return const <Celebration>[];
    final List<dynamic> ids = data['ids'] as List<dynamic>;
    final Map<String, dynamic> names = data['names'] as Map<String, dynamic>;
    final List<dynamic> local =
        (names[UiCopy.code] ?? names['en']) as List<dynamic>;
    final List<Celebration> out = <Celebration>[
      for (final dynamic row in rows)
        Celebration(
          id: ids[row[0] as int] as String,
          name: local[row[0] as int] as String,
          rank: _rank(row[1] as String),
          colour: row[2] as String,
        ),
    ];
    out.sort((Celebration a, Celebration b) => a.rank.index.compareTo(b.rank.index));
    return out;
  }

  /// The celebration that gives the day its name: the highest rank, except
  /// that an optional memorial never displaces the weekday.
  static Celebration? principal(DateTime date, {String? inRegion}) {
    final List<Celebration> all = on(date, inRegion: inRegion);
    if (all.isEmpty) return null;
    final Celebration top = all.first;
    if (top.rank == CelebrationRank.optional) {
      return all.firstWhere(
        (Celebration c) => c.rank == CelebrationRank.weekday,
        orElse: () => top,
      );
    }
    return top;
  }

  /// Optional memorials that may be kept on [date].
  static List<Celebration> optionalOn(DateTime date, {String? inRegion}) => on(
    date,
    inRegion: inRegion,
  ).where((Celebration c) => c.rank == CelebrationRank.optional).toList();

  /// Solemnities and feasts in the [days] days from [from] (inclusive).
  static List<({DateTime date, Celebration celebration})> upcoming(
    DateTime from, {
    int days = 30,
    String? inRegion,
  }) {
    final DateTime start = DateTime(from.year, from.month, from.day);
    return <({DateTime date, Celebration celebration})>[
      for (int i = 0; i < days; i++)
        if (principal(DateTime(start.year, start.month, start.day + i),
                inRegion: inRegion)
            case final Celebration c
            when c.rank == CelebrationRank.solemnity ||
                c.rank == CelebrationRank.feast)
          (date: DateTime(start.year, start.month, start.day + i), celebration: c),
    ];
  }

  /// Universal holy days that fall on a weekday (not a Sunday) in the
  /// [days] days from [from]: the ones a reminder is useful for.
  static List<({DateTime date, Celebration celebration})> weekdayHolyDays(
    DateTime from, {
    int days = 60,
    String? inRegion,
  }) => upcoming(from, days: days, inRegion: inRegion)
      .where(
        (({DateTime date, Celebration celebration}) e) =>
            e.celebration.isUniversalHolyDay &&
            e.date.weekday != DateTime.sunday,
      )
      .toList();
}
