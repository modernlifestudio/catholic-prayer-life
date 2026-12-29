import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/data/advent_christmas.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/free_tier.dart';
import 'package:catholic_prayer/data/lent_easter.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/screens/prayer_detail_screen.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';

const MethodChannel channel = MethodChannel('prayerlife/entitlement');

/// A fake StoreKit for the bridge. Values can be changed per test.
class FakeStore {
  Map<String, bool> keychain = <String, bool>{};
  Map<String, Object?>? appTransaction;
  bool appTransactionThrows = false;
  bool owns = false;
  bool revoked = false;
  String? price = '£4.99';
  String purchaseResult = 'success';
  int syncCalls = 0;

  Future<Object?> handle(MethodCall call) async {
    final Map<Object?, Object?> args =
        (call.arguments as Map<Object?, Object?>?) ?? <Object?, Object?>{};
    switch (call.method) {
      case 'cacheGet':
        return keychain[args['key']] ?? false;
      case 'cacheSet':
        keychain[args['key']! as String] = args['value']! as bool;
        return null;
      case 'appTransaction':
        if (appTransactionThrows) {
          throw PlatformException(code: 'offline');
        }
        return appTransaction;
      case 'ownership':
        return <String, Object?>{'owns': owns, 'revoked': revoked};
      case 'product':
        return price == null ? null : <String, Object?>{'displayPrice': price};
      case 'purchase':
        if (purchaseResult == 'success') owns = true;
        return purchaseResult;
      case 'sync':
        syncCalls++;
        return null;
    }
    return null;
  }
}

Map<String, Object?> tx(
  String build,
  DateTime date, {
  String env = 'Production',
  bool verified = true,
}) => <String, Object?>{
  'verified': verified,
  'originalAppVersion': build,
  'originalPurchaseDateMs': date.millisecondsSinceEpoch.toDouble(),
  'environment': env,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Section> library;
  late FakeStore store;

  setUpAll(() {
    library = BookCorpus.parse(
      File('assets/data/book_prayers.json').readAsStringSync(),
    );
    PrayerRepository.install(library);
  });

  tearDownAll(PrayerRepository.resetInstalled);

  setUp(() {
    store = FakeStore();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, store.handle);
    Entitlement.instance.debugReset();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    Entitlement.instance.debugReset();
  });

  final DateTime before = DateTime.utc(2026, 11, 1);
  final DateTime after = EntitlementRules.switchDate.add(
    const Duration(days: 1),
  );

  group('A4.4 grandfathering rule (pure)', () {
    bool legacy(
      String build,
      DateTime? date, {
      String env = 'Production',
      bool verified = true,
    }) => EntitlementRules.isLegacyBuyer(
      verified: verified,
      originalAppVersion: build,
      originalPurchaseDate: date,
      environment: env,
    );

    test('every paid build 1..8 is granted, whatever the date', () {
      for (int b = 1; b <= 8; b++) {
        expect(legacy('$b', after), isTrue, reason: 'build $b');
      }
      expect(EntitlementRules.lastPaidBuild, 8);
    });

    test('first free build (9) is granted only before SWITCH_DATE', () {
      expect(legacy('9', before), isTrue);
      expect(legacy('9', after), isFalse);
      expect(legacy('10', after), isFalse);
    });

    test('Sandbox/TestFlight "1.0" never uses the date rule', () {
      expect(legacy('1.0', before, env: 'Sandbox'), isFalse);
      expect(legacy('1.0', after, env: 'Sandbox'), isFalse);
      expect(legacy('1.0', before, env: 'Xcode'), isFalse);
    });

    test('unverified or missing data never grants', () {
      expect(legacy('3', before, verified: false), isFalse);
      expect(legacy('9', null), isFalse);
      expect(legacy('', null), isFalse);
    });

    test('a purchase grant stays until a verified revocation', () {
      expect(
        EntitlementRules.purchaseGrant(
          cached: false,
          owns: true,
          verifiedRevocation: false,
        ),
        isTrue,
      );
      expect(
        EntitlementRules.purchaseGrant(
          cached: true,
          owns: false,
          verifiedRevocation: false,
        ),
        isTrue,
      );
      expect(
        EntitlementRules.purchaseGrant(
          cached: true,
          owns: false,
          verifiedRevocation: true,
        ),
        isFalse,
      );
      expect(
        EntitlementRules.purchaseGrant(
          cached: false,
          owns: false,
          verifiedRevocation: false,
        ),
        isFalse,
      );
    });
  });

  group('A4.8 acceptance via the bridge', () {
    test(
      '1: fresh install after the switch, no purchase -> free tier',
      () async {
        store.appTransaction = tx('9', after);
        await Entitlement.instance.init();
        await Entitlement.instance.refresh();
        expect(Entitlement.instance.isComplete, isFalse);
        expect(Entitlement.instance.displayPrice, '£4.99');
      },
    );

    test('2: originalAppVersion "8" -> Complete, cached in Keychain', () async {
      store.appTransaction = tx('8', after);
      await Entitlement.instance.init();
      await Entitlement.instance.refresh();
      expect(Entitlement.instance.isComplete, isTrue);
      expect(Entitlement.instance.isLegacyBuyer, isTrue);
      expect(store.keychain['complete_legacy'], isTrue);
      expect(await Entitlement.instance.shouldShowLegacyNote(), isTrue);
      await Entitlement.instance.markLegacyNoteShown();
      expect(await Entitlement.instance.shouldShowLegacyNote(), isFalse);
    });

    test('3: later build bought before SWITCH_DATE -> Complete', () async {
      store.appTransaction = tx('9', before);
      await Entitlement.instance.init();
      await Entitlement.instance.refresh();
      expect(Entitlement.instance.isComplete, isTrue);
    });

    test(
      '4: buying unlocks immediately and survives relaunch offline',
      () async {
        store.appTransaction = tx('9', after);
        await Entitlement.instance.init();
        expect(await Entitlement.instance.buy(), PurchaseOutcome.success);
        expect(Entitlement.instance.isComplete, isTrue);
        // Relaunch offline: StoreKit cannot answer, cache still unlocks.
        Entitlement.instance.debugReset();
        store.appTransactionThrows = true;
        store.owns = false;
        await Entitlement.instance.init();
        expect(Entitlement.instance.isComplete, isTrue);
      },
    );

    test('5: reinstall then Restore -> Complete restored', () async {
      store.appTransaction = tx('9', after);
      await Entitlement.instance.init();
      expect(Entitlement.instance.isComplete, isFalse);
      store.owns = true; // after AppStore.sync the purchase is visible
      expect(await Entitlement.instance.restore(), isTrue);
      expect(store.syncCalls, 1);
    });

    test('5b: restore with nothing to find', () async {
      store.appTransaction = tx('9', after);
      await Entitlement.instance.init();
      expect(await Entitlement.instance.restore(), isFalse);
    });

    test(
      '6: Family Sharing member (entitlement present) -> Complete',
      () async {
        store.appTransaction = tx('12', after);
        store.owns = true;
        await Entitlement.instance.init();
        await Entitlement.instance.refresh();
        expect(Entitlement.instance.isComplete, isTrue);
      },
    );

    test(
      '7: AppTransaction throws with a cached legacy grant -> stays unlocked',
      () async {
        store.keychain['complete_legacy'] = true;
        store.appTransactionThrows = true;
        await Entitlement.instance.init();
        await Entitlement.instance.refresh(forceAppTransaction: true);
        expect(Entitlement.instance.isComplete, isTrue);
        expect(store.keychain['complete_legacy'], isTrue);
      },
    );

    test('8: refund removes an IAP-only grant, never a legacy grant', () async {
      store.appTransaction = tx('9', after);
      store.keychain['complete_purchase'] = true;
      store.revoked = true;
      await Entitlement.instance.init();
      await Entitlement.instance.refresh();
      expect(Entitlement.instance.isComplete, isFalse);

      Entitlement.instance.debugReset();
      store.keychain = <String, bool>{'complete_purchase': true};
      store.appTransaction = tx('5', after);
      await Entitlement.instance.init();
      await Entitlement.instance.refresh();
      expect(Entitlement.instance.isComplete, isTrue);
      expect(Entitlement.instance.hasPurchase, isFalse);
      expect(Entitlement.instance.isLegacyBuyer, isTrue);
    });

    test('pending and cancelled purchases do not unlock', () async {
      store.appTransaction = tx('9', after);
      await Entitlement.instance.init();
      store.purchaseResult = 'pending';
      expect(await Entitlement.instance.buy(), PurchaseOutcome.pending);
      store.purchaseResult = 'cancelled';
      expect(await Entitlement.instance.buy(), PurchaseOutcome.cancelled);
      expect(Entitlement.instance.isComplete, isFalse);
    });

    test('no bridge at all (MissingPlugin) -> free tier, no crash', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      await Entitlement.instance.init();
      await Entitlement.instance.refresh();
      expect(Entitlement.instance.isComplete, isFalse);
      expect(Entitlement.instance.productUnavailable, isTrue);
    });
  });

  group('A4.2 free tier', () {
    Prayer byId(String id) => library
        .expand((Section s) => s.needs)
        .expand((Need n) => n.prayers)
        .firstWhere((Prayer p) => p.bookId == id);

    final DateTime ordinary = DateTime(2026, 9, 15);

    test('Essential prayers chapter is free in full', () {
      final Set<String> free = FreeTier.alwaysFreeIds(library);
      for (int i = 1; i <= 21; i++) {
        expect(free, contains('cpl-${i.toString().padLeft(4, '0')}'));
      }
    });

    test(
      '1.2.1-chapters: Essential prayers chapter (21) plus the first prayer in every chapter',
      () {
        expect(FreeTier.essentialIds(library).length, 21);
        final Set<String> firsts = FreeTier.firstInChapterIds(library);
        expect(firsts.length, library.length);
        expect(firsts, hasLength(16));
        final Set<String> free = FreeTier.alwaysFreeIds(library);
        // 1.2.2 (QA TC-04): plus the first prayer of Anxiety, Grief and
        // Gratitude (the other Today topics are already chapter firsts): 39.
        expect(free, hasLength(39));
        expect(free, containsAll(firsts));
        expect(free, containsAll(<String>['cpl-0082', 'cpl-0106', 'cpl-0337']));
        expect(
          free,
          isNot(contains('cpl-0083')),
        ); // rest of Anxiety stays locked
        expect(free, isNot(contains('cpl-0107'))); // rest of Grief stays locked
        expect(free, contains('cpl-0001')); // first in Essential prayers
        expect(free, contains('cpl-0022')); // first in Strength
        expect(
          free,
          contains('cpl-0139'),
        ); // first in Physical Healing / Healing chapter
        expect(free, isNot(contains('cpl-0023')));
        expect(free, isNot(contains('cpl-0140')));
        expect(
          free,
          isNot(contains('cpl-0142')),
        ); // first of a later Healing need
        expect(
          free,
          contains('cpl-0613'),
        ); // first in the Times of Loss chapter
        expect(free, isNot(contains('cpl-0614')));
      },
    );

    test('locked outside the free set; prayer of the day always free', () {
      final Prayer healing2 = byId('cpl-0140');
      final Prayer potd = PrayerRepository.prayerForDay(ordinary)!;
      expect(FreeTier.isFree(potd, now: ordinary), isTrue);
      if (potd.bookId != 'cpl-0140') {
        expect(FreeTier.isFree(healing2, now: ordinary), isFalse);
      }
      expect(FreeTier.isFree(byId('cpl-0139'), now: ordinary), isTrue);
    });

    test('seasonal sections are no longer free in season (Complete)', () {
      final Prayer christmas = byId('cpl-0692');
      expect(FreeTier.isFree(christmas, now: DateTime(2026, 12, 1)), isFalse);
      expect(
        FreeTier.isFree(byId('cpl-0698'), now: DateTime(2027, 2, 20)),
        isFalse,
      );
      expect(LentEaster.isInSeason(DateTime(2027, 2, 10)), isTrue);
      expect(LentEaster.isInSeason(DateTime(2027, 4, 5)), isFalse);
    });

    test(
      'Advent Sundays and Christmas Day: seasonal prayer of the day, free',
      () {
        final Map<DateTime, String> expected = <DateTime, String>{
          DateTime(2026, 11, 29): 'cpl-0688',
          DateTime(2026, 12, 6): 'cpl-0689',
          DateTime(2026, 12, 13): 'cpl-0690',
          // Fourth Sunday: the Rorate caeli prayer, not the collect titled
          // for the First Sunday.
          DateTime(2026, 12, 20): 'cpl-0689',
          DateTime(2026, 12, 25): 'cpl-0691',
        };
        expected.forEach((DateTime day, String id) {
          final Prayer potd = PrayerRepository.prayerForDay(day)!;
          expect(potd.bookId, id, reason: '$day');
          expect(FreeTier.isFree(potd, now: day), isTrue);
        });
        // Other days keep the normal rotation.
        expect(
          AdventChristmas.prayerOfDayBookId(DateTime(2026, 11, 30)),
          isNull,
        );
        expect(
          AdventChristmas.prayerOfDayBookId(DateTime(2026, 11, 22)),
          isNull,
        );
        expect(
          AdventChristmas.prayerOfDayBookId(DateTime(2026, 12, 27)),
          isNull,
        );
        expect(
          AdventChristmas.prayerOfDayBookId(DateTime(2027, 11, 28)),
          'cpl-0688',
        );
      },
    );

    test('limits: one intention, favourites need Complete', () {
      expect(FreeTier.canAddIntention(current: 0, complete: false), isTrue);
      expect(FreeTier.canAddIntention(current: 1, complete: false), isFalse);
      expect(FreeTier.canAddIntention(current: 9, complete: true), isTrue);
      expect(FreeTier.canAddFavourite(current: 0, complete: false), isFalse);
      expect(FreeTier.canAddFavourite(current: 50, complete: true), isTrue);
    });
  });

  group('Lent & Easter section', () {
    test('built only from book units, in book order', () {
      final Section section = LentEaster.section(library)!;
      expect(section.name, AppStrings.lentEasterTitle);
      expect(section.needs.first.name, 'Prayer for Lent');
      expect(section.prayersInNeeds, 21);
      expect(
        section.needs.expand((Need n) => n.prayers).map((Prayer p) => p.bookId),
        LentEaster.bookIds,
      );
      expect(
        section.needs.first.prayers.map((Prayer p) => p.title),
        contains('Prayer of St. Ephrem the Syrian (Lenten Prayer)'),
      );
    });
  });

  group('A3.3 deep links', () {
    DeepLink? u(String s) => DeepLinks.parseUri(Uri.parse(s));

    test('need slugs map to the right chapter', () {
      final Map<String, String> expected = <String, String>{
        'healing': 'HEALING PRAYERS',
        'grief': 'TIMES OF LOSS PRAYERS',
        'anxiety': 'MENTAL AND EMOTIONAL WELLBEING PRAYERS',
        'strength': 'Strength, Courage and Endurance',
        'protection': 'PROTECTION PRAYERS',
        'family': 'Family and Relationships',
        'work': 'WORK AND FINANCES PRAYERS',
        'mary': 'Essential prayers',
      };
      expected.forEach((String slug, String chapter) {
        expect(
          u('catholicprayerlife://need/$slug'),
          DeepLink(LinkKind.need, slug),
        );
        expect(
          DeepLinks.sectionFor(slug, library)?.name,
          chapter,
          reason: slug,
        );
      });
    });

    test('all the plan routes parse, cold-start route strings too', () {
      expect(u('catholicprayerlife://advent'), const DeepLink(LinkKind.advent));
      expect(u('catholicprayerlife://lent'), const DeepLink(LinkKind.lent));
      expect(
        u('catholicprayerlife://intentions'),
        const DeepLink(LinkKind.intentions),
      );
      expect(u('catholicprayerlife://saved'), const DeepLink(LinkKind.saved));
      expect(u('catholicprayerlife://today'), const DeepLink(LinkKind.today));
      expect(
        u('catholicprayerlife://hub/prepare'),
        const DeepLink(LinkKind.page, 'prepare'),
      );
      expect(
        u('catholicprayerlife://church'),
        const DeepLink(LinkKind.page, 'church'),
      );
      expect(
        u('catholicprayerlife://moment'),
        const DeepLink(LinkKind.page, 'moment'),
      );
      expect(u('catholicprayerlife://hub/nowhere'), isNull);
      expect(
        u('catholicprayerlife:///need/grief'),
        const DeepLink(LinkKind.need, 'grief'),
      );
      expect(
        u('https://modernlife.studio/advent'),
        const DeepLink(LinkKind.advent),
      );
      expect(DeepLinks.parseRoute('/advent'), const DeepLink(LinkKind.advent));
      expect(
        DeepLinks.parseRoute('/need/healing'),
        const DeepLink(LinkKind.need, 'healing'),
      );
      expect(
        DeepLinks.parseRoute('catholicprayerlife://need/anxiety'),
        const DeepLink(LinkKind.need, 'anxiety'),
      );
    });

    test('unknown paths open home (null), never throw', () {
      for (final String s in <String>[
        '/',
        '',
        'catholicprayerlife://',
        'catholicprayerlife://need',
        'catholicprayerlife://need/unknown',
        'catholicprayerlife://settings',
        'https://example.com/advent',
        'https://modernlife.studio/privacy-policy',
        'mailto:x@y.z',
        '%%%',
      ]) {
        expect(DeepLinks.parseRoute(s), isNull, reason: s);
      }
      expect(AdventChristmas.matchesRoute('/advent'), isTrue);
    });
  });

  group('A4.3 paywall and locks (widgets)', () {
    Need healingNeed() => library
        .firstWhere((Section s) => s.name == 'HEALING PRAYERS')
        .needs
        .firstWhere(
          (Need n) => n.prayers.any((Prayer p) => !FreeTier.isFree(p)),
        );

    testWidgets('locked prayer shows the lock and the exact paywall', (
      WidgetTester tester,
    ) async {
      store.appTransaction = tx('9', after);
      await Entitlement.instance.init();
      await tester.pumpAndSettle();
      final Need need = healingNeed();
      final int lockedIndex = need.prayers.indexWhere(
        (Prayer p) => !FreeTier.isFree(p),
      );
      expect(lockedIndex, greaterThanOrEqualTo(0));
      await tester.pumpWidget(
        MaterialApp(
          home: PrayerDetailScreen(need: need, initialIndex: lockedIndex),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.lockedSheetBody), findsOneWidget);
      expect(
        find.text(
          AppStrings.unlockAllOnce(PrayerRepository.uniquePrayerCount, '£4.99'),
        ),
        findsOneWidget,
      );
      // No prayer text, listen or share for a locked prayer.
      expect(find.text(AppStrings.actListen), findsNothing);
      await tester.tap(find.byKey(const Key('locked-unlock')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('paywall')), findsOneWidget);
      expect(
        find.text(
          AppStrings.paywallHeadline(PrayerRepository.uniquePrayerCount),
        ),
        findsOneWidget,
      );
      expect(find.text(AppStrings.restorePurchases), findsOneWidget);
      expect(find.text('Not now'), findsOneWidget);
      expect(
        find.text(
          'Lifetime option: a one-time purchase charged to your Apple Account. It does not renew.',
        ),
        findsOneWidget,
      );
      expect(Entitlement.instance.paywallSeenThisSession, isTrue);
      // Buy in the sandbox: unlocks at once.
      await tester.tap(find.byKey(const Key('paywall-buy')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('paywall')), findsNothing);
      expect(find.text(AppStrings.lockedSheetBody), findsNothing);
      expect(find.text(AppStrings.actListen), findsOneWidget);
    });

    testWidgets('legacy buyer sees no lock anywhere', (
      WidgetTester tester,
    ) async {
      store.appTransaction = tx('6', after);
      await Entitlement.instance.init();
      await Entitlement.instance.refresh();
      final Need need = healingNeed();
      for (int i = 0; i < need.prayers.length; i++) {
        await tester.pumpWidget(
          MaterialApp(
            home: PrayerDetailScreen(
              key: ValueKey<int>(i),
              need: need,
              initialIndex: i,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.lockedSheetBody), findsNothing);
      }
    });

    testWidgets(
      'Settings shows the card and Restore; Complete shows Unlocked',
      (WidgetTester tester) async {
        store.appTransaction = tx('9', after);
        await Entitlement.instance.init();
        await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('settings-unlock')), findsOneWidget);
        expect(
          find.text(
            AppStrings.unlockAllOnce(
              PrayerRepository.uniquePrayerCount,
              '£4.99',
            ),
          ),
          findsOneWidget,
        );
        expect(find.text(AppStrings.restorePurchases), findsOneWidget);

        store.owns = true;
        await tester.tap(find.byKey(const Key('settings-restore')));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.completeUnlocked), findsOneWidget);
        expect(find.byKey(const Key('settings-unlock')), findsNothing);
      },
    );
  });
}
