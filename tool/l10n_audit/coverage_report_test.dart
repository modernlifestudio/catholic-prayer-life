// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/content_l10n.dart';
import 'package:catholic_prayer/data/devotions.dart';
import 'package:catholic_prayer/data/learn_pages.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/section.dart';

/// Prints the 5-language coverage of the app's content (not run in CI:
/// lives under tool/). Run: flutter test tool/l10n_audit/coverage_report_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('coverage report', () {
    LearnPages.install(File('assets/data/learn_pages.json').readAsStringSync());
    Devotions.install(File('assets/data/devotions.json').readAsStringSync());
    ContentL10n.install(
      File('assets/data/content_l10n.json').readAsStringSync(),
    );
    PrayerL10n.install(
      File('assets/data/prayers_l10n.json').readAsStringSync(),
    );
    final List<Section> sections = BookCorpus.parse(
      File('assets/data/book_prayers.json').readAsStringSync(),
    );
    final Set<String> needNames = <String>{
      for (final Section s in sections)
        for (final Need n in s.needs) n.name,
    };
    final Map<String, Prayer> prayers = <String, Prayer>{
      for (final Section s in sections)
        for (final Need n in s.needs)
          for (final Prayer p in n.prayers) p.bookId ?? p.title: p,
    };
    final Map<String, dynamic> lit =
        jsonDecode(
              File('assets/data/liturgical_calendar.json').readAsStringSync(),
            )
            as Map<String, dynamic>;
    final StringBuffer out = StringBuffer();
    out.writeln(
      'sections=${sections.length} needs=${needNames.length} prayers=${prayers.length} devotions=${Devotions.all.length} learn=${LearnPages.all.length}',
    );
    for (final String lang in <String>['es', 'fr', 'pt', 'it']) {
      UiCopy.debugSystemCode = lang;
      final int ch = sections
          .where((Section s) => PrayerL10n.chapter(s.name) != s.name)
          .length;
      final int nd = needNames
          .where((String n) => ContentL10n.needName(n) != n)
          .length;
      final List<String> ndMiss = needNames
          .where((String n) => ContentL10n.needName(n) == n)
          .toList();
      final int pr = prayers.values.where(PrayerL10n.isTranslated).length;
      final List<String> prMiss = <String>[
        for (final Prayer p in prayers.values)
          if (!PrayerL10n.isTranslated(p))
            '${p.bookId} ${p.title} [${p.contentLanguage}]',
      ];
      final int dv = Devotions.all.where((Devotion d) => d.translated).length;
      final int lp = LearnPages.all
          .where((LearnPage p) => ContentL10n.learn(p.id) != null)
          .length;
      final int litN =
          ((lit['names'] as Map<String, dynamic>)[lang] as List<dynamic>)
              .where((dynamic x) => x != null && '$x'.isNotEmpty)
              .length;
      out.writeln(
        '$lang chapters=$ch/${sections.length} needs=$nd/${needNames.length} prayers=$pr/${prayers.length} devotions=$dv/${Devotions.all.length} learn=$lp/${LearnPages.all.length} liturgical=$litN',
      );
      if (lang == 'es') {
        out.writeln('  needs untranslated: ${ndMiss.take(40).join(" | ")}');
        out.writeln('  prayers untranslated: ${prMiss.join(" | ")}');
      }
    }
    UiCopy.debugSystemCode = null;
    // ignore: avoid_print
    print(out);
  });
}
