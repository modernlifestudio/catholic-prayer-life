import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/saved_prayers_controller.dart';
import 'package:catholic_prayer/core/strings_150.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/cloud_sync.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/examen.dart';
import 'package:catholic_prayer/data/free_tier.dart';
import 'package:catholic_prayer/data/intention_reminders.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/prayer_streak.dart';
import 'package:catholic_prayer/data/reminder_plan.dart';
import 'package:catholic_prayer/data/saints_catalog.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/models/intention.dart';
import 'package:catholic_prayer/models/saved_prayer.dart';
import 'package:catholic_prayer/screens/examen_screen.dart';
import 'package:catholic_prayer/screens/prayer_journey_screen.dart';
import 'package:catholic_prayer/screens/saved_screen.dart';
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

Widget _wrap(Widget child, {IntentionsController? intentions}) => MaterialApp(
  home: SavedPrayersScope(
    controller: SavedPrayersController(),
    child: IntentionsScope(
      controller: intentions ?? IntentionsController(),
      child: child,
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final DateTime now = DateTime(2026, 12, 29, 10);

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    AppStorage.debugClearMemory();
    Entitlement.instance.debugReset();
    Entitlement.instance.debugSet(complete: false);
    NotificationService.instance.debugReset();
    UiCopy.debugSystemCode = 'en';
  });

  tearDown(() {
    AppStorage.onWrite = null;
    Entitlement.instance.debugReset();
    NotificationService.instance.debugReset();
    UiCopy.debugSystemCode = null;
  });

  List<PlannedReminder> pending(ReminderKind kind) => NotificationService
      .instance
      .debugPending
      .values
      .where((PlannedReminder r) => r.kind == kind)
      .toList();

  group('intentions', () {
    test('the free tier still includes one intention', () {
      expect(FreeTier.freeIntentions, 1);
      expect(FreeTier.canAddIntention(current: 0, complete: false), isTrue);
      expect(FreeTier.canAddIntention(current: 1, complete: false), isFalse);
      expect(FreeTier.canAddIntention(current: 1, complete: true), isTrue);
    });

    test('reminders need Complete and stop when answered or deleted', () async {
      NotificationService.instance.debugFakePlatform(granted: true);
      NotificationService.instance.debugNow = now;
      AppStorage.saveIntentions(const <Intention>[
        Intention(name: 'Mum'),
        Intention(name: 'Dad'),
        Intention(name: 'Exam'),
      ]);
      IntentionReminders.set('Mum', minuteOfDay: 18 * 60 + 15);
      IntentionReminders.set('Dad', minuteOfDay: 19 * 60);
      IntentionReminders.set('Exam', minuteOfDay: 20 * 60);

      await NotificationService.instance.reschedule(now: now);
      expect(pending(ReminderKind.intentionSpecific), isEmpty);
      expect(IntentionReminders.loadAll(), hasLength(3));

      Entitlement.instance.debugSet(complete: true);
      await NotificationService.instance.reschedule(now: now);
      final List<PlannedReminder> all = pending(ReminderKind.intentionSpecific);
      expect(all, isNotEmpty);
      final PlannedReminder mum = all.firstWhere(
        (PlannedReminder r) => r.payload == ReminderPayloads.intention('Mum'),
      );
      expect(mum.when, DateTime(2026, 12, 29, 18, 15));
      expect(mum.id, inInclusiveRange(9700, 9799));

      AppStorage.saveIntentions(<Intention>[
        Intention(name: 'Mum', answeredAt: DateTime(2026, 12, 28)),
        Intention(name: 'Dad'),
      ]);
      await NotificationService.instance.reschedule(now: now);
      expect(
        pending(
          ReminderKind.intentionSpecific,
        ).map((PlannedReminder r) => r.payload).toSet(),
        <String>{ReminderPayloads.intention('Dad')},
      );
      expect(
        AppStorage.loadIntentions().first.answeredAt,
        DateTime(2026, 12, 28),
      );

      Entitlement.instance.debugSet(complete: false);
      await NotificationService.instance.reschedule(now: now);
      expect(pending(ReminderKind.intentionSpecific), isEmpty);
    });

    testWidgets('free users see answered items without dated history', (
      WidgetTester tester,
    ) async {
      final IntentionsController c = IntentionsController(
        initial: <Intention>[
          const Intention(name: 'Family'),
          Intention(name: 'Old prayer', answeredAt: DateTime(2026, 12, 1)),
        ],
      );
      await tester.pumpWidget(_wrap(const SavedScreen(), intentions: c));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Intentions'));
      await tester.pumpAndSettle();

      expect(find.text('Family'), findsOneWidget);
      expect(find.text('Old prayer'), findsOneWidget);
      expect(find.byKey(const Key('answered-group')), findsNothing);
      expect(find.textContaining('1 Dec 2026'), findsNothing);

      await tester.tap(find.byKey(const Key('intention-options-Family')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('opt-reminder')));
      await tester.pumpAndSettle();
      expect(find.byType(PaywallSheet), findsOneWidget);
      expect(IntentionReminders.isEnabled('Family'), isFalse);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 21));
    });

    testWidgets('Complete user sets a reminder from Saved', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugSet(complete: true);
      NotificationService.instance.debugFakePlatform(granted: true);
      AppStorage.saveIntentions(const <Intention>[Intention(name: 'Family')]);
      final IntentionsController c = IntentionsController(
        initial: const <Intention>[Intention(name: 'Family')],
      );
      await tester.pumpWidget(_wrap(const SavedScreen(), intentions: c));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Intentions'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('intention-options-Family')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('opt-reminder')));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(IntentionReminders.forName('Family')?.minuteOfDay, 19 * 60);
      expect(pending(ReminderKind.intentionSpecific), isNotEmpty);

      await tester.tap(find.byKey(const Key('intention-options-Family')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('opt-reminder')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('intention-reminder-off')));
      await tester.pumpAndSettle();
      expect(IntentionReminders.isEnabled('Family'), isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('denied notification permission saves no reminder', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugSet(complete: true);
      NotificationService.instance.debugFakePlatform(granted: false);
      final IntentionsController c = IntentionsController(
        initial: const <Intention>[Intention(name: 'Family')],
      );
      await tester.pumpWidget(_wrap(const SavedScreen(), intentions: c));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Intentions'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('intention-options-Family')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('opt-reminder')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(IntentionReminders.isEnabled('Family'), isFalse);
      expect(find.text(S150.t('denied')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('journey history follows the Complete purchase', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final IntentionsController c = IntentionsController(
        initial: <Intention>[
          Intention(
            name: 'Earlier',
            addedAt: DateTime(2026, 11, 1),
            answeredAt: DateTime(2026, 12, 1),
          ),
          Intention(
            name: 'Later',
            addedAt: DateTime(2026, 11, 2),
            answeredAt: DateTime(2026, 12, 20),
          ),
        ],
      );
      await tester.pumpWidget(
        _wrap(PrayerJourneyScreen(now: now), intentions: c),
      );
      await tester.pumpAndSettle();
      expect(find.text('Earlier'), findsOneWidget);
      expect(find.text('Later'), findsOneWidget);
      expect(find.byKey(const Key('journey-answered-locked')), findsOneWidget);
      expect(find.textContaining('20 Dec 2026'), findsNothing);

      Entitlement.instance.debugSet(complete: true);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('journey-answered-locked')), findsNothing);
      expect(find.textContaining('20 Dec 2026'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Later')).dy,
        lessThan(tester.getTopLeft(find.text('Earlier')).dy),
      );
    });

    testWidgets('Complete user chooses the answered date', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugSet(complete: true);
      final IntentionsController c = IntentionsController(
        initial: const <Intention>[Intention(name: 'Family')],
      );
      await tester.pumpWidget(
        _wrap(PrayerJourneyScreen(now: now), intentions: c),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('intention-answer-Family')),
      );
      await tester.tap(find.byKey(const Key('intention-answer-Family')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('21'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(c.items.single.answeredAt, DateTime(2026, 12, 21, 12));
    });
  });

  group('days prayed', () {
    PrayerStreak on(List<int> days, int today) => PrayerStreak.fromDays(
      days.map((int d) => SpiritualDays.dayKey(DateTime(2026, 12, d))),
      DateTime(2026, 12, today),
    );

    test('counts prayed days and allows today to remain open', () {
      expect(on(<int>[], 10).days, 0);
      expect(on(<int>[], 10).hasPrayed, isFalse);
      expect(on(<int>[8, 9, 10], 10).days, 3);
      expect(on(<int>[8, 9], 10).days, 2);
      expect(on(<int>[8, 9], 10).prayedToday, isFalse);
    });

    test('one grace day keeps the count', () {
      final PrayerStreak s = on(<int>[7, 8], 10);
      expect(s.days, 2);
      expect(s.graceRecent, isTrue);
      expect(on(<int>[7, 8, 10], 10).days, 3);
      expect(on(<int>[7, 8, 10], 10).graceRecent, isTrue);
    });

    test('two mercy days keep the count and a third ends it', () {
      expect(on(<int>[7, 8], 11).days, 2);
      expect(on(<int>[7, 8], 11).hasPrayed, isTrue);
      expect(on(<int>[7, 8], 12).days, 0);
      expect(on(<int>[7, 8], 12).hasPrayed, isTrue);
      expect(on(<int>[6, 8, 10], 10).days, 3);
      expect(on(<int>[6, 8, 10, 12], 12).days, 1);
      expect(on(<int>[1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 13], 13).days, 11);
    });

    test('ignores damaged and future dates and crosses clock changes', () {
      final PrayerStreak s = PrayerStreak.fromDays(<String>[
        '2026-03-28',
        '2026-03-29',
        '2026-03-30',
        '2026-02-31',
        'bad',
        '2026-04-01',
      ], DateTime(2026, 3, 30));
      expect(s.days, 3);
    });

    testWidgets('journey shows the grace note and records a prayer', (
      WidgetTester tester,
    ) async {
      SpiritualDays.record(DateTime(2026, 12, 27, 9));
      await tester.pumpWidget(_wrap(PrayerJourneyScreen(now: now)));
      await tester.pumpAndSettle();
      expect(find.text('1 day prayed'), findsOneWidget);
      expect(find.text(S150.t('daysGrace')), findsOneWidget);
      await tester.tap(find.byKey(const Key('journey-mark-prayed')));
      await tester.pumpAndSettle();
      expect(find.text('2 days prayed'), findsOneWidget);
      expect(SpiritualDays.prayedOn(now), isTrue);
    });
  });

  group('Nightly Examen', () {
    test('bedtime reminder is optional and uses its own identifiers', () async {
      NotificationService.instance.debugFakePlatform(granted: true);
      expect(Examen.reminderOn, isFalse);
      await NotificationService.instance.reschedule(now: now);
      expect(pending(ReminderKind.bedtime), isEmpty);

      Examen.setReminder(true, minuteOfDay: 22 * 60);
      AppStorage.setFlag(ReminderStore.quietOnKey, true);
      await NotificationService.instance.reschedule(now: now);
      List<PlannedReminder> r = pending(ReminderKind.bedtime);
      expect(r, isNotEmpty);
      expect(r.first.when, DateTime(2026, 12, 29, 22));
      expect(r.first.payload, 'open:examen');
      for (final PlannedReminder p in r) {
        expect(p.id, inInclusiveRange(14000, 14099));
        expect(ReminderIds.kindOf(p.id), ReminderKind.bedtime);
      }

      Examen.complete(now);
      await NotificationService.instance.reschedule(now: now);
      r = pending(ReminderKind.bedtime);
      expect(r.first.when, DateTime(2026, 12, 30, 22));

      ReminderStore.setMasterOn(false);
      await NotificationService.instance.reschedule(now: now);
      expect(pending(ReminderKind.bedtime), isEmpty);
      ReminderStore.setMasterOn(true);

      Examen.setReminder(false);
      await NotificationService.instance.reschedule(now: now);
      expect(pending(ReminderKind.bedtime), isEmpty);
      expect(Examen.minute, 22 * 60);
    });

    test('bedtime identifiers overlap no other reminder range', () {
      for (final ReminderKind k in ReminderKind.values) {
        if (k == ReminderKind.bedtime) continue;
        final int base = ReminderIds.baseFor(k);
        expect(base + 99 < 14000 || base > 14099, isTrue, reason: k.name);
      }
      for (final List<int> range in <List<int>>[
        <int>[9900, 9999],
        <int>[12000, 12099],
        <int>[13000, 13199],
      ]) {
        expect(range[1] < 14000, isTrue);
      }
      expect(
        File('docs/notification-ids.md').readAsStringSync(),
        contains('14000–14099'),
      );
    });

    test('bedtime notification opens the Examen and old links remain', () {
      expect(
        NotificationService.linkForPayload('open:examen'),
        const DeepLink(LinkKind.page, 'examen'),
      );
      expect(
        NotificationService.linkForPayload('open:journey'),
        const DeepLink(LinkKind.page, 'journey'),
      );
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://intention/Mum')),
        DeepLinks.parseRoute('/intention/Mum'),
      );
    });

    testWidgets('Pray hub opens the guided Examen, which records prayer', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (BuildContext context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(HubScreen.route(Hub.pray, now: now)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('examen-card')), findsOneWidget);
      await tester.tap(find.byKey(const Key('examen-card')));
      await tester.pumpAndSettle();
      expect(find.byType(ExamenScreen), findsOneWidget);

      await tester.tap(find.byKey(const Key('examen-next')));
      await tester.pumpAndSettle();
      for (int i = 1; i <= 6; i++) {
        expect(find.text(S150.t('s$i')), findsWidgets);
        expect(
          Examen.sources[i - 1].url,
          startsWith('https://www.vatican.va/'),
        );
        await tester.tap(find.byKey(const Key('examen-next')));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const Key('examen-done')), findsOneWidget);
      expect(SpiritualDays.prayedOn(now), isTrue);
    });

    testWidgets('bedtime reminder turns on only with permission', (
      WidgetTester tester,
    ) async {
      NotificationService.instance.debugFakePlatform(granted: false);
      await tester.pumpWidget(_wrap(ExamenScreen(now: now)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('examen-reminder')));
      await tester.pumpAndSettle();
      expect(Examen.reminderOn, isFalse);

      NotificationService.instance.debugFakePlatform(granted: true);
      await tester.tap(find.byKey(const Key('examen-reminder')));
      await tester.pumpAndSettle();
      expect(Examen.reminderOn, isTrue);
      expect(find.byKey(const Key('examen-reminder-time')), findsOneWidget);
      await tester.tap(find.byKey(const Key('examen-reminder-time')));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('examen-reminder')));
      await tester.pumpAndSettle();
      expect(Examen.reminderOn, isFalse);
    });
  });

  group('iCloud', () {
    test(
      'intentions, days prayed, favourites, reminders and settings sync',
      () async {
        final _Cloud cloud = _Cloud();
        final _Phone a = _Phone();
        final _Phone b = _Phone();

        CloudSync s = await a.open(cloud);
        final Set<String> writes = <String>{};
        final void Function(String)? listener = AppStorage.onWrite;
        AppStorage.onWrite = (String k) {
          writes.add(k);
          listener?.call(k);
        };
        AppStorage.saveIntentions(<Intention>[
          Intention(name: 'Mum', answeredAt: DateTime(2026, 12, 28, 12)),
        ]);
        SpiritualDays.record(now);
        AppStorage.saveSaved(const <SavedPrayer>[
          SavedPrayer(
            category: 'c',
            title: 'Healing',
            source: 's',
            origin: 'manuscript',
            bookId: 'cpl-0139',
          ),
        ]);
        IntentionReminders.set('Dad', minuteOfDay: 8 * 60);
        Examen.setReminder(true, minuteOfDay: 22 * 60);
        AppStorage.setAppearance('dark');
        AppStorage.setUiLanguage('fr');
        AppStorage.setSpeechFactor(0.8);
        AppStorage.setSanctuaryOn(true);
        AppStorage.setReminderTime(const TimeOfDay(hour: 6, minute: 30));
        ReminderStore.setMinute(ReminderStore.middayTimeKey, 12 * 60 + 10);
        AppStorage.setStr(
          SaintsCatalog.favouritesKey,
          jsonEncode(<String>['francis']),
        );
        AppStorage.setFlag('complete_purchase', true);
        AppStorage.setVoiceId('device-voice');
        expect(
          writes,
          containsAll(<String>[
            'appearance',
            'ui_language',
            'speech_factor',
            'sanctuary_on',
            Examen.reminderKey,
            ReminderStore.middayTimeKey,
            IntentionReminders.storageKey,
          ]),
        );
        a.clock = 2000;
        await s.syncNow();
        await a.close(s);

        b.clock = 3000;
        s = await b.open(cloud);
        expect(
          AppStorage.loadIntentions().single.answeredAt,
          DateTime(2026, 12, 28, 12),
        );
        expect(PrayerStreak.current(now).days, 1);
        expect(AppStorage.loadSaved().single.bookId, 'cpl-0139');
        expect(IntentionReminders.forName('Dad')?.minuteOfDay, 480);
        expect(Examen.reminderOn, isTrue);
        expect(Examen.minute, 1320);
        expect(AppStorage.appearance, 'dark');
        expect(AppStorage.uiLanguage, 'fr');
        expect(AppStorage.speechFactor, 0.8);
        expect(AppStorage.sanctuaryOn, isTrue);
        expect(AppStorage.reminderTime, const TimeOfDay(hour: 6, minute: 30));
        expect(ReminderStore.middayMinute, 730);
        expect(SaintsCatalog.favouriteIds(), <String>{'francis'});
        expect(CloudSync.isSyncedKey('complete_purchase'), isFalse);
        expect(cloud.data.values.join(), isNot(contains('device-voice')));

        b.clock = 4000;
        AppStorage.setAppearance('light');
        AppStorage.setUiLanguage(null);
        IntentionReminders.remove('Dad');
        await s.syncNow();
        await b.close(s);

        a.clock = 5000;
        s = await a.open(cloud);
        expect(AppStorage.appearance, 'light');
        expect(AppStorage.uiLanguage, isNull);
        expect(IntentionReminders.loadAll(), isEmpty);
        await a.close(s);
      },
    );

    test('damaged settings from iCloud do not change stored types', () async {
      final _Cloud cloud = _Cloud();
      cloud.data['pl.sync.settings'] = jsonEncode(<String, Object>{
        'v': 1,
        'r': <String, Object>{
          'speech_factor': <String, Object>{'t': 2000, 'v': '"fast"'},
        },
        'd': <String, int>{},
      });
      final _Phone p = _Phone();
      final CloudSync s = await p.open(cloud);
      expect(AppStorage.speechFactor, 1);
      await p.close(s);
    });

    test('iCloud key-value entitlement is declared', () {
      final String ent = File(
        'ios/Runner/Runner.entitlements',
      ).readAsStringSync();
      expect(ent, contains('com.apple.developer.ubiquity-kvstore-identifier'));
      expect(
        File('ios/Runner/AppDelegate.swift').readAsStringSync(),
        contains('NSUbiquitousKeyValueStore'),
      );
    });
  });

  test('new text is translated and gentle in every language', () {
    final Set<String> keys = S150.table['en']!.keys.toSet();
    final RegExp banned = RegExp(
      r'AI|artificial intelligence|streak|missed|dont forget|hurry|last chance|in a row',
      caseSensitive: false,
    );
    expect(S150.table.keys.toSet(), <String>{'en', 'es', 'fr', 'pt', 'it'});
    for (final MapEntry<String, Map<String, String>> lang
        in S150.table.entries) {
      expect(lang.value.keys.toSet(), keys, reason: lang.key);
      for (final String k in keys) {
        final String v = lang.value[k]!;
        expect(v.trim(), isNotEmpty, reason: '${lang.key} $k');
        expect(banned.hasMatch(v), isFalse, reason: '${lang.key} $k: $v');
        for (final String ph in <String>['{0}', '{1}']) {
          expect(
            v.contains(ph),
            S150.table['en']![k]!.contains(ph),
            reason: '${lang.key} $k',
          );
        }
      }
      UiCopy.debugSystemCode = lang.key;
      expect(S150.t('examen'), lang.value['examen']);
    }
  });

  for (final String lang in <String>['en', 'es', 'fr', 'pt', 'it']) {
    testWidgets('Examen fits a small screen with large text: $lang', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      UiCopy.debugSystemCode = lang;
      await tester.pumpWidget(
        MaterialApp(
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: ExamenScreen(now: now),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('examen-next')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
