import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/strings_130.dart';
import 'package:catholic_prayer/screens/pray_tab_screen.dart';
import 'package:catholic_prayer/core/strings_124.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/content_l10n.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/devotions.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/main.dart';
import 'package:catholic_prayer/screens/church_calendar_screen.dart';
import 'package:catholic_prayer/screens/devotions_screen.dart';
import 'package:catholic_prayer/screens/find_screen.dart';
import 'package:catholic_prayer/screens/prayer_detail_screen.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:catholic_prayer/screens/today_screen.dart';
import 'package:catholic_prayer/v12/extras.dart';
import 'package:catholic_prayer/v12/hubs.dart';

const List<String> _langs = <String>['en', 'es', 'fr', 'pt', 'it'];
const List<String> _newIds = <String>[
  'pd-novena-st-joseph',
  'saint-nicholas',
  'saint-carlo-acutis',
];

Future<void> _pushLink(WidgetTester tester, String location) async {
  final ByteData message = const JSONMethodCodec().encodeMethodCall(
    MethodCall('pushRouteInformation', <String, Object?>{
      'location': location,
      'state': null,
    }),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    message,
    (_) {},
  );
  await tester.pumpAndSettle();
}

Future<void> _tall(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 6000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

/// 1.2.4: widget deep links, Today's "More" link and tappable date, the
/// St Joseph novena, the first saints, and the iCloud backup note.
void main() {
  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
    Devotions.install(File('assets/data/devotions.json').readAsStringSync());
    ContentL10n.install(
      File('assets/data/content_l10n.json').readAsStringSync(),
    );
  });
  tearDownAll(PrayerRepository.resetInstalled);
  setUp(AppStorage.debugClearMemory);
  tearDown(() => UiCopy.debugSystemCode = null);

  group('strings', () {
    test('every 1.2.4 string exists, non-empty, in all 5 languages', () {
      final Set<String> en = strings124['en']!.keys.toSet();
      for (final String l in _langs) {
        expect(strings124[l]!.keys.toSet(), en, reason: l);
        for (final String v in strings124[l]!.values) {
          expect(v.trim(), isNotEmpty, reason: l);
        }
      }
      expect(S124.languageNames.keys.toList(), _langs);
    });

    test('no AI mention, streaks or urgency in new copy and content', () {
      final String all = <String>[
        for (final Map<String, String> m in strings124.values) ...m.values,
        File('assets/data/devotions.json').readAsStringSync(),
        File('tool/devotions/additions_124.py').readAsStringSync(),
      ].join(' ').toLowerCase();
      for (final String w in <String>[
        'artificial intelligence',
        'intelligenza artificiale',
        'inteligencia artificial',
        'generated',
        'streak',
        'hurry',
        'chatgpt',
      ]) {
        expect(RegExp('\\b${w.trim()}\\b').hasMatch(all), isFalse, reason: w);
      }
    });
  });

  group('widget deep links', () {
    test('catholicprayerlife://prayer/<id> parses; bad ids do not', () {
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://prayer/cpl-0077')),
        const DeepLink(LinkKind.prayer, 'cpl-0077'),
      );
      expect(
        DeepLinks.parseRoute('/prayer/cpl-0132'),
        const DeepLink(LinkKind.prayer, 'cpl-0132'),
      );
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://prayer')),
        isNull,
      );
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://prayer/x')),
        isNull,
      );
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://prayer/cpl-77')),
        isNull,
      );
      expect(DeepLinks.prayerPayload('cpl-0077'), 'cpl:book:cpl-0077');
    });

    test(
      'every prayer the iOS widget shows has its own link that resolves',
      () {
        final String swift = File(
          'ios/PrayerLifeWidget/WidgetTexts.swift',
        ).readAsStringSync();
        final Set<String> ids = RegExp(
          r'id: "(cpl-\d{4})"',
        ).allMatches(swift).map((RegExpMatch m) => m.group(1)!).toSet();
        expect(ids, <String>{'cpl-0077', 'cpl-0132'});
        expect(RegExp(r'WidgetPrayerText\(id:').allMatches(swift).length, 10);
        for (final String id in ids) {
          final DeepLink? link = DeepLinks.parseUri(
            Uri.parse('catholicprayerlife://prayer/$id'),
          );
          expect(link?.kind, LinkKind.prayer);
          final target = PrayerRepository.locate(DeepLinks.prayerPayload(id));
          expect(target, isNotNull, reason: id);
          expect(target!.need.prayers[target.index].bookId, id);
        }
        final String view = File(
          'ios/PrayerLifeWidget/PrayerLifeWidget.swift',
        ).readAsStringSync();
        expect(view, contains('catholicprayerlife://prayer/'));
        expect(
          view,
          isNot(
            contains('widgetURL(URL(string: "catholicprayerlife://today"))'),
          ),
        );
        expect(view, contains('.systemLarge'));
        expect(view, contains('minimumScaleFactor'));
      },
    );

    testWidgets('a widget tap (warm start) opens that exact prayer', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const CatholicPrayerApp());
      await tester.pumpAndSettle();
      await _pushLink(tester, 'catholicprayerlife://prayer/cpl-0077');
      final PrayerDetailScreen screen = tester.widget(
        find.byType(PrayerDetailScreen),
      );
      expect(screen.need.prayers[screen.initialIndex].bookId, 'cpl-0077');
      await _pushLink(tester, 'catholicprayerlife://prayer/cpl-9999');
      expect(tester.takeException(), isNull);
    });

    testWidgets('a widget tap (cold start) opens that exact prayer', (
      WidgetTester tester,
    ) async {
      tester.binding.platformDispatcher.defaultRouteNameTestValue =
          'catholicprayerlife://prayer/cpl-0132';
      addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
      );
      await tester.pumpWidget(const CatholicPrayerApp());
      await tester.pumpAndSettle();
      final PrayerDetailScreen screen = tester.widget(
        find.byType(PrayerDetailScreen),
      );
      expect(screen.need.prayers[screen.initialIndex].bookId, 'cpl-0132');
    });
  });

  group('Today', () {
    for (final String lang in _langs) {
      testWidgets(
        '[$lang] Pray More shows the library; the date opens the Catholic calendar',
        (WidgetTester tester) async {
          UiCopy.debugSystemCode = lang;
          await _tall(tester);
          await tester.pumpWidget(
            MaterialApp(home: PrayScreen(now: DateTime(2026, 12, 11, 9))),
          );
          await tester.pump();
          final Finder more = find.byKey(const Key('today-needs-more'));
          expect(more, findsOneWidget);
          expect(
            find.descendant(of: more, matching: find.text(S124.t('todayMore'))),
            findsOneWidget,
          );
          await tester.tap(more);
          await tester.pumpAndSettle();
          final Finder library = find.descendant(
            of: find.byType(PrayScreen),
            matching: find.byType(PrayerLibrarySection),
          );
          expect(library, findsOneWidget);
          expect(
            find.descendant(
              of: library,
              matching: find.text(S130.t('library')),
            ),
            findsWidgets,
          );
          final double top = tester.getTopLeft(library).dy;
          expect(top, greaterThanOrEqualTo(0));
          expect(
            top,
            lessThan(
              tester.view.physicalSize.height / tester.view.devicePixelRatio,
            ),
          );
          expect(find.byType(FindScreen), findsNothing);

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpWidget(
            MaterialApp(home: TodayScreen(now: DateTime(2026, 12, 11, 9))),
          );
          await tester.pump();
          expect(find.byKey(const Key('today-focus-card')), findsOneWidget);
          expect(find.byKey(const Key('today-needs-more')), findsNothing);

          final Finder date = find.byKey(const Key('today-date'));
          expect(date, findsOneWidget);
          expect(
            find.bySemanticsLabel(
              RegExp(RegExp.escape(S124.t('todayDateHint'))),
            ),
            findsOneWidget,
          );
          await tester.tap(date);
          await tester.pumpAndSettle();
          expect(find.byType(ChurchCalendarScreen), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('novenas and saints', () {
    test('St Joseph novena, St Nicholas and St Carlo Acutis load', () {
      UiCopy.debugSystemCode = 'en';
      final Devotion? joseph = Devotions.byId('pd-novena-st-joseph');
      expect(joseph, isNotNull);
      expect(joseph!.kind, DevotionKind.novena);
      expect(joseph.year, 1889);
      expect(
        joseph.sections.expand((DevotionSection s) => s.paragraphs).join(' '),
        contains('To thee, O blessed Joseph'),
      );
      expect(
        Devotions.ofKind(DevotionKind.novena).length,
        greaterThanOrEqualTo(5),
      );
      final List<Devotion> saints = Devotions.ofKind(DevotionKind.saint);
      expect(
        saints.map((Devotion d) => d.id),
        containsAll(<String>['saint-nicholas', 'saint-carlo-acutis']),
      );
      expect(Devotions.byId('saint-nicholas')!.note, contains('6 December'));
      expect(
        Devotions.byId('saint-carlo-acutis')!.note,
        contains('12 October'),
      );
      for (final Devotion d in saints) {
        expect(d.url, startsWith('https://'));
        expect(d.sections.length, greaterThanOrEqualTo(2));
      }
    });

    for (final String lang in _langs.skip(1)) {
      test('[$lang] the new novena and saints are fully translated', () {
        UiCopy.debugSystemCode = lang;
        for (final String id in _newIds) {
          expect(Devotions.byId(id)!.translated, isTrue, reason: '$lang $id');
        }
        expect(Devotions.allTranslated, isTrue, reason: lang);
      });
    }

    testWidgets('the St Joseph novena runs 9 days with the prayed button', (
      WidgetTester tester,
    ) async {
      await _tall(tester);
      final Devotion d = Devotions.byId('pd-novena-st-joseph')!;
      await tester.pumpWidget(
        MaterialApp(home: DevotionDetailScreen(devotion: d)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NovenaCompanion), findsOneWidget);
      Future<void> at(DateTime now) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NovenaCompanion(id: d.id, title: d.title, now: now),
          ),
        ),
      );
      await at(DateTime(2027, 3, 10, 9));
      await tester.tap(find.byKey(const Key('novena-start')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('novena-prayed')));
      await tester.pump();
      expect(NovenaProgress.prayedDays(d.id), <int>{1});
      await at(DateTime(2027, 3, 18, 9));
      expect(find.text('Day 9 of 9'), findsOneWidget);
      expect(find.byKey(const Key('novena-prayed')), findsOneWidget);
      await at(DateTime(2027, 3, 19, 9));
      expect(find.text('Novena complete'), findsOneWidget);
      expect(
        DeepLinks.parseRoute('/novena/pd-novena-st-joseph'),
        const DeepLink(LinkKind.novena, 'pd-novena-st-joseph'),
      );
    });

    for (final String lang in _langs) {
      testWidgets('[$lang] Devotions lists Saints with their own source line', (
        WidgetTester tester,
      ) async {
        UiCopy.debugSystemCode = lang;
        await _tall(tester);
        await tester.pumpWidget(const MaterialApp(home: DevotionsScreen()));
        await tester.pumpAndSettle();
        expect(find.text(S124.t('devotionsSaints')), findsOneWidget);
        expect(
          find.byKey(const Key('devotion-saint-nicholas')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('devotion-saint-carlo-acutis')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('devotion-pd-novena-st-joseph')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('devotions-english-only')), findsNothing);
        final Devotion nicholas = Devotions.byId('saint-nicholas')!;
        expect(DevotionsScreen.sourceLine(nicholas), contains(nicholas.book));
      });
    }
  });

  group('Settings iCloud backup note', () {
    for (final String lang in _langs) {
      testWidgets(
        '[$lang] explains delete and new iPhone under the iCloud row',
        (WidgetTester tester) async {
          UiCopy.debugSystemCode = lang;
          await _tall(tester);
          await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
          await tester.pumpAndSettle();
          final Finder note = find.byKey(const Key('icloud-backup-note'));
          expect(note, findsOneWidget);
          expect(find.text(S124.t('icloudBackupTitle')), findsOneWidget);
          expect(find.text(S124.t('icloudBackupNote')), findsOneWidget);
          final double rowY = tester
              .getTopLeft(find.byKey(const Key('icloud-row')))
              .dy;
          expect(tester.getTopLeft(note).dy, greaterThan(rowY));
        },
      );
    }
  });
}
