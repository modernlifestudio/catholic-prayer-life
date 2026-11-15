import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/library_text.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/section.dart';

void main() {
  group('LibraryText.stripLeadingTitleHeading', () {
    test('drops a book heading that restates the title, including a leading The', () {
      const String extracted =
          'The Our Father\nOur Father, who art in heaven, hallowed be Thy name;\nThy kingdom come;';
      final String cleaned = LibraryText.stripLeadingTitleHeading(
        extracted,
        'Our Father',
      );
      expect(cleaned.startsWith('The Our Father'), isFalse);
      expect(
        cleaned.startsWith('Our Father, who art in heaven'),
        isTrue,
      );
    });

    test('drops an exact first-line title before the prayer', () {
      const String extracted = 'The Memorare\nRemember, O most gracious Virgin Mary,';
      expect(
        LibraryText.stripLeadingTitleHeading(extracted, 'The Memorare'),
        'Remember, O most gracious Virgin Mary,',
      );
    });

    test('keeps a body that merely begins with the title words', () {
      const String body =
          'The Rosary is not a single prayer but a woven meditation on the life of Christ.';
      expect(
        LibraryText.stripLeadingTitleHeading(body, 'The Rosary'),
        body,
      );
    });

    test('keeps a short first line that is prayer text, not a heading', () {
      const String body = 'My God,\nI am sorry for my sins with all my heart.';
      expect(
        LibraryText.stripLeadingTitleHeading(
          body,
          'Act of Contrition (Short Form)',
        ),
        body,
      );
    });

    test('leaves text without a newline unchanged', () {
      const String body =
          'In the name of the Father, and of the Son, and of the Holy Spirit. Amen.';
      expect(
        LibraryText.stripLeadingTitleHeading(body, 'The Sign of the Cross'),
        body,
      );
    });
  });

  group('BookCorpus applies the strip when loading the library', () {
    late Prayer ourFather;

    setUpAll(() {
      final String raw =
          File('assets/data/book_prayers.json').readAsStringSync();
      final List<Section> sections = BookCorpus.parse(raw);
      ourFather = sections
          .expand((Section s) => s.needs)
          .expand((need) => need.prayers)
          .firstWhere((Prayer p) => p.bookId == 'cpl-0007');
    });

    test('Our Father body starts with the prayer, not the heading', () {
      expect(ourFather.title, 'Our Father');
      expect(ourFather.paragraphs, isNotEmpty);
      final String first = ourFather.paragraphs.first;
      expect(first.startsWith('The Our Father'), isFalse);
      expect(first.startsWith('Our Father, who art in heaven'), isTrue);
    });

    test('a drop cap on that opening uses O, not T', () {
      final String first = ourFather.paragraphs.first;
      expect(first.substring(0, 1), 'O');
      expect(first.substring(1).startsWith('ur Father, who art in heaven'), isTrue);
    });
  });
}
