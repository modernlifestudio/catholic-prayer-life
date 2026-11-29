import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/s12.dart';
import '../core/ui_copy.dart';
import '../models/need.dart';
import '../models/prayer.dart';
import '../models/section.dart';
import '../v12/extras.dart';
import '../v12/strings.dart';

/// Vernacular forms of the Essential prayers (es, fr, pt, it).
///
/// Only prayers listed in assets/data/prayers_l10n.json are shown in the
/// device language; every other prayer stays in the book's English. The
/// model objects are never changed: identity (favourites, reminders, free
/// tier) always uses the book prayer. [shown] returns a display copy.
class PrayerL10n {
  const PrayerL10n._();

  static const String assetPath = 'assets/data/prayers_l10n.json';

  static Map<String, Map<String, Map<String, String>>> _data =
      <String, Map<String, Map<String, String>>>{};

  static Future<void> load() async {
    try {
      install(await rootBundle.loadString(assetPath));
    } catch (_) {
      // English only if the asset cannot be read.
    }
  }

  static void install(String raw) {
    final Map<String, dynamic> decoded = jsonDecode(raw) as Map<String, dynamic>;
    _data = <String, Map<String, Map<String, String>>>{
      for (final MapEntry<String, dynamic> lang in decoded.entries)
        lang.key: <String, Map<String, String>>{
          for (final MapEntry<String, dynamic> p
              in (lang.value as Map<String, dynamic>).entries)
            p.key: <String, String>{
              for (final MapEntry<String, dynamic> f
                  in (p.value as Map<String, dynamic>).entries)
                f.key: '${f.value}',
            },
        },
    };
  }

  static Map<String, String>? _entry(Prayer prayer) {
    final String? id = prayer.bookId;
    if (id == null) return null;
    final String code = UiCopy.code;
    if (code == 'en') return null;
    return _data[code]?[id];
  }

  static bool isTranslated(Prayer prayer) => _entry(prayer) != null;

  /// The prayer as it should be displayed and read aloud right now.
  static Prayer shown(Prayer prayer) {
    final Map<String, String>? e = _entry(prayer);
    if (e == null) return prayer;
    final String text = e['text'] ?? '';
    final List<String> paragraphs = text
        .split(RegExp(r'\n\s*\n'))
        .map((String p) => p.trim())
        .where((String p) => p.isNotEmpty)
        .toList();
    return Prayer(
      title: e['title'] ?? prayer.title,
      attribution: prayer.attribution,
      paragraphs: paragraphs.isEmpty ? prayer.paragraphs : paragraphs,
      aboutText: prayer.aboutText,
      category: prayer.category,
      contentLanguage: UiCopy.code,
      excerpt: prayer.excerpt,
      bookId: prayer.bookId,
    );
  }

  /// Display title only (lists, search rows, cards).
  static String title(Prayer prayer) => _entry(prayer)?['title'] ?? prayer.title;

  /// The line under a translated prayer's title naming its source.
  static String? sourceLine(Prayer prayer) {
    final Map<String, String>? e = _entry(prayer);
    if (e == null) return null;
    switch (e['src']) {
      case 'B':
        return UiCopy.t('translatedFromBook');
      case 'C':
        return UiCopy.t('translatedCollect');
      case 'M':
        // Internal src remains 'M'; no user-visible machine-translation label.
        return null;
      default:
        return UiCopy.t('traditionalForm');
    }
  }

  /// Chapter names are translated; need and prayer names stay as printed.
  /// Chapter names as shown: the book sets some in capitals and some with a
  /// trailing "Prayers"; shown consistently (1.2.0 typography).
  static String chapter(String english) {
    final String s = UiCopy.tr('ch:$english', english);
    if (s != english) return sentenceCaseTitle(s);
    return Scripture.chapterKey(english);
  }

  /// "N prayers from the book" in the UI language (the book corpus builds
  /// the English line); any other description is shown as written.
  static String needDescription(Need need) {
    if (UiCopy.code == 'en') return need.description;
    final RegExpMatch? m =
        RegExp(r'^(\d+) prayers? from the book$').firstMatch(need.description);
    if (m == null) return need.description;
    final int n = int.parse(m.group(1)!);
    return n == 1
        ? V12.t('onePrayerBook')
        : V12.t('nPrayersBook', <Object>[n]);
  }

  static String sectionSubtitle(Section section, {required bool essential}) {
    if (UiCopy.code == 'en') return section.subtitle;
    if (essential) return UiCopy.t('traditionalForm');
    final List<Prayer> all = <Prayer>[
      for (final Need n in section.needs) ...n.prayers,
    ];
    final int total = all.length;
    final int done = all.where(isTranslated).length;
    if (done == 0) return UiCopy.tr('sectionInEnglish', section.subtitle);
    if (done == total) {
      // Every prayer is translated: the book line in the reader's language.
      return section.subtitle == 'From the book.'
          ? '${UiCopy.tr('fromTheBook', 'From the book')}.'
          : section.subtitle;
    }
    return S12.t('sectionPartly', <Object>[done, total]);
  }

  /// Internal: the prayer's l10n source is 'M'. Not shown to users.
  static bool isMachine(Prayer prayer) => _entry(prayer)?['src'] == 'M';

  /// Every id with a translation, per language (for tests and the log).
  static Map<String, Set<String>> get ids => <String, Set<String>>{
    for (final MapEntry<String, Map<String, Map<String, String>>> e
        in _data.entries)
      e.key: e.value.keys.toSet(),
  };
}
