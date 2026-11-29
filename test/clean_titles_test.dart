import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/content_l10n.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/section.dart';

/// No shown prayer or need title may carry a chapter heading prefix such as
/// "HEALING PRAYERS — Prayer for Physical Healing", in any language.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Section> library;

  setUpAll(() {
    library = BookCorpus.parse(
      File('assets/data/book_prayers.json').readAsStringSync(),
    );
    PrayerL10n.install(
      File('assets/data/prayers_l10n.json').readAsStringSync(),
    );
    ContentL10n.install(
      File('assets/data/content_l10n.json').readAsStringSync(),
    );
  });

  tearDown(() => UiCopy.debugSystemCode = null);

  test('one need per book heading inside a chapter (no 1 + N split)', () {
    for (final Section s in library) {
      final Set<String> shown = <String>{};
      for (final Need n in s.needs) {
        UiCopy.debugSystemCode = 'en';
        expect(
          shown.add(ContentL10n.needName(n.name)),
          isTrue,
          reason: '${s.name}: ${n.name} appears twice',
        );
      }
    }
  });

  for (final String code in <String>['en', 'es', 'fr', 'pt', 'it']) {
    test('$code: no chapter prefix in any need or prayer title', () {
      UiCopy.debugSystemCode = code;
      final List<String> prefixes = <String>[
        for (final Section s in library) ...<String>[
          s.name,
          PrayerL10n.chapter(s.name),
        ],
      ];
      final List<String> bad = <String>[];
      void check(String label, String value) {
        // Need headings never contain the internal key separator; prayer
        // titles may ("Psalm 46 — God is Our Refuge"), so only chapter
        // prefixes are checked for them.
        if (label != 'prayer' && value.contains(' — ')) {
          bad.add('$label: $value');
        }
        for (final String p in prefixes) {
          if (value.toLowerCase().startsWith('${p.toLowerCase()} —') ||
              value.toLowerCase().startsWith('${p.toLowerCase()}:')) {
            bad.add('$label: $value');
          }
        }
      }

      for (final Section s in library) {
        for (final Need n in s.needs) {
          check('need', ContentL10n.needName(n.name));
          for (final Prayer p in n.prayers) {
            check('prayer', PrayerL10n.title(p));
            check('category', ContentL10n.needName(p.category));
          }
        }
      }
      expect(bad, isEmpty);
    });
  }
}
