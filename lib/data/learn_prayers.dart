import 'dart:convert';

import '../core/ui_copy.dart';
import '../models/prayer.dart';
import 'app_storage.dart';
import 'prayer_l10n.dart';
import 'prayer_repository.dart';
import 'rosary.dart';
import 'spiritual_days.dart';

class LearnPrayer {
  const LearnPrayer({
    required this.id,
    required this.title,
    required this.text,
    required this.language,
    this.excerpt = false,
  });

  final String id;
  final String title;
  final String text;
  final String language;
  final bool excerpt;

  bool get inEnglish => UiCopy.code != 'en' && language == 'en';
  String get progressId => '$id@$language';
}

class LearnToken {
  const LearnToken(this.text, {this.word = -1});
  final String text;
  final int word;
}

class LearnProgress {
  const LearnProgress({this.stage = 0, this.mastered = false});
  final int stage;
  final bool mastered;
}

class LearnPrayers {
  const LearnPrayers._();

  static const String progressKey = 'learn_prayers_progress_v1';
  static const String reminderKey = 'learn_prayers_reminder_v1';
  static const String practisedKey = 'learn_prayers_practised_v1';
  static const String freePrayer = 'our-father';
  static const int lastStage = 4;
  static const int defaultMinute = 18 * 60;

  static const Map<String, List<String>> essentials = <String, List<String>>{
    'our-father': <String>['cpl-0007', 'The Our Father'],
    'hail-mary': <String>['cpl-0004', 'The Hail Mary'],
    'glory-be': <String>['cpl-0011', 'The Glory Be'],
    'apostles-creed': <String>['cpl-0014', "The Apostles' Creed"],
    'hail-holy-queen': <String>['cpl-0019', ''],
    'act-of-contrition': <String>['cpl-0016', 'Act of Contrition'],
    'sign-of-the-cross': <String>['cpl-0001', 'The Sign of the Cross'],
    'memorare': <String>['cpl-0005', 'The Memorare'],
    'anima-christi': <String>['cpl-0009', ''],
    'fatima': <String>['cpl-0013', ''],
  };

  static List<Prayer> prayers() {
    final Set<String> seen = <String>{};
    return <Prayer>[
      for (final Prayer p in PrayerRepository.allPrayers)
        if (p.paragraphs.any((String s) => s.trim().isNotEmpty) &&
            seen.add(PrayerRepository.payloadFor(p)))
          p,
    ];
  }

  static String textOf(Prayer p) {
    final Prayer shown = PrayerL10n.shown(p);
    if (p.bookId == 'cpl-0019') {
      final ({String text, bool inEnglish})? s = Rosary.salve();
      if (s != null) return s.text;
    }
    final List<String> paragraphs = p.bookId == 'cpl-0007'
        ? shown.paragraphs
              .where(
                (String s) =>
                    s.trim() != p.title.trim() && s.trim() != 'The Our Father',
              )
              .toList()
        : shown.paragraphs;
    return paragraphs.join('\n\n').trim();
  }

  static List<LearnPrayer> all() {
    final List<Prayer> library = prayers();
    final Map<String, Prayer> byPayload = <String, Prayer>{
      for (final Prayer p in library) PrayerRepository.payloadFor(p): p,
    };
    final Set<String> used = <String>{};
    final List<LearnPrayer> out = <LearnPrayer>[];

    void add(String id, Prayer p) {
      used.add(PrayerRepository.payloadFor(p));
      final Prayer shown = PrayerL10n.shown(p);
      final String text = textOf(p);
      if (text.isEmpty) return;
      out.add(
        LearnPrayer(
          id: id,
          title: PrayerL10n.title(p),
          text: text,
          language: shown.contentLanguage,
          excerpt: p.excerpt,
        ),
      );
    }

    final bool book = library.any((Prayer p) => p.bookId != null);
    essentials.forEach((String id, List<String> names) {
      final Prayer? p = book
          ? byPayload[PrayerRepository.bookPayloadPrefix + names[0]]
          : byPayload[PrayerRepository.originalPayloadPrefix + names[1]];
      if (p != null) add(id, p);
    });
    for (final Prayer p in library) {
      final String payload = PrayerRepository.payloadFor(p);
      if (used.contains(payload)) continue;
      if (p.bookId == 'cpl-0006' &&
          used.contains('${PrayerRepository.bookPayloadPrefix}cpl-0019')) {
        continue;
      }
      add(payload, p);
    }
    return out;
  }

  static LearnPrayer? byId(String id) {
    for (final LearnPrayer p in all()) {
      if (p.id == id) return p;
    }
    return null;
  }

  static bool allowed(String id, {required bool complete}) =>
      complete || id == freePrayer;

  static final RegExp _word = RegExp(
    r"\p{L}[\p{L}\p{M}\p{N}]*(?:['’\-][\p{L}\p{M}\p{N}]+)*|\p{N}+",
    unicode: true,
  );

  static List<LearnToken> tokens(String text) {
    final List<LearnToken> out = <LearnToken>[];
    int end = 0;
    int n = 0;
    for (final RegExpMatch m in _word.allMatches(text)) {
      if (m.start > end) out.add(LearnToken(text.substring(end, m.start)));
      out.add(LearnToken(m.group(0)!, word: n++));
      end = m.end;
    }
    if (end < text.length) out.add(LearnToken(text.substring(end)));
    return out;
  }

  static bool hidden(int word, int stage) {
    switch (stage) {
      case <= 0:
        return false;
      case 1:
        return word % 4 == 3;
      case 2:
        return word.isOdd;
      case 3:
        return word % 4 != 0;
      default:
        return true;
    }
  }

  static String initial(String token) {
    final RegExpMatch? m = RegExp(
      r'[\p{L}\p{N}][\p{M}]*',
      unicode: true,
    ).firstMatch(token);
    return m?.group(0) ?? token;
  }

  static Map<String, String> rawProgress() {
    final String? raw = AppStorage.getStr(progressKey);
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

  static LearnProgress progress(String progressId) {
    final List<String> p = (rawProgress()[progressId] ?? '').split('|');
    final int stage = int.tryParse(p.first) ?? 0;
    return LearnProgress(
      stage: stage.clamp(0, lastStage),
      mastered: p.length > 1 && p[1] == '1',
    );
  }

  static bool started(String progressId) =>
      rawProgress().containsKey(progressId);

  static void save(String progressId, int stage, {bool? mastered}) {
    final Map<String, String> all = rawProgress();
    final bool done = mastered ?? progress(progressId).mastered;
    all[progressId] = '${stage.clamp(0, lastStage)}|${done ? 1 : 0}';
    AppStorage.setStr(progressKey, jsonEncode(all));
  }

  static List<String> get _reminder =>
      (AppStorage.getStr(reminderKey) ?? '').split('|');
  static bool get reminderOn => _reminder.first == '1';
  static int get reminderMinute {
    final List<String> p = _reminder;
    final int? m = p.length == 2 ? int.tryParse(p[1]) : null;
    return m != null && m >= 0 && m < 1440 ? m : defaultMinute;
  }

  static void setReminder(bool on, {int? minute}) {
    final int m = minute ?? reminderMinute;
    if (m < 0 || m >= 1440) return;
    AppStorage.setStr(reminderKey, '${on ? 1 : 0}|$m');
  }

  static String? get practisedDay => AppStorage.getStr(practisedKey);

  static void practised(DateTime now) {
    SpiritualDays.record(now);
    if (practisedDay != SpiritualDays.dayKey(now)) {
      AppStorage.setStr(practisedKey, SpiritualDays.dayKey(now));
    }
  }
}
