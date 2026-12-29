import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/app_strings_l10n.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/core/unlock_copy.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/free_tier.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/upgrade_prompt.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/data/content_l10n.dart';
import 'package:catholic_prayer/screens/prayer_detail_screen.dart';
import 'package:catholic_prayer/screens/section_detail_screen.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:catholic_prayer/screens/onboarding_screen.dart';
import 'package:catholic_prayer/widgets/paywall_sheet.dart';
import 'package:catholic_prayer/widgets/upgrade_prompt_dialog.dart';
import 'helpers/onboarding_130.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Section> library;

  setUpAll(() {
    library = BookCorpus.parse(
      File('assets/data/book_prayers.json').readAsStringSync(),
    );
    PrayerRepository.install(library);
  });

  tearDownAll(PrayerRepository.resetInstalled);

  setUp(() {
    Entitlement.instance.debugReset();
    Entitlement.instance.debugSet(complete: false, price: '£4.99');
    UpgradePrompt.debugReset();
    UiCopy.debugSystemCode = null;
  });

  tearDown(() {
    Entitlement.instance.debugReset();
    UpgradePrompt.debugReset();
    UiCopy.debugSystemCode = null;
  });

  final DateTime day1 = DateTime(2026, 12, 2, 9);
  final DateTime day2 = DateTime(2026, 12, 3, 9);

  group('unique prayer count', () {
    test('matches the unique book ids in the shipped corpus', () {
      final Set<String> ids = <String>{};
      for (final Section s in library) {
        for (final Need n in s.needs) {
          for (final Prayer p in n.prayers) {
            if (p.bookId != null && p.bookId!.isNotEmpty) ids.add(p.bookId!);
          }
        }
      }
      expect(ids.length, 729);
      expect(PrayerRepository.uniquePrayerCount, 729);
    });
  });

  group('prompt frequency', () {
    test(
      'does not show before the third locked tap or the third prayer read',
      () {
        expect(
          UpgradePrompt.shouldShow(
            isComplete: false,
            lockedTaps: 2,
            prayersRead: 2,
            lastShownDay: null,
            today: UpgradePrompt.dayKey(day1),
            paywallSeenThisSession: false,
          ),
          isFalse,
        );
      },
    );

    test('shows after the third locked tap', () {
      expect(
        UpgradePrompt.shouldShow(
          isComplete: false,
          lockedTaps: 3,
          prayersRead: 0,
          lastShownDay: null,
          today: UpgradePrompt.dayKey(day1),
          paywallSeenThisSession: false,
        ),
        isTrue,
      );
    });

    test('shows after the third prayer read', () {
      expect(
        UpgradePrompt.shouldShow(
          isComplete: false,
          lockedTaps: 0,
          prayersRead: 3,
          lastShownDay: null,
          today: UpgradePrompt.dayKey(day1),
          paywallSeenThisSession: false,
        ),
        isTrue,
      );
    });

    test('never shows to someone who already has Complete', () {
      expect(
        UpgradePrompt.shouldShow(
          isComplete: true,
          lockedTaps: 5,
          prayersRead: 5,
          lastShownDay: null,
          today: UpgradePrompt.dayKey(day1),
          paywallSeenThisSession: false,
        ),
        isFalse,
      );
    });

    test('at most once a calendar day; 1.2.1 cap waits until day 3', () {
      expect(
        UpgradePrompt.shouldShow(
          isComplete: false,
          lockedTaps: 3,
          prayersRead: 0,
          lastShownDay: UpgradePrompt.dayKey(day1),
          today: UpgradePrompt.dayKey(day1),
          paywallSeenThisSession: false,
        ),
        isFalse,
      );
      expect(
        UpgradePrompt.shouldShow(
          isComplete: false,
          lockedTaps: 3,
          prayersRead: 0,
          lastShownDay: UpgradePrompt.dayKey(day1),
          today: UpgradePrompt.dayKey(day2),
          paywallSeenThisSession: false,
        ),
        isFalse,
      );
      expect(
        UpgradePrompt.shouldShow(
          isComplete: false,
          lockedTaps: 3,
          prayersRead: 0,
          lastShownDay: UpgradePrompt.dayKey(day1),
          today: UpgradePrompt.dayKey(day1.add(const Duration(days: 2))),
          paywallSeenThisSession: false,
        ),
        isTrue,
      );
    });

    test('does not show in a session that has already seen the paywall', () {
      expect(
        UpgradePrompt.shouldShow(
          isComplete: false,
          lockedTaps: 3,
          prayersRead: 3,
          lastShownDay: null,
          today: UpgradePrompt.dayKey(day1),
          paywallSeenThisSession: true,
        ),
        isFalse,
      );
    });

    test('recordLockedTap persists and qualifies on the third tap', () {
      UpgradePrompt.recordLockedTap(day1);
      UpgradePrompt.recordLockedTap(day1);
      expect(UpgradePrompt.pending, isFalse);
      expect(UpgradePrompt.lockedTaps, 2);
      UpgradePrompt.recordLockedTap(day1);
      expect(UpgradePrompt.lockedTaps, 3);
      expect(UpgradePrompt.pending, isTrue);
    });

    test('recordPrayerRead persists and qualifies on the third read', () {
      UpgradePrompt.recordPrayerRead(day1);
      UpgradePrompt.recordPrayerRead(day1);
      expect(UpgradePrompt.pending, isFalse);
      UpgradePrompt.recordPrayerRead(day1);
      expect(UpgradePrompt.prayersRead, 3);
      expect(UpgradePrompt.pending, isTrue);
    });

    test('does not record or qualify when Complete is already unlocked', () {
      Entitlement.instance.debugSet(complete: true, price: '£4.99');
      UpgradePrompt.recordLockedTap(day1);
      UpgradePrompt.recordPrayerRead(day1);
      UpgradePrompt.recordLockedTap(day1);
      UpgradePrompt.recordPrayerRead(day1);
      UpgradePrompt.recordLockedTap(day1);
      UpgradePrompt.recordPrayerRead(day1);
      expect(UpgradePrompt.lockedTaps, 0);
      expect(UpgradePrompt.prayersRead, 0);
      expect(UpgradePrompt.pending, isFalse);
      expect(UpgradePrompt.prepareToShow(day1), isFalse);
    });

    test('prepareToShow is once a day and marks the session', () {
      UpgradePrompt.recordLockedTap(day1);
      UpgradePrompt.recordLockedTap(day1);
      UpgradePrompt.recordLockedTap(day1);
      expect(UpgradePrompt.prepareToShow(day1), isTrue);
      expect(Entitlement.instance.paywallSeenThisSession, isTrue);
      expect(UpgradePrompt.lastShownDay, UpgradePrompt.dayKey(day1));
      Entitlement.instance.paywallSeenThisSession = false;
      expect(UpgradePrompt.prepareToShow(day1), isFalse);
      // 1.2.1 cap: not on day 2, yes on day 3.
      expect(UpgradePrompt.prepareToShow(day2), isFalse);
      Entitlement.instance.paywallSeenThisSession = false;
      expect(
        UpgradePrompt.prepareToShow(day1.add(const Duration(days: 2))),
        isTrue,
      );
    });

    test('1.2.1 cap: days 1, 3 and 7, then weekly', () {
      for (int i = 0; i < 3; i++) {
        UpgradePrompt.recordLockedTap(day1);
      }
      final List<int> shownOn = <int>[];
      for (int d = 0; d < 40; d++) {
        Entitlement.instance.paywallSeenThisSession = false;
        final DateTime now = day1.add(Duration(days: d));
        UpgradePrompt.recordPrayerRead(now);
        if (UpgradePrompt.prepareToShow(now)) shownOn.add(d + 1);
      }
      expect(shownOn, <int>[1, 3, 7, 14, 21, 28, 35]);
      expect(UpgradePrompt.shownCount, 7);
      expect(UpgradePrompt.firstShownDay, UpgradePrompt.dayKey(day1));
    });

    test('1.2.1 cap: a prompt shown under 1.2.0 counts as day 1', () {
      bool allows(int day) => UpgradePrompt.capAllows(
        firstShownDay: null,
        lastShownDay: '2026-12-02',
        shownCount: 0,
        today: UpgradePrompt.dayKey(DateTime(2026, 12, 1 + day)),
      );
      expect(allows(2), isFalse); // 3 Dec = day 2
      expect(allows(3), isTrue); // 4 Dec = day 3
      expect(
        UpgradePrompt.capAllows(
          firstShownDay: '2026-12-02',
          lastShownDay: '2026-12-04',
          shownCount: 2,
          today: '2026-12-07',
        ),
        isFalse, // day 6
      );
      expect(
        UpgradePrompt.capAllows(
          firstShownDay: '2026-12-02',
          lastShownDay: '2026-12-04',
          shownCount: 2,
          today: '2026-12-08',
        ),
        isTrue, // day 7
      );
      expect(
        UpgradePrompt.capAllows(
          firstShownDay: '2026-12-02',
          lastShownDay: '2026-12-08',
          shownCount: 3,
          today: '2026-12-14',
        ),
        isFalse, // 6 days after the last
      );
    });
  });

  group('locked-category unlock', () {
    Section healing() =>
        library.firstWhere((Section s) => s.name == 'HEALING PRAYERS');

    test('Healing is locked for a free user and free for Complete', () {
      final Section section = healing();
      expect(FreeTier.sectionIsLocked(section), isTrue);
      expect(section.needs.any(FreeTier.needIsLocked), isTrue);
      Entitlement.instance.debugSet(complete: true, price: '£4.99');
      // Lock helpers are about the content, not the entitlement; the
      // screen combines them. The helpers still report locked prayers.
      expect(FreeTier.sectionIsLocked(section), isTrue);
    });

    testWidgets('Unlock on a locked chapter opens the paywall naming it', (
      WidgetTester tester,
    ) async {
      final Section section = healing();
      await tester.pumpWidget(
        MaterialApp(home: SectionDetailScreen(section: section)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('section-unlock')), findsOneWidget);
      await tester.tap(find.byKey(const Key('section-unlock')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('paywall')), findsOneWidget);
      expect(find.text(PrayerL10n.chapter(section.name)), findsWidgets);
      expect(
        find.text(AppStrings.needPaywallBody(FreeTier.lockedInSection(section))),
        findsOneWidget,
      );
    });

    testWidgets('Unlock on a locked prayer opens the paywall naming its need', (
      WidgetTester tester,
    ) async {
      final Need need = healing().needs.firstWhere(FreeTier.needIsLocked);
      final int i = need.prayers.indexWhere((Prayer p) => !FreeTier.isFree(p));
      await tester.pumpWidget(
        MaterialApp(
          home: PrayerDetailScreen(need: need, initialIndex: i),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('locked-unlock')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('paywall')), findsOneWidget);
      expect(find.text(ContentL10n.needName(need.name)), findsWidgets);
      expect(
        find.text(AppStrings.needPaywallBody(FreeTier.lockedCount(need))),
        findsOneWidget,
      );
      expect(UpgradePrompt.lockedTaps, 1);
    });

    test('section rows carry no per-row Unlock (one per chapter, minimal)', () {
      expect(
        File('lib/screens/section_detail_screen.dart').readAsStringSync(),
        isNot(contains('need-unlock:')),
      );
    });

    testWidgets('Complete users do not see Unlock on a locked chapter', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugSet(complete: true, price: '£4.99');
      await tester.pumpWidget(
        MaterialApp(home: SectionDetailScreen(section: healing())),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('section-unlock')), findsNothing);
      expect(find.text(AppStrings.needUnlock), findsNothing);
    });
  });

  group('paywall ordering and welcome / settings buttons', () {
    testWidgets(
      'headline leads with the real count; Buy is first and largest; Restore stays visible',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(body: SingleChildScrollView(child: PaywallSheet())),
          ),
        );
        await tester.pumpAndSettle();
        final int count = PrayerRepository.uniquePrayerCount;
        expect(find.text(AppStrings.paywallHeadline(count)), findsOneWidget);
        expect(
          find.text(AppStrings.paywallBullets(count).first),
          findsOneWidget,
        );
        expect(find.byKey(const Key('paywall-buy')), findsOneWidget);
        expect(find.byKey(const Key('paywall-restore')), findsOneWidget);
        expect(find.text(AppStrings.restorePurchases), findsOneWidget);
        expect(find.byKey(const Key('paywall-dismiss')), findsOneWidget);

        final Rect buy = tester.getRect(find.byKey(const Key('paywall-buy')));
        final Rect restore = tester.getRect(
          find.byKey(const Key('paywall-restore')),
        );
        final Rect dismiss = tester.getRect(
          find.byKey(const Key('paywall-dismiss')),
        );
        expect(buy.top, lessThan(restore.top));
        expect(restore.top, lessThan(dismiss.top));
        expect(buy.width, greaterThanOrEqualTo(restore.width));
        expect(buy.height, greaterThanOrEqualTo(restore.height));
        expect(
          find.text(AppStrings.unlockAllOnce(count, '£4.99')),
          findsOneWidget,
        );
      },
    );

    testWidgets('Settings has a clear unlock button with count and price', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settings-unlock')), findsOneWidget);
      expect(
        find.text(
          AppStrings.unlockAllOnce(PrayerRepository.uniquePrayerCount, '£4.99'),
        ),
        findsOneWidget,
      );
      expect(find.text(AppStrings.restorePurchases), findsOneWidget);
    });

    testWidgets(
      'welcome leads with a prayer; the unlock waits until onboarding is done',
      (WidgetTester tester) async {
        final int count = PrayerRepository.uniquePrayerCount;
        Entitlement.instance.debugSet(complete: false, price: '£4.99');
        await openOnboarding(tester);
        expect(find.byKey(const Key('onboarding')), findsOneWidget);
        // 1.3.0: screen 1 is a prayer and the first candle, no price.
        expect(find.textContaining('£'), findsNothing);
        expect(find.byKey(const Key('onboarding-prayer')), findsOneWidget);
        await goToOnboardingReminder(
          tester,
          onStep: (String step) {
            // No payment before the prayer, questions and reminder choice.
            expect(find.textContaining('£'), findsNothing, reason: step);
            expect(
              find.text(AppStrings.unlockAllOnce(count, '£4.99')),
              findsNothing,
              reason: step,
            );
            expectNoOnboardingOffer(step);
            expect(find.byKey(const Key('onboarding-skip')), findsOneWidget);
          },
        );
        await tapOnboarding(tester, 'onboarding-not-now');
        expect(find.byType(PaywallSheet), findsOneWidget);
        expect(
          find.text(AppStrings.unlockAllOnce(count, '£4.99')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('paywall-dismiss')), findsOneWidget);
        await tester.pump(const Duration(seconds: 21));
        await tapOnboarding(tester, 'paywall-dismiss');
        expect(find.byType(OnboardingFlow), findsNothing);
      },
    );

    testWidgets(
      'soft prompt is easy to dismiss and never shown when already unlocked',
      (WidgetTester tester) async {
        final int count = PrayerRepository.uniquePrayerCount;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (BuildContext context) {
                return TextButton(
                  onPressed: () {
                    showDialog<void>(
                      context: context,
                      builder: (_) => const UpgradePromptDialog(),
                    );
                  },
                  child: const Text('open'),
                );
              },
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('upgrade-prompt')), findsOneWidget);
        expect(find.text(AppStrings.upgradePromptBody(count)), findsOneWidget);
        expect(find.byKey(const Key('upgrade-prompt-dismiss')), findsOneWidget);
        await tester.tap(find.byKey(const Key('upgrade-prompt-dismiss')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('upgrade-prompt')), findsNothing);

        Entitlement.instance.debugSet(complete: true, price: '£4.99');
        UpgradePrompt.recordLockedTap(day1);
        UpgradePrompt.recordLockedTap(day1);
        UpgradePrompt.recordLockedTap(day1);
        expect(
          UpgradePromptDialog.maybeStartOnHome(
            tester.element(find.text('open')),
            day1,
          ),
          isFalse,
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('upgrade-prompt')), findsNothing);
      },
    );

    testWidgets(
      'price falls back to £4.99 when the store product has not loaded',
      (WidgetTester tester) async {
        Entitlement.instance.debugSet(complete: false);
        expect(Entitlement.instance.displayPrice, isNull);
        expect(AppStrings.displayPriceOrFallback(null), '£4.99');
        await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
        await tester.pumpAndSettle();
        expect(
          find.text(
            AppStrings.unlockAllOnce(
              PrayerRepository.uniquePrayerCount,
              '£4.99',
            ),
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('localisation', () {
    test(
      'new upgrade strings exist in all five languages with the same placeholders',
      () {
        const List<String> keys = <String>[
          'needUnlock',
          'upgradePromptTitle',
          'upgradePromptBody',
          'onboardBody',
        ];
        final RegExp ph = RegExp(r'\{\d\}');
        final Map<String, Set<String>> english = <String, Set<String>>{
          'needUnlock': <String>{},
          'upgradePromptTitle': <String>{},
          'upgradePromptBody': <String>{'{0}'},
          'onboardBody': <String>{'{0}'},
        };
        // English source (via the public API, language en).
        UiCopy.debugSystemCode = 'en';
        expect(ph.allMatches(AppStrings.unlockAllOnce(1, 'x')).length, 0);
        expect(AppStrings.unlockAllOnce(729, '£4.99'), contains('729'));
        expect(AppStrings.unlockAllOnce(729, '£4.99'), contains('£4.99'));
        for (final String code in <String>['es', 'fr', 'pt', 'it']) {
          final Map<String, String> table = appStringsL10n[code]!;
          for (final String key in keys) {
            expect(table.containsKey(key), isTrue, reason: '$code $key');
            expect(table[key]!.trim(), isNotEmpty, reason: '$code $key');
            expect(
              ph.allMatches(table[key]!).map((Match m) => m[0]!).toSet(),
              english[key],
              reason: '$code $key',
            );
          }
          // 1.2.1: the unlock wording lives in UnlockCopy, same placeholders
          // as English, translated (not English), never labelled machine.
          for (final String key in UnlockCopy.keys) {
            final String en = UnlockCopy.raw(key, 'en');
            final String t = UnlockCopy.raw(key, code);
            expect(t.trim(), isNotEmpty, reason: '$code $key');
            expect(t, isNot(en), reason: '$code $key');
            expect(
              ph.allMatches(t).map((Match m) => m[0]!).toSet(),
              ph.allMatches(en).map((Match m) => m[0]!).toSet(),
              reason: '$code $key',
            );
            expect(t.toLowerCase(), isNot(contains('machine')));
          }
          expect(
            UnlockCopy.raw('bullets', code).split('\n\n').length,
            UnlockCopy.raw('bullets', 'en').split('\n\n').length,
          );
          expect(
            table['upgradePromptBody']!.toLowerCase(),
            isNot(contains('machine')),
          );
        }
      },
    );
  });
}
