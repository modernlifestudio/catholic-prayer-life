import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/need.dart';
import '../models/prayer.dart';
import '../models/section.dart';
import 'library_text.dart';

/// Turns the manuscript JSON into the app's section/need/prayer model.
///
/// Wording is the extracted book text. Ellipses are kept. This is not a
/// human collation of all 468 pages.
class BookCorpus {
  const BookCorpus._();

  static const String assetPath = 'assets/data/book_prayers.json';

  static Future<List<Section>> load() async {
    final String raw = await rootBundle.loadString(assetPath);
    return parse(raw);
  }

  static List<Section> parse(String raw) {
    final Map<String, dynamic> decoded =
        jsonDecode(raw) as Map<String, dynamic>;
    final List<dynamic> prayers = decoded['prayers'] as List<dynamic>;
    final List<String> chapterOrder = <String>[];
    final Map<String, List<Map<String, dynamic>>> byChapter =
        <String, List<Map<String, dynamic>>>{};
    for (final dynamic item in prayers) {
      final Map<String, dynamic> row = item as Map<String, dynamic>;
      final String chapter = ((row['chapter'] as String?) ?? '').trim();
      if (chapter.isEmpty) continue;
      byChapter.putIfAbsent(chapter, () {
        chapterOrder.add(chapter);
        return <Map<String, dynamic>>[];
      });
      byChapter[chapter]!.add(row);
    }

    final Set<String> usedNeedNames = <String>{};
    final List<Section> sections = <Section>[];
    for (int i = 0; i < chapterOrder.length; i++) {
      final String chapter = chapterOrder[i];
      final Map<String, List<Prayer>> needs = <String, List<Prayer>>{};
      final List<String> needOrder = <String>[];
      for (final Map<String, dynamic> row in byChapter[chapter]!) {
        final String section = ((row['section'] as String?) ?? chapter).trim();
        final String base = section.isEmpty || section == chapter
            ? chapter
            : section;
        // A heading reused from an EARLIER chapter gets a unique internal
        // key ("Chapter — Heading"); repeats inside one chapter belong to
        // the same need. Display strips the key prefix (ContentL10n.needName).
        String name = base;
        if (!needs.containsKey(base) && usedNeedNames.contains(base)) {
          name = '$chapter — $base';
        }
        if (!needs.containsKey(name)) {
          usedNeedNames.add(name);
          needOrder.add(name);
          needs[name] = <Prayer>[];
        }
        needs[name]!.add(_prayer(row, category: name));
      }
      sections.add(
        Section(
          numeral: '${i + 1}',
          name: chapter,
          subtitle: 'From the book.',
          needs: <Need>[
            for (final String name in needOrder)
              Need(
                name: name,
                description: needs[name]!.length == 1
                    ? '1 prayer from the book'
                    : '${needs[name]!.length} prayers from the book',
                prayers: needs[name]!,
              ),
          ],
        ),
      );
    }
    return sections;
  }

  static Prayer _prayer(Map<String, dynamic> row, {required String category}) {
    final String title = ((row['title'] as String?) ?? 'Untitled prayer')
        .trim();
    final String text = LibraryText.stripLeadingTitleHeading(
      ((row['text'] as String?) ?? '').trim(),
      title,
    );
    final List<String> paragraphs = text
        .split(RegExp(r'\n\s*\n'))
        .map((String p) => p.trim())
        .where((String p) => p.isNotEmpty)
        .toList();
    final String about = ((row['about'] as String?) ?? '').trim();
    final String? rubric = (row['rubric'] as String?)?.trim();
    final String aboutText = <String>[
      if (rubric != null && rubric.isNotEmpty) rubric,
      if (about.isNotEmpty) about,
    ].join('\n\n');
    final Map<String, dynamic>? replacement =
        row['replacement'] as Map<String, dynamic>?;
    final String? kind = replacement?['kind'] as String?;
    final String? replacedSource = (kind == 'OURS' || kind == 'PD')
        ? replacement!['source'] as String?
        : null;
    return Prayer(
      title: title,
      attribution:
          replacedSource ?? 'Catholic Prayers: A Prayer for Every Need',
      replacedSource: replacedSource,
      paragraphs: paragraphs.isEmpty ? <String>[text] : paragraphs,
      aboutText: aboutText,
      category: category,
      contentLanguage: (row['content_language'] as String?) ?? 'en',
      excerpt: row['excerpt_in_book'] as bool? ?? false,
      bookId: row['id'] as String?,
    );
  }
}
