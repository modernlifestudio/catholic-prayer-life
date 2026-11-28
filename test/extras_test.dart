import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/v12/hubs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:io';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync()),
    );
  });

  tearDownAll(() {
    UiCopy.debugSystemCode = null;
    PrayerRepository.resetInstalled();
  });

  test('the remember tile is Grief Guidance in all five languages', () {
    const Map<String, String> expected = <String, String>{
      'en': 'Grief Guidance',
      'es': 'Acompañamiento en el duelo',
      'fr': 'Accompagnement du deuil',
      'pt': 'Apoio no luto',
      'it': 'Accompagnamento nel lutto',
    };
    expected.forEach((String code, String title) {
      UiCopy.debugSystemCode = code;
      expect(hubTitle(Hub.remember), title, reason: code);
    });
  });

  test('grief and bereavement searches still find prayers', () {
    const List<String> queries = <String>[
      'grief', 'bereavement', 'death', 'mourning', 'funeral',
      'those who have died', 'duelo', 'luto', 'deuil', 'lutto',
      'difuntos', 'défunts', 'falecidos', 'defunti',
    ];
    for (final String q in queries) {
      expect(PrayerRepository.search(q), isNotEmpty, reason: q);
    }
  });

  test('share text ends with the App Store link', () {
    final String text = AppStrings.shareText('Hail Mary', 'Traditional', 'Hail Mary, full of grace');
    expect(text.endsWith('From Catholic Prayer Life: https://apps.apple.com/app/id6820480958'), isTrue);
    expect(text, startsWith('Hail Mary\nTraditional\n\n'));
  });
}
