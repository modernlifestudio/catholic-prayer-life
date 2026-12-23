import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/saved_prayers_controller.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/daily_prayer.dart';
import 'package:catholic_prayer/data/daily_use_l10n.dart';
import 'package:catholic_prayer/data/guided_programmes.dart';
import 'package:catholic_prayer/data/notification_messages.dart';
import 'package:catholic_prayer/data/notification_prompts.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/reengagement.dart';
import 'package:catholic_prayer/data/reminder_plan.dart';
import 'package:catholic_prayer/data/saints_catalog.dart';
import 'package:catholic_prayer/data/scripture_daily.dart';
import 'package:catholic_prayer/screens/daily_prayer_screen.dart';
import 'package:catholic_prayer/screens/prayer_journey_screen.dart';
import 'package:catholic_prayer/screens/programmes_screen.dart';
import 'package:catholic_prayer/screens/reminders_screen.dart';
import 'package:catholic_prayer/screens/saint_screen.dart';
import 'package:catholic_prayer/screens/scripture_screen.dart';
import 'package:catholic_prayer/screens/time_of_day_prayer_screen.dart';
import 'package:catholic_prayer/v12/extras.dart';
import 'package:catholic_prayer/widgets/eyebrow_label.dart';
import 'package:catholic_prayer/widgets/daily_companion_section.dart';

Widget _wrap(Widget child, {IntentionsController? intentions, double scale = 1}) {
  return MaterialApp(
    builder: (BuildContext context, Widget? c) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
      child: c!,
    ),
    home: SavedPrayersScope(
      controller: SavedPrayersController(),
      child: IntentionsScope(
        controller: intentions ?? IntentionsController(),
        child: child,
      ),
    ),
  );
}

/// Strings that are the same word in a language, or contain no words.
const Map<String, Set<String>> _sameWord = <String, Set<String>>{
  'es': <String>{'{0} · 2–5 min'},
  'fr': <String>{
    'Christ', 'Courage', 'Gratitude', 'Guidance', 'Patience', 'Programmes',
    'programme', '{0} · 2–5 min',
  },
  'pt': <String>{'{0} · 2–5 min'},
  'it': <String>{'{0} · 2–5 min'},
};


/// A translated lookup must differ from its English source, except for the
/// few words that are spelled the same in that language.
void _expectTranslated(String code, String source, String translated) {
  if (_sameWord[code]!.contains(source) && translated == source) return;
  expect(translated, isNot(equals(source)), reason: source);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const List<String> langs = <String>['es', 'fr', 'pt', 'it'];
  late Map<String, dynamic> asset;

  setUpAll(() {
    final String raw =
        File('assets/data/daily_use_l10n.json').readAsStringSync();
    asset = jsonDecode(raw) as Map<String, dynamic>;
    DailyUseL10n.install(raw);
    Scripture.install(File('assets/data/scripture.json').readAsStringSync());
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    AppStorage.debugClearMemory();
    NotificationService.instance.debugReset();
    Entitlement.instance.debugReset();
    GuidedProgrammes.clearExtras();
  });

  tearDown(() => UiCopy.debugSystemCode = null);

  test('English is unchanged: every lookup returns the source text', () {
    UiCopy.debugSystemCode = 'en';
    for (final String k in (asset['es'] as Map<String, dynamic>).keys) {
      expect(DailyUseL10n.t(k), k);
      expect(DailyUseL10n.ref(k), k);
    }
    expect(DailyUseL10n.historyTitle('Daily Prayer — Peace'), 'Daily Prayer — Peace');
  });

  for (final String code in langs) {
    group(code, () {
      setUp(() => UiCopy.debugSystemCode = code);

      test('every daily-use string has a translation, not left in English', () {
        final Map<String, dynamic> m = asset[code] as Map<String, dynamic>;
        expect(m.length, greaterThanOrEqualTo(840));
        final Set<String> allowed = _sameWord[code]!;
        for (final MapEntry<String, dynamic> e in m.entries) {
          final String tr = e.value as String;
          expect(tr.trim(), isNotEmpty, reason: e.key);
          if (!allowed.contains(e.key)) {
            expect(tr, isNot(equals(e.key)), reason: 'left in English: ${e.key}');
          }
        }
      });

      test('Daily Prayer and Morning/Midday/Evening content resolves translated', () {
        for (final DailyPrayerEntry e in DailyPrayerService.entries) {
          for (final String s in <String>[
            e.theme, e.title, e.prayerText, e.scriptureText, e.reflection,
            e.dailyIntention, e.closingPrayer,
          ]) {
            _expectTranslated(code, s, DailyUseL10n.t(s));
          }
          expect(DailyUseL10n.ref(e.scriptureRef), isNot(equals(e.scriptureRef)));
          expect(DailyUseL10n.ref(e.scriptureRef), isNot(contains('Douay-Rheims')));
        }
        for (final PrayerTimeSlot slot in PrayerTimeSlot.values) {
          final TimeOfDayPrayer p =
              DailyPrayerService.forSlot(slot, DateTime(2026, 12, 23));
          _expectTranslated(code, p.title, DailyUseL10n.t(p.title));
          _expectTranslated(code, p.subtitle, DailyUseL10n.t(p.subtitle));
          for (final TimePrayerSection s in p.sections) {
            _expectTranslated(code, s.heading, DailyUseL10n.t(s.heading));
            _expectTranslated(code, s.body, DailyUseL10n.t(s.body));
          }
        }
      });

      test('all 15 guided programmes resolve translated, including repeated days', () {
        expect(GuidedProgrammes.all.length, 15);
        for (final GuidedProgramme p in GuidedProgrammes.all) {
          for (final String s in <String>[
            p.title, p.subtitle, p.introduction, p.category,
          ]) {
            _expectTranslated(code, s, DailyUseL10n.t(s));
          }
          for (final ProgrammeDay d in p.days) {
            final String title = DailyUseL10n.t(d.title);
            _expectTranslated(code, d.title, title);
            expect(title, isNot(contains('(Day ')), reason: d.title);
            for (final String? s in <String?>[
              d.prayer, d.scriptureText, d.reflection, d.suggestedAction,
            ]) {
              if (s == null) continue;
              _expectTranslated(code, s, DailyUseL10n.t(s));
            }
            expect(DailyUseL10n.ref(d.scriptureRef), isNot(equals(d.scriptureRef)));
          }
        }
      });

      test('Saint of the Day and Scripture of the Day resolve translated', () {
        for (final SaintEntry s in SaintsCatalog.entries) {
          for (final String v in <String>[
            s.name, s.feastLabel, s.patronage, s.biography,
            s.historicalContext, s.teachings, s.quotation,
            s.quotationAttribution, s.relatedPrayerTitle, s.relatedPrayerText,
          ]) {
            _expectTranslated(code, v, DailyUseL10n.t(v));
          }
        }
        for (int i = 0; i < 60; i++) {
          final DailyScriptureEntry e = ScriptureDailyService.forDay(
            DateTime(2026, 1, 1).add(Duration(days: i * 6)),
          );
          expect(DailyUseL10n.ref(e.ref), isNot(equals(e.ref)), reason: e.ref);
          expect(DailyUseL10n.t(e.text), isNot(equals(e.text)), reason: e.ref);
          expect(DailyUseL10n.t(e.translation), isNot(equals(e.translation)));
          expect(DailyUseL10n.explanation(e.ref), isNot(equals(e.explanation)));
          expect(DailyUseL10n.explanation(e.ref), isNot(contains('{0}')));
          expect(DailyUseL10n.scriptureShareText(e),
              contains(DailyUseL10n.t('Shared from Catholic Prayer Life')));
        }
      });

      test('notification messages, prompts, re-engagement and history resolve translated', () {
        final Set<String> msgs = <String>{
          ...NotificationMessages.dailyPrayer,
          ...NotificationMessages.scripture,
          ...NotificationMessages.saint,
          ...NotificationMessages.programmes,
          ...NotificationMessages.sunday,
          ...NotificationMessages.advent,
          ...NotificationMessages.lent,
          ...NotificationMessages.easter,
          ...NotificationMessages.devotional,
        };
        expect(msgs.length, greaterThanOrEqualTo(40));
        for (final String m in msgs) {
          _expectTranslated(code, m, DailyUseL10n.t(m));
        }
        for (final NotificationPromptPlacement p
            in NotificationPromptPlacement.values) {
          final ContextualPromptCopy c = NotificationPrompts.copyFor(p);
          _expectTranslated(code, c.message, DailyUseL10n.t(c.message));
          _expectTranslated(code, c.actionLabel, DailyUseL10n.t(c.actionLabel));
        }
        for (final ReengagementTier tier in <ReengagementTier>[
          ReengagementTier.day3, ReengagementTier.day7,
          ReengagementTier.day14, ReengagementTier.day30,
        ]) {
          final ReengagementMessage m =
              ReengagementService.messageForTier(tier, daysAway: 3);
          final Map<String, dynamic> map = asset[code] as Map<String, dynamic>;
          expect(map.values, contains(m.title));
          expect(map.values, contains(m.body));
        }
        for (final String k in <String>['daily', 'morning', 'midday', 'evening', 'programme', 'prayer']) {
          _expectTranslated(code, k, DailyUseL10n.t(k));
        }
        expect(DailyUseL10n.historyTitle('Daily Prayer — Peace'),
            isNot(equals('Daily Prayer — Peace')));
        expect(
          DailyUseL10n.historyTitle('Seven Days with Jesus — Day 3'),
          allOf(contains('3'), isNot(contains('Day 3'))),
        );
        expect(DailyUseL10n.historyTitle('Morning Prayer'),
            isNot(equals('Morning Prayer')));
      });

      test('new daily-use notifications are planned in the app language', () {
        final DateTime now = DateTime(2026, 12, 23, 6, 0);
        final List<PlannedReminder> plan = ReminderPlanner.build(
          ReminderSettings(
            dailyPrayerMinute: 9 * 60,
            scriptureMinute: 8 * 60 + 30,
            saintMinute: 9 * 60 + 30,
            reengagementOn: true,
          ),
          now,
        );
        final Map<String, dynamic> map = asset[code] as Map<String, dynamic>;
        final Iterable<PlannedReminder> daily = plan.where(
          (PlannedReminder r) => r.kind == ReminderKind.dailyPrayer,
        );
        expect(daily, isNotEmpty);
        for (final PlannedReminder r in daily) {
          expect(r.title, map['Daily Prayer']);
          expect(map.values, contains(r.body));
        }
        final Iterable<PlannedReminder> re = plan.where(
          (PlannedReminder r) => r.kind == ReminderKind.reengage,
        );
        for (final PlannedReminder r in re) {
          expect(map.values, contains(r.title));
        }
      });

      testWidgets('new daily-use screens show translated copy', (
        WidgetTester tester,
      ) async {
        final DateTime day = DateTime(2026, 12, 23, 10, 0);
        await tester.pumpWidget(_wrap(DailyPrayerScreen(now: day)));
        await tester.pumpAndSettle();
        expect(find.text(displayLabel(DailyUseL10n.t('PRAYER OF THE DAY'))), findsOneWidget);
        expect(find.text(displayLabel('PRAYER OF THE DAY')), findsNothing);
        expect(
          find.text(DailyUseL10n.t(DailyPrayerService.forDay(day).title)),
          findsOneWidget,
        );

        await tester.pumpWidget(
          _wrap(const TimeOfDayPrayerScreen(initialSlot: PrayerTimeSlot.evening)),
        );
        await tester.pumpAndSettle();
        expect(find.text(DailyUseL10n.t('Evening Prayer')), findsOneWidget);

        await tester.pumpWidget(_wrap(SaintScreen(now: day)));
        await tester.pumpAndSettle();
        expect(find.text(displayLabel('BIOGRAPHY')), findsNothing);
        expect(find.text(displayLabel(DailyUseL10n.t('BIOGRAPHY'))), findsOneWidget);

        await tester.pumpWidget(_wrap(ScriptureScreen(now: day)));
        await tester.pumpAndSettle();
        expect(find.text('SCRIPTURE OF THE DAY'), findsNothing);

        await tester.pumpWidget(_wrap(ProgrammesScreen(now: day)));
        await tester.pumpAndSettle();
        expect(find.text('Daily Prayer Journeys'), findsNothing);
        expect(find.text(DailyUseL10n.t('Daily Prayer Journeys')), findsOneWidget);
      });

      for (final double scale in <double>[1.0, 3.0]) {
        testWidgets('daily-use screens do not overflow at ${scale}x text', (
          WidgetTester tester,
        ) async {
          tester.view.physicalSize = const Size(375 * 3, 812 * 3);
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);
          NotificationService.instance.debugFakePlatform(granted: true);
          final DateTime day = DateTime(2026, 12, 23, 10, 0);
          final IntentionsController ic = IntentionsController()
            ..add('Sophie')
            ..add('Peace in our family and parish');
          GuidedProgrammes.enroll('seven-days-with-jesus', now: day);
          DailyPrayerService.markDailyCompleted(day);

          final List<Widget> screens = <Widget>[
            DailyPrayerScreen(now: day),
            TimeOfDayPrayerScreen(initialSlot: PrayerTimeSlot.morning, now: day),
            TimeOfDayPrayerScreen(initialSlot: PrayerTimeSlot.midday, now: day),
            TimeOfDayPrayerScreen(initialSlot: PrayerTimeSlot.evening, now: day),
            ProgrammesScreen(now: day),
            ProgrammeDetailScreen(programmeId: 'seven-days-with-jesus', now: day),
            ProgrammeDetailScreen(programmeId: 'nine-days-of-hope', now: day),
            ProgrammeSessionScreen(
              programmeId: 'seven-days-with-jesus', dayNumber: 2, now: day),
            SaintScreen(now: day),
            ScriptureScreen(now: day),
            PrayerJourneyScreen(now: day),
            const RemindersScreen(),
            Scaffold(
              body: SingleChildScrollView(
                child: DailyCompanionSection(now: day),
              ),
            ),
          ];
          for (final Widget screen in screens) {
            await tester.pumpWidget(_wrap(screen, intentions: ic, scale: scale));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull,
                reason: '${screen.runtimeType} at ${scale}x in $code');
            // Scroll through long screens so lower content is laid out too.
            final Finder scrollable = find.byType(Scrollable);
            if (scrollable.evaluate().isNotEmpty) {
              for (int i = 0; i < 6; i++) {
                await tester.drag(scrollable.first, const Offset(0, -600));
                await tester.pumpAndSettle();
                expect(tester.takeException(), isNull,
                    reason: '${screen.runtimeType} scrolled at ${scale}x in $code');
              }
            }
          }
        });
      }
    });
  }
}
