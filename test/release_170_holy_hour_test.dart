import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/strings_170.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/holy_hour.dart';
import 'package:catholic_prayer/data/prayer_year.dart';
import 'package:catholic_prayer/screens/holy_hour_screen.dart';

import 'helpers/h170.dart';

void main() {
  setup170();

  test('five parts add up to one hour and pause keeps time', () {
    DateTime now = DateTime(2026, 12, 29, 10);
    final HolyHour h = HolyHour()..start(now);
    expect(HolyHour.totalMinutes, 60);
    expect(HolyStage.values.map((HolyStage s) => s.name), <String>[
      'adoration',
      'scripture',
      'silence',
      'intercession',
      'closing',
    ]);
    now = now.add(const Duration(minutes: 12));
    expect(h.tick(now), isTrue);
    expect(h.current, HolyStage.scripture);
    expect(h.remainingMs, 13 * 60000);
    h.pause(now);
    now = now.add(const Duration(hours: 2));
    h.tick(now);
    expect(h.remainingMs, 13 * 60000);
    h.save();
    final HolyHour loaded = HolyHour.load()!;
    expect(loaded.current, HolyStage.scripture);
    loaded.start(now);
    now = now.add(const Duration(minutes: 48));
    loaded.tick(now);
    expect(loaded.finished, isTrue);
    expect(loaded.prayedMs, 60 * 60000);
    loaded.save();
    expect(HolyHour.load(), isNull);
  });

  test('holy hour deep link', () {
    expect(
      DeepLinks.parseUri(Uri.parse('catholicprayerlife://holy-hour')),
      const DeepLink(LinkKind.page, 'holy-hour'),
    );
  });

  testWidgets('runs automatically, pauses, resumes and records once', (
    WidgetTester tester,
  ) async {
    DateTime now = DateTime(2026, 12, 29, 10);
    final IntentionsController intentions = IntentionsController();
    intentions.add('My brother');
    await show170(
      tester,
      HolyHourScreen(clock: () => now),
      intentions: intentions,
      settle: false,
    );
    await tap170(tester, 'holy-start', settle: false);

    Future<void> advance(Duration d) async {
      now = now.add(d);
      await tester.pump(const Duration(seconds: 1));
    }

    await advance(const Duration(minutes: 5));
    expect(find.text('05:00'), findsOneWidget);
    await tap170(tester, 'holy-pause', settle: false);
    await advance(const Duration(minutes: 20));
    expect(find.text('05:00'), findsOneWidget);
    await tap170(tester, 'holy-pause', settle: false);
    await advance(const Duration(minutes: 36));
    expect(
      tester.widget<Text>(find.byKey(const Key('holy-stage'))).data,
      S170.t('holy_intercession'),
    );
    expect(find.text('My brother'), findsOneWidget);
    await advance(const Duration(minutes: 19));
    expect(find.byKey(const Key('holy-done')), findsOneWidget);
    final YearSummary y = PrayerYear.summary(2026, now);
    expect(y.count(YearActivity.holyHour), 1);
    expect(y.holySeconds, 3600);
    await tester.pump(const Duration(seconds: 2));
    expect(PrayerYear.summary(2026, now).count(YearActivity.holyHour), 1);
  });

  testWidgets('leaving keeps the session; ending clears it', (
    WidgetTester tester,
  ) async {
    await show170(tester, const HolyHourScreen(), settle: false);
    await tap170(tester, 'holy-start', settle: false);
    await tap170(tester, 'holy-next', settle: false);
    await tester.pageBack();
    await settle170(tester, false);
    await tap170(tester, 'test-open', settle: false);
    await tap170(tester, 'holy-resume', settle: false);
    expect(
      tester.widget<Text>(find.byKey(const Key('holy-stage'))).data,
      S170.t('holy_scripture'),
    );
    await tap170(tester, 'holy-menu', settle: false);
    await tap170(tester, 'holy-end', settle: false);
    await tap170(tester, 'holy-end-confirm', settle: false);
    expect(HolyHour.load(), isNull);
    expect(find.byKey(const Key('holy-start')), findsOneWidget);
  });

  testWidgets('holy hour needs Complete', (WidgetTester tester) async {
    Entitlement.instance.debugSet(complete: false);
    await show170(tester, const HolyHourScreen(), settle: false);
    expect(find.byKey(const Key('gate170-unlock')), findsOneWidget);
  });

  for (final String lang in UiCopy.supported) {
    testWidgets('holy hour fits small screen: $lang', (
      WidgetTester tester,
    ) async {
      UiCopy.debugSystemCode = lang;
      await show170(
        tester,
        const HolyHourScreen(),
        width: 320,
        scale: 2,
        settle: false,
      );
      await tap170(tester, 'holy-start', settle: false);
      for (int i = 0; i < 5; i++) {
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const Key('holy-next')));
        await tester.pump();
      }
      expect(find.byKey(const Key('holy-done')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
