import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// AM-18b (Tom, 29 Nov 2026: "I dont accept poor work or errors"): the PDF
/// extraction left about-notes, life dates, page footers, footnote markers and
/// the next prayer's heading inside some prayer texts, and cut some titles in
/// half. Every one was fixed from the source PDF. This test fails if any of
/// those patterns come back, in English or in any translation.
void main() {
  late List<Map<String, dynamic>> prayers;
  late Map<String, dynamic> l10n;

  setUpAll(() {
    prayers = (jsonDecode(File('assets/data/book_prayers.json').readAsStringSync())
            as Map<String, dynamic>)['prayers']
        .cast<Map<String, dynamic>>() as List<Map<String, dynamic>>;
    l10n = jsonDecode(File('assets/data/prayers_l10n.json').readAsStringSync())
        as Map<String, dynamic>;
  });

  /// Debris that must never appear inside the words of a prayer.
  final Map<String, RegExp> textDebris = <String, RegExp>{
    'about-note heading': RegExp(r'About the Prayer'),
    'page footer': RegExp(r'P\s?a\s?g\s?e\s+\d|\bPage \d+\b'),
    'footnote asterisk': RegExp(r'\*'),
    'source note': RegExp(r'\(Public domain|translation[,.]\s*\d{4}\)'),
    'life dates': RegExp(r'\(\d{3,4}\s*[–-]\s*\d{3,4}\)'),
    'biography': RegExp(r'Doctor of the\s+Church|\bwritten (around|in) AD\b|founder of the Society'),
    'numbered heading of the next prayer': RegExp(
        r'(?<![\w’' "'" r'])\d{1,2}\.\s+(Prayer|Traditional|Litany|Act|Psalm|A |The |Short|Morning|Evening|Night)\b'),
    'title fragment at the start': RegExp(r'^\s*\('),
    'double space': RegExp(r'\S {2,}\S'),
    'odd character': RegExp('[\uFFFD\u00AD\uF0B7\u200B]'),
    'markup or placeholder': RegExp(r'[{}]|<[a-zA-Z/]|\bTODO\b|\bundefined\b|\bnull\b'),
  };

  final Map<String, RegExp> titleDebris = <String, RegExp>{
    'list number': RegExp(r'^\d+\.\s'),
    'cut off': RegExp(r'(\b(by|of|the|and|for|to)|[—–\-:,])$'),
    'asterisk or note': RegExp(r'\*|About the Prayer'),
  };

  /// A line break inside a sentence (a page-layout break from the PDF).
  final RegExp midSentenceBreak = RegExp(r'[a-z]\n[a-z]');
  // Translated verse (Lead, Kindly Light; the Lorica) keeps its line layout.
  const Set<String> verse = <String>{'cpl-0032', 'cpl-0085'};

  List<String> check(String where, String title, String text, {bool english = true}) {
    final List<String> bad = <String>[];
    textDebris.forEach((String name, RegExp re) {
      if (re.hasMatch(text)) bad.add('$where text: $name');
    });
    titleDebris.forEach((String name, RegExp re) {
      if (re.hasMatch(title.trim())) bad.add('$where title "$title": $name');
    });
    if (text.trim().isEmpty) bad.add('$where: empty text');
    return bad;
  }

  test('English prayer texts and titles carry no PDF debris', () {
    final List<String> bad = <String>[];
    for (final Map<String, dynamic> p in prayers) {
      final String id = p['id'] as String;
      final String text = p['text'] as String;
      bad.addAll(check(id, p['title'] as String, text));
      if (midSentenceBreak.hasMatch(text)) bad.add('$id text: line break mid-sentence');
      if (!verse.contains(id) && RegExp(r'\b(of|the|and|to|for|with|by|a|an|from|that|which)\n').hasMatch(text)) {
        bad.add('$id text: line break after "of", "the" or similar');
      }
      for (final String f in <String>['about', 'rubric']) {
        final String s = (p[f] as String?) ?? '';
        if (RegExp(r'About the Prayer:|\*|P\s?a\s?g\s?e\s+\d').hasMatch(s)) bad.add('$id $f: debris');
      }
      final String section = (p['section'] as String?) ?? '';
      if (section.contains('About the Prayer')) bad.add('$id section: debris');
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('translated prayer texts and titles carry no PDF debris', () {
    final List<String> bad = <String>[];
    for (final String lang in <String>['es', 'fr', 'pt', 'it']) {
      final Map<String, dynamic> m = l10n[lang] as Map<String, dynamic>;
      expect(m, isNotEmpty);
      m.forEach((String id, dynamic v) {
        final Map<String, dynamic> e = v as Map<String, dynamic>;
        final String text = e['text'] as String;
        bad.addAll(check('$lang $id', e['title'] as String, text));
        if (!verse.contains(id) && RegExp(r'[a-zà-ÿ]\n[a-zà-ÿ]').hasMatch(text)) {
          bad.add('$lang $id text: line break mid-sentence');
        }
      });
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('the ten prayers that carried debris are clean and translated', () {
    const Map<String, String> titles = <String, String>{
      'cpl-0042': 'Lenten Prayer of St. Ephrem the Syrian',
      'cpl-0045': 'Late Have I Loved Thee (St. Augustine)',
      'cpl-0052': 'Psalm 37 — Wait Patiently for the Lord',
      'cpl-0094': 'Prayer for Right Judgment — St. Thomas Aquinas',
      'cpl-0157': 'Prayer for Full Recovery',
      'cpl-0189': 'Traditional Prayer for Wisdom (from the Book of Wisdom / Sirach tradition)',
      'cpl-0556': 'Prayer for Catechists',
      'cpl-0621': 'Prayer to St. Elizabeth of Hungary',
      'cpl-0629': 'O God, Creator and Redeemer',
      'cpl-0633': 'Prayer for the Most Forsaken Soul (Novena for the Holy Souls)',
    };
    final Map<String, Map<String, dynamic>> byId = <String, Map<String, dynamic>>{
      for (final Map<String, dynamic> p in prayers) p['id'] as String: p,
    };
    titles.forEach((String id, String title) {
      final Map<String, dynamic> p = byId[id]!;
      expect(p['title'], title, reason: id);
      expect((p['text'] as String).trimRight(), endsWith('.'), reason: id);
      for (final String lang in <String>['es', 'fr', 'pt', 'it']) {
        expect((l10n[lang] as Map<String, dynamic>).containsKey(id), isTrue, reason: '$lang $id');
      }
    });
  });

  test('the debris patterns are caught (self-check)', () {
    expect(check('x', 'Prayer for Peace', 'Amen. About the Prayer: written by').isNotEmpty, isTrue);
    expect(check('x', 'Prayer for Peace', 'Amen. 12. Prayer for Hope').isNotEmpty, isTrue);
    expect(check('x', 'Prayer for Peace', 'Amen.*').isNotEmpty, isTrue);
    expect(check('x', 'Prayer for Peace', 'St. Ephrem (306–373) Amen.').isNotEmpty, isTrue);
    expect(check('x', 'Prayer by', 'Amen.').isNotEmpty, isTrue);
    expect(check('x', '3. Prayer for Peace', 'Amen.').isNotEmpty, isTrue);
    expect(check('x', 'Prayer for Peace', 'P a g e 12 Amen.').isNotEmpty, isTrue);
    expect(check('x', 'Prayer for Peace', 'Lord, grant us peace. Amen.'), isEmpty);
    expect(check('x', 'Prayer to St. Pius X', 'Glorious Pope of the Eucharist, St. Pius X, pray for us.'), isEmpty);
  });
}
