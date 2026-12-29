import 'dart:async';
import 'dart:convert';

import '../core/day_math.dart';
import '../core/journey_text.dart';
import '../data/app_storage.dart';
import '../data/journeys.dart';
import '../data/liturgical_calendar.dart';
import '../data/notification_service.dart';
import '../data/spiritual_days.dart';
import 'novena_en.dart';
import 'novena_es.dart';
import 'novena_fr.dart';
import 'novena_it.dart';
import 'novena_meta.dart';
import 'novena_pt.dart';
import 'novena_strings.dart';

class NovenaFeast {
  const NovenaFeast(this.kind, {this.month = 1, this.day = 1, this.offset = 0});

  final String kind;
  final int month;
  final int day;
  final int offset;

  DateTime inYear(int year) {
    if (kind == 'easter') {
      return DayMath.addDays(LiturgicalCalendar.easterFor(year), offset);
    }
    if (kind == 'holyFamily') {
      final DateTime christmas = DateTime(year, 12, 25);
      if (christmas.weekday == DateTime.sunday) return DateTime(year, 12, 30);
      return DateTime(year, 12, 25 + DateTime.sunday - christmas.weekday);
    }
    return DateTime(year, month, day);
  }

  DateTime nextFeast(DateTime now) {
    final DateTime today = DayMath.dateOnly(now);
    DateTime feast = inYear(now.year);
    if (!feast.isAfter(today)) feast = inYear(now.year + 1);
    return feast;
  }

  DateTime nextStart(DateTime now) {
    for (int year = now.year; ; year++) {
      final DateTime start = DayMath.addDays(inYear(year), -9);
      if (!start.isBefore(DayMath.dateOnly(now))) return start;
    }
  }
}

class NovenaEntry {
  NovenaEntry({
    required this.key,
    required this.intentions,
    required this.feast,
    required this.journey,
  });

  final String key;
  final List<String> intentions;
  final NovenaFeast? feast;
  final JourneyDefinition journey;
}

class NovenaStartReminder {
  const NovenaStartReminder({
    required this.when,
    required this.title,
    required this.body,
    required this.payload,
  });

  final DateTime when;
  final String title;
  final String body;
  final String payload;
}

class NovenaCatalogue {
  const NovenaCatalogue._();

  static const String storageKey = 'catalogue_novena_feast_reminders_v1';
  static const String routeId = 'catalogue';
  static const int dailyBase = 13100;
  static const int dailyCapacity = 100;

  static const List<String> intentions = <String>[
    'mercy',
    'help',
    'mary',
    'family',
    'healing',
    'guidance',
    'peace',
    'protection',
    'departed',
    'church',
    'poor',
    'work',
    'young',
  ];

  static const Map<String, String> _groups = <String, String>{
    'mercy': 'mercy',
    'trust': 'mercy',
    'love': 'mercy',
    'purity': 'mercy',
    'salvation': 'mercy',
    'hopeless': 'help',
    'help': 'help',
    'lost': 'help',
    'impossible': 'help',
    'hope': 'help',
    'mary': 'mary',
    'family': 'family',
    'children': 'family',
    'mothers': 'family',
    'parents': 'family',
    'home': 'family',
    'healing': 'healing',
    'cancer': 'healing',
    'guidance': 'guidance',
    'courage': 'guidance',
    'holy-spirit': 'guidance',
    'peace': 'peace',
    'creation': 'peace',
    'protection': 'protection',
    'departed': 'departed',
    'church': 'church',
    'mission': 'church',
    'prayer': 'church',
    'christmas': 'church',
    'poor': 'poor',
    'work': 'work',
    'young': 'young',
  };

  static final List<NovenaEntry> entries = _decode();

  static final Map<String, NovenaEntry> _byJourney = <String, NovenaEntry>{
    for (final NovenaEntry n in entries) n.journey.id: n,
  };

  static final List<JourneyDefinition> journeys = <JourneyDefinition>[
    for (final NovenaEntry n in entries) n.journey,
  ];

  static NovenaEntry? forJourney(String id) => _byJourney[id];

  static List<NovenaEntry> _decode() {
    final List<dynamic> meta = jsonDecode(novenaDataMeta) as List<dynamic>;
    final Map<String, dynamic> texts = <String, dynamic>{
      'en': jsonDecode(novenaDataEn),
      'es': jsonDecode(novenaDataEs),
      'fr': jsonDecode(novenaDataFr),
      'pt': jsonDecode(novenaDataPt),
      'it': jsonDecode(novenaDataIt),
    };
    final List<NovenaEntry> out = <NovenaEntry>[];
    for (final dynamic raw in meta) {
      final Map<String, dynamic> m = raw as Map<String, dynamic>;
      final String key = m['id'] as String;
      final Map<String, dynamic>? f = m['feast'] as Map<String, dynamic>?;
      final NovenaFeast? feast = f == null
          ? null
          : NovenaFeast(
              f['kind'] as String,
              month: f['month'] as int? ?? 1,
              day: f['day'] as int? ?? 1,
              offset: f['offset'] as int? ?? 0,
            );
      LocalizedJourneyText field(String name) => <String, String>{
        for (final String lang in texts.keys)
          if (texts[lang][key] != null)
            lang: texts[lang][key][name] as String,
      };
      LocalizedJourneyText dayField(int index, int part) => <String, String>{
        for (final String lang in texts.keys)
          if (texts[lang][key] != null)
            lang: texts[lang][key]['days'][index][part] as String,
      };
      final LocalizedJourneyText base = feast == null
          ? NovenaStrings.all['memory']!
          : NovenaStrings.all['intro']!;
      final LocalizedJourneyText intro = <String, String>{
        for (final String lang in base.keys)
          lang: key == 'christmas-st-andrew'
              ? [base[lang]!, NovenaStrings.all['christmas']![lang]!].join(String.fromCharCode(10) + String.fromCharCode(10))
              : base[lang]!,
      };
      out.add(
        NovenaEntry(
          key: key,
          intentions: <String>{
            for (final dynamic i in m['intentions'] as List<dynamic>)
              _groups[i as String]!,
          }.toList(),
          feast: feast,
          journey: JourneyDefinition(
            id: 'novena-$key',
            title: field('title'),
            summary: field('summary'),
            intro: intro,
            completion: JourneyContent.novena.completion,
            days: <JourneyDay>[
              for (int i = 0; i < 9; i++)
                JourneyDay(
                  title: dayField(i, 0),
                  prayer: dayField(i, 1),
                  source: _quote(key, i),
                ),
            ],
            reminderBase: dailyBase,
            reminderCapacity: 9,
            source: JourneySource(
              reference: <String, String>{'en': m['sourceName'] as String},
              url: m['sourceUrl'] as String,
            ),
          ),
        ),
      );
    }
    return List<NovenaEntry>.unmodifiable(out);
  }

  static JourneySource? _quote(String key, int day) => null;

  static List<NovenaEntry> byFeast(DateTime now) {
    final List<NovenaEntry> out = List<NovenaEntry>.of(entries);
    out.sort((NovenaEntry a, NovenaEntry b) {
      if (a.feast == null) return b.feast == null ? 0 : 1;
      if (b.feast == null) return -1;
      return a.feast!.nextFeast(now).compareTo(b.feast!.nextFeast(now));
    });
    return out;
  }

  static Set<String> get selected {
    final String? raw = AppStorage.getStr(storageKey);
    if (raw == null) return <String>{};
    try {
      final Object? data = jsonDecode(raw);
      if (data is List) {
        return data.whereType<String>().where((String k) =>
            k == '*' || entries.any((NovenaEntry n) => n.key == k)).toSet();
      }
    } on FormatException {
      return <String>{};
    }
    return <String>{};
  }

  static bool get allReminders => selected.contains('*');

  static bool reminderOn(String key) {
    final Set<String> s = selected;
    return s.contains('*') || s.contains(key);
  }

  static void _store(Set<String> s, {bool reschedule = true}) {
    AppStorage.setStrQuiet(storageKey, s.isEmpty ? null : jsonEncode(s.toList()));
    Journeys.changes.value++;
    if (reschedule) unawaited(NotificationService.instance.reschedule());
  }

  static void setAll(bool on) => _store(on ? <String>{'*'} : <String>{});

  static void setReminder(String key, bool on) {
    Set<String> s = selected;
    if (s.contains('*')) {
      s = <String>{
        for (final NovenaEntry n in entries)
          if (n.feast != null) n.key,
      };
    }
    if (on) {
      s.add(key);
    } else {
      s.remove(key);
    }
    _store(s);
  }

  static void clearReminders() {
    if (AppStorage.getStr(storageKey) != null) {
      _store(<String>{}, reschedule: false);
    }
  }

  static List<NovenaStartReminder> startReminders({
    required DateTime now,
    required Set<String> chosen,
  }) {
    final Map<String, List<NovenaEntry>> groups = <String, List<NovenaEntry>>{};
    final Map<String, DateTime> times = <String, DateTime>{};
    for (final NovenaEntry n in entries) {
      final NovenaFeast? f = n.feast;
      if (f == null || (!chosen.contains('*') && !chosen.contains(n.key))) {
        continue;
      }
      for (int year = now.year; year <= now.year + 1; year++) {
        final DateTime start = DayMath.addDays(f.inYear(year), -9);
        final DateTime at = DateTime(start.year, start.month, start.day, 9);
        if (!at.isAfter(now)) continue;
        final JourneyProgress? p = Journeys.progress(n.journey.id);
        final bool active = p != null &&
            !p.isComplete(n.journey) &&
            p.started.compareTo(SpiritualDays.dayKey(start)) <= 0 &&
            p.started.compareTo(
                  SpiritualDays.dayKey(DayMath.addDays(start, -8)),
                ) >=
                0;
        if (!active) {
          final String day = SpiritualDays.dayKey(start);
          groups.putIfAbsent(day, () => <NovenaEntry>[]).add(n);
          times[day] = at;
        }
        break;
      }
    }
    final List<String> days = groups.keys.toList()..sort();
    return <NovenaStartReminder>[
      for (final String day in days)
        NovenaStartReminder(
          when: times[day]!,
          title: groups[day]!.length == 1
              ? JourneyText.resolve(groups[day]!.single.journey.title)
              : NovenaStrings.t('multi'),
          body: groups[day]!.length == 1
              ? NovenaStrings.t('body')
              : NovenaStrings.t('multiBody').replaceAll(
                  '{0}',
                  groups[day]!
                      .map((NovenaEntry n) =>
                          JourneyText.resolve(n.journey.title))
                      .join(', '),
                ),
          payload: groups[day]!.length == 1
              ? groups[day]!.single.journey.payload
              : 'open:journeys/$routeId',
        ),
    ];
  }
}
