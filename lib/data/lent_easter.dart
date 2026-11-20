import '../core/app_strings.dart';
import '../models/need.dart';
import '../models/prayer.dart';
import '../models/section.dart';
import 'liturgical_calendar.dart';
import 'prayer_repository.dart';

/// A Lent, Holy Week and Easter collection drawn from prayers already in the
/// book's Seasonal and Liturgical chapter. No prayer text is added here.
class LentEaster {
  const LentEaster._();

  /// Book groupings in printed order: Lent, Holy Week, Palm Sunday,
  /// Holy Thursday, Good Friday, Holy Saturday, Easter.
  static const List<List<String>> groups = <List<String>>[
    <String>['cpl-0697', 'cpl-0698', 'cpl-0699'],
    <String>['cpl-0700', 'cpl-0701', 'cpl-0702'],
    <String>['cpl-0703', 'cpl-0704', 'cpl-0705'],
    <String>['cpl-0706', 'cpl-0707', 'cpl-0708'],
    <String>['cpl-0709', 'cpl-0710', 'cpl-0711'],
    <String>['cpl-0712', 'cpl-0713', 'cpl-0714'],
    <String>['cpl-0715', 'cpl-0716', 'cpl-0717'],
  ];

  static final List<String> bookIds = <String>[
    for (final List<String> g in groups) ...g,
  ];

  static const String linkHost = 'lent';
  static const String customUrl = 'catholicprayerlife://lent';
  static const String routeName = '/lent';

  /// Ash Wednesday through the Octave of Easter (Easter Sunday + 7 days).
  static bool isInSeason(DateTime date) {
    final DateTime day = DateTime(date.year, date.month, date.day);
    final DateTime easter = LiturgicalCalendar.easterFor(day.year);
    final DateTime ash = DateTime(easter.year, easter.month, easter.day - 46);
    final DateTime octave = DateTime(easter.year, easter.month, easter.day + 7);
    return !day.isBefore(ash) && !day.isAfter(octave);
  }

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
    final List<Need> needs = <Need>[];
    for (final List<String> ids in groups) {
      final List<Prayer> prayers = <Prayer>[
        for (final String id in ids)
          if (byId[id] != null) byId[id]!,
      ];
      if (prayers.isEmpty) continue;
      needs.add(
        Need(
          name: prayers.first.category,
          description: AppStrings.fromTheBook,
          prayers: prayers,
        ),
      );
    }
    if (needs.isEmpty) return null;
    return Section(
      numeral: AppStrings.eyebrowSeason,
      name: AppStrings.lentEasterTitle,
      subtitle: AppStrings.fromTheBook,
      needs: needs,
    );
  }
}
