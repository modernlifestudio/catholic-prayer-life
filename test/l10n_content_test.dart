import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/legal_l10n.dart';
import 'package:catholic_prayer/core/s12.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/content_l10n.dart';
import 'package:catholic_prayer/data/devotions.dart';
import 'package:catholic_prayer/data/learn_pages.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/screens/devotions_screen.dart';
import 'package:catholic_prayer/screens/learn_screen.dart';
import 'package:catholic_prayer/v12/extras.dart';

/// Build 13: the app's own content is translated into es, fr, pt and it, with
/// English as the fallback. Scripture stays English by design.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const List<String> langs = <String>['es', 'fr', 'pt', 'it'];
  late List<String> needNames;
  late Map<String, LearnPage> englishPages;
  late Map<String, Devotion> englishDevotions;

  setUpAll(() {
    LearnPages.install(File('assets/data/learn_pages.json').readAsStringSync());
    Devotions.install(File('assets/data/devotions.json').readAsStringSync());
    ContentL10n.install(
      File('assets/data/content_l10n.json').readAsStringSync(),
    );
    final List<Section> sections = BookCorpus.parse(
      File('assets/data/book_prayers.json').readAsStringSync(),
    );
    needNames = <String>[
      for (final Section s in sections)
        for (final Need n in s.needs) n.name,
    ];
    UiCopy.debugSystemCode = 'en';
    englishPages = <String, LearnPage>{
      for (final LearnPage p in LearnPages.all) p.id: p,
    };
    englishDevotions = <String, Devotion>{
      for (final Devotion d in Devotions.all) d.id: d,
    };
    UiCopy.debugSystemCode = null;
  });

  tearDown(() => UiCopy.debugSystemCode = null);

  test('English is unchanged and is the fallback', () {
    UiCopy.debugSystemCode = 'en';
    for (final String n in needNames) {
      // Internal keys for headings repeated from an earlier chapter are
      // "CHAPTER — Heading"; only the heading is shown.
      final int k = n.indexOf(' — ');
      expect(ContentL10n.needName(n), k > 0 ? n.substring(k + 3) : n);
    }
    expect(LearnPages.byId('examination')!.isTranslated, isFalse);
    expect(Devotions.allTranslated, isFalse);
    expect(BreathPrayer.all.first.inhale, 'Lord Jesus Christ, Son of God,');
    expect(AppStrings.privacyPageTitle, 'Privacy Policy');
    UiCopy.debugSystemCode = 'de';
    expect(ContentL10n.needName(needNames.first), needNames.first);
    expect(Devotions.allTranslated, isFalse);
  });

  for (final String code in langs) {
    group(code, () {
      setUp(() => UiCopy.debugSystemCode = code);

      test('every chapter topic heading is translated', () {
        // 244 book headings in 16 chapters (AM-20: prayers under one
        // heading are no longer split into "N" and "CHAPTER — N").
        expect(needNames.length, 244);
        final List<String> missing = <String>[
          for (final String n in needNames)
            if (ContentL10n.needName(n) ==
                (n.contains(' — ') ? n.substring(n.indexOf(' — ') + 3) : n))
              n,
        ];
        expect(missing, isEmpty);
      });

      test('all 11 teaching pages are translated, with their own titles', () {
        expect(LearnPages.all.length, 11);
        for (final LearnPage p in LearnPages.all) {
          final LearnPage en = englishPages[p.id]!;
          expect(p.isTranslated, isTrue, reason: p.id);
          expect(p.title, isNot(en.title), reason: p.id);
          expect(p.sections.length, en.sections.length, reason: p.id);
        }
      });

      test('all 9 devotions are translated with the same shape', () {
        expect(Devotions.all.length, 21);
        expect(Devotions.allTranslated, isTrue);
        for (final Devotion d in Devotions.all) {
          final Devotion en = englishDevotions[d.id]!;
          expect(d.translated, isTrue, reason: d.id);
          expect(d.title, isNot(en.title), reason: d.id);
          expect(d.sections.length, en.sections.length, reason: d.id);
          for (int i = 0; i < d.sections.length; i++) {
            expect(
              d.sections[i].paragraphs.length,
              en.sections[i].paragraphs.length,
              reason: '${d.id} §$i',
            );
          }
          expect(d.url, en.url, reason: 'the source link stays');
        }
      });

      test('the breath prayers are in the language', () {
        UiCopy.debugSystemCode = 'en';
        final List<BreathPrayer> en = BreathPrayer.all;
        UiCopy.debugSystemCode = code;
        expect(BreathPrayer.all.length, en.length);
        for (int i = 0; i < en.length; i++) {
          // "Jesus," is also Portuguese, so compare the whole prayer.
          expect(
            '${BreathPrayer.all[i].inhale} ${BreathPrayer.all[i].exhale}',
            isNot('${en[i].inhale} ${en[i].exhale}'),
          );
          expect(BreathPrayer.all[i].source, isNot(en[i].source));
        }
      });

      test('the privacy policy and contact page are translated', () {
        expect(legalL10n[code]!.keys.toSet(), legalL10n['es']!.keys.toSet());
        expect(legalL10n[code]!.length, greaterThanOrEqualTo(50));
        expect(AppStrings.privacyPageTitle, isNot('Privacy Policy'));
        expect(AppStrings.journalRow, isNot('Journal and lists'));
        // The policy mentions the App Store version check, as the English does.
        expect(legalL10n[code]!['thirdPartyText'], contains('App Store'));
      });

      testWidgets('a devotion says it is in the language, not English only', (
        WidgetTester tester,
      ) async {
        Entitlement.instance.debugSet(complete: true);
        addTearDown(Entitlement.instance.debugReset);
        await tester.pumpWidget(
          MaterialApp(
            home: DevotionDetailScreen(
              devotion: Devotions.byId('pd-litany-loreto')!,
            ),
          ),
        );
        expect(find.byKey(const Key('devotion-language')), findsOneWidget);
        await tester.pumpWidget(const MaterialApp(home: DevotionsScreen()));
        expect(find.byKey(const Key('devotions-english-only')), findsNothing);
        await tester.pumpWidget(
          MaterialApp(
            home: LearnPageScreen(page: LearnPages.byId('examination')!),
          ),
        );
        expect(find.text(S12.t('shownInEnglishShort')), findsNothing);
        expect(find.text(LearnPages.byId('examination')!.title), findsWidgets);
      });
    });
  }

  test('no text calls itself machine translated', () {
    final RegExp label = RegExp(
      r'machine.?translat|translated automatically|traducci[oó]n autom[aá]tica|'
      r'traduction automatique|tradu[cç][aã]o autom[aá]tica|traduzione automatica',
      caseSensitive: false,
    );
    expect(
      label.hasMatch(File('assets/data/content_l10n.json').readAsStringSync()),
      isFalse,
    );
    expect(label.hasMatch(jsonEncode(legalL10n)), isFalse);
    for (final File f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      // Code comments may say that no such label is shown; shown text may not.
      final String code = f
          .readAsLinesSync()
          .where((String l) => !l.trimLeft().startsWith('//'))
          .join('\n');
      expect(label.hasMatch(code), isFalse, reason: f.path);
    }
  });

  test(
    'the widget gallery name and description exist in all five languages',
    () {
      final String swift = File(
        'ios/PrayerLifeWidget/WidgetTexts.swift',
      ).readAsStringSync();
      final String widget = File(
        'ios/PrayerLifeWidget/PrayerLifeWidget.swift',
      ).readAsStringSync();
      for (final String code in <String>['en', ...langs]) {
        expect(
          RegExp(
            '"$code": \\(name: "[^"]+", description: "[^"]+"\\)',
          ).hasMatch(swift),
          isTrue,
          reason: code,
        );
      }
      expect(
        widget,
        contains('.configurationDisplayName(OfferingWidget.gallery.name)'),
      );
      expect(
        widget,
        contains('.description(OfferingWidget.gallery.description)'),
      );
    },
  );
}
