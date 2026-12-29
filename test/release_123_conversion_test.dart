import 'dart:async';
import 'dart:io';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/strings_128.dart';
import 'package:catholic_prayer/core/subscription_strings.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/data/unlock_moments.dart';
import 'package:catholic_prayer/screens/complete_compare_screen.dart';
import 'package:catholic_prayer/widgets/complete_gate.dart';
import 'package:catholic_prayer/widgets/paywall_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:catholic_prayer/data/personalisation.dart';
import 'helpers/onboarding_130.dart';

const List<String> _langs = <String>['en', 'es', 'fr', 'pt', 'it'];

const List<String> _banned = <String>[
  ' ai ',
  'artificial',
  'streak',
  'racha',
  'série de',
  'sequência',
  'points',
  'puntos',
  'punti',
  'pontos',
  'hurry',
  'last chance',
  'limited time',
  'missed',
  'miss out',
  'don\'t',
  'guilt',
  'only today',
  'perdiste',
  'manqué',
];

const List<Size> _phones = <Size>[
  Size(375, 667),
  Size(393, 852),
  Size(430, 932),
];

const MethodChannel _channel = MethodChannel('prayerlife/entitlement');

String? _purchaseResult;

void _fakeStore() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, (MethodCall call) async {
        switch (call.method) {
          case 'purchase':
            return _purchaseResult;
          case 'ownership':
            return <String, Object>{'owns': false, 'revoked': false};
          default:
            return null;
        }
      });
}

void _phone(WidgetTester tester, Size size) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<BuildContext> _host(WidgetTester tester) async {
  late BuildContext ctx;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (BuildContext c) {
          ctx = c;
          return const Scaffold();
        },
      ),
    ),
  );
  return ctx;
}

Future<void> _scrollTo(WidgetTester tester, Finder f) async {
  for (int i = 0; i < 40 && f.evaluate().isEmpty; i++) {
    await tester.drag(
      find.byKey(const Key('complete-compare-list')),
      const Offset(0, -120),
    );
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

Future<void> _scrollUpTo(WidgetTester tester, Finder f) async {
  for (int i = 0; i < 40 && f.evaluate().isEmpty; i++) {
    await tester.drag(
      find.byKey(const Key('complete-compare-list')),
      const Offset(0, 160),
    );
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
  });

  setUp(() {
    AppStorage.debugClearMemory();
    NotificationService.instance.debugReset();
    Entitlement.instance.debugReset();
    UnlockMoments.debugReset();
    _purchaseResult = null;
    _fakeStore();
  });

  tearDown(() => UiCopy.debugSystemCode = null);

  group('1.2.3 strings', () {
    test('every key exists in all five languages, none empty', () {
      final Set<String> en = strings128['en']!.keys.toSet();
      for (final String l in _langs) {
        expect(strings128[l]!.keys.toSet(), en, reason: l);
        for (final String v in strings128[l]!.values) {
          expect(v.trim(), isNotEmpty, reason: l);
        }
      }
    });

    test('no AI, streak, points, guilt or pushy wording', () {
      for (final String l in _langs) {
        for (final MapEntry<String, String> e in strings128[l]!.entries) {
          final String v = ' ${e.value.toLowerCase()} ';
          for (final String b in _banned) {
            expect(v.contains(b), isFalse, reason: '$l ${e.key}: $b');
          }
        }
      }
    });

    test('every unlock reason has a benefit line in every language', () {
      for (final String l in _langs) {
        UiCopy.debugSystemCode = l;
        for (final UnlockReason r in UnlockReason.values) {
          expect(
            strings128[l]!['why_${r.name}'],
            isNotNull,
            reason: '$l ${r.name}',
          );
          expect(UnlockMoments.benefit(r), isNot(startsWith('why_')));
        }
      }
    });

    test(
      'pay-once line: live price, then UK/US fallback, never a wrong currency',
      () {
        for (final String l in _langs) {
          UiCopy.debugSystemCode = l;
          expect(
            UnlockMoments.payOnceLine('4,99 €', region: 'FR'),
            contains('4,99 €'),
          );
          expect(
            UnlockMoments.payOnceLine(null, region: 'GB'),
            contains('£4.99'),
          );
          expect(
            UnlockMoments.payOnceLine(null, region: 'US'),
            contains(r'$4.99'),
          );
          final String other = UnlockMoments.payOnceLine(null, region: 'DE');
          expect(other, S128.t('payOnceNoPrice'));
          expect(other.contains('£') || other.contains(r'$'), isFalse);
        }
      },
    );
  });

  group('third-saved moment', () {
    final DateTime now = DateTime(2026, 12, 12);
    bool offer({
      bool complete = false,
      int count = 3,
      bool shown = false,
      String? dismissed,
    }) => UnlockMoments.shouldOfferMilestone(
      isComplete: complete,
      savedCount: count,
      alreadyShown: shown,
      lastDismissedDay: dismissed,
      now: now,
    );

    test('third only, never for Complete, once, with a cooldown', () {
      expect(offer(), isTrue);
      expect(offer(count: 2), isFalse);
      expect(offer(count: 4), isFalse);
      expect(offer(complete: true), isFalse);
      expect(offer(shown: true), isFalse);
      expect(offer(dismissed: '2026-12-05'), isFalse);
      expect(offer(dismissed: '2026-11-20'), isTrue);
    });

    test('marks shown, so it never repeats; hidden when Complete', () {
      Entitlement.instance.debugSet(complete: false);
      expect(
        UnlockMoments.takeMilestone(UnlockReason.favourites, 3, now),
        isTrue,
      );
      expect(
        UnlockMoments.takeMilestone(UnlockReason.favourites, 3, now),
        isFalse,
      );
      expect(
        UnlockMoments.takeMilestone(UnlockReason.intentions, 3, now),
        isTrue,
      );
      UnlockMoments.debugReset();
      Entitlement.instance.debugSet(complete: true);
      expect(
        UnlockMoments.takeMilestone(UnlockReason.intentions, 3, now),
        isFalse,
      );
    });

    for (final UnlockReason kind in <UnlockReason>[
      UnlockReason.favourites,
      UnlockReason.intentions,
    ]) {
      final String n = kind.name;
      testWidgets('third $n: gentle sheet once, one-tap dismiss, then quiet', (
        WidgetTester tester,
      ) async {
        Entitlement.instance.debugSet(complete: false, price: '£4.99');
        final BuildContext ctx = await _host(tester);
        unawaited(maybeOfferSavedMoment(ctx, kind, 3, now: now));
        await tester.pumpAndSettle();
        expect(find.text(S128.t('milestone_$n')), findsOneWidget);
        expect(find.text(UnlockMoments.benefit(kind)), findsOneWidget);
        await tester.ensureVisible(find.byKey(const Key('paywall-dismiss')));
        await tester.tap(find.byKey(const Key('paywall-dismiss')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('paywall')), findsNothing);
        expect(AppStorage.getStr(UnlockMoments.dismissedDayKey), '2026-12-12');
        unawaited(maybeOfferSavedMoment(ctx, kind, 3, now: now));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('paywall')), findsNothing);
      });
    }
  });

  group('contextual unlock sheet', () {
    for (final UnlockReason reason in <UnlockReason>[
      UnlockReason.novena,
      UnlockReason.prayer,
      UnlockReason.prayWithMe,
      UnlockReason.feature,
    ]) {
      final String n = reason.name;
      for (final String l in _langs) {
        testWidgets('[$l] locked $n: benefit, live price, Restore, compare', (
          WidgetTester tester,
        ) async {
          UiCopy.debugSystemCode = l;
          _phone(tester, const Size(375, 667));
          Entitlement.instance.debugSet(complete: false, price: '£4.99');
          bool opened = false;
          final BuildContext ctx = await _host(tester);
          unawaited(
            openIfComplete(
              ctx,
              lockedBody: 'Locked',
              reason: reason,
              open: () => opened = true,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text(UnlockMoments.benefit(reason)), findsOneWidget);
          expect(
            find.text(SubscriptionStrings.t('lifetime', '£4.99')),
            findsOneWidget,
          );
          expect(find.byKey(const Key('paywall-restore')), findsOneWidget);
          expect(find.byKey(const Key('paywall-compare')), findsOneWidget);
          await tester.ensureVisible(find.byKey(const Key('paywall-dismiss')));
          await tester.tap(find.byKey(const Key('paywall-dismiss')));
          await tester.pumpAndSettle();
          expect(opened, isFalse);
        });
      }
    }

    testWidgets('Complete owners go straight through', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugSet(complete: true);
      bool opened = false;
      final BuildContext ctx = await _host(tester);
      await openIfComplete(
        ctx,
        lockedBody: 'x',
        reason: UnlockReason.novena,
        open: () => opened = true,
      );
      await tester.pumpAndSettle();
      expect(opened, isTrue);
      expect(find.byKey(const Key('paywall')), findsNothing);
    });

    testWidgets('compare link opens the comparison', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugSet(complete: false, price: '£4.99');
      final BuildContext ctx = await _host(tester);
      unawaited(PaywallSheet.show(ctx, reason: UnlockReason.prayer));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('paywall-compare')));
      await tester.tap(find.byKey(const Key('paywall-compare')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('complete-compare')), findsOneWidget);
    });
  });

  group('What is in Prayer Life Complete', () {
    for (final String l in _langs) {
      for (final Size size in _phones) {
        final String dims = '${size.width.toInt()}x${size.height.toInt()}';
        testWidgets('[$l] $dims: no overflow, every row, price, buy, restore', (
          WidgetTester tester,
        ) async {
          UiCopy.debugSystemCode = l;
          _phone(tester, size);
          Entitlement.instance.debugSet(complete: false, price: '£4.99');
          await tester.pumpWidget(
            const MaterialApp(home: CompleteCompareScreen()),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text(S128.t('compareTitle')), findsOneWidget);
          final Set<String> seen = <String>{};
          final List<CompareRow> rows = CompleteCompareScreen.rows(
            PrayerRepository.uniquePrayerCount,
          );
          for (int i = 0; i < 20; i++) {
            for (final CompareRow r in rows) {
              if (find.text(r.label).evaluate().isNotEmpty) seen.add(r.label);
            }
            await tester.drag(
              find.byKey(const Key('complete-compare-list')),
              const Offset(0, -120),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
          expect(seen.length, rows.length);
          await _scrollUpTo(tester, find.byKey(const Key('compare-pay-once')));
          expect(
            find.text(SubscriptionStrings.t('lifetime', '£4.99')),
            findsOneWidget,
          );
          expect(find.byKey(const Key('compare-buy')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('owned: thank-you line, no buy button', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugSet(complete: true);
      await tester.pumpWidget(const MaterialApp(home: CompleteCompareScreen()));
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.byKey(const Key('compare-owned')));
      expect(find.byKey(const Key('compare-buy')), findsNothing);
    });

    testWidgets('price not loaded: fallback line, buy waits for StoreKit', (
      WidgetTester tester,
    ) async {
      UnlockMoments.debugRegion = 'US';
      Entitlement.instance.debugSet(complete: false);
      await tester.pumpWidget(const MaterialApp(home: CompleteCompareScreen()));
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.byKey(const Key('compare-pay-once')));
      expect(
        find.text(SubscriptionStrings.t('lifetimeNoPrice')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('compare-buy')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('compare-message')), findsNothing);
    });

    for (final String result in <String>['pending', 'failed', 'cancelled']) {
      testWidgets('purchase $result', (WidgetTester tester) async {
        _purchaseResult = result;
        Entitlement.instance.debugSet(complete: false, price: '£4.99');
        await tester.pumpWidget(
          const MaterialApp(home: CompleteCompareScreen()),
        );
        await tester.pumpAndSettle();
        await _scrollTo(tester, find.byKey(const Key('compare-buy')));
        await tester.tap(find.byKey(const Key('compare-buy')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('compare-message')),
          result == 'cancelled' ? findsNothing : findsOneWidget,
        );
      });
    }

    testWidgets('purchase success unlocks and shows the thank-you', (
      WidgetTester tester,
    ) async {
      _purchaseResult = 'success';
      Entitlement.instance.debugReset();
      Entitlement.instance.debugSet(price: '£4.99');
      await tester.pumpWidget(const MaterialApp(home: CompleteCompareScreen()));
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.byKey(const Key('compare-buy')));
      await tester.tap(find.byKey(const Key('compare-buy')));
      await tester.pumpAndSettle();
      expect(Entitlement.instance.isComplete, isTrue);
      await _scrollTo(tester, find.byKey(const Key('compare-owned')));
      expect(find.byKey(const Key('compare-owned')), findsOneWidget);
    });

    testWidgets('restore with nothing to restore says so', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugSet(complete: false, price: '£4.99');
      await tester.pumpWidget(const MaterialApp(home: CompleteCompareScreen()));
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.byKey(const Key('compare-restore')));
      await tester.tap(find.byKey(const Key('compare-restore')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('compare-message')), findsOneWidget);
    });
  });

  group('first session', () {
    for (final String l in _langs) {
      testWidgets('[$l] a prayer and the first candle come before Complete', (
        WidgetTester tester,
      ) async {
        UiCopy.debugSystemCode = l;
        _phone(tester, const Size(375, 667));
        await openOnboarding(tester);
        expect(find.text(S128.t('obPrayer')), findsOneWidget);
        expect(find.textContaining('Complete'), findsNothing);
        expect(find.textContaining('£'), findsNothing);
        expect(find.byKey(const Key('onboarding-skip')), findsOneWidget);
        await tapOnboarding(tester, 'onboarding-pray');
        expect(find.byKey(const Key('onboarding-lit')), findsOneWidget);
        expect(Personalisation.firstPrayerDone, isTrue);
        expect(SpiritualDays.load().length, 1);
        expect(tester.takeException(), isNull);
        await tapOnboarding(tester, 'onboarding-continue');
        expect(find.byKey(const Key('onboarding-heart')), findsOneWidget);
        await tapOnboarding(tester, 'onboarding-heart-peace');
        expect(find.byKey(const Key('onboarding-time-of-day')), findsOneWidget);
        await tapOnboarding(tester, 'onboarding-time-morning');
        expect(find.byKey(const Key('onboarding-prayer-type')), findsOneWidget);
        await tapOnboarding(tester, 'onboarding-type-short');
        expect(find.byKey(const Key('onboarding-when')), findsOneWidget);
        expect(find.textContaining('Complete'), findsNothing);
        expect(find.textContaining('£'), findsNothing);
        expectNoOnboardingOffer();
        await tapOnboarding(tester, 'onboarding-not-now');
        expect(find.byType(PaywallSheet), findsOneWidget);
        await tester.pump(const Duration(seconds: 21));
        await tapOnboarding(tester, 'paywall-dismiss');
        expect(find.byType(PaywallSheet), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
