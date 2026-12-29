import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/app_colors.dart';
import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/free_tier.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/review_prompt.dart';
import 'package:catholic_prayer/data/voice_rank.dart';
import 'package:catholic_prayer/models/intention.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/screens/pray_mode_screen.dart';
import 'package:catholic_prayer/screens/prayer_detail_screen.dart';
import 'package:catholic_prayer/screens/saved_screen.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:catholic_prayer/widgets/save_heart_button.dart';

import 'entitlement_test.dart' show FakeStore, channel, tx;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Section> library;
  late FakeStore store;
  final List<double> brightnessCalls = <double>[];

  setUpAll(() {
    library = BookCorpus.parse(
      File('assets/data/book_prayers.json').readAsStringSync(),
    );
    PrayerRepository.install(library);
    PrayerL10n.install(
      File('assets/data/prayers_l10n.json').readAsStringSync(),
    );
  });

  tearDownAll(PrayerRepository.resetInstalled);

  setUp(() {
    store = FakeStore();
    brightnessCalls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getBrightness') return 0.8;
          if (call.method == 'setBrightness') {
            brightnessCalls.add(
              ((call.arguments as Map)['value'] as num).toDouble(),
            );
            return null;
          }
          return store.handle(call);
        });
    Entitlement.instance.debugReset();
    UiCopy.debugSystemCode = 'en';
    AppColors.sanctuary = false;
    AppColors.dark = false;
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    Entitlement.instance.debugReset();
    UiCopy.debugSystemCode = null;
  });

  Prayer byId(String id) => library
      .expand((Section s) => s.needs)
      .expand((Need n) => n.prayers)
      .firstWhere((Prayer p) => p.bookId == id);

  Need needOf(String id) => library
      .expand((Section s) => s.needs)
      .firstWhere((Need n) => n.prayers.any((Prayer p) => p.bookId == id));

  group('§1 grandfathering cut-off 23 Nov 2026 11:45 GMT', () {
    bool legacy(String build, DateTime date) => EntitlementRules.isLegacyBuyer(
      verified: true,
      originalAppVersion: build,
      originalPurchaseDate: date,
      environment: 'Production',
    );

    test('switchDate is the moment the price went Free', () {
      expect(EntitlementRules.switchDate, DateTime.utc(2026, 11, 23, 11, 45));
    });
    test('(a) original build 8 unlocks whatever the date', () {
      expect(legacy('8', DateTime.utc(2026, 12, 1)), isTrue);
    });
    test('(b) download at 11:30 GMT on 23 Nov unlocks', () {
      expect(legacy('10', DateTime.utc(2026, 11, 23, 11, 30)), isTrue);
    });
    test('(c) download at 13:00 GMT on 23 Nov stays free tier', () {
      expect(legacy('10', DateTime.utc(2026, 11, 23, 13)), isFalse);
      expect(legacy('11', DateTime.utc(2026, 11, 25)), isFalse);
    });
    test('(d) a grant cached by 1.1.0 is kept, even offline', () async {
      store.keychain['complete_legacy'] = true;
      store.appTransactionThrows = true;
      await Entitlement.instance.init();
      await Entitlement.instance.refresh();
      expect(Entitlement.instance.isComplete, isTrue);
      // And a later AppTransaction saying "after the cut-off" does not revoke it.
      store.appTransactionThrows = false;
      store.appTransaction = tx('10', DateTime.utc(2026, 11, 24));
      await Entitlement.instance.refresh(forceAppTransaction: true);
      expect(Entitlement.instance.isComplete, isTrue);
    });
  });

  group('§2 tier and locked preview', () {
    testWidgets(
      'free user: Essential prayer open, other prayer shows preview + sheet',
      (WidgetTester tester) async {
        store.appTransaction = tx('11', DateTime.utc(2026, 11, 25));
        await Entitlement.instance.init();
        // Essential: Our Father opens with its text.
        await tester.pumpWidget(
          MaterialApp(
            home: PrayerDetailScreen(
              need: needOf('cpl-0007'),
              initialIndex: needOf(
                'cpl-0007',
              ).prayers.indexWhere((Prayer p) => p.bookId == 'cpl-0007'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.lockedSheetBody), findsNothing);
        expect(find.text(AppStrings.actListen), findsOneWidget);
        // A healing prayer (not the prayer of the day) is locked with a preview.
        final Need healing = library
            .firstWhere((Section s) => s.name == 'HEALING PRAYERS')
            .needs
            .first;
        final int i = healing.prayers.indexWhere(
          (Prayer p) => !FreeTier.isFree(p),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: PrayerDetailScreen(
              key: const ValueKey<String>('h'),
              need: healing,
              initialIndex: i,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(
            "The first prayer in every chapter is free, along with today's prayer and the essential Catholic prayers. Unlock the rest with a lifetime purchase or a monthly subscription.",
          ),
          findsOneWidget,
        );
        // 1.2.1-chapters: this chapter's first prayer is free, so the title counts the rest.
        expect(FreeTier.isFree(healing.prayers.first), isTrue);
        expect(i, greaterThan(0));
        expect(
          find.text(
            'The other ${FreeTier.lockedCount(healing)} prayers in “Prayer for Physical Healing” are in Prayer Life Complete',
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('locked-preview')), findsOneWidget);
        final Text preview = tester.widget<Text>(
          find.descendant(
            of: find.byKey(const Key('locked-preview')),
            matching: find.byType(Text),
          ),
        );
        expect(preview.maxLines, 2);
        expect(healing.prayers[i].paragraphs.first.trim(), preview.data);
      },
    );

    testWidgets('free user: tapping the heart asks for Complete', (
      WidgetTester tester,
    ) async {
      store.appTransaction = tx('11', DateTime.utc(2026, 11, 25));
      await Entitlement.instance.init();
      final Need n = needOf('cpl-0004');
      await tester.pumpWidget(MaterialApp(home: PrayerDetailScreen(need: n)));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(SaveHeartButton).first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('paywall')), findsOneWidget);
      expect(
        find.text('Save favourites with Prayer Life Complete.'),
        findsOneWidget,
      );
    });
  });

  group('§3 rating', () {
    testWidgets('Settings has the Rate row', (WidgetTester tester) async {
      await Entitlement.instance.init();
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byKey(const Key('rate-row')), 200);
      expect(find.text('Rate Prayer Life'), findsOneWidget);
      expect(
        AppStrings.writeReviewUrl,
        'https://apps.apple.com/app/id6820480958?action=write-review',
      );
    });

    test(
      'prompt is never asked in a paywall session and only on home',
      () async {
        reviewPending = true;
        Entitlement.instance.paywallSeenThisSession = true;
        await maybeAskOnHome(DateTime(2026, 12, 1));
        expect(reviewPending, isFalse);
        expect(
          reviewShouldAsk(
            completedPrayers: 5,
            distinctDays: 1,
            speaking: false,
            lastAsked: null,
            now: DateTime(2026, 12, 1),
          ),
          isFalse,
        );
      },
    );
  });

  group('§4 Sanctuary', () {
    testWidgets('on dims to 40% and forces dark; off restores brightness', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: PrayModeScreen(prayer: byId('cpl-0007'))),
      );
      await tester.pump();
      expect(find.text('Sanctuary'), findsOneWidget);
      await tester.tap(find.byKey(const Key('sanctuary')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(AppColors.dark, isTrue);
      expect(brightnessCalls, contains(0.4));
      await tester.tap(find.byKey(const Key('sanctuary')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(brightnessCalls.last, 0.8);
      expect(AppColors.sanctuary, isFalse);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  });

  group('§5–6 intentions', () {
    test('model: optional date, answered, backward-compatible', () {
      const Intention old = Intention(name: 'Mum');
      expect(old.date, isNull);
      expect(old.answered, isFalse);
      final Intention dated = old.copyWith(date: DateTime(2026, 12, 1));
      expect(dated.showLetThemKnow(DateTime(2026, 12, 1)), isFalse);
      expect(dated.showLetThemKnow(DateTime(2026, 12, 2)), isTrue);
      final IntentionsController c = IntentionsController(
        initial: <Intention>[old],
      );
      c.add('Dad');
      expect(c.nextForRibbon(index: 0)!.name, 'Mum');
      expect(c.nextForRibbon(index: 1)!.name, 'Dad');
      c.setAnswered('Mum', true);
      expect(c.open.map((Intention i) => i.name), <String>['Dad']);
      expect(c.items.length, 2, reason: 'answered ones still count');
      expect(
        FreeTier.canAddIntention(current: c.items.length, complete: false),
        isFalse,
      );
      c.setAnswered('Mum', false);
      expect(c.open.length, 2);
      expect(IntentionsController().nextForRibbon(index: 0), isNull);
    });

    testWidgets('"Praying for" line appears at the end of a prayer', (
      WidgetTester tester,
    ) async {
      final IntentionsController c = IntentionsController(
        initial: const <Intention>[Intention(name: 'Grandma')],
      );
      await tester.pumpWidget(
        IntentionsScope(
          controller: c,
          child: MaterialApp(home: PrayModeScreen(prayer: byId('cpl-0004'))),
        ),
      );
      await tester.pump();
      expect(find.text('Praying for Grandma'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('no intentions: no line', (WidgetTester tester) async {
      await tester.pumpWidget(
        IntentionsScope(
          controller: IntentionsController(),
          child: MaterialApp(home: PrayModeScreen(prayer: byId('cpl-0004'))),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('praying-for')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('mark as answered moves it to the Answered group', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugSet(complete: true);
      final IntentionsController c = IntentionsController(
        initial: <Intention>[
          Intention(
            name: 'Exam',
            date: DateTime(2020, 1, 1),
            addedAt: DateTime(2019, 12, 1),
          ),
        ],
      );
      await tester.pumpWidget(
        IntentionsScope(
          controller: c,
          child: const MaterialApp(home: SavedScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.segIntentions));
      await tester.pumpAndSettle();
      expect(find.text('Let them know you prayed'), findsOneWidget);
      await tester.tap(find.byKey(const Key('intention-options-Exam')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('opt-answered')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(c.items.single.answered, isTrue);
      expect(find.byKey(const Key('answered-group')), findsOneWidget);
      expect(find.text('Answered prayers (1)'), findsOneWidget);
    });
  });

  group('§7 grace, not guilt', () {
    test('daily reminder copy has no streak or missed language', () {
      expect(
        AppStrings.dailyReminderBody,
        "Today's prayer is ready, whenever you are.",
      );
      expect(AppStrings.welcomeBack, "Welcome back. Today's prayer is ready.");
    });
  });

  group('Localisation (es, fr, pt, it)', () {
    test('every translated table has every key', () {
      for (final String lang in <String>['es', 'fr', 'pt', 'it']) {
        UiCopy.debugSystemCode = lang;
        expect(UiCopy.code, lang);
        expect(AppStrings.tabToday, isNot('Today'), reason: lang);
        expect(
          AppStrings.lockedSheetBody,
          isNot(contains('essential Catholic prayers')),
        );
        expect(
          AppStrings.paywallBullets(PrayerRepository.uniquePrayerCount).length,
          5,
        );
        expect(AppStrings.needs.length, AppStrings.needsEn.length);
        expect(
          PrayerL10n.chapter('Essential prayers'),
          isNot('Essential prayers'),
        );
        // 18 Essential prayers in traditional/hand-checked form; 1.2.0 adds
        // machine translations of other book prayers on top (see release_120_test).
        expect(
          PrayerL10n.ids[lang]!
              .where((String id) => id.compareTo('cpl-0021') <= 0)
              .length,
          18,
        );
      }
      UiCopy.debugSystemCode = 'de';
      expect(
        UiCopy.code,
        'en',
        reason: 'unsupported device language falls back to English',
      );
    });

    test(
      'only listed Essential prayers are translated; the rest stay English',
      () {
        UiCopy.debugSystemCode = 'es';
        final Prayer ourFather = byId('cpl-0007');
        final Prayer shown = PrayerL10n.shown(ourFather);
        expect(shown.title, 'Padre nuestro');
        expect(shown.contentLanguage, 'es');
        expect(
          shown.paragraphs.join(' '),
          startsWith('Padre nuestro, que estás en los cielos'),
        );
        expect(shown.bookId, ourFather.bookId);
        // Identity is untouched: the book prayer itself is unchanged.
        expect(ourFather.title, 'Our Father');
        // Nicene Creed (modern official texts are copyrighted) stays English.
        expect(PrayerL10n.isTranslated(byId('cpl-0015')), isFalse);
        expect(PrayerL10n.isTranslated(byId('cpl-0017')), isFalse);
        expect(
          PrayerL10n.isTranslated(byId('cpl-0008')),
          isFalse,
          reason: 'Latin stays Latin',
        );
        expect(
          PrayerL10n.isTranslated(byId('cpl-0250')),
          isFalse,
          reason: 'Act of Contrition stays English',
        );
        UiCopy.debugSystemCode = 'en';
        expect(PrayerL10n.shown(ourFather).title, 'Our Father');
      },
    );

    testWidgets('Spanish device: translated prayer shows its source line', (
      WidgetTester tester,
    ) async {
      UiCopy.debugSystemCode = 'es';
      await Entitlement.instance.init();
      final Need n = needOf('cpl-0004');
      final int i = n.prayers.indexWhere((Prayer p) => p.bookId == 'cpl-0004');
      await tester.pumpWidget(
        MaterialApp(
          home: PrayerDetailScreen(need: n, initialIndex: i),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('El Ave María'), findsOneWidget);
      expect(find.text('Forma tradicional en español'), findsOneWidget);
      expect(find.text('Escuchar'), findsOneWidget);
    });

    test('vernacular prayers are read with a voice in that language', () {
      const List<RankedVoice> voices = <RankedVoice>[
        RankedVoice(
          id: 'en',
          name: 'Daniel',
          locale: 'en-GB',
          qualityRank: 3,
          network: false,
        ),
        RankedVoice(
          id: 'es',
          name: 'Mónica',
          locale: 'es-ES',
          qualityRank: 1,
          network: false,
        ),
      ];
      expect(
        chooseDeviceVoice(
          voices: voices,
          contentLanguage: 'es',
          preferredId: 'en',
        )!.id,
        'es',
      );
      expect(
        chooseDeviceVoice(
          voices: voices,
          contentLanguage: 'en',
          preferredId: 'en',
        )!.id,
        'en',
      );
    });
  });
}
