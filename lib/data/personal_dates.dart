import 'dart:convert';

import '../core/strings_125.dart';
import 'app_storage.dart';

/// The kinds of personal spiritual dates a person can keep.
enum PersonalDateKind { baptism, marriage, confirmation, patron, remembrance, custom }

/// A day that matters in someone's life of faith: kept on this device (and
/// in their own iCloud with sync on), never sent anywhere else.
class PersonalDate {
  const PersonalDate({
    required this.id,
    required this.kind,
    required this.month,
    required this.day,
    this.title = '',
    this.year,
    this.remind = false,
  });

  final String id;
  final PersonalDateKind kind;
  final String title;
  final int month;
  final int day;
  final int? year;
  final bool remind;

  PersonalDate copyWith({bool? remind}) => PersonalDate(
    id: id,
    kind: kind,
    title: title,
    month: month,
    day: day,
    year: year,
    remind: remind ?? this.remind,
  );

  /// The name shown in lists: the person's own words, or the kind.
  String get label =>
      title.trim().isNotEmpty ? title.trim() : S125.t('pdKind_${kind.name}');

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'kind': kind.name,
    'title': title,
    'month': month,
    'day': day,
    'year': year,
    'remind': remind,
  };

  static PersonalDate? fromJson(Object? o) {
    if (o is! Map) return null;
    final Object? id = o['id'];
    final Object? kind = o['kind'];
    final Object? month = o['month'];
    final Object? day = o['day'];
    if (id is! String || kind is! String || month is! int || day is! int) {
      return null;
    }
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    PersonalDateKind k = PersonalDateKind.custom;
    for (final PersonalDateKind v in PersonalDateKind.values) {
      if (v.name == kind) k = v;
    }
    final Object? year = o['year'];
    final Object? title = o['title'];
    return PersonalDate(
      id: id,
      kind: k,
      title: title is String ? title : '',
      month: month,
      day: day,
      year: year is int ? year : null,
      remind: o['remind'] == true,
    );
  }

  /// This date in [year]; 29 February falls on 28 February in other years.
  DateTime inYear(int year) {
    final int last = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day > last ? last : day);
  }

  /// The calm note of thanks for this date.
  String get notificationBody => S125.t('pdNotif_${kind.name}', <Object>[label]);
}

/// Reads and writes the personal dates.
class PersonalDates {
  const PersonalDates._();

  static const String key = 'personal_dates_v1';

  /// The morning note comes at 9am (quiet hours still apply).
  static const int notifyMinute = 9 * 60;

  /// Days ahead a date's note is scheduled; later ones are topped up.
  static const int windowDays = 60;

  /// At most this many date notes at once, well inside the 60 budget.
  static const int capacity = 8;

  static List<PersonalDate> load() {
    final String? raw = AppStorage.rawPref(key) ?? AppStorage.getStr(key);
    if (raw == null) return <PersonalDate>[];
    try {
      final Object? list = jsonDecode(raw);
      if (list is! List) return <PersonalDate>[];
      return <PersonalDate>[
        for (final Object? o in list)
          if (PersonalDate.fromJson(o) case final PersonalDate d) d,
      ]..sort(_byDate);
    } catch (_) {
      return <PersonalDate>[];
    }
  }

  static int _byDate(PersonalDate a, PersonalDate b) {
    final int m = a.month.compareTo(b.month);
    return m != 0 ? m : a.day.compareTo(b.day);
  }

  static void save(List<PersonalDate> items) => AppStorage.setStr(
    key,
    items.isEmpty
        ? null
        : jsonEncode(<Object?>[for (final PersonalDate d in items) d.toJson()]),
  );

  static String newId(DateTime now) =>
      'pd${now.microsecondsSinceEpoch.toRadixString(36)}';

  static void upsert(PersonalDate d) {
    final List<PersonalDate> all = load()
      ..removeWhere((PersonalDate e) => e.id == d.id);
    save(<PersonalDate>[...all, d]);
  }

  static void remove(String id) =>
      save(load()..removeWhere((PersonalDate e) => e.id == id));

  /// "Turn all reminders off": every date stays, its note goes off.
  static void allRemindersOff() {
    final List<PersonalDate> all = load();
    if (!all.any((PersonalDate d) => d.remind)) return;
    save(<PersonalDate>[for (final PersonalDate d in all) d.copyWith(remind: false)]);
  }

  /// Notes for dates with a reminder on, in the next [windowDays] days, at
  /// [notifyMinute], soonest first and no more than [capacity].
  static List<({DateTime when, String body})> plan(
    List<PersonalDate> dates,
    DateTime now,
  ) {
    final DateTime end = DateTime(now.year, now.month, now.day + windowDays);
    final List<({DateTime when, String body})> out =
        <({DateTime when, String body})>[];
    for (final PersonalDate d in dates) {
      if (!d.remind) continue;
      for (final int y in <int>[now.year, now.year + 1]) {
        final DateTime day = d.inYear(y);
        final DateTime at = DateTime(
          day.year,
          day.month,
          day.day,
          notifyMinute ~/ 60,
          notifyMinute % 60,
        );
        if (at.isAfter(now) && !at.isAfter(end)) {
          out.add((when: at, body: d.notificationBody));
          break;
        }
      }
    }
    out.sort((a, b) => a.when.compareTo(b.when));
    return out.take(capacity).toList();
  }
}
