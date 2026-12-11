import 'dart:convert';

import 'package:flutter/services.dart';

import 'content_l10n.dart';

/// Traditional devotions (litanies, the Stations of the Cross, novenas)
/// taken from public-domain Catholic prayer books. Not part of the book the
/// app is built on, and always labelled as such. Shown in es/fr/pt/it from
/// [ContentL10n] where translated, otherwise in English as printed.
///
/// Built by tool/devotions/build.py; sources are logged in
/// /workspace/aso/devotions-sources.md.
/// 1.2.4: [saint] pages hold a short life in our own words and prayers
/// with their origin marked.
enum DevotionKind { litany, stations, novena, saint }

class DevotionSection {
  const DevotionSection(this.heading, this.paragraphs);
  final String heading;
  final List<String> paragraphs;
}

class Devotion {
  const Devotion({
    required this.id,
    required this.kind,
    required this.title,
    required this.book,
    required this.year,
    required this.url,
    required this.note,
    required this.excerpt,
    required this.sections,
    this.omitted,
    this.translated = false,
  });

  /// True when this copy is a translation of the English source.
  final bool translated;

  final String id;
  final DevotionKind kind;
  final String title;
  final String book;
  final int year;
  final String url;
  final String note;
  final bool excerpt;
  final String? omitted;
  final List<DevotionSection> sections;

  /// This devotion in the app language; English as printed when there is no
  /// translation or its shape does not match the source.
  Devotion shown() {
    final Map<String, dynamic>? t = ContentL10n.devotion(id);
    if (t == null) return this;
    final List<dynamic> ts = (t['sections'] as List<dynamic>?) ?? <dynamic>[];
    if (ts.length != sections.length) return this;
    return Devotion(
      id: id,
      kind: kind,
      title: (t['title'] as String?) ?? title,
      book: book,
      year: year,
      url: url,
      note: (t['note'] as String?) ?? note,
      excerpt: excerpt,
      omitted: (t['omitted'] as String?) ?? omitted,
      translated: true,
      sections: <DevotionSection>[
        for (int i = 0; i < sections.length; i++)
          DevotionSection(
            ((ts[i] as Map<String, dynamic>)['heading'] as String?) ??
                sections[i].heading,
            ts[i].containsKey('paragraphs')
                ? <String>[
                    for (final dynamic p
                        in ts[i]['paragraphs'] as List<dynamic>)
                      '$p',
                  ]
                : sections[i].paragraphs,
          ),
      ],
    );
  }

  factory Devotion.fromJson(Map<String, dynamic> j) {
    final Map<String, dynamic> src = j['source'] as Map<String, dynamic>;
    return Devotion(
      id: j['id'] as String,
      kind: DevotionKind.values.byName(j['kind'] as String),
      title: j['title'] as String,
      book: src['book'] as String,
      year: src['year'] as int,
      url: src['url'] as String,
      note: (j['note'] as String?) ?? '',
      excerpt: (j['excerpt'] as bool?) ?? false,
      omitted: j['omitted'] as String?,
      sections: <DevotionSection>[
        for (final dynamic s in j['sections'] as List<dynamic>)
          DevotionSection(
            (s as Map<String, dynamic>)['heading'] as String,
            <String>[
              for (final dynamic p in s['paragraphs'] as List<dynamic>) '$p',
            ],
          ),
      ],
    );
  }
}

class Devotions {
  const Devotions._();

  static const String assetPath = 'assets/data/devotions.json';

  /// Part of Prayer Life Complete: Tom's free tier is the Essential prayers,
  /// the prayer of the day and one intention, plus the approved 1.2.0 free
  /// features (Rosary, daily prayer, Today in the Church, reminders).
  static const bool requiresComplete = true;

  static List<Devotion> _all = <Devotion>[];
  static List<Devotion> get all => <Devotion>[
    for (final Devotion d in _all) d.shown(),
  ];

  /// True when every devotion is shown in the app language.
  static bool get allTranslated => all.every((Devotion d) => d.translated);

  static Future<void> load() async {
    try {
      install(await rootBundle.loadString(assetPath));
    } catch (_) {
      _all = <Devotion>[];
    }
  }

  static void install(String raw) {
    final Map<String, dynamic> d = jsonDecode(raw) as Map<String, dynamic>;
    _all = <Devotion>[
      for (final dynamic e in d['devotions'] as List<dynamic>)
        Devotion.fromJson(e as Map<String, dynamic>),
    ];
  }

  static List<Devotion> ofKind(DevotionKind k) =>
      all.where((Devotion d) => d.kind == k).toList();

  static Devotion? byId(String id) {
    for (final Devotion d in _all) {
      if (d.id == id) return d.shown();
    }
    return null;
  }
}
