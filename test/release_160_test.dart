import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/saved_prayers_controller.dart';
import 'package:catholic_prayer/core/strings_160.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/cloud_sync.dart';
import 'package:catholic_prayer/data/custom_routines.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/devotions.dart';
import 'package:catholic_prayer/data/examen.dart';
import 'package:catholic_prayer/data/journeys.dart';
import 'package:catholic_prayer/data/learn_prayers.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/reminder_plan.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/screens/custom_routines_screen.dart';
import 'package:catholic_prayer/screens/learn_prayer_practice_screen.dart';
import 'package:catholic_prayer/screens/learn_prayers_screen.dart';
import 'package:catholic_prayer/v12/hubs.dart';
import 'package:catholic_prayer/widgets/paywall_sheet.dart';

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

class _Phone {
  Map<String, Object> prefs = <String, Object>{};
  int clock = 1000;

  Future<CloudSync> open(_Cloud cloud) async {
    SharedPreferences.setMockInitialValues(prefs);
    await AppStorage.init();
    AppStorage.debugClearMemory();
    final CloudSync s = CloudSync(store: cloud, clock: () => clock);
    await s.start();
    return s;
  }

  Future<void> close(CloudSync s) async {
    s.debugStop();
    final SharedPreferences p = await SharedPreferences.getInstance();
    prefs = <String, Object>{for (final String k in p.getKeys()) k: p.get(k)!};
    await p.clear();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final DateTime now = DateTime(2026, 12, 29, 10); // Tuesday
  late List<Section> library;

  setUpAll(() {
    library = BookCorpus.parse(
      File('assets/data/book_prayers.json').readAsStringSync(),
    );
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    AppStorage.debugClearMemory();
    Entitlement.instance.debugReset();
    Entitlement.instance.debugSet(complete: false);
    NotificationService.instance.debugReset();
    NotificationService.instance.debugFakePlatform(granted: true);
    NotificationService.instance.debugNow = now;
    UiCopy.debugSystemCode = 'en';
    PrayerRepository.install(library);
    PrayerL10n.install(
      File('assets/data/prayers_l10n.json').readAsStringSync(),
    );
    Devotions.install(File('assets/data/devotions.json').readAsStringSync());
  });

  tearDown(() {
    AppStorage.onWrite = null;
    Entitlement.instance.debugReset();
    NotificationService.instance.debugReset();
    UiCopy.debugSystemCode = null;
    PrayerRepository.resetInstalled();
  });

  List<PlannedReminder> pending(ReminderKind kind) => NotificationService
      .instance
      .debugPending
      .values
      .where((PlannedReminder r) => r.kind == kind)
      .toList();

  const List<CustomStep> sampleSteps = <CustomStep>[
    CustomStep(CustomStepKind.prayer, 'cpl:book:cpl-0007'),
    CustomStep(CustomStepKind.journey, 'novena'),
    CustomStep(CustomStepKind.examen),
    CustomStep(CustomStepKind.silence),
  ];

  CustomRoutine sample({
    String id = 'abc',
    bool reminder = true,
    Set<int> days = const <int>{1, 2, 3, 4, 5, 6, 7},
    List<CustomStep> steps = sampleSteps,
  }) => CustomRoutine(
    id: id,
    name: 'Private evening routine',
    steps: steps,
    created: 1,
    minute: 18 * 60,
    reminder: reminder,
    weekdays: days,
  );

  Future<void> screen(
    WidgetTester tester,
    Widget child, {
    double width = 390,
    double scale = 1,
    IntentionsController? intentions,
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: SavedPrayersScope(
          controller: SavedPrayersController(),
          child: IntentionsScope(
            controller: intentions ?? IntentionsController(),
            child: child,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final Finder f = find.byKey(Key(key));
    if (f.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        f,
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  test('every new string is translated with matching placeholders', () {
    final Map<String, String> en = S160.table['en']!;
    expect(S160.table.keys.toSet(), <String>{'en', 'es', 'fr', 'pt', 'it'});
    for (final String lang in S160.table.keys) {
      final Map<String, String> t = S160.table[lang]!;
      expect(t.keys.toSet(), en.keys.toSet(), reason: lang);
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
  });

  group('learn by heart', () {
    test('uses existing texts and puts the essential prayers first', () {
      final List<LearnPrayer> all = LearnPrayers.all();
      expect(all.take(6).map((LearnPrayer p) => p.id), <String>[
        'our-father',
        'hail-mary',
        'glory-be',
        'apostles-creed',
        'hail-holy-queen',
        'act-of-contrition',
      ]);
      expect(all.every((LearnPrayer p) => p.text.trim().isNotEmpty), isTrue);
      expect(all.map((LearnPrayer p) => p.id).toSet().length, all.length);
      expect(all.first.text, startsWith('Our Father, who art in heaven'));
      expect(all[4].text.toLowerCase(), startsWith('hail, holy queen'));
      expect(
        all
            .where(
              (LearnPrayer p) => LearnPrayers.allowed(p.id, complete: false),
            )
            .map((LearnPrayer p) => p.id),
        <String>['our-father'],
      );

      for (final String lang in <String>['es', 'fr', 'pt', 'it']) {
        UiCopy.debugSystemCode = lang;
        final List<LearnPrayer> translated = LearnPrayers.all();
        expect(translated.first.id, 'our-father');
        expect(translated.first.language, lang);
        expect(translated[1].language, lang);
      }

      PrayerRepository.resetInstalled();
      UiCopy.debugSystemCode = 'en';
      expect(LearnPrayers.all().first.id, 'our-father');
    });

    test('hides progressively more words and keeps the original text', () {
      const String text =
          "Notre Père, qui es aux cieux,\nqu’aujourd’hui soit béni. Amen.";
      final List<LearnToken> tokens = LearnPrayers.tokens(text);
      expect(tokens.map((LearnToken t) => t.text).join(), text);
      final List<LearnToken> words = tokens
          .where((LearnToken t) => t.word >= 0)
          .toList();
      int previous = -1;
      for (int stage = 0; stage <= LearnPrayers.lastStage; stage++) {
        final int hidden = words
            .where((LearnToken t) => LearnPrayers.hidden(t.word, stage))
            .length;
        expect(hidden, greaterThan(previous));
        previous = hidden;
      }
      expect(previous, words.length);
      expect(LearnPrayers.initial('Écoute'), 'É');
    });

    testWidgets('free user practises the Our Father through to mastery', (
      WidgetTester tester,
    ) async {
      await screen(tester, LearnPrayersScreen(now: now));
      await tap(tester, 'learn-prayer-our-father');
      expect(find.byType(LearnPrayerPracticeScreen), findsOneWidget);
      expect(find.byKey(const Key('learn-full-text')), findsOneWidget);
      for (int i = 0; i < 5; i++) {
        await tap(tester, 'learn-success');
      }
      expect(find.byKey(const Key('learn-mastered')), findsOneWidget);
      expect(LearnPrayers.progress('our-father@en').mastered, isTrue);
      expect(SpiritualDays.prayedOn(now), isTrue);
      Navigator.of(
        tester.element(find.byType(LearnPrayerPracticeScreen)),
      ).pop();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('learn-filter-2')),
        -200,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('learn-list')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('learn-filter-2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('learn-prayer-our-father')), findsOneWidget);
      expect(find.byKey(const Key('learn-prayer-hail-mary')), findsNothing);
    });

    testWidgets('initials reveal words and retrying keeps the same stage', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugSet(complete: true);
      await screen(
        tester,
        LearnPrayerPracticeScreen(id: 'hail-mary', now: now),
      );
      await tap(tester, 'learn-mode-initials');
      expect(find.byKey(const Key('learn-word-0')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('learn-word-0')),
          matching: find.text('H'),
        ),
        findsOneWidget,
      );
      await tap(tester, 'learn-word-0');
      expect(find.byKey(const Key('learn-word-0')), findsNothing);
      await tap(tester, 'learn-again');
      expect(find.byKey(const Key('learn-full-text')), findsOneWidget);
      await tap(tester, 'learn-retry');
      expect(LearnPrayers.progress('hail-mary@en').stage, 0);
      expect(find.byKey(const Key('learn-word-0')), findsOneWidget);
    });

    testWidgets('other prayers open the paywall for free users', (
      WidgetTester tester,
    ) async {
      await screen(tester, LearnPrayersScreen(now: now));
      await tap(tester, 'learn-prayer-hail-mary');
      expect(find.byType(PaywallSheet), findsOneWidget);
      expect(find.byType(LearnPrayerPracticeScreen), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 21));

      await screen(
        tester,
        LearnPrayerPracticeScreen(id: 'hail-mary', now: now),
      );
      expect(find.byKey(const Key('learn-full-text')), findsNothing);
      expect(find.text(S160.t('learnLock')), findsOneWidget);
    });

    test(
      'practice reminders are off by default and skip a practised day',
      () async {
        await NotificationService.instance.reschedule(now: now);
        expect(pending(ReminderKind.prayerPractice), isEmpty);
        LearnPrayers.setReminder(true, minute: 18 * 60);
        await NotificationService.instance.reschedule(now: now);
        final List<PlannedReminder> first = pending(
          ReminderKind.prayerPractice,
        );
        expect(first, isNotEmpty);
        expect(first.first.when, DateTime(2026, 12, 29, 18));
        expect(first.first.payload, 'open:learn-by-heart');
        expect(
          first.every((PlannedReminder r) => r.id >= 15000 && r.id <= 15099),
          isTrue,
        );

        LearnPrayers.practised(now);
        await NotificationService.instance.reschedule(now: now);
        expect(
          pending(ReminderKind.prayerPractice).first.when,
          DateTime(2026, 12, 30, 18),
        );

        ReminderStore.setMasterOn(false);
        await NotificationService.instance.reschedule(now: now);
        expect(pending(ReminderKind.prayerPractice), isEmpty);
      },
    );
  });

  group('custom routines', () {
    test('every kind of step has content', () {
      final Devotion litany = Devotions.ofKind(DevotionKind.litany).first;
      final List<CustomStep> steps = <CustomStep>[
        ...sampleSteps,
        CustomStep(CustomStepKind.devotion, litany.id),
        CustomStep(CustomStepKind.journey, Journeys.registered.last.id),
        const CustomStep(CustomStepKind.decade),
        const CustomStep(CustomStepKind.intentions),
      ];
      for (final String lang in <String>['en', 'es', 'fr', 'pt', 'it']) {
        UiCopy.debugSystemCode = lang;
        for (final CustomStep s in steps) {
          final List<CustomPart> parts = CustomRoutines.parts(s, now);
          expect(parts, isNotEmpty, reason: s.kind.name);
          expect(
            parts.every((CustomPart p) => p.text.trim().isNotEmpty),
            isTrue,
            reason: '$lang ${s.kind.name}',
          );
          expect(
            parts.first.text,
            isNot(S160.t('unavailable')),
            reason: s.kind.name,
          );
        }
      }
      expect(
        CustomRoutines.parts(
          const CustomStep(CustomStepKind.prayer, 'cpl:book:cpl-9999'),
          now,
        ).single.text,
        S160.t('unavailable'),
      );
    });

    test(
      'reminders need Complete, follow chosen days and stop when pruned',
      () async {
        expect(CustomRoutines.save(sample(id: 'none')), isTrue);
        CustomRoutines.save(sample(days: <int>{2, 4}));
        Entitlement.instance.debugSet(complete: false);
        await NotificationService.instance.reschedule(now: now);
        expect(pending(ReminderKind.customRoutine), isEmpty);
        expect(CustomRoutines.all(), hasLength(2));

        Entitlement.instance.debugSet(complete: true);
        CustomRoutines.delete('none');
        await NotificationService.instance.reschedule(now: now);
        final List<PlannedReminder> rs = pending(ReminderKind.customRoutine);
        expect(rs, isNotEmpty);
        for (final PlannedReminder r in rs) {
          expect(<int>[
            DateTime.tuesday,
            DateTime.thursday,
          ], contains(r.when.weekday));
          expect(r.when.hour, 18);
          expect(r.id, inInclusiveRange(16000, 16099));
          expect(ReminderIds.kindOf(r.id), ReminderKind.customRoutine);
          expect(r.payload, 'open:my-routines/abc');
          expect(r.title + r.body, isNot(contains('Private evening routine')));
          expect(
            NotificationService.linkForPayload(r.payload),
            const DeepLink(LinkKind.page, 'my-routines/abc'),
          );
        }

        CustomRoutines.complete('abc', now);
        await NotificationService.instance.reschedule(now: now);
        expect(
          pending(ReminderKind.customRoutine).first.when,
          DateTime(2026, 12, 31, 18),
        );

        CustomRoutines.delete('abc');
        await NotificationService.instance.reschedule(now: now);
        expect(pending(ReminderKind.customRoutine), isEmpty);
      },
    );

    test('new notification ranges do not overlap any other kind', () {
      for (final ReminderKind k in ReminderKind.values) {
        if (k == ReminderKind.prayerPractice ||
            k == ReminderKind.customRoutine) {
          continue;
        }
        final int b = ReminderIds.baseFor(k);
        expect(b + 99 < 15000 || b > 16099, isTrue, reason: k.name);
      }
      expect(ReminderIds.kindOf(15000), ReminderKind.prayerPractice);
      expect(ReminderIds.kindOf(16099), ReminderKind.customRoutine);
      final String doc = File('docs/notification-ids.md').readAsStringSync();
      expect(doc, contains('15000–15099'));
      expect(doc, contains('16000–16099'));
    });

    test(
      'routines, practice progress and deletions sync through iCloud',
      () async {
        final _Cloud cloud = _Cloud();
        final _Phone a = _Phone();
        final _Phone b = _Phone();

        CloudSync s = await a.open(cloud);
        a.clock = 2000;
        CustomRoutines.save(sample());
        LearnPrayers.save('our-father@en', 4, mastered: true);
        LearnPrayers.setReminder(true, minute: 600);
        await s.syncNow();
        await a.close(s);

        s = await b.open(cloud);
        expect(
          CustomRoutines.byId('abc')!.steps.map((CustomStep x) => x.kind),
          sampleSteps.map((CustomStep x) => x.kind),
        );
        expect(CustomRoutines.byId('abc')!.minute, 1080);
        expect(CustomRoutines.byId('abc')!.reminder, isTrue);
        expect(LearnPrayers.progress('our-father@en').mastered, isTrue);
        expect(LearnPrayers.reminderMinute, 600);

        b.clock = 3000;
        CustomRoutines.save(sample(steps: sampleSteps.reversed.toList()));
        await s.syncNow();
        await b.close(s);

        s = await a.open(cloud);
        expect(
          CustomRoutines.byId('abc')!.steps.first.kind,
          CustomStepKind.silence,
        );
        a.clock = 4000;
        CustomRoutines.delete('abc');
        await s.syncNow();
        await a.close(s);

        s = await b.open(cloud);
        expect(CustomRoutines.all(), isEmpty);
        await b.close(s);
        expect(jsonEncode(cloud.data), contains('pl.sync.customroutines'));
        expect(CloudSync.isSyncedKey(CustomRoutines.storageKey), isTrue);
      },
    );

    testWidgets('Complete user builds, reorders and prays a routine', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugSet(complete: true);
      await screen(tester, CustomRoutinesScreen(now: now));
      await tap(tester, 'custom-new');
      await tester.enterText(find.byKey(const Key('custom-name')), 'Morning');
      await tap(tester, 'custom-add');
      await tap(tester, 'custom-pick-prayer-cpl:book:cpl-0007');
      await tap(tester, 'custom-add');
      await tap(tester, 'custom-category-novenas');
      await tap(tester, 'custom-pick-journey-novena');
      await tap(tester, 'custom-add');
      await tap(tester, 'custom-category-other');
      await tap(tester, 'custom-pick-examen-');
      await tap(tester, 'custom-step-menu-2');
      await tap(tester, 'custom-up-2');
      await tap(tester, 'custom-save');

      final CustomRoutine r = CustomRoutines.all().single;
      expect(r.name, 'Morning');
      expect(r.steps.map((CustomStep s) => s.kind), <CustomStepKind>[
        CustomStepKind.prayer,
        CustomStepKind.examen,
        CustomStepKind.journey,
      ]);
      expect(r.minute, isNull);
      expect(r.reminder, isFalse);

      await tap(tester, 'custom-routine-${r.id}');
      await tap(tester, 'custom-begin');
      expect(find.text('Our Father'), findsOneWidget);
      await tap(tester, 'custom-next');
      await tap(tester, 'custom-previous');
      expect(find.text('Our Father'), findsOneWidget);
      await tap(tester, 'custom-next');
      for (int i = 0; i < Examen.sources.length; i++) {
        await tap(tester, 'custom-next');
      }
      expect(Examen.completedDay, SpiritualDays.dayKey(now));
      await tap(tester, 'custom-next');
      expect(find.byKey(const Key('custom-done')), findsOneWidget);
      expect(Journeys.progress('novena')?.completed, 1);
      expect(Journeys.progress('novena')?.remindersOn, isFalse);
      expect(CustomRoutines.completed()[r.id], SpiritualDays.dayKey(now));
      expect(SpiritualDays.prayedOn(now), isTrue);
    });

    testWidgets('saves an optional time and reminder', (
      WidgetTester tester,
    ) async {
      NotificationService.instance.debugReset();
      NotificationService.instance.debugFakePlatform(granted: true);
      NotificationService.instance.debugNow = now;
      Entitlement.instance.debugSet(complete: true);
      CustomRoutines.save(sample(reminder: false));
      await screen(tester, CustomRoutinesScreen(now: now));
      await tap(tester, 'custom-menu-abc');
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('custom-reminder')),
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('custom-editor-list')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tap(tester, 'custom-reminder');
      await tap(tester, 'custom-day-7');
      await tap(tester, 'custom-save');
      expect(CustomRoutines.byId('abc')!.reminder, isTrue);
      expect(CustomRoutines.byId('abc')!.weekdays, <int>{1, 2, 3, 4, 5, 6});
      expect(pending(ReminderKind.customRoutine), isNotEmpty);

      await tap(tester, 'custom-menu-abc');
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tap(tester, 'custom-delete-confirm');
      expect(CustomRoutines.all(), isEmpty);
      expect(pending(ReminderKind.customRoutine), isEmpty);
    });

    testWidgets(
      'free users cannot create or pray routines but keep saved ones',
      (WidgetTester tester) async {
        CustomRoutines.save(sample());
        await screen(tester, CustomRoutinesScreen(now: now));
        expect(find.byKey(const Key('custom-new')), findsNothing);
        expect(find.text('Private evening routine'), findsOneWidget);
        await screen(tester, CustomRoutinePlayer(id: 'abc', now: now));
        expect(find.byKey(const Key('custom-begin')), findsNothing);

        await screen(tester, CustomRoutinesScreen(now: now));
        await tap(tester, 'custom-unlock');
        expect(find.byType(PaywallSheet), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 21));
      },
    );
  });

  testWidgets('Pray hub leads to both new features', (
    WidgetTester tester,
  ) async {
    await screen(tester, HubScreen(hub: Hub.pray, now: now));
    await tap(tester, 'custom-routines-card');
    expect(find.byType(CustomRoutinesScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(CustomRoutinesScreen))).pop();
    await tester.pumpAndSettle();
    await tap(tester, 'learn-by-heart-card');
    expect(find.byType(LearnPrayersScreen), findsOneWidget);
  });

  test('existing links are unchanged and routine links resolve', () {
    expect(
      DeepLinks.parseRoute('/routine'),
      const DeepLink(LinkKind.page, 'routine'),
    );
    expect(
      DeepLinks.parseRoute('/examen'),
      const DeepLink(LinkKind.page, 'examen'),
    );
    expect(
      NotificationService.linkForPayload('open:learn-by-heart'),
      const DeepLink(LinkKind.page, 'learn-by-heart'),
    );
    expect(
      DeepLinks.parseRoute('catholicprayerlife://my-routines'),
      const DeepLink(LinkKind.page, 'my-routines'),
    );
  });

  for (final String lang in <String>['es', 'fr', 'pt', 'it']) {
    testWidgets('new screens fit a narrow phone with large text in $lang', (
      WidgetTester tester,
    ) async {
      UiCopy.debugSystemCode = lang;
      Entitlement.instance.debugSet(complete: true);
      CustomRoutines.save(sample());
      LearnPrayers.save(LearnPrayers.byId('our-father')!.progressId, 2);
      final List<Widget> screens = <Widget>[
        LearnPrayersScreen(now: now),
        LearnPrayerPracticeScreen(id: 'our-father', now: now),
        CustomRoutinesScreen(now: now),
        CustomRoutineEditor(routine: CustomRoutines.byId('abc'), now: now),
        CustomStepPicker(now: now),
        CustomRoutinePlayer(id: 'abc', now: now),
      ];
      for (final Widget w in screens) {
        await screen(tester, w, width: 320, scale: 2);
        expect(
          tester.takeException(),
          isNull,
          reason: w.runtimeType.toString(),
        );
      }
      await tap(tester, 'custom-begin');
      expect(tester.takeException(), isNull);
    });
  }
}
