import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/models/prayer.dart';

/// Tom's decision of 25 Nov 2026: copyrighted printed wording is replaced by
/// public-domain or fresh translations (docs/book-replacement-texts.md).
void main() {
  late List<dynamic> rows;
  late Map<String, Prayer> byId;
  late String library;

  setUpAll(() {
    final String raw = File('assets/data/book_prayers.json').readAsStringSync();
    rows = (jsonDecode(raw) as Map<String, dynamic>)['prayers'] as List<dynamic>;
    byId = <String, Prayer>{
      for (final s in BookCorpus.parse(raw))
        for (final n in s.needs)
          for (final Prayer p in n.prayers) p.bookId!: p,
    };
    library = File('lib/data/prayer_library.dart').readAsStringSync();
  });

  tearDown(() => UiCopy.debugSystemCode = null);

  test('no ICEL, Marian Fathers or modern Bible fingerprints remain in prayer texts', () {
    const List<String> fingerprints = <String>[
      'consubstantial',
      'In choosing to do wrong',
      'run forth to meet',
      'uphold me with a willing spirit',
      'A good wife who can find',
      'quiet and tranquil life',
      'Owe no one anything',
      'Greater love has no man than this',
      'more than watchmen wait for the dawn',
      'Protect us, Lord, as we stay awake',
      'dearly beloved Son',
      'For the sake of His sorrowful',
      'people of good will',
      'according to Your steadfast love',
      'my brothers and sisters, that',
      'God of my right',
      'Grant, we pray',
      'May you live in peace this day, may your home be with God in Zion',
      // KJV / Book of Common Prayer 1662 (Crown rights in the UK)
      'He maketh me to lie down',
      'lettest thou thy servant depart',
      'regarded the lowliness of his handmaiden',
      'the dayspring from on high',
      'We praise thee, O God; we acknowledge thee',
      'Thomas Merton',
      'to have Thee for their theme',
      'they have lifts instead',
      'I wish no more than this, O Lord',
      'The fruit of silence is prayer',
      'trusting You will leave me more destitute',
      'Divine Jailor',
      'dispose of it wholly according to',
      'God will bury you in his arms',
      'Stay with me, Lord, for it is necessary',
      'so that I may never be suspicious or judge by appearances',
      'Thy unprofitable servant, not because of my worth',
      'Keep unstained their anointed hands',
      'for Thy unfaithful and tepid priests',
      'Thy priests whose lives burn out before',
      'we are the millions of believers',
      'possessors of wisdom and heroes of sacrifice',
      'a convincing sign of Your kingdom',
      'for having been pleased, through no merit of mine',
      'is seated at the right hand of God the Father almighty',
      'Holy Mighty One',
      'how good You are, how lovable You are',
      'love You as You have never yet been loved',
      'Detach it from all creatures',
      'open the eyes of my heart, that I may hear Thy word',
      'marvels which Thou didst once work',
      'enthusiasm for the Gospel, zeal for the salvation',
      'relying on the promise made us by Thy',
      'help me to spread Thy fragrance',
      'that we may know the help of her intercession',
      'approach with fear and trembling',
      'made better by his/her chastening',
      'Father, I abandon myself into your hands',
    ];
    for (final dynamic r in rows) {
      final String text = (r as Map<String, dynamic>)['text'] as String;
      for (final String f in fingerprints) {
        expect(text.contains(f), isFalse, reason: '${r['id']} contains "$f"');
      }
    }
    for (final String f in fingerprints) {
      expect(library.contains(f), isFalse, reason: 'library contains "$f"');
    }
  });

  test('replaced prayers name their source and are marked as not printed', () {
    int replaced = 0;
    for (final dynamic r in rows) {
      final Map<String, dynamic> row = r as Map<String, dynamic>;
      final Map<String, dynamic>? rep = row['replacement'] as Map<String, dynamic>?;
      final Prayer p = byId[row['id']]!;
      if (rep != null && (rep['kind'] == 'OURS' || rep['kind'] == 'PD')) {
        replaced++;
        expect(p.replacedSource, isNotEmpty, reason: row['id'] as String);
        expect(p.attribution, p.replacedSource);
        expect(rep['printed_sha256'], isNot(row['text_sha256']), reason: row['id'] as String);
      } else {
        expect(p.replacedSource, isNull, reason: row['id'] as String);
      }
    }
    expect(replaced, greaterThanOrEqualTo(55));
    expect(byId['cpl-0688']!.attribution, contains('Latin'));
    expect(byId['cpl-0015']!.paragraphs.join(), contains('of one substance with the Father'));
    expect(byId['cpl-0017']!.paragraphs.join(), byId['cpl-0016']!.paragraphs.join());
    expect(byId['cpl-0001']!.attribution, 'Catholic Prayers: A Prayer for Every Need');
  });

  test('acknowledgements carry the ELLC credit and are translated around the credits', () {
    expect(AppStrings.acknowledgements.join('\n'), contains('English Language Liturgical Consultation'));
    expect(AppStrings.acknowledgements.join('\n'), contains('Douay-Rheims'));
    UiCopy.debugSystemCode = 'fr';
    expect(AppStrings.acknowledgements.first, contains('domaine public'));
  });
}
