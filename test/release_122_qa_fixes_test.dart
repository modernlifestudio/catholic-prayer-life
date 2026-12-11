import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/app_colors.dart';
import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/saved_prayers_controller.dart';
import 'package:catholic_prayer/core/s12.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/core/unlock_copy.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/free_tier.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/search_result.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/screens/prayer_detail_screen.dart';
import 'package:catholic_prayer/screens/search_screen.dart';
import 'package:catholic_prayer/widgets/search_result_row.dart';
import 'package:catholic_prayer/widgets/save_heart_button.dart';

/// 1.2.2 QA report (Build 1.2.2 TestFlight): TC-04 and TC-11.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Section> library;
  final DateTime day = DateTime(2026, 12, 11);

  setUpAll(() {
    library = BookCorpus.parse(
      File('assets/data/book_prayers.json').readAsStringSync(),
    );
    PrayerRepository.install(library);
  });
  tearDownAll(PrayerRepository.resetInstalled);

  setUp(() {
    Entitlement.instance.debugReset();
    UiCopy.debugSystemCode = 'en';
    AppColors.sanctuary = false;
    AppColors.dark = false;
  });
  tearDown(() {
    Entitlement.instance.debugReset();
    UiCopy.debugSystemCode = null;
  });

  Need needNamed(String name) => library
      .expand((Section s) => s.needs)
      .firstWhere((Need n) => n.name == name);

  group(
    'TC-04: the first prayer in every chapter and every Today topic is free',
    () {
      test('every one of the 16 chapters has a free first prayer', () {
        expect(library, hasLength(16));
        for (final Section s in library) {
          final Need first = s.needs.firstWhere(
            (Need n) => n.prayers.isNotEmpty,
          );
          expect(
            FreeTier.isFree(first.prayers.first, now: day),
            isTrue,
            reason: 'chapter ${s.name} has no free first prayer',
          );
          expect(
            FreeTier.sectionIsLocked(s, now: day),
            s.numeral == '1' ? isFalse : isTrue,
            reason: s.name,
          );
        }
      });

      test('Anxiety and Grief each have a free first prayer of their own', () {
        final Need anxiety = needNamed('Prayer for Anxiety');
        final Need grief = needNamed('Prayer for Grief');
        for (final Need n in <Need>[anxiety, grief]) {
          expect(
            FreeTier.isFree(n.prayers.first, now: day),
            isTrue,
            reason: n.name,
          );
          // Only the first one: the rest of the need stays in Complete.
          for (final Prayer p in n.prayers.skip(1)) {
            expect(FreeTier.isFree(p, now: day), isFalse, reason: p.title);
          }
          expect(FreeTier.lockedCount(n, now: day), n.prayerCount - 1);
        }
        expect(anxiety.prayers.first.bookId, 'cpl-0082');
        expect(grief.prayers.first.bookId, 'cpl-0106');
      });

      test('the topics map to the six chips on Today, in order', () {
        expect(FreeTier.topicNeeds.keys.toList(), AppStrings.needsEn);
        for (final String topic in AppStrings.needsEn) {
          expect(
            FreeTier.topicLeadId(topic, library),
            isNotNull,
            reason: topic,
          );
        }
      });

      test('every Today topic: the first result is a free prayer', () {
        for (final String topic in AppStrings.needsEn) {
          final List<SearchResult> raw = PrayerRepository.search(topic);
          final List<SearchResult> results = FreeTier.withTopicLead(raw, topic);
          expect(results, isNotEmpty, reason: topic);
          expect(
            FreeTier.isFree(results.first.prayer, now: day),
            isTrue,
            reason: '$topic opens on a locked prayer',
          );
          // Nothing is dropped or duplicated; at most the lead is added.
          final Set<String?> before = raw
              .map((SearchResult r) => r.prayer.bookId)
              .toSet();
          final Set<String?> after = results
              .map((SearchResult r) => r.prayer.bookId)
              .toSet();
          expect(after.containsAll(before), isTrue, reason: topic);
          expect(after.length - before.length, lessThanOrEqualTo(1));
          expect(results.length, after.length, reason: '$topic duplicates');
        }
      });

      test('other searches are not reordered', () {
        final List<SearchResult> raw = PrayerRepository.search('surgery');
        expect(FreeTier.withTopicLead(raw, 'surgery'), same(raw));
        final List<SearchResult> mixed = PrayerRepository.search('anxiety');
        expect(
          FreeTier.withTopicLead(mixed, 'anxiety about work'),
          same(mixed),
        );
        // Case and spaces do not matter for the topic itself.
        expect(
          FreeTier.withTopicLead(mixed, '  ANXIETY ').first.prayer.bookId,
          'cpl-0082',
        );
      });

      test(
        'free is still decided per prayer: 36 before, 3 extra topic firsts after',
        () {
          expect(FreeTier.essentialIds(library), hasLength(21));
          expect(FreeTier.firstInChapterIds(library), hasLength(16));
          // The Essential chapter's first prayer is also its chapter first: 36.
          // Healing, Guidance and Protection leads are already chapter-first.
          expect(
            FreeTier.firstInTopicIds(
              library,
            ).difference(FreeTier.firstInChapterIds(library)),
            <String>{'cpl-0082', 'cpl-0106', 'cpl-0337'},
          );
          expect(FreeTier.alwaysFreeIds(library), hasLength(39)); // 36 + 3
          final Map<String, Set<bool>> seen = <String, Set<bool>>{};
          for (final Section s in library) {
            for (final Need n in s.needs) {
              for (final Prayer p in n.prayers) {
                (seen[p.bookId!] ??= <bool>{}).add(
                  FreeTier.isFree(p, now: day),
                );
              }
            }
          }
          expect(seen.values.where((Set<bool> v) => v.length > 1), isEmpty);
        },
      );

      for (final String topic in <String>['Anxiety', 'Grief', 'Guidance']) {
        testWidgets(
          'tapping $topic on Today: the first row is free, no lock',
          (WidgetTester tester) async {
            tester.view.physicalSize = const Size(1170, 2532);
            tester.view.devicePixelRatio = 3;
            addTearDown(tester.view.reset);
            Entitlement.instance.debugSet(complete: false, price: '£4.99');
            await tester.pumpWidget(
              MaterialApp(home: SearchScreen(initialQuery: topic)),
            );
            await tester.pumpAndSettle();
            final Finder first = find.byType(SearchResultRow).first;
            expect(first, findsOneWidget);
            expect(
              find.descendant(
                of: first,
                matching: find.byIcon(Icons.lock_outline),
              ),
              findsNothing,
            );
            // Locked prayers further down still show their lock.
            expect(find.byIcon(Icons.lock_outline), findsWidgets);
          },
        );
      }

      test('the lock copy still tells the truth', () {
        expect(
          UnlockCopy.lockTitle(needName: 'Prayer for Anxiety', locked: 2),
          'The other 2 prayers in “Prayer for Anxiety” are in Prayer Life Complete',
        );
      });
    },
  );

  group(
    'TC-11: favourites and private notes (Complete only, one consistent rule)',
    () {
      test(
        'the shipped limit: no free favourites, anyone with Complete is unlimited',
        () {
          expect(FreeTier.freeFavourites, 0);
          expect(
            FreeTier.canAddFavourite(current: 0, complete: false),
            isFalse,
          );
          expect(FreeTier.canAddFavourite(current: 0, complete: true), isTrue);
          expect(
            FreeTier.canAddFavourite(current: 999, complete: true),
            isTrue,
          );
        },
      );

      test('no in-app copy promises free favourites or free notes', () {
        expect(
          AppStrings.moreFavouritesPrompt,
          'Save favourites with Prayer Life Complete.',
        );
        expect(
          S12.t('notesLocked'),
          'Private notes are part of Prayer Life Complete.',
        );
        for (final String s in <String>[
          AppStrings.moreFavouritesPrompt,
          S12.t('notesLocked'),
        ]) {
          expect(s.toLowerCase(), isNot(contains('five')));
          expect(s.toLowerCase(), isNot(contains('free favourite')));
        }
      });

      Future<void> openFree(WidgetTester tester) async {
        tester.view.physicalSize = const Size(1170, 4000);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final Need need = needNamed('Prayer for Anxiety');
        // The new free first prayer, so the test covers a free prayer.
        expect(
          FreeTier.isFree(need.prayers.first, now: DateTime.now()),
          isTrue,
        );
        await tester.pumpWidget(
          SavedPrayersScope(
            controller: SavedPrayersController(),
            child: MaterialApp(home: PrayerDetailScreen(need: need)),
          ),
        );
        await tester.pumpAndSettle();
      }

      testWidgets(
        'free user, free prayer: the heart opens the Complete sheet with the favourites line',
        (WidgetTester tester) async {
          Entitlement.instance.debugSet(complete: false, price: '£4.99');
          await openFree(tester);
          await tester.tap(find.byType(SaveHeartButton).first);
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('paywall')), findsOneWidget);
          expect(
            find.text('Save favourites with Prayer Life Complete.'),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'free user, free prayer: a private note opens the Complete sheet with the notes line',
        (WidgetTester tester) async {
          Entitlement.instance.debugSet(complete: false, price: '£4.99');
          await openFree(tester);
          await tester.scrollUntilVisible(
            find.byKey(const Key('prayer-note')),
            300,
            scrollable: find.byType(Scrollable).last,
          );
          await tester.tap(find.byKey(const Key('prayer-note')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('paywall')), findsOneWidget);
          expect(find.text(S12.t('notesLocked')), findsOneWidget);
          expect(find.byKey(const Key('note-field')), findsNothing);
        },
      );

      testWidgets('Complete user: heart and note work with no sheet', (
        WidgetTester tester,
      ) async {
        Entitlement.instance.debugSet(complete: true);
        await openFree(tester);
        await tester.tap(find.byType(SaveHeartButton).first);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('paywall')), findsNothing);
        await tester.scrollUntilVisible(
          find.byKey(const Key('prayer-note')),
          300,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(find.byKey(const Key('prayer-note')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('paywall')), findsNothing);
        expect(find.byKey(const Key('note-field')), findsOneWidget);
      });
    },
  );
}
