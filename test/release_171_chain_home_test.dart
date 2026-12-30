import 'package:catholic_prayer/core/app_colors.dart';
import 'package:catholic_prayer/core/liturgical_theme.dart';
import 'package:catholic_prayer/core/strings_130b.dart';
import 'package:catholic_prayer/core/strings_171.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/prayer_chain.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/screens/prayer_chain_detail_screen.dart';
import 'package:catholic_prayer/widgets/liturgical_look.dart';
import 'package:catholic_prayer/widgets/prayer_chain_slot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime dec(int d) => DateTime(2026, 12, d);
Finder key(String k) => find.byKey(Key(k));
String text(WidgetTester t, String k) => t.widget<Text>(key(k)).data!;

Future<void> show(
  WidgetTester tester, {
  double width = 430,
  double scale = 1,
}) async {
  tester.view.physicalSize = Size(width * 3, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: PrayerChainSlot(key: UniqueKey(), now: dec(30)),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    AppStorage.debugClearMemory();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    UiCopy.debugSystemCode = 'en';
  });
  tearDown(() {
    UiCopy.debugSystemCode = null;
    AppColors.dark = false;
  });

  testWidgets('first use shows a gentle start and ten open-ended days', (
    WidgetTester tester,
  ) async {
    await show(tester);
    expect(text(tester, 'prayer-chain-headline'), S130b.t('chainEmpty'));
    expect(key('prayer-chain-best'), findsNothing);
    final List<ChainBead> beads = tester
        .widgetList<ChainBead>(find.byType(ChainBead))
        .toList();
    expect(beads, hasLength(10));
    expect(beads.last.isToday, isTrue);
    expect(beads.last.kind, ChainDayKind.open);
    expect(
      beads.take(9).every((ChainBead b) => b.kind == ChainDayKind.missed),
      isTrue,
    );
  });

  for (final bool dark in <bool>[false, true]) {
    testWidgets('chain shows current, best and last ten days, dark: $dark', (
      WidgetTester tester,
    ) async {
      AppColors.dark = dark;
      for (final int d in <int>[1, 2, 3, 4, 5, 27, 28, 29]) {
        SpiritualDays.record(dec(d));
      }
      final Set<String> before = SpiritualDays.load();
      await show(tester);
      expect(text(tester, 'prayer-chain-headline'), '3 days');
      expect(text(tester, 'prayer-chain-best'), 'Best: 5 days');
      final ChainBeadRow row = tester.widget<ChainBeadRow>(
        find.byType(ChainBeadRow),
      );
      expect(row.days, <DateTime>[for (int d = 21; d <= 30; d++) dec(d)]);
      final LiturgicalPalette p = LiturgicalTheme.paletteFor(
        dec(30),
        dark: dark,
      );
      final LiturgicalPalette actual = tester
          .widget<LookCard>(key('prayer-chain-slot'))
          .palette;
      expect(actual.accent, p.accent);
      expect(actual.card, p.card);
      expect(actual.dark, dark);
      for (final String label in <String>[
        'Prayed',
        'Mercy day',
        'Today',
        'Last 10 days',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      final Rect card = tester.getRect(key('prayer-chain-slot'));
      final Rect view = tester.getRect(find.text('View history'));
      expect(card.right - view.right, lessThan(45));
      expect(SpiritualDays.load(), before);

      await tester.tap(find.text('View history'));
      await tester.pumpAndSettle();
      expect(find.byType(PrayerChainDetailScreen), findsOneWidget);
    });
  }

  testWidgets('mercy days and a fresh start keep the earlier best', (
    WidgetTester tester,
  ) async {
    SpiritualDays.record(dec(28));
    SpiritualDays.record(dec(30));
    await show(tester);
    expect(text(tester, 'prayer-chain-headline'), '2 days');
    expect(key('prayer-chain-mercy'), findsOneWidget);
    final List<ChainBead> beads = tester
        .widgetList<ChainBead>(find.byType(ChainBead))
        .toList();
    expect(beads[8].kind, ChainDayKind.mercy);
    expect(beads[9].kind, ChainDayKind.prayed);

    AppStorage.debugClearMemory();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    SpiritualDays.record(dec(10));
    await show(tester);
    expect(text(tester, 'prayer-chain-headline'), S130b.t('chainWelcome'));
    expect(text(tester, 'prayer-chain-best'), 'Best: 1 day');

    SpiritualDays.record(dec(30));
    await show(tester);
    expect(text(tester, 'prayer-chain-headline'), '1 day');
  });

  for (final String lang in <String>['en', 'es', 'fr', 'pt', 'it']) {
    testWidgets('chain legend and history fit without truncation: $lang', (
      WidgetTester tester,
    ) async {
      UiCopy.debugSystemCode = lang;
      SpiritualDays.record(dec(28));
      SpiritualDays.record(dec(30));
      for (final double scale in <double>[1, 2]) {
        await show(tester, width: 320, scale: scale);
        expect(tester.takeException(), isNull);
        final Iterable<Text> legend = tester.widgetList<Text>(
          find.descendant(
            of: find.byType(ChainLegend),
            matching: find.byType(Text),
          ),
        );
        expect(legend, hasLength(4));
        for (final Text t in legend) {
          expect(t.overflow, isNot(TextOverflow.ellipsis));
          final Finder f = find.descendant(
            of: find.byType(ChainLegend),
            matching: find.text(t.data!),
          );
          final Rect outer = tester.getRect(key('prayer-chain-slot'));
          final Rect inner = tester.getRect(f);
          expect(inner.left, greaterThanOrEqualTo(outer.left));
          expect(inner.right, lessThanOrEqualTo(outer.right));
        }
        expect(find.text(S171.t('viewHistory')), findsOneWidget);
      }
    });
  }
}
