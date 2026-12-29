import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/strings_170.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/daily_prayer.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/prayer_year.dart';
import 'package:catholic_prayer/data/review_prompt.dart';
import 'package:catholic_prayer/data/rosary.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/data/synced_preferences.dart';
import 'package:catholic_prayer/screens/prayer_journey_screen.dart';
import 'package:catholic_prayer/screens/prayer_year_screen.dart';
import 'package:catholic_prayer/screens/rosary_screen.dart';

import 'helpers/h170.dart';

void main() {
  setup170();
  final DateTime now = DateTime(2026, 12, 29, 10);

  tearDown(() => PrayerYearScreen.debugShareSink = null);

  test('counts each year separately and carries over recent history', () {
    DailyPrayerService.recordCompletion(
      id: 'old',
      title: 'Old',
      kind: 'daily',
      at: DateTime(2026, 12, 1),
    );
    // Simulate an upgrade from a version without the yearly summary.
    AppStorage.setStrQuiet('private_prayer_year_started_v1', null);
    AppStorage.setStrQuiet(PrayerYear.key(2026), null);

    for (final DateTime d in <DateTime>[
      DateTime(2025, 12, 31),
      DateTime(2026, 1, 1),
      DateTime(2026, 1, 2),
      DateTime(2026, 1, 3),
      DateTime(2026, 12, 29),
      DateTime(2026, 12, 30),
    ]) {
      SpiritualDays.record(d);
    }
    recordCandleLit(now);
    recordNovenaDayPrayed(now, day: 2);
    final YearSummary y = PrayerYear.summary(2026, now);
    expect(y.days, 4);
    expect(y.longestRun, 3);
    expect(y.months[0], 3);
    expect(y.count(YearActivity.daily), 1);
    expect(y.count(YearActivity.candle), 1);
    expect(y.count(YearActivity.novena), 1);
    expect(PrayerYear.summary(2025, now).days, 1);
    expect(PrayerYear.years(now), <int>[2026, 2025]);

    final List<String> writes = <String>[];
    AppStorage.onWrite = writes.add;
    PrayerYear.record(YearActivity.prayer, now, prayerId: 'cpl-0007');
    expect(writes, isEmpty);
    expect(SyncedPreferences.owns(PrayerYear.key(2026)), isFalse);
  });

  testWidgets('rosary completion is recorded', (WidgetTester tester) async {
    await show170(tester, RosaryScreen(now: now));
    final int n = Rosary.steps(Rosary.forDay(now)).length;
    for (int i = 0; i < n; i++) {
      await tester.tap(find.byKey(const Key('rosary-next')));
      await tester.pump();
    }
    expect(PrayerYear.summary(2026, now).count(YearActivity.rosary), 1);
    await tester.tap(find.byKey(const Key('rosary-back')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('rosary-next')));
    await tester.pump();
    expect(PrayerYear.summary(2026, now).count(YearActivity.rosary), 1);
  });

  testWidgets('free for everyone; shares only what the person chooses', (
    WidgetTester tester,
  ) async {
    Entitlement.instance.debugSet(complete: false);
    SpiritualDays.record(now);
    SpiritualDays.record(DateTime(2025, 5, 1));
    recordCandleLit(now);
    PrayerYear.record(YearActivity.prayer, now, prayerId: 'cpl-0007');
    final List<ShareParams> sent = <ShareParams>[];
    PrayerYearScreen.debugShareSink = (ShareParams p) async => sent.add(p);

    await show170(tester, PrayerJourneyScreen(now: now));
    await tap170(tester, 'prayer-year-card');
    expect(find.byType(PrayerYearScreen), findsOneWidget);
    expect(sent, isEmpty);

    await tap170(tester, 'year-previous');
    expect(find.text('2025'), findsOneWidget);
    await tap170(tester, 'year-next');
    expect(find.text('2026'), findsOneWidget);

    await tap170(tester, 'year-share');
    await tap170(tester, 'year-choose-candle');
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('year-share-confirm')));
      for (int i = 0; i < 50 && sent.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();
    expect(sent.length, 1);
    final String text = sent.single.text!;
    expect(text, contains(S170.t('yearDays')));
    expect(text, contains(S170.t('yearCandles')));
    expect(text, isNot(contains(S170.t('yearPrayers'))));
    expect(sent.single.files!.length, 1);
  });

  test('yearly summary deep link', () {
    expect(
      DeepLinks.parseUri(Uri.parse('catholicprayerlife://prayer-year')),
      const DeepLink(LinkKind.page, 'prayer-year'),
    );
  });

  test(
    'every 1.7.0 string exists in all languages with matching placeholders',
    () {
      final Map<String, String> en = S170.table['en']!;
      expect(S170.table.keys.toSet(), UiCopy.supported.toSet());
      for (final String lang in S170.table.keys) {
        final Map<String, String> t = S170.table[lang]!;
        expect(t.keys.toSet(), en.keys.toSet());
        for (final String k in en.keys) {
          expect(t[k]!.trim(), isNotEmpty, reason: '$lang:$k');
          for (int i = 0; i < 2; i++) {
            expect(
              t[k]!.contains('{$i}'),
              en[k]!.contains('{$i}'),
              reason: '$lang:$k',
            );
          }
          expect(RegExp(r'\bAI\b').hasMatch(t[k]!), isFalse);
        }
      }
    },
  );

  for (final String lang in UiCopy.supported) {
    testWidgets('yearly summary fits small screen: $lang', (
      WidgetTester tester,
    ) async {
      UiCopy.debugSystemCode = lang;
      await show170(tester, PrayerYearScreen(now: now), width: 320, scale: 2);
      expect(find.byKey(const Key('year-empty')), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      SpiritualDays.record(now);
      await tap170(tester, 'test-open');
      await tap170(tester, 'year-share');
      expect(tester.takeException(), isNull);
    });
  }
}
