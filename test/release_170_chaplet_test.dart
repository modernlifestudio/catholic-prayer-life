import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/strings_170.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/divine_mercy.dart';
import 'package:catholic_prayer/data/prayer_year.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/screens/divine_mercy_screen.dart';

import 'helpers/h170.dart';

void main() {
  setup170();
  final DateTime now = DateTime(2026, 12, 29, 15);

  for (final String lang in UiCopy.supported) {
    test('chaplet follows Diary 476 in $lang', () {
      UiCopy.debugSystemCode = lang;
      final List<ChapletStep> s = DivineMercy.steps(closing: false);
      final List<String> w = DivineMercy.words[lang]!;
      expect(s.length, 63);
      expect(s[1].text, DivineMercy.bookWords('cpl-0007')!.text);
      expect(s[2].text, DivineMercy.bookWords('cpl-0004')!.text);
      expect(s[3].text, DivineMercy.bookWords('cpl-0014')!.text);
      for (int d = 0; d < 5; d++) {
        final int at = 4 + d * 11;
        expect(s[at].text, w[0]);
        expect(s[at].decade, d + 1);
        for (int b = 1; b <= 10; b++) {
          expect(s[at + b].text, w[1]);
          expect(s[at + b].bead, b);
        }
      }
      for (int i = 59; i < 62; i++) {
        expect(s[i].text, w[2]);
      }
      expect(s.last.text, s.first.text);
      final List<ChapletStep> o = DivineMercy.steps(closing: true);
      expect(o.length, 64);
      expect(o[62].text, w[3]);
    });
  }

  test('chaplet deep link', () {
    expect(
      DeepLinks.parseUri(
        Uri.parse('https://modernlife.studio/open/divine-mercy'),
      ),
      const DeepLink(LinkKind.page, 'divine-mercy'),
    );
  });

  testWidgets('prays the whole chaplet, resumes and records once', (
    WidgetTester tester,
  ) async {
    await show170(tester, DivineMercyScreen(now: now));
    await tap170(tester, 'chaplet-next');
    await tap170(tester, 'chaplet-next');
    await tap170(tester, 'chaplet-back');
    expect(DivineMercy.savedStep, 1);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap170(tester, 'test-open');
    expect(find.text(S170.t('resumed')), findsOneWidget);

    for (int i = 1; i < 63; i++) {
      await tester.tap(find.byKey(const Key('chaplet-next')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chaplet-done')), findsOneWidget);
    expect(DivineMercy.savedStep, 0);
    expect(PrayerYear.summary(2026, now).count(YearActivity.chaplet), 1);
    expect(SpiritualDays.prayedOn(now), isTrue);
  });

  testWidgets('optional closing prayer is off until chosen; lock is kept', (
    WidgetTester tester,
  ) async {
    await show170(tester, const DivineMercyScreen());
    await tap170(tester, 'chaplet-menu');
    await tap170(tester, 'chaplet-optional');
    expect(DivineMercy.optionalClosing, isTrue);
    Entitlement.instance.debugSet(complete: false);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gate170-unlock')), findsOneWidget);
  });
}
