import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/app_strings_l10n.dart';
import 'package:catholic_prayer/core/strings_v12.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/watch_sync.dart';
import 'package:catholic_prayer/models/intention.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/section.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Section> library;
  late Map<String, dynamic> book;
  late Map<String, dynamic> l10n;

  setUpAll(() {
    final String raw = File('assets/data/book_prayers.json').readAsStringSync();
    library = BookCorpus.parse(raw);
    book = <String, dynamic>{
      for (final dynamic p in (jsonDecode(raw) as Map<String, dynamic>)['prayers'] as List<dynamic>)
        (p as Map<String, dynamic>)['id'] as String: p,
    };
    PrayerRepository.install(library);
    final String l = File('assets/data/prayers_l10n.json').readAsStringSync();
    l10n = jsonDecode(l) as Map<String, dynamic>;
    PrayerL10n.install(l);
  });

  tearDownAll(() {
    PrayerRepository.resetInstalled();
    UiCopy.debugSystemCode = null;
  });

  Prayer byId(String id) {
    for (final Section s in library) {
      for (final n in s.needs) {
        for (final Prayer p in n.prayers) {
          if (p.bookId == id) return p;
        }
      }
    }
    throw StateError(id);
  }

  group('1.2.0 machine translations of the book', () {
    const Set<String> neverTranslated = <String>{
      'cpl-0015', // Nicene Creed (ICEL) – Tom: keep in English
      'cpl-0017', // Act of Contrition (ICEL Rite of Penance) – keep in English
      'cpl-0250',
    };

    test('every machine translation keeps the English line count and Amen', () {
      for (final String lang in <String>['es', 'fr', 'pt', 'it']) {
        final Map<String, dynamic> table = l10n[lang] as Map<String, dynamic>;
        int machine = 0;
        table.forEach((String id, dynamic v) {
          final Map<String, dynamic> e = v as Map<String, dynamic>;
          if (e['src'] != 'M') return;
          machine++;
          final String en = (book[id] as Map<String, dynamic>)['text'] as String;
          final String tr = e['text'] as String;
          expect('\n'.allMatches(tr).length, '\n'.allMatches(en).length, reason: '$lang $id lines');
          expect('…'.allMatches(tr).length, '…'.allMatches(en).length, reason: '$lang $id ellipses');
          if (en.trim().endsWith('Amen.')) {
            expect(tr.trim(), anyOf(endsWith('Amen.'), endsWith('Amén.'), endsWith('Amém.')),
                reason: '$lang $id Amen');
          }
          expect((e['title'] as String).trim(), isNotEmpty, reason: '$lang $id title');
        });
        expect(machine, greaterThan(0), reason: lang);
      }
    });

    test('the Creed, the ICEL Acts of Contrition and copyrighted texts are never translated', () {
      final List<dynamic> dnt = jsonDecode(
        File('test/fixtures/do_not_translate.json').readAsStringSync(),
      ) as List<dynamic>;
      for (final String lang in <String>['es', 'fr', 'pt', 'it']) {
        final Map<String, dynamic> table = l10n[lang] as Map<String, dynamic>;
        for (final String id in <String>{...neverTranslated, ...dnt.cast<String>()}) {
          expect(table.containsKey(id), isFalse, reason: '$lang $id');
        }
      }
    });

    test('machine-translated prayers are not labelled as such', () {
      UiCopy.debugSystemCode = 'es';
      final Prayer p = byId('cpl-0626');
      expect(PrayerL10n.isTranslated(p), isTrue);
      expect(PrayerL10n.isMachine(p), isTrue);
      expect(PrayerL10n.sourceLine(p), isNull);
      final Section loss = library.firstWhere((Section s) => s.name.contains('LOSS'));
      final String lossSub = PrayerL10n.sectionSubtitle(loss, essential: false);
      expect(lossSub.toLowerCase(), isNot(contains('automátic')));
      // AM-18b: every LOSS prayer is translated now, so the line is fully Spanish.
      expect(lossSub, 'Del libro.');
      final Section partly = library.firstWhere((Section s) => s.needs
          .expand((Need n) => n.prayers)
          .any((Prayer q) => !PrayerL10n.isTranslated(q)));
      final String partlySub = PrayerL10n.sectionSubtitle(partly, essential: false);
      expect(partlySub.toLowerCase(), isNot(contains('automátic')));
      expect(partlySub, contains('inglés'));
      final Section work = library.firstWhere((Section s) => s.name.contains('WORK'));
      expect(
        PrayerL10n.sectionSubtitle(work, essential: false).toLowerCase(),
        isNot(contains('automátic')),
      );
      UiCopy.debugSystemCode = 'en';
      expect(PrayerL10n.isTranslated(p), isFalse);
      UiCopy.debugSystemCode = null;
    });

    test('no user-facing string mentions machine translation', () {
      final RegExp banned = RegExp(
        r'machine[- ]translat|traducci[oó]n autom[aá]tica|traducidas autom[aá]ticamente|'
        r'traduction automatique|traduites automatiquement|'
        r'tradu[cç][aã]o autom[aá]tica|traduzidas automaticamente|'
        r'traduzione automatica|tradotte automaticamente',
        caseSensitive: false,
      );
      void check(String label, String value) {
        expect(banned.hasMatch(value), isFalse, reason: '$label: $value');
      }

      for (final String code in <String>['en', 'es', 'fr', 'pt', 'it']) {
        v12Strings[code]!.forEach((String k, String v) => check('v12 $code.$k', v));
        (appStringsL10n[code] ?? <String, String>{}).forEach((String k, String v) => check('app $code.$k', v));
        UiCopy.debugSystemCode = code;
        check('sourcesBody $code', AppStrings.sourcesBody.join('\n'));
      }
      UiCopy.debugSystemCode = null;
      check('widget texts', File('ios/PrayerLifeWidget/WidgetTexts.swift').readAsStringSync());
    });
  });

  group('Apple Watch payload', () {
    test('a week of prayers, open intentions only, all four mystery sets, labels', () {
      UiCopy.debugSystemCode = 'en';
      final DateTime now = DateTime(2026, 11, 29, 9);
      final Map<String, Object?> p = WatchSync.payload(
        now: now,
        intentions: <Intention>[
          Intention(name: 'Mum', date: DateTime(2026, 12, 3)),
          Intention(name: 'Answered one', answeredAt: DateTime(2026, 11, 1)),
        ],
        complete: false,
      );
      final List<dynamic> days = p['prayers']! as List<dynamic>;
      expect(days.length, WatchSync.daysAhead);
      expect((days.first as Map<String, Object?>)['date'], '2026-11-29');
      expect(
        (days.first as Map<String, Object?>)['title'],
        PrayerRepository.prayerForDay(now)!.title,
      );
      final List<dynamic> intentions = p['intentions']! as List<dynamic>;
      expect(intentions.length, 1);
      expect((intentions.first as Map<String, Object?>)['date'], '2026-12-03');
      final Map<String, Object?> sets = p['rosary']! as Map<String, Object?>;
      expect(sets.keys.toSet(), <String>{'joyful', 'luminous', 'sorrowful', 'glorious'});
      final List<dynamic> steps = (sets['joyful']! as Map<String, Object?>)['steps']! as List<dynamic>;
      final int hails = steps.where((dynamic s) => (s as Map<String, Object?>)['bead'] != null).length;
      expect(hails, 50);
      final Map<String, String> byDay = p['rosaryByWeekday']! as Map<String, String>;
      expect(byDay['1'], 'joyful');
      expect(byDay['4'], 'luminous');
      expect(byDay['7'], 'glorious');
      expect((p['labels']! as Map<String, String>)['watchRosary'], 'Rosary');
      // Property-list safe: no nulls anywhere (WatchConnectivity rejects them).
      void noNulls(Object? v) {
        expect(v, isNotNull);
        if (v is Map) v.values.forEach(noNulls);
        if (v is List) v.forEach(noNulls);
      }
      noNulls(p);
      // Comfortably under the application-context size limit.
      expect(utf8.encode(jsonEncode(p)).length, lessThan(200000));
      UiCopy.debugSystemCode = null;
    });

    test('in Spanish the watch gets Spanish labels and the translated prayer', () {
      UiCopy.debugSystemCode = 'es';
      final Map<String, Object?> p = WatchSync.payload(
        now: DateTime(2026, 11, 29),
        intentions: const <Intention>[],
        complete: true,
      );
      expect((p['labels']! as Map<String, String>)['watchRosary'], 'Rosario');
      expect(p['lang'], 'es');
      UiCopy.debugSystemCode = null;
    });
  });
}
