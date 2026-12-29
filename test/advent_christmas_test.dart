import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/data/advent_christmas.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/liturgical_calendar.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/screens/advent_christmas_screen.dart';
import 'package:catholic_prayer/screens/pray_tab_screen.dart';

void main() {
  late List<Section> library;

  setUpAll(() {
    final String raw = File('assets/data/book_prayers.json').readAsStringSync();
    library = BookCorpus.parse(raw);
    PrayerRepository.install(library);
  });

  tearDownAll(PrayerRepository.resetInstalled);

  group('LiturgicalCalendar Advent 2026', () {
    test('First Sunday of Advent 2026 is 29 November', () {
      expect(LiturgicalCalendar.adventFor(2026), DateTime(2026, 11, 29));
    });

    test('season window for the Advent and Christmas card', () {
      expect(AdventChristmas.isInSeason(DateTime(2026, 11, 16)), isFalse);
      expect(AdventChristmas.isInSeason(DateTime(2026, 11, 28)), isFalse);
      expect(AdventChristmas.isInSeason(DateTime(2026, 11, 29)), isTrue);
      expect(AdventChristmas.isInSeason(DateTime(2026, 12, 13)), isTrue);
      expect(AdventChristmas.isInSeason(DateTime(2026, 12, 24)), isTrue);
      expect(AdventChristmas.isInSeason(DateTime(2026, 12, 25)), isTrue);
      expect(AdventChristmas.isInSeason(DateTime(2027, 1, 6)), isTrue);
      expect(AdventChristmas.isInSeason(DateTime(2027, 1, 7)), isFalse);
    });
  });

  group('AdventChristmas collection', () {
    test('uses only the book Advent and Christmas units', () {
      final Section? section = AdventChristmas.section(library);
      expect(section, isNotNull);
      expect(section!.name, AppStrings.adventChristmasTitle);
      expect(section.needs, hasLength(2));
      expect(section.needs[0].name, 'Prayer for Advent');
      expect(section.needs[1].name, 'Prayer for Christmas');
      expect(
        section.needs.expand((Need n) => n.prayers).map((Prayer p) => p.bookId),
        AdventChristmas.bookIds,
      );
      expect(section.prayersInNeeds, 6);
    });

    test('does not invent prayer wording', () {
      final Map<String, Prayer> original = <String, Prayer>{};
      for (final Section section in library) {
        for (final Need need in section.needs) {
          for (final Prayer prayer in need.prayers) {
            final String? id = prayer.bookId;
            if (id != null) original[id] = prayer;
          }
        }
      }
      final Section curated = AdventChristmas.section(library)!;
      for (final Prayer prayer in curated.needs.expand((Need n) => n.prayers)) {
        final Prayer source = original[prayer.bookId]!;
        expect(prayer.title, source.title);
        expect(prayer.paragraphs, source.paragraphs);
        expect(prayer.aboutText, source.aboutText);
      }
    });
  });

  group('deep link parsing', () {
    test('accepts the custom scheme and a future universal link', () {
      expect(
        AdventChristmas.matchesUri(Uri.parse('catholicprayerlife://advent')),
        isTrue,
      );
      expect(
        AdventChristmas.matchesUri(Uri.parse('catholicprayerlife:///advent')),
        isTrue,
      );
      expect(
        AdventChristmas.matchesUri(
          Uri.parse('catholicprayerlife://open/advent'),
        ),
        isTrue,
      );
      expect(
        AdventChristmas.matchesUri(
          Uri.parse('https://modernlife.studio/advent'),
        ),
        isTrue,
      );
      expect(
        AdventChristmas.matchesUri(
          Uri.parse('https://www.modernlife.studio/advent?src=event'),
        ),
        isTrue,
      );
      expect(AdventChristmas.matchesRoute('/advent'), isTrue);
      expect(AdventChristmas.matchesRoute('advent'), isTrue);
      expect(
        AdventChristmas.matchesRoute('catholicprayerlife://advent'),
        isTrue,
      );
    });

    test('rejects unrelated URLs', () {
      expect(
        AdventChristmas.matchesUri(Uri.parse('catholicprayerlife://today')),
        isFalse,
      );
      expect(
        AdventChristmas.matchesUri(
          Uri.parse('https://modernlife.studio/privacy-policy'),
        ),
        isFalse,
      );
      expect(AdventChristmas.matchesRoute('/'), isFalse);
      expect(AdventChristmas.matchesRoute('/settings'), isFalse);
    });
  });

  testWidgets('the Advent section lists both book groupings', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AdventChristmasScreen(section: AdventChristmas.section(library)!),
      ),
    );
    expect(find.text('Advent & Christmas'), findsOneWidget);
    expect(find.text('Prayer for Advent'), findsOneWidget);
    expect(find.text('Prayer for Christmas'), findsOneWidget);
    expect(
      find.text('Collect for the First Sunday of Advent (Roman Missal)'),
      findsNothing,
    );
    // Titles appear after opening a grouping; the list shows need names.
    expect(find.text('2 needs · 6 prayers'), findsOneWidget);
  });

  testWidgets('Pray shows the seasonal card only in season', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: PrayScreen(now: DateTime(2026, 11, 16))),
    );
    await tester.pump();
    expect(find.text('Advent & Christmas'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(home: PrayScreen(now: DateTime(2026, 11, 29))),
    );
    await tester.pump();
    expect(find.text('Advent & Christmas'), findsOneWidget);
    expect(
      find.text('Prayer for Advent · Prayer for Christmas'),
      findsOneWidget,
    );
  });

  test('prayer counter does not repeat Prayer for', () {
    expect(
      AppStrings.prayerCounter('Prayer for Advent', 1, 3),
      'Prayer for Advent · 1 of 3',
    );
    expect(
      AppStrings.prayerCounter('Anxiety', 1, 2),
      'Prayer for Anxiety · 1 of 2',
    );
  });
}
