import 'dart:convert';
import 'dart:io';

import 'package:catholic_prayer/core/app_colors.dart';
import 'package:catholic_prayer/core/liturgical_theme.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/church_calendar.dart';
import 'package:catholic_prayer/data/cloud_sync.dart';
import 'package:catholic_prayer/data/prayer_chain.dart';
import 'package:catholic_prayer/data/prayer_streak.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/saintle/saintle_controller.dart';
import 'package:catholic_prayer/saintle/saintle_game.dart';
import 'package:catholic_prayer/screens/prayer_chain_detail_screen.dart';
import 'package:catholic_prayer/widgets/prayer_chain_slot.dart';
import 'package:catholic_prayer/widgets/prayer_days_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime dec(int d) => DateTime(2026, 12, d);

Set<DateTime> set(List<int> days) => <DateTime>{
  for (final int d in days) dec(d),
};

PrayerChainHistory hist(List<int> days, int today) =>
    PrayerChain.history(dec(today), prayed: set(days));

String legacy(List<int> days) => jsonEncode(<Object>[
  for (final int d in days)
    <String, String>{'day': SpiritualDays.dayKey(dec(d))},
]);

double contrast(Color a, Color b) {
  final double x = a.computeLuminance();
  final double y = b.computeLuminance();
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

class _Cloud implements CloudStore {
  final Map<String, String> data = <String, String>{};
  @override
  Future<Map<String, String>> getAll(List<String> keys) async =>
      <String, String>{
        for (final String k in keys)
          if (data[k] != null) k: data[k]!,
      };
  @override
  Future<bool> setAll(Map<String, String> values) async {
    data.addAll(values);
    return true;
  }

  @override
  set onExternalChange(void Function(List<String> keys, bool quota)? f) {}
}

Future<void> reset() async {
  AppStorage.debugClearMemory();
  SharedPreferences.setMockInitialValues(<String, Object>{});
  await AppStorage.init();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await reset();
    UiCopy.debugSystemCode = 'en';
  });

  tearDown(() {
    UiCopy.debugSystemCode = null;
    AppColors.dark = false;
    SaintleController.instance.debugSet(null);
    SaintleController.instance.debugNow = null;
  });

  group('prayer chain history', () {
    test('empty history', () {
      final PrayerChainHistory h = hist(<int>[], 10);
      expect(h.current, 0);
      expect(h.best, 0);
      expect(h.total, 0);
      expect(h.kindOf(dec(10)), ChainDayKind.open);
      expect(h.kindOf(dec(9)), ChainDayKind.missed);
      expect(h.kindOf(dec(11)), ChainDayKind.future);
      expect(h.nextMilestone, 7);
    });

    test('two mercy days keep the chain without adding to it', () {
      final PrayerChainHistory h = hist(<int>[1, 2, 4, 6, 7], 7);
      expect(h.current, 5);
      expect(h.best, 5);
      expect(h.mercy, set(<int>[3, 5]));
      expect(h.kindOf(dec(3)), ChainDayKind.mercy);
      expect(h.kindOf(dec(5)), ChainDayKind.mercy);
      expect(h.kindOf(dec(4)), ChainDayKind.prayed);
      expect(h.state.mercyLeft, 0);
    });

    test('the third miss in seven days ends the chain', () {
      final PrayerChainHistory open = hist(<int>[1, 2, 4, 6], 7);
      expect(open.current, 4, reason: 'today is still open');

      final PrayerChainHistory ended = hist(<int>[1, 2, 4, 6], 8);
      expect(ended.current, 0);
      expect(ended.state.welcomeBack, isTrue);
      expect(ended.best, 4);
      expect(ended.total, 4);
      expect(ended.kindOf(dec(7)), ChainDayKind.missed);

      final PrayerChainHistory fresh = hist(<int>[1, 2, 4, 6, 8], 8);
      expect(fresh.current, 1);
      expect(fresh.best, 4);
      expect(fresh.total, 5);
    });

    test('mercy days return once the rolling week has passed', () {
      // Misses on 2 and 4, then on 9, which is seven days after 2.
      expect(hist(<int>[1, 3, 5, 6, 7, 8, 10], 10).current, 7);
      // A miss on 8 is still within seven days of the miss on 2.
      expect(hist(<int>[1, 3, 5, 6, 7, 9], 9).current, 1);
    });

    test('trailing mercy days and today', () {
      final PrayerChainHistory h = hist(<int>[1, 2, 3], 6);
      expect(h.current, 3);
      expect(h.mercy, set(<int>[4, 5]));
      expect(h.kindOf(dec(6)), ChainDayKind.open);
      expect(hist(<int>[1, 2, 3], 7).current, 0);
    });

    test('last 30 days and milestones', () {
      final PrayerChainHistory h = PrayerChain.history(
        DateTime(2027, 1, 5),
        prayed: <DateTime>{
          for (int i = 1; i <= 30; i++) dec(i),
          DateTime(2027, 2, 1),
        },
      );
      final List<DateTime> last = h.lastDays(30);
      expect(last.length, 30);
      expect(last.first, DateTime(2026, 12, 7));
      expect(last.last, DateTime(2027, 1, 5));
      expect(h.total, 30);
      expect(h.nextMilestone, 100);
      expect(PrayerChainHistory.milestones, <int>[7, 30, 100, 365]);
    });

    test('Journey counts the same as Home for every pattern', () {
      for (int mask = 0; mask < 512; mask++) {
        final Set<String> keys = <String>{
          for (int i = 0; i < 9; i++)
            if (mask & (1 << i) != 0) SpiritualDays.dayKey(dec(i + 1)),
        };
        for (final int today in <int>[9, 10, 12]) {
          final PrayerChainHistory h = PrayerChain.history(
            dec(today),
            prayed: PrayerChain.prayedDays(keys),
          );
          final PrayerStreak s = PrayerStreak.fromDays(keys, dec(today));
          expect(s.days, h.current, reason: 'mask $mask today $today');
          expect(s.prayedToday, h.prayed.contains(dec(today)));
          expect(s.hasPrayed, keys.isNotEmpty);
        }
      }
    });

    test('playing Saintle does not add a day to the prayer chain', () async {
      SpiritualDays.record(dec(30));
      final SaintleController c = SaintleController.instance;
      final SaintleDaily daily = SaintleDaily.decode(
        File('assets/data/saintle.json').readAsStringSync(),
      );
      final DateTime now = DateTime(2026, 12, 31, 12);
      c.debugSet(daily);
      c.debugNow = () => now;
      c.guess(c.game!.day, c.game!.answer.id);
      expect(c.streak.played(now), isTrue);

      expect(SpiritualDays.load(), <String>{'2026-12-30'});
      expect(PrayerChain.history(now).current, 1);
      expect(PrayerChain.history(now).kindOf(now), ChainDayKind.open);
      expect(PrayerStreak.current(now).days, 1);
      expect(PrayerStreak.current(now).prayedToday, isFalse);
    });
  });

  group('best chain carry-over', () {
    test('existing prayer history gives the first best chain', () {
      final String old = legacy(<int>[1, 2, 3, 4, 5, 6, 20, 21]);
      AppStorage.setStr(SpiritualDays.key, old);
      expect(PrayerChain.storedBest, 0);

      final PrayerChainHistory h = PrayerChain.history(dec(21));
      expect(PrayerChain.bestChain(h), 6);
      expect(PrayerChain.storedBest, 6);
      expect(h.current, 2);
      expect(AppStorage.getStr(SpiritualDays.key), old);
    });

    test('the best chain never goes down and grows with a longer chain', () {
      AppStorage.setStr(SpiritualDays.key, legacy(<int>[1, 2, 3, 4]));
      expect(PrayerChain.bestChain(PrayerChain.history(dec(4))), 4);

      PrayerChainHistory later = PrayerChain.history(dec(20));
      expect(later.current, 0);
      expect(PrayerChain.bestChain(later), 4);

      SpiritualDays.record(dec(20));
      expect(PrayerChain.bestChain(PrayerChain.history(dec(20))), 4);
      for (int d = 21; d <= 24; d++) {
        SpiritualDays.record(dec(d));
      }
      expect(PrayerChain.bestChain(PrayerChain.history(dec(24))), 5);

      // A larger best kept after older days were pruned is retained.
      AppStorage.setStr(SpiritualDays.key, legacy(<int>[24]));
      expect(PrayerChain.bestChain(PrayerChain.history(dec(24))), 5);
    });

    test('a damaged saved best falls back to the history', () {
      AppStorage.setStr(SpiritualDays.key, legacy(<int>[1, 2]));
      AppStorage.writeTypedQuiet(PrayerChain.bestKey, 'damaged');
      expect(PrayerChain.bestChain(PrayerChain.history(dec(2))), 2);
    });

    test(
      'best chain syncs beside prayed days and keeps the larger value',
      () async {
        final _Cloud cloud = _Cloud();
        int clock = 1000;
        AppStorage.setStr(SpiritualDays.key, legacy(<int>[1, 2, 3, 4]));
        PrayerChain.bestChain(PrayerChain.history(dec(4)));

        CloudSync sync = CloudSync(store: cloud, clock: () => clock);
        await sync.start();
        await sync.syncNow();
        sync.debugStop();
        expect(
          cloud.data.keys,
          containsAll(<String>[
            'pl.sync.candledays',
            'pl.sync.prayerchainbest',
          ]),
        );
        expect(
          SyncDoc.decode(
            cloud.data['pl.sync.prayerchainbest'],
          )!.records['best']!.value,
          '4',
        );

        // A second device has a smaller, newer value.
        await reset();
        clock = 2000;
        AppStorage.setInt(PrayerChain.bestKey, 2);
        SpiritualDays.record(dec(21));
        sync = CloudSync(store: cloud, clock: () => clock);
        await sync.start();
        await sync.syncNow();
        sync.debugStop();
        expect(PrayerChain.storedBest, 4);
        expect(
          SyncDoc.decode(
            cloud.data['pl.sync.prayerchainbest'],
          )!.records['best']!.value,
          '4',
        );
        expect(SpiritualDays.load().length, 5);
        expect(CloudSync.isSyncedKey(PrayerChain.bestKey), isTrue);
      },
    );
  });

  group('prayer chain screens', () {
    testWidgets('home chain opens the detail screen and keeps its keys', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      AppStorage.setStr(
        SpiritualDays.key,
        legacy(<int>[0, 1, 2, 3, 4, 5, 6, 20, 22, 23]),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: PrayerChainSlot(now: dec(23))),
        ),
      );
      expect(find.byKey(const Key('prayer-chain-slot')), findsOneWidget);
      expect(find.byKey(const Key('prayer-chain-headline')), findsOneWidget);
      expect(find.byKey(const Key('prayer-chain-mercy')), findsOneWidget);

      await tester.tap(find.byKey(const Key('prayer-chain-slot')));
      await tester.pumpAndSettle();
      expect(find.byType(PrayerChainDetailScreen), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('chain-current'))).data,
        '3',
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('chain-best'))).data,
        '7',
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('chain-total'))).data,
        '10',
      );
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('24 Nov – 23 Dec'), findsOneWidget);

      await tester.tap(find.byKey(const Key('chain-prev-month')));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);
      await tester.tap(find.byKey(const Key('chain-next-month')));
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsOneWidget);

      await tester.tap(find.byKey(const Key('chain-detail-back')));
      await tester.pumpAndSettle();
      expect(find.byType(PrayerChainDetailScreen), findsNothing);

      PrayerChain.setShown(false);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrayerChainSlot(key: const Key('again'), now: dec(23)),
          ),
        ),
      );
      expect(find.byKey(const Key('prayer-chain-slot')), findsNothing);
    });

    testWidgets('Journey card shows the home chain count', (
      WidgetTester tester,
    ) async {
      AppStorage.setStr(SpiritualDays.key, legacy(<int>[20, 21]));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: <Widget>[
                PrayerChainSlot(now: dec(24)),
                PrayerDaysCard(now: dec(24)),
              ],
            ),
          ),
        ),
      );
      expect(find.text('2 days prayed'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('prayer-chain-headline')))
            .data,
        '2 days of prayer',
      );
      await tester.tap(find.byKey(const Key('journey-mark-prayed')));
      await tester.pumpAndSettle();
      expect(find.text('3 days prayed'), findsOneWidget);
    });
  });

  group('liturgical palettes', () {
    test('each season maps to its colours', () {
      final Map<DateTime, LiturgicalLook> expected = <DateTime, LiturgicalLook>{
        DateTime(2026, 11, 28): LiturgicalLook.ordinary,
        DateTime(2026, 11, 29): LiturgicalLook.advent,
        DateTime(2026, 12, 13): LiturgicalLook.rose, // Gaudete
        DateTime(2026, 12, 14): LiturgicalLook.advent,
        DateTime(2026, 12, 24): LiturgicalLook.advent,
        DateTime(2026, 12, 25): LiturgicalLook.christmas,
        DateTime(2027, 1, 6): LiturgicalLook.christmas,
        DateTime(2027, 1, 7): LiturgicalLook.ordinary,
        DateTime(2027, 2, 9): LiturgicalLook.ordinary,
        DateTime(2027, 2, 10): LiturgicalLook.lent, // Ash Wednesday
        DateTime(2027, 3, 6): LiturgicalLook.lent,
        DateTime(2027, 3, 7): LiturgicalLook.rose, // Laetare
        DateTime(2027, 3, 8): LiturgicalLook.lent,
        DateTime(2027, 3, 27): LiturgicalLook.lent,
        DateTime(2027, 3, 28): LiturgicalLook.easter,
        DateTime(2027, 5, 15): LiturgicalLook.easter,
        DateTime(2027, 5, 16): LiturgicalLook.pentecost,
        DateTime(2027, 5, 17): LiturgicalLook.ordinary,
        DateTime(2035, 3, 4): LiturgicalLook.rose, // Laetare 2035
      };
      expected.forEach((DateTime date, LiturgicalLook look) {
        expect(LiturgicalTheme.lookFor(date), look, reason: '$date');
        expect(LiturgicalTheme.paletteFor(date, dark: true).look, look);
      });
    });

    test('rose days agree with the Catholic calendar', () {
      ChurchCalendar.install(
        File('assets/data/liturgical_calendar.json').readAsStringSync(),
      );
      ChurchCalendar.setRegion('general');
      for (int y = 2026; y <= 2032; y++) {
        for (
          DateTime d = DateTime(y);
          d.year == y;
          d = DateTime(d.year, d.month, d.day + 1)
        ) {
          final bool rose = ChurchCalendar.principal(d)?.colour == 'o';
          expect(
            LiturgicalTheme.lookFor(d) == LiturgicalLook.rose,
            rose,
            reason: '$d',
          );
        }
      }
    });

    test('palette colours and light or dark mode', () {
      Color accent(LiturgicalLook l, bool dark) =>
          LiturgicalTheme.palette(l, dark: dark).accent;
      for (final bool dark in <bool>[false, true]) {
        expect(
          accent(LiturgicalLook.advent, dark),
          accent(LiturgicalLook.lent, dark),
        );
        expect(
          accent(LiturgicalLook.christmas, dark),
          accent(LiturgicalLook.easter, dark),
        );
        final Set<Color> distinct = <Color>{
          for (final LiturgicalLook l in <LiturgicalLook>[
            LiturgicalLook.advent,
            LiturgicalLook.christmas,
            LiturgicalLook.ordinary,
            LiturgicalLook.pentecost,
            LiturgicalLook.rose,
          ])
            accent(l, dark),
        };
        expect(distinct.length, 5);
      }
      AppColors.dark = false;
      expect(LiturgicalTheme.paletteFor(DateTime(2027, 7, 1)).dark, isFalse);
      AppColors.dark = true;
      expect(LiturgicalTheme.paletteFor(DateTime(2027, 7, 1)).dark, isTrue);
    });

    for (final LiturgicalLook look in LiturgicalLook.values) {
      for (final bool dark in <bool>[false, true]) {
        final String mode = dark ? 'dark' : 'light';
        test('${look.name} $mode meets WCAG AA', () {
          final LiturgicalPalette p = LiturgicalTheme.palette(look, dark: dark);
          void check(String name, Color fg, Color bg, double min) {
            final Color shown = fg.a < 1 ? Color.alphaBlend(fg, bg) : fg;
            expect(
              contrast(shown, bg),
              greaterThanOrEqualTo(min),
              reason: '${look.name} $mode: $name',
            );
          }

          final Map<String, Color> surfaces = <String, Color>{
            'background': p.background,
            'card': p.card,
            'soft': p.soft,
            for (int i = 0; i <= 10; i++)
              'prayer card $i': Color.lerp(p.heroStart, p.heroEnd, i / 10)!,
          };
          surfaces.forEach((String name, Color surface) {
            check('body text on $name', p.ink, surface, 4.5);
            check('secondary text on $name', p.muted, surface, 4.5);
            check('accent text on $name', p.accent, surface, 4.5);
          });
          check('button text on accent', p.onAccent, p.accent, 4.5);

          final Color mercy = Color.lerp(p.soft, p.accent, 0.20)!;
          check('number on mercy bead', p.ink, mercy, 4.5);
          check('dot on mercy bead', p.accent, mercy, 3);

          final List<Color> stops = <Color>[p.beadLight, p.accent, p.beadDark];
          for (int j = 0; j < stops.length - 1; j++) {
            for (int i = 0; i <= 10; i++) {
              final Color bead = Color.lerp(stops[j], stops[j + 1], i / 10)!;
              check('number on prayed bead', p.onAccent, bead, 4.5);
              check('prayed bead on card', bead, p.card, 3);
            }
          }
          check('unprayed bead outline on card', p.idleLine, p.card, 3);
          check(
            'outlined button border on card',
            Color.alphaBlend(p.accent.withValues(alpha: 0.7), p.card),
            p.card,
            3,
          );
        });
      }
    }
  });
}
