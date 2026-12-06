import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/church_calendar.dart';
import 'package:catholic_prayer/data/devotions.dart';
import 'package:catholic_prayer/data/free_tier.dart';
import 'package:catholic_prayer/data/intention_extras.dart';
import 'package:catholic_prayer/data/learn_pages.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/v12/extras.dart';
import 'package:catholic_prayer/v12/hubs.dart';
import 'package:catholic_prayer/v12/strings.dart';
import 'package:catholic_prayer/widgets/eyebrow_label.dart';

import 'entitlement_test.dart' show FakeStore, channel;

/// 1.2.0 additions (Tom, 25 Nov 2026 13:46): consolidated into four hubs.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Section> library;
  late FakeStore store;

  setUpAll(() {
    library = BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync());
    PrayerRepository.install(library);
    PrayerL10n.install(File('assets/data/prayers_l10n.json').readAsStringSync());
    ChurchCalendar.install(File('assets/data/liturgical_calendar.json').readAsStringSync());
    Scripture.install(File('assets/data/scripture.json').readAsStringSync());
    LearnPages.install(File('assets/data/learn_pages.json').readAsStringSync());
  });
  tearDownAll(PrayerRepository.resetInstalled);

  setUp(() {
    store = FakeStore();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) => store.handle(call));
    Entitlement.instance.debugReset();
    AppStorage.debugClearMemory();
    NotificationService.instance.debugReset();
    UiCopy.debugSystemCode = 'en';
    ChurchCalendar.setRegion('general');
    IntentionsScope.debugReset();
  });
  tearDown(() {
    Entitlement.instance.debugReset();
    NotificationService.instance.debugReset();
    UiCopy.debugSystemCode = null;
  });

  Future<void> tall(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  group('offline', () {
    test('every prayer, devotion, Scripture and teaching asset is bundled and parses', () {
      final Map<String, dynamic> pubspec = <String, dynamic>{'raw': File('pubspec.yaml').readAsStringSync()};
      expect(pubspec['raw'], contains('assets/data/'));
      for (final String f in <String>[
        'book_prayers.json', 'prayers_l10n.json', 'liturgical_calendar.json',
        'devotions.json', 'learn_pages.json', 'scripture.json',
      ]) {
        final File file = File('assets/data/$f');
        expect(file.existsSync(), isTrue, reason: f);
        expect(() => jsonDecode(file.readAsStringSync()), returnsNormally, reason: f);
      }
      expect(File('assets/audio/gymnopedie1.m4a').existsSync(), isTrue);
      expect(File('assets/audio/MUSIC-LICENSE.txt').existsSync(), isTrue);
      // No prayer text is fetched: the only URLs in lib/ are links out.
      final Iterable<File> dart = Directory('lib').listSync(recursive: true).whereType<File>()
          .where((File f) => f.path.endsWith('.dart'));
      for (final File f in dart) {
        expect(f.readAsStringSync(), isNot(contains('package:http')), reason: f.path);
      }
    });

    test('hub prayers all exist in the book', () {
      for (final List<String> ids in <List<String>>[
        HubPrayers.confession, HubPrayers.mass, HubPrayers.family, HubPrayers.remember,
      ]) {
        expect(bookPrayers(ids).length, ids.length, reason: ids.join(','));
      }
      expect(bookPrayers(<String>[ChurchDayPrayer.gloryBe, ChurchDayPrayer.subTuum, ChurchDayPrayer.allSaints]).length, 3);
    });
  });

  group('Scripture', () {
    test('a Douay-Rheims passage for every day, stable within a day', () {
      for (int d = 0; d < 400; d++) {
        final DateTime day = DateTime(2026, 1, 1).add(Duration(days: d));
        expect(Scripture.forDay(day), isNotNull);
      }
      expect(Scripture.forDay(DateTime(2026, 11, 25, 7))!.ref, Scripture.forDay(DateTime(2026, 11, 25, 22))!.ref);
    });

    test('every book chapter and two hubs have passages; names normalise', () {
      for (final Section s in library) {
        expect(Scripture.forChapter(s.name), isNotEmpty, reason: s.name);
      }
      expect(Scripture.forChapter('Family'), isNotEmpty);
      expect(Scripture.forChapter('Remember'), isNotEmpty);
      expect(Scripture.chapterKey('MENTAL AND EMOTIONAL WELLBEING PRAYERS'), 'Mental and Emotional Wellbeing');
      expect(Scripture.chapterKey('Essential prayers'), 'Essential prayers');
    });
  });

  group('Today in the Church prayer', () {
    test('saints get the litany invocation; Mary the Sub tuum; the Lord the Glory Be', () {
      final Celebration cath = ChurchDayPrayer.focus(DateTime(2026, 11, 25))!;
      expect(ChurchDayPrayer.invocation(cath), 'Saint Catherine of Alexandria, pray for us.');
      expect(ChurchDayPrayer.prayerIdFor(cath), ChurchDayPrayer.allSaints);
      final Celebration imm = ChurchCalendar.principal(DateTime(2026, 12, 8))!;
      expect(ChurchDayPrayer.prayerIdFor(imm), ChurchDayPrayer.subTuum);
      final Celebration xmas = ChurchCalendar.principal(DateTime(2026, 12, 25))!;
      expect(ChurchDayPrayer.invocation(xmas), isNull);
      expect(ChurchDayPrayer.prayerIdFor(xmas), ChurchDayPrayer.gloryBe);
    });

    test('that day\'s prayer is free', () {
      final DateTime day = DateTime(2026, 11, 25);
      final prayer = bookPrayers(<String>[ChurchDayPrayer.allSaints]).single;
      expect(FreeTier.isFree(prayer, now: day), isTrue);
      // 1.2.1-chapters: All Saints is not the first prayer of its chapter,
      // so it is free on a saint's day (via Today in the Church) but not
      // on Christmas, when that day's prayer is the Glory Be.
      expect(FreeTier.isFree(prayer, now: DateTime(2026, 12, 25)), isFalse);
    });
  });

  group('Pope\'s intention and book link', () {
    test('2026 and 2027 have twelve summaries; 2028 falls back to the link', () {
      for (final int y in <int>[2026, 2027]) {
        for (int m = 1; m <= 12; m++) {
          expect(PopeIntention.forMonth(DateTime(y, m)), isNotNull, reason: '$y-$m');
        }
      }
      expect(PopeIntention.forMonth(DateTime(2026, 11))!.title, 'For the proper use of wealth');
      expect(PopeIntention.forMonth(DateTime(2027, 6))!.title, 'For the good use of artificial intelligence');
      expect(PopeIntention.forMonth(DateTime(2028, 1)), isNull);
      // Translated from December 2026 (the first month of 1.2.0) on.
      for (final String code in <String>['es', 'fr', 'pt', 'it']) {
        final Map<int, Map<int, List<String>>> l = PopeIntention.debugL10n[code]!;
        expect(l[2026]![12], hasLength(2));
        for (int m = 1; m <= 12; m++) {
          expect(l[2027]![m], hasLength(2), reason: '$code 2027-$m');
          expect(l[2027]![m]!.every((String s) => s.trim().isNotEmpty), isTrue);
        }
      }
      expect(PopeIntention.url, startsWith('https://www.popesprayer.va/'));
    });

    test('studio book page is used, not Amazon', () {
      expect(MoreFromModernLife.bookUri.toString(),
          'https://modernlife.studio/catholic-prayers-book/?from=prayerlife_app');
      expect(MoreFromModernLife.bookUrl.contains('amazon'), isFalse);
      expect(MoreFromModernLife.bookUrl.contains('tag='), isFalse);
    });
  });

  group('novena companion', () {
    test('day counting and the reminder plan', () {
      NovenaProgress.start('n', DateTime(2026, 11, 29, 8));
      expect(NovenaProgress.day('n', DateTime(2026, 11, 29, 23)), 1);
      expect(NovenaProgress.day('n', DateTime(2026, 12, 7)), 9);
      expect(NovenaProgress.day('n', DateTime(2026, 12, 9)), 10);
      final plan = NotificationService.novenaPlan('Novena', DateTime(2026, 11, 29), DateTime(2026, 11, 29, 20));
      expect(plan.length, 8);
      expect(plan.first.body, 'Day 2: Novena');
      NovenaProgress.stop('n');
      expect(NovenaProgress.day('n', DateTime(2026, 12, 1)), isNull);
    });

    testWidgets('start, see the day, turn on the reminder', (WidgetTester tester) async {
      await tall(tester);
      NotificationService.instance.debugFakePlatform(granted: true);
      final DateTime now = DateTime(2026, 11, 29, 9);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: NovenaCompanion(id: 'pd-novena-immaculate', title: 'Novena', now: now)),
      ));
      await tester.tap(find.byKey(const Key('novena-start')));
      await tester.pump();
      expect(find.text('Day 1 of 9'), findsOneWidget);
      await tester.tap(find.byKey(const Key('novena-remind')));
      await tester.pumpAndSettle();
      expect(NotificationService.instance.debugNovena.length, 9);
      await tester.tap(find.byKey(const Key('novena-stop')));
      await tester.pumpAndSettle();
      expect(NotificationService.instance.debugNovena, isEmpty);
      expect(find.byKey(const Key('novena-start')), findsOneWidget);
    });
  });

  group('hubs', () {
    testWidgets('Confession and Mass lists the sourced pages and the book prayers', (WidgetTester tester) async {
      await tall(tester);
      await tester.pumpWidget(const MaterialApp(home: HubScreen(hub: Hub.prepare)));
      await tester.pumpAndSettle();
      for (final String id in <String>['examination', 'prepare-confession', 'prepare-return', 'prepare-mass', 'after-mass']) {
        expect(find.byKey(Key('hub-page-$id')), findsOneWidget, reason: id);
      }
      expect(find.byKey(const Key('hub-prayers-confession')), findsOneWidget);
      expect(find.byKey(const Key('hub-prayers-mass')), findsOneWidget);
    });

    testWidgets('Family: wheel and family prayers locked for free users; breath prayer free',
        (WidgetTester tester) async {
      await tall(tester);
      Entitlement.instance.debugSet(complete: false);
      await tester.pumpWidget(const MaterialApp(home: HubScreen(hub: Hub.family)));
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byKey(const Key('wheel-row')), matching: find.byIcon(Icons.lock_outline)), findsOneWidget);
      expect(find.byKey(const Key('scripture-locked')), findsOneWidget);
      await tester.tap(find.byKey(const Key('breath-row')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Lord Jesus Christ, Son of God,'), findsOneWidget);
    });

    testWidgets('family wheel: names stay on the device, a spin picks a leader and prompts',
        (WidgetTester tester) async {
      await tall(tester);
      AppStorage.setStr(FamilyWheelScreen.namesKey, 'Anna\nBen\nCara');
      await tester.pumpWidget(const MaterialApp(home: FamilyWheelScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('wheel-go')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('wheel-leader')), findsOneWidget);
      expect(find.text('Anna leads tonight').evaluate().length +
          find.text('Ben leads tonight').evaluate().length +
          find.text('Cara leads tonight').evaluate().length, 1);
      expect(find.textContaining('· '), findsNWidgets(3));
    });

    testWidgets('Those who have died: add a loved one; they join intentions as Departed',
        (WidgetTester tester) async {
      await tall(tester);
      Entitlement.instance.debugSet(complete: true);
      final IntentionsController c = IntentionsController();
      await tester.pumpWidget(MaterialApp(
        home: IntentionsScope(controller: c, child: const HubScreen(hub: Hub.remember)),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('loved-add')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Grandad');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(c.items.single.name, 'Grandad');
      expect(IntentionExtras.category('Grandad'), 'catDeparted');
      expect(find.byKey(const Key('loved-Grandad')), findsOneWidget);
      expect(find.byKey(const Key('hub-page-remember-teaching')), findsOneWidget);
    });

    testWidgets('Moment with Jesus: 5 minutes free, longer locked, the timer runs and ends',
        (WidgetTester tester) async {
      await tall(tester);
      Entitlement.instance.debugSet(complete: false);
      await tester.pumpWidget(const MaterialApp(home: MomentScreen()));
      await tester.pump();
      expect(find.descendant(of: find.byKey(const Key('moment-10')), matching: find.byIcon(Icons.lock_outline)), findsOneWidget);
      await tester.tap(find.byKey(const Key('moment-start')));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('4:59'), findsOneWidget);
      await tester.pump(const Duration(minutes: 5));
      expect(find.byKey(const Key('moment-done')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('typography', () {
    test('no label is set in capitals', () {
      expect(displayLabel('HEALING PRAYERS'), 'Healing Prayers');
      expect(displayLabel('Prayer of the day'), 'Prayer of the day');
      for (final String f in <String>['lib/core/app_strings.dart', 'lib/core/app_strings_l10n.dart', 'lib/v12/strings.dart']) {
        final String src = File(f).readAsStringSync();
        final Iterable<RegExpMatch> caps = RegExp(r"'([A-ZÀ-Ý¿ ]{4,}[^a-zà-ÿ']*)'").allMatches(src);
        expect(
          caps.map((RegExpMatch m) => m.group(1)).where((String? s) => s != null && s.trim().length > 4 && s.contains(' ')),
          isEmpty,
          reason: f,
        );
      }
      for (final String f in <String>['lib/widgets/eyebrow_label.dart', 'lib/widgets/section_divider.dart', 'lib/core/saved_prayers_controller.dart']) {
        expect(File(f).readAsStringSync(), isNot(contains('toUpperCase')), reason: f);
      }
    });

    test('new strings exist in every language with matching placeholders', () {
      for (final String code in <String>['en', 'es', 'fr', 'pt', 'it']) {
        UiCopy.debugSystemCode = code;
        expect(V12.t('hub_pray'), isNot('hub_pray'));
        expect(V12.prompts().length, 12);
        expect(V12.t('novenaDay', <Object>[3]), contains('3'));
      }
      expect(Devotions.requiresComplete, isA<bool>());
    });
  });
}
