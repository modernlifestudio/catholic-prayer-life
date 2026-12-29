import 'dart:convert';
import 'dart:math';

import '../core/strings_150.dart';
import '../core/strings_160.dart';
import '../core/ui_copy.dart';
import '../models/intention.dart';
import '../models/prayer.dart';
import 'app_storage.dart';
import 'devotions.dart';
import 'examen.dart';
import 'journeys.dart';
import 'learn_prayers.dart';
import 'prayer_l10n.dart';
import 'prayer_repository.dart';
import 'rosary.dart';
import 'spiritual_days.dart';
import '../models/need.dart';

enum CustomStepKind {
  prayer,
  journey,
  devotion,
  examen,
  decade,
  intentions,
  silence,
}

class CustomStep {
  const CustomStep(this.kind, [this.ref = '']);
  final CustomStepKind kind;
  final String ref;

  Map<String, String> toJson() => <String, String>{'k': kind.name, 'r': ref};

  static CustomStep? fromJson(Object? o) {
    if (o is! Map || o['k'] is! String || o['r'] is! String) return null;
    for (final CustomStepKind k in CustomStepKind.values) {
      if (k.name == o['k']) return CustomStep(k, o['r'] as String);
    }
    return null;
  }
}

class CustomRoutine {
  const CustomRoutine({
    required this.id,
    required this.name,
    required this.steps,
    this.created = 0,
    this.minute,
    this.reminder = false,
    this.weekdays = const <int>{1, 2, 3, 4, 5, 6, 7},
  });

  final String id;
  final String name;
  final List<CustomStep> steps;
  final int created;
  final int? minute;
  final bool reminder;
  final Set<int> weekdays;

  String get title => name.trim().isEmpty ? S160.t('routines') : name.trim();

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'created': created,
    'steps': <Object>[for (final CustomStep s in steps) s.toJson()],
    'minute': minute,
    'reminder': reminder && minute != null,
    'days': weekdays.toList()..sort(),
  };

  CustomRoutine copyWith({bool? reminder}) => CustomRoutine(
    id: id,
    name: name,
    steps: steps,
    created: created,
    minute: minute,
    reminder: reminder ?? this.reminder,
    weekdays: weekdays,
  );

  static CustomRoutine? fromJson(Map<String, dynamic> o) {
    final Object? id = o['id'];
    if (id is! String || id.isEmpty) return null;
    final Object? raw = o['steps'];
    final Object? minute = o['minute'];
    final int? m = minute is int && minute >= 0 && minute < 1440
        ? minute
        : null;
    final Object? days = o['days'];
    final Set<int> weekdays = days is List
        ? <int>{
            for (final Object? d in days)
              if (d is int && d >= 1 && d <= 7) d,
          }
        : <int>{1, 2, 3, 4, 5, 6, 7};
    return CustomRoutine(
      id: id,
      name: o['name'] is String ? o['name'] as String : '',
      created: o['created'] is int ? o['created'] as int : 0,
      steps: List<CustomStep>.unmodifiable(<CustomStep>[
        if (raw is List)
          for (final Object? s in raw) ?CustomStep.fromJson(s),
      ]),
      minute: m,
      reminder: o['reminder'] == true && m != null,
      weekdays: weekdays.isEmpty ? <int>{1, 2, 3, 4, 5, 6, 7} : weekdays,
    );
  }
}

class CustomPart {
  const CustomPart({
    required this.title,
    required this.text,
    this.subtitle = '',
    this.journeyId,
    this.journeyDay,
    this.examenEnd = false,
    this.source,
    this.quote = '',
  });

  final String title;
  final String text;
  final String subtitle;
  final String? journeyId;
  final int? journeyDay;
  final bool examenEnd;
  final String? source;
  final String quote;
}

class CustomRoutines {
  const CustomRoutines._();

  static const String storageKey = 'custom_prayer_routines_v1';
  static const String completedKey = 'custom_prayer_routines_completed_v1';
  static const int maxRoutines = 50;
  static const int maxSteps = 50;
  static const int maxName = 60;

  static String newId() {
    final Random r = Random();
    final String time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    return '$time${r.nextInt(1 << 30).toRadixString(36)}';
  }

  static List<CustomRoutine> all() {
    final String? raw =
        AppStorage.rawPref(storageKey) ?? AppStorage.getStr(storageKey);
    if (raw == null) return <CustomRoutine>[];
    try {
      final Object? o = jsonDecode(raw);
      if (o is! List) return <CustomRoutine>[];
      final List<CustomRoutine> out = <CustomRoutine>[
        for (final Object? e in o)
          if (e is Map<String, dynamic>) ?CustomRoutine.fromJson(e),
      ];
      out.sort((CustomRoutine a, CustomRoutine b) {
        final int c = a.created.compareTo(b.created);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
      return out;
    } on FormatException {
      return <CustomRoutine>[];
    }
  }

  static CustomRoutine? byId(String? id) {
    for (final CustomRoutine r in all()) {
      if (r.id == id) return r;
    }
    return null;
  }

  static void _write(List<CustomRoutine> list) => AppStorage.setStr(
    storageKey,
    jsonEncode(<Object>[for (final CustomRoutine r in list) r.toJson()]),
  );

  static bool save(CustomRoutine routine) {
    if (routine.steps.isEmpty || routine.steps.length > maxSteps) return false;
    final List<CustomRoutine> list = all();
    final int i = list.indexWhere((CustomRoutine r) => r.id == routine.id);
    if (i >= 0) {
      list[i] = routine;
    } else {
      if (list.length >= maxRoutines) return false;
      list.add(routine);
    }
    _write(list);
    return true;
  }

  static void delete(String id) {
    _write(<CustomRoutine>[
      for (final CustomRoutine r in all())
        if (r.id != id) r,
    ]);
    final Map<String, String> c = completed();
    if (c.remove(id) != null) {
      AppStorage.setStr(completedKey, jsonEncode(c));
    }
  }

  static Map<String, String> completed() {
    final String? raw = AppStorage.getStr(completedKey);
    if (raw == null) return <String, String>{};
    try {
      final Object? o = jsonDecode(raw);
      if (o is! Map) return <String, String>{};
      return <String, String>{
        for (final MapEntry<dynamic, dynamic> e in o.entries)
          if (e.key is String && e.value is String)
            e.key as String: e.value as String,
      };
    } on FormatException {
      return <String, String>{};
    }
  }

  static void complete(String id, DateTime now) {
    if (byId(id) != null) {
      final Map<String, String> c = completed();
      c[id] = SpiritualDays.dayKey(now);
      AppStorage.setStr(completedKey, jsonEncode(c));
    }
    SpiritualDays.record(now);
  }

  static void remindersOff() {
    final List<CustomRoutine> list = all();
    if (!list.any((CustomRoutine r) => r.reminder)) return;
    _write(<CustomRoutine>[
      for (final CustomRoutine r in list) r.copyWith(reminder: false),
    ]);
  }

  static Prayer? prayer(String ref) {
    final ({Need need, int index})? at = PrayerRepository.locate(ref);
    if (at == null) return null;
    return at.need.prayers[at.index];
  }

  static String title(CustomStep s) {
    switch (s.kind) {
      case CustomStepKind.prayer:
        final Prayer? p = prayer(s.ref);
        return p == null ? S160.t('unavailable') : PrayerL10n.title(p);
      case CustomStepKind.journey:
        final JourneyDefinition? d = Journeys.byId(s.ref);
        return d == null ? S160.t('unavailable') : JourneyText.resolve(d.title);
      case CustomStepKind.devotion:
        return Devotions.byId(s.ref)?.title ?? S160.t('unavailable');
      case CustomStepKind.examen:
        return S150.t('examen');
      case CustomStepKind.decade:
        return S160.t('decade');
      case CustomStepKind.intentions:
        return S160.t('intentions');
      case CustomStepKind.silence:
        return S160.t('silence');
    }
  }

  static CustomPart _missing() =>
      CustomPart(title: S160.t('routines'), text: S160.t('unavailable'));

  static List<CustomPart> parts(
    CustomStep s,
    DateTime now, {
    List<String> intentions = const <String>[],
  }) {
    switch (s.kind) {
      case CustomStepKind.prayer:
        final Prayer? p = prayer(s.ref);
        if (p == null) return <CustomPart>[_missing()];
        final Prayer shown = PrayerL10n.shown(p);
        return <CustomPart>[
          CustomPart(
            title: PrayerL10n.title(p),
            text: LearnPrayers.textOf(p),
            subtitle: UiCopy.code != 'en' && shown.contentLanguage == 'en'
                ? S160.t('inEnglish')
                : '',
          ),
        ];
      case CustomStepKind.journey:
        final JourneyDefinition? d = Journeys.byId(s.ref);
        if (d == null || d.days.isEmpty) return <CustomPart>[_missing()];
        final JourneyProgress? p = Journeys.progress(d.id);
        int index = 0;
        if (p != null) {
          index = p.displayIndex(d, now);
        } else if (d.calendarBased) {
          index = d.calendarIndex(now);
        }
        index = index.clamp(0, d.days.length - 1);
        final JourneyDay? rest = d.restContent(now);
        final JourneyDay day = rest ?? d.days[index];
        final String extra = p == null ? '' : Journeys.intentionPrayer(p);
        return <CustomPart>[
          CustomPart(
            title: JourneyText.resolve(d.title),
            subtitle: rest != null
                ? JourneyText.resolve(rest.title)
                : '${S160.t('day', <Object>[index + 1, d.length])} · ${JourneyText.resolve(day.title)}',
            text: <String>[
              if (day.reflection != null) JourneyText.resolve(day.reflection),
              JourneyText.resolve(day.prayer),
              extra,
            ].where((String t) => t.trim().isNotEmpty).join('\n\n'),
            journeyId: d.id,
            journeyDay: rest == null ? index + 1 : null,
            source: day.source?.url,
          ),
        ];
      case CustomStepKind.devotion:
        final Devotion? d = Devotions.byId(s.ref);
        if (d == null || d.sections.isEmpty) return <CustomPart>[_missing()];
        return <CustomPart>[
          for (final DevotionSection section in d.sections)
            CustomPart(
              title: d.title,
              subtitle: section.heading,
              text: section.paragraphs.join('\n\n'),
            ),
        ];
      case CustomStepKind.examen:
        return <CustomPart>[
          for (int i = 0; i < Examen.sources.length; i++)
            CustomPart(
              title: S150.t('s${i + 1}'),
              subtitle: S150.t('examen'),
              text: S150.t('b${i + 1}'),
              quote: S150.t('q${i + 1}'),
              source: Examen.sources[i].url,
              examenEnd: i == Examen.sources.length - 1,
            ),
        ];
      case CustomStepKind.decade:
        final List<RosaryStep> rosary = Rosary.steps(Rosary.forDay(now));
        final List<RosaryStep> decade = <RosaryStep>[
          for (final RosaryStep r in rosary)
            if (r.decade == 1) r,
        ];
        if (decade.isEmpty) return <CustomPart>[_missing()];
        return <CustomPart>[
          for (final RosaryStep r in decade)
            CustomPart(
              title: r.label,
              subtitle: r.mystery?.name ?? S160.t('decade'),
              text: r.text,
            ),
        ];
      case CustomStepKind.intentions:
        return <CustomPart>[
          CustomPart(
            title: S160.t('intentions'),
            text: intentions.isEmpty
                ? S160.t('noIntentions')
                : intentions.map((String n) => '• $n').join('\n\n'),
          ),
        ];
      case CustomStepKind.silence:
        return <CustomPart>[
          CustomPart(title: S160.t('silence'), text: S160.t('silenceBody')),
        ];
    }
  }

  static List<String> openIntentions(Iterable<Intention> items) => <String>[
    for (final Intention i in items)
      if (!i.answered && i.name.trim().isNotEmpty) i.name,
  ];
}
