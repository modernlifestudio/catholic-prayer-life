import '../core/app_strings.dart';
import '../models/need.dart';
import '../models/prayer.dart';
import '../models/section.dart';
import 'liturgical_calendar.dart';
import 'prayer_repository.dart';

/// A curated Advent and Christmas collection drawn from prayers that
/// already exist in the book library. No prayer text is added here.
class AdventChristmas {
  const AdventChristmas._();

  /// Book units under the heading "Prayer for Advent" (printed pp. 440–441).
  static const List<String> adventBookIds = <String>[
    'cpl-0688',
    'cpl-0689',
    'cpl-0690',
  ];

  /// Book units under the heading "Prayer for Christmas" (printed pp. 442–443).
  static const List<String> christmasBookIds = <String>[
    'cpl-0691',
    'cpl-0692',
    'cpl-0693',
  ];

  static const List<String> bookIds = <String>[
    ...adventBookIds,
    ...christmasBookIds,
  ];

  static const String urlScheme = 'catholicprayerlife';
  static const String linkHost = 'advent';
  static const String customUrl = 'catholicprayerlife://advent';
  static const String routeName = '/advent';

  /// Recommended universal-link URL once an apple-app-site-association
  /// file is hosted. The app already parses this URI; iOS will not open
  /// it until Associated Domains are enabled and the AASA file is live.
  static const String recommendedUniversalLink =
      'https://modernlife.studio/advent';

  /// First Sunday of Advent: the Sunday from 27 Nov to 3 Dec.
  static DateTime firstSundayOfAdvent(int year) {
    final int weekday = DateTime.utc(year, 11, 27).weekday; // 1 Mon … 7 Sun
    return DateTime(year, 11, 27 + (DateTime.sunday - weekday) % 7);
  }

  /// On the four Sundays of Advent and on Christmas Day the prayer of the
  /// day comes from the book's Advent and Christmas prayers, in book order:
  /// Advent Sundays 1-3 take the three Advent prayers, the fourth Sunday
  /// the Rorate caeli prayer again; Christmas Day takes the first Christmas
  /// prayer.
  /// Returns null on every other day.
  static String? prayerOfDayBookId(DateTime date) {
    final DateTime day = DateTime(date.year, date.month, date.day);
    if (day.month == 12 && day.day == 25) return christmasBookIds.first;
    if (day.weekday != DateTime.sunday) return null;
    final DateTime first = firstSundayOfAdvent(day.year);
    if (day.isBefore(first) || !day.isBefore(DateTime(day.year, 12, 25))) {
      return null;
    }
    final int week = DateTime.utc(day.year, day.month, day.day)
            .difference(DateTime.utc(first.year, first.month, first.day))
            .inDays ~/
        7;
    if (week > 3) return null;
    // The fourth Sunday takes the Rorate caeli prayer (that Sunday's
    // entrance antiphon), not the collect titled for the First Sunday.
    if (week == 3) return adventBookIds[1];
    return adventBookIds[week];
  }

  static bool isInSeason(DateTime date) {
    switch (LiturgicalCalendar.seasonFor(date)) {
      case LiturgicalSeason.advent:
      case LiturgicalSeason.gaudete:
      case LiturgicalSeason.christmas:
        return true;
      case LiturgicalSeason.lent:
      case LiturgicalSeason.easter:
      case LiturgicalSeason.pentecost:
      case LiturgicalSeason.ordinaryTime:
        return false;
    }
  }

  static bool matchesRoute(String? name) {
    if (name == null || name.isEmpty || name == '/') return false;
    if (name == routeName || name == linkHost) return true;
    final Uri? uri = Uri.tryParse(name);
    if (uri == null) return false;
    if (uri.hasScheme) return matchesUri(uri);
    return _pathIsAdvent(uri.path) || uri.pathSegments.contains(linkHost);
  }

  static bool matchesUri(Uri uri) {
    final String scheme = uri.scheme.toLowerCase();
    final String host = uri.host.toLowerCase();
    if (scheme == urlScheme) {
      if (host == linkHost) return true;
      if (_pathIsAdvent(uri.path) || uri.pathSegments.contains(linkHost)) {
        return true;
      }
      return false;
    }
    if (scheme == 'https' || scheme == 'http') {
      const Set<String> sites = <String>{
        'modernlife.studio',
        'www.modernlife.studio',
      };
      if (!sites.contains(host)) return false;
      return uri.pathSegments.isNotEmpty &&
          uri.pathSegments.first.toLowerCase() == linkHost;
    }
    return false;
  }

  static bool _pathIsAdvent(String path) {
    final String trimmed = path.toLowerCase().replaceAll(RegExp(r'^/+|/+$'), '');
    return trimmed == linkHost;
  }

  /// Builds the seasonal section from [library], defaulting to the
  /// installed manuscript. Returns null if those book units are missing.
  static Section? section([List<Section>? library]) {
    final Map<String, Prayer> byId = <String, Prayer>{};
    for (final Section section in library ?? PrayerRepository.activeSections) {
      for (final Need need in section.needs) {
        for (final Prayer prayer in need.prayers) {
          final String? id = prayer.bookId;
          if (id != null && id.isNotEmpty) byId[id] = prayer;
        }
      }
    }

    Need? group(List<String> ids) {
      final List<Prayer> prayers = <Prayer>[
        for (final String id in ids)
          if (byId[id] != null) byId[id]!,
      ];
      if (prayers.isEmpty) return null;
      return Need(
        name: prayers.first.category,
        description: AppStrings.fromTheBook,
        prayers: prayers,
      );
    }

    final Need? advent = group(adventBookIds);
    final Need? christmas = group(christmasBookIds);
    final List<Need> needs = <Need>[
      ?advent,
      ?christmas,
    ];
    if (needs.isEmpty) return null;
    return Section(
      numeral: AppStrings.eyebrowSeason,
      name: AppStrings.adventChristmasTitle,
      subtitle: AppStrings.fromTheBook,
      needs: needs,
    );
  }
}
