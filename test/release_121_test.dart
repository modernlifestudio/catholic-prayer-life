import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/icloud_copy.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/core/unlock_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/cloud_sync.dart';
import 'package:catholic_prayer/data/devotions.dart';
import 'package:catholic_prayer/data/free_tier.dart';
import 'package:catholic_prayer/data/journal.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/upgrade_prompt.dart';
import 'package:catholic_prayer/models/intention.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/saved_prayer.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/screens/prayer_detail_screen.dart';
import 'package:catholic_prayer/widgets/paywall_sheet.dart';

/// In-memory stand-in for NSUbiquitousKeyValueStore (one iCloud account).
class FakeCloud implements CloudStore {
  final Map<String, String> data = <String, String>{};
  bool refuse = false;
  int writes = 0;
  void Function(List<String> keys, bool quota)? listener;

  @override
  Future<Map<String, String>> getAll(List<String> keys) async =>
      <String, String>{
        for (final String k in keys)
          if (data[k] != null) k: data[k]!,
      };

  @override
  Future<bool> setAll(Map<String, String> values) async {
    writes++;
    if (refuse) return false;
    data.addAll(values);
    return true;
  }

  @override
  set onExternalChange(void Function(List<String> keys, bool quota)? f) =>
      listener = f;
}

/// One iPhone: its own device store, synced to [cloud].
class Device {
  Device(this.cloud, this.prefs);
  final FakeCloud cloud;
  Map<String, Object> prefs;
  int clock = 1000;

  Future<CloudSync> open() async {
    SharedPreferences.setMockInitialValues(prefs);
    await AppStorage.init();
    AppStorage.debugClearMemory();
    Journal.instance.debugReset();
    final CloudSync sync = CloudSync(store: cloud, clock: () => clock);
    await sync.start();
    return sync;
  }

  Future<void> close(CloudSync sync) async {
    sync.debugStop();
    final SharedPreferences p = await SharedPreferences.getInstance();
    prefs = <String, Object>{for (final String k in p.getKeys()) k: p.get(k)!};
  }
}

SavedPrayer fav(String id, String title) => SavedPrayer(
  category: 'c',
  title: title,
  source: 's',
  origin: 'manuscript',
  bookId: id,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('iCloud merge rules (SyncDoc)', () {
    test('union of both sides; newest edit wins', () {
      final SyncDoc a = SyncDoc(
        records: <String, SyncRecord>{
          'x': const SyncRecord(10, 'a-x'),
          'y': const SyncRecord(30, 'a-y'),
        },
      );
      final SyncDoc b = SyncDoc(
        records: <String, SyncRecord>{
          'y': const SyncRecord(20, 'b-y'),
          'z': const SyncRecord(5, 'b-z'),
        },
      );
      final SyncDoc m = SyncDoc.merge(a, b);
      expect(m.records.keys.toSet(), <String>{'x', 'y', 'z'});
      expect(m.records['y']!.value, 'a-y');
      expect(SyncDoc.merge(b, a).encode(), m.encode(), reason: 'order-free');
    });

    test('a tombstone removes older edits only, and is kept', () {
      final SyncDoc a = SyncDoc(tombstones: <String, int>{'x': 50, 'y': 50});
      final SyncDoc b = SyncDoc(
        records: <String, SyncRecord>{
          'x': const SyncRecord(40, 'old'),
          'y': const SyncRecord(60, 'edited after delete'),
        },
      );
      final SyncDoc m = SyncDoc.merge(a, b);
      expect(m.records.containsKey('x'), isFalse);
      expect(m.tombstones['x'], 50);
      expect(m.records['y']!.value, 'edited after delete');
      expect(m.tombstones.containsKey('y'), isFalse);
    });

    test('an empty, missing or damaged side never wipes the other', () {
      final SyncDoc a = SyncDoc(
        records: <String, SyncRecord>{'x': const SyncRecord(1, 'v')},
      );
      expect(SyncDoc.merge(a, null).records.keys, <String>['x']);
      expect(SyncDoc.merge(a, SyncDoc()).records.keys, <String>['x']);
      expect(SyncDoc.decode('{not json'), isNull);
      expect(
        SyncDoc.decode(
          jsonEncode(<String, Object>{'v': 99, 'r': <String, Object>{}}),
        ),
        isNull,
      );
    });

    test('fromLocal dates new and edited records, stones deleted ones', () {
      final SyncDoc base = SyncDoc(
        records: <String, SyncRecord>{
          'keep': const SyncRecord(5, 'same'),
          'edit': const SyncRecord(5, 'before'),
          'gone': const SyncRecord(5, 'bye'),
        },
      );
      final SyncDoc d = SyncDoc.fromLocal(
        <String, String>{'keep': 'same', 'edit': 'after', 'new': 'hi'},
        base,
        100,
      );
      expect(d.records['keep']!.t, 5);
      expect(d.records['edit']!.t, 100);
      expect(d.records['new']!.t, 100);
      expect(d.tombstones['gone'], 100);
      // First sync ever: everything already here is older than any edit.
      final SyncDoc first = SyncDoc.fromLocal(
        <String, String>{'a': '1'},
        null,
        100,
      );
      expect(first.records['a']!.t, SyncDoc.unknownAge);
      expect(first.tombstones, isEmpty);
    });

    test(
      'first sync keeps what this iPhone holds, even against an old deletion',
      () {
        final SyncDoc mine = SyncDoc.fromLocal(
          <String, String>{'mum': 'v'},
          null,
          100,
        );
        final SyncDoc cloud = SyncDoc(tombstones: <String, int>{'mum': 50});
        expect(
          SyncDoc.merge(mine, cloud, protectA: true).records.keys,
          <String>['mum'],
        );
        expect(SyncDoc.merge(mine, cloud).records, isEmpty);
      },
    );

    test('old tombstones are pruned', () {
      final SyncDoc a = SyncDoc(
        tombstones: <String, int>{'old': 10, 'new': 500},
      );
      final SyncDoc m = SyncDoc.merge(a, null, pruneBefore: 100);
      expect(m.tombstones.keys, <String>['new']);
    });
  });

  group('iCloud sync end to end (two devices, one account)', () {
    setUp(() => AppStorage.onWrite = null);

    test('delete and reinstall brings everything back', () async {
      final FakeCloud cloud = FakeCloud();
      final Device phone = Device(cloud, <String, Object>{});
      CloudSync s = await phone.open();
      AppStorage.saveSaved(<SavedPrayer>[fav('cpl-0139', 'Healing')]);
      AppStorage.saveIntentions(const <Intention>[
        Intention(name: 'Mum', litCount: 3),
      ]);
      Journal.instance.add('kThankful', 'Thank you', at: DateTime(2026, 12, 5));
      AppStorage.setStr('note:cpl-0139', 'for Dad');
      await s.syncNow();
      await phone.close(s);

      final Device reinstalled = Device(cloud, <String, Object>{});
      s = await reinstalled.open();
      expect(AppStorage.loadSaved().single.bookId, 'cpl-0139');
      expect(AppStorage.loadIntentions().single.litCount, 3);
      expect(Journal.instance.entries.single.text, 'Thank you');
      expect(AppStorage.getStr('note:cpl-0139'), 'for Dad');
      await reinstalled.close(s);
    });

    test(
      'second device: union, newest edit wins, deletes stay deleted',
      () async {
        final FakeCloud cloud = FakeCloud();
        final Device a = Device(cloud, <String, Object>{});
        final Device b = Device(cloud, <String, Object>{});

        CloudSync s = await a.open();
        AppStorage.saveIntentions(const <Intention>[
          Intention(name: 'Mum'),
          Intention(name: 'Tom'),
        ]);
        await s.syncNow();
        await a.close(s);

        b.clock = 2000;
        s = await b.open();
        expect(
          AppStorage.loadIntentions().map((Intention i) => i.name),
          <String>['Mum', 'Tom'],
        );
        // B lights a candle for Mum and removes Tom.
        AppStorage.saveIntentions(const <Intention>[
          Intention(name: 'Mum', litCount: 1),
        ]);
        AppStorage.saveSaved(<SavedPrayer>[fav('cpl-0022', 'Strength')]);
        await s.syncNow();
        await b.close(s);

        a.clock = 3000;
        s = await a.open();
        final List<Intention> onA = AppStorage.loadIntentions();
        expect(onA.map((Intention i) => i.name), <String>['Mum']);
        expect(onA.single.litCount, 1);
        expect(AppStorage.loadSaved().single.bookId, 'cpl-0022');
        await a.close(s);
      },
    );

    test(
      'offline: edits made without iCloud are merged later, nothing lost',
      () async {
        final FakeCloud cloud = FakeCloud();
        final Device a = Device(cloud, <String, Object>{});
        CloudSync s = await a.open();
        AppStorage.saveIntentions(const <Intention>[Intention(name: 'Mum')]);
        cloud.refuse = true; // offline or refused
        await s.syncNow();
        expect(s.tooLarge, contains('quota'));
        expect(AppStorage.loadIntentions().single.name, 'Mum');
        cloud.refuse = false;
        a.clock = 1500;
        AppStorage.saveIntentions(const <Intention>[
          Intention(name: 'Mum'),
          Intention(name: 'Ann'),
        ]);
        await s.syncNow();
        expect(s.tooLarge, isEmpty);
        final SyncDoc doc = SyncDoc.decode(cloud.data['pl.sync.intentions'])!;
        expect(doc.records.keys.toSet(), <String>{'mum', 'ann'});
        await a.close(s);
      },
    );

    test('switch off: no sync, both copies kept as they are', () async {
      final FakeCloud cloud = FakeCloud();
      final Device a = Device(cloud, <String, Object>{
        CloudSync.enabledKey: false,
      });
      final CloudSync s = await a.open();
      expect(CloudSync.enabled, isFalse);
      AppStorage.saveIntentions(const <Intention>[Intention(name: 'Mum')]);
      await s.syncNow();
      expect(cloud.writes, 0);
      await s.setEnabled(true);
      expect(cloud.data.containsKey('pl.sync.intentions'), isTrue);
      await a.close(s);
    });

    test('on by default', () async {
      final Device a = Device(FakeCloud(), <String, Object>{});
      final CloudSync s = await a.open();
      expect(CloudSync.enabled, isTrue);
      await a.close(s);
    });

    test(
      'stays inside the 1 MB iCloud limit; a huge journal stays local',
      () async {
        final FakeCloud cloud = FakeCloud();
        final Device a = Device(cloud, <String, Object>{});
        final CloudSync s = await a.open();
        AppStorage.saveIntentions(const <Intention>[Intention(name: 'Mum')]);
        final String big = 'x' * 2000;
        for (int i = 0; i < 600; i++) {
          Journal.instance.add(
            'kMoment',
            '$i $big',
            at: DateTime(2026, 1, 1).add(Duration(minutes: i)),
          );
        }
        await s.syncNow();
        expect(s.tooLarge, contains('journal'));
        expect(cloud.data.containsKey('pl.sync.intentions'), isTrue);
        expect(
          SyncDoc.decode(cloud.data['pl.sync.journal'])?.records ??
              const <String, SyncRecord>{},
          isEmpty,
        );
        final int total = cloud.data.entries.fold<int>(
          0,
          (int n, MapEntry<String, String> e) =>
              n + utf8.encode(e.key).length + utf8.encode(e.value).length,
        );
        expect(total, lessThan(1024 * 1024));
        expect(cloud.data.length, lessThan(1024));
        expect(
          Journal.instance.entries.length,
          600,
          reason: 'still on the iPhone',
        );
        await a.close(s);
      },
    );

    test('unavailable iCloud (no native side) is a quiet no-op', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await AppStorage.init();
      final CloudSync s = CloudSync();
      await s.start();
      AppStorage.saveIntentions(const <Intention>[Intention(name: 'Mum')]);
      await s.syncNow();
      expect(AppStorage.loadIntentions().single.name, 'Mum');
      s.debugStop();
    });

    test('sync keys cover user content and settings, not purchases', () {
      expect(CloudSync.isSyncedKey('saved_prayers'), isTrue);
      expect(CloudSync.isSyncedKey('intentions'), isTrue);
      expect(CloudSync.isSyncedKey('journal_v1'), isTrue);
      expect(CloudSync.isSyncedKey('note:cpl-0001'), isTrue);
      expect(CloudSync.isSyncedKey('icat:Mum'), isTrue);
      expect(CloudSync.isSyncedKey('irefl:Mum'), isTrue);
      expect(CloudSync.isSyncedKey('family_names'), isTrue);
      expect(CloudSync.isSyncedKey('ui_language'), isTrue);
      expect(CloudSync.isSyncedKey('icloud_sync_on'), isFalse);
      expect(CloudSync.isSyncedKey('upgrade_shown_day'), isFalse);
      expect(CloudSync.isSyncedKey('complete_purchase'), isFalse);
    });
  });

  group('1.2.1 free tier: the first prayer in every chapter', () {
    late List<Section> library;
    setUpAll(() {
      library = BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      );
      PrayerRepository.install(library);
    });
    tearDownAll(PrayerRepository.resetInstalled);

    test(
      'first listed prayer in each chapter is free; the rest stay locked',
      () {
        final DateTime day = DateTime(2026, 12, 9);
        final Prayer? potd = PrayerRepository.prayerForDay(day);
        final Set<String> firsts = FreeTier.firstInChapterIds(library);
        final Set<String> topicFirsts = FreeTier.firstInTopicIds(library);
        expect(firsts, hasLength(16));
        expect(FreeTier.essentialIds(library), hasLength(21));
        // 1.2.2 (QA TC-04): + first prayer of Anxiety, Grief and Gratitude.
        expect(FreeTier.alwaysFreeIds(library), hasLength(39));
        for (final Section s in library.skip(1)) {
          final Need firstNeed = s.needs.firstWhere(
            (Need n) => n.prayers.isNotEmpty,
          );
          expect(
            FreeTier.isFree(firstNeed.prayers.first, now: day),
            isTrue,
            reason: s.name,
          );
          bool seenFirstNeed = false;
          for (final Need n in s.needs) {
            if (n.prayers.isEmpty) continue;
            final bool isChapterFirst = !seenFirstNeed;
            seenFirstNeed = true;
            if (isChapterFirst) {
              expect(
                FreeTier.isFree(n.prayers.first, now: day),
                isTrue,
                reason: n.name,
              );
            }
            for (final Prayer p
                in isChapterFirst ? n.prayers.skip(1) : n.prayers) {
              if (p.bookId == potd?.bookId ||
                  firsts.contains(p.bookId) ||
                  topicFirsts.contains(p.bookId)) {
                continue;
              }
              expect(
                FreeTier.isFree(p, now: day),
                isFalse,
                reason: '${n.name} ${p.bookId}',
              );
            }
          }
        }
      },
    );

    test(
      'free is per prayer: the same prayer is free or locked everywhere',
      () {
        final Map<String, Set<bool>> seen = <String, Set<bool>>{};
        final DateTime day = DateTime(2026, 12, 9);
        for (final Section s in library) {
          for (final Need n in s.needs) {
            for (final Prayer p in n.prayers) {
              (seen[p.bookId!] ??= <bool>{}).add(FreeTier.isFree(p, now: day));
            }
          }
        }
        expect(seen.values.where((Set<bool> v) => v.length > 1), isEmpty);
      },
    );

    test('locked count per need is the need minus its free prayers', () {
      final DateTime day = DateTime(2026, 12, 9);
      final Need healing = library
          .firstWhere((Section s) => s.name == 'HEALING PRAYERS')
          .needs
          .first;
      expect(FreeTier.lockedCount(healing, now: day), healing.prayerCount - 1);
      final Section essentials = library.first;
      expect(FreeTier.lockedInSection(essentials, now: day), 0);
    });

    test("today's prayer and the essentials are free; 729 is counted", () {
      expect(PrayerRepository.uniquePrayerCount, 729);
      expect(FreeTier.essentialIds(library).length, 21);
      for (int d = 0; d < 60; d++) {
        final DateTime day = DateTime(2026, 12, 1).add(Duration(days: d));
        expect(
          FreeTier.isFree(PrayerRepository.prayerForDay(day)!, now: day),
          isTrue,
        );
      }
      for (final Need n in library.first.needs) {
        for (final Prayer p in n.prayers) {
          expect(FreeTier.isFree(p), isTrue);
        }
      }
    });

    testWidgets('lock screen names the need and counts only locked prayers', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugReset();
      Entitlement.instance.debugSet(complete: false, price: '£4.99');
      UpgradePrompt.debugReset();
      final Need healing = library
          .firstWhere((Section s) => s.name == 'HEALING PRAYERS')
          .needs
          .first;
      final int locked = FreeTier.lockedCount(healing);
      await tester.pumpWidget(
        MaterialApp(home: PrayerDetailScreen(need: healing, initialIndex: 1)),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          'The other $locked prayers in “Prayer for Physical Healing” are in Prayer Life Complete',
        ),
        findsOneWidget,
      );
      expect(find.text('Unlock all 729 prayers · £4.99 once'), findsOneWidget);
      // A list the app put together (not one of the book's needs) uses the general line.
      await tester.pumpWidget(
        MaterialApp(
          home: PrayerDetailScreen(
            key: const ValueKey<String>('hub'),
            need: Need(
              name: 'Family',
              description: '',
              prayers: <Prayer>[healing.prayers[1]],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('This prayer is part of Prayer Life Complete'),
        findsOneWidget,
      );
      Entitlement.instance.debugReset();
    });

    testWidgets('paywall shows the approved wording with the store price', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugReset();
      Entitlement.instance.debugSet(complete: false, price: r'$4.99');
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext c) => TextButton(
              onPressed: () => PaywallSheet.show(c),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Pray for every need: healing, grief, anxiety, family, Advent and more. Unlock all 729 prayers.',
        ),
        findsOneWidget,
      );
      for (final String b in <String>[
        'Every prayer in the book, not just the essentials',
        'Pray for everyone you love: unlimited intentions and candles',
        'Save favourites, keep a prayer journal',
        'Scripture by need, novenas, longer prayer times with music',
        'The lifetime purchase can be shared with your family.',
      ]) {
        expect(find.text(b), findsOneWidget, reason: b);
      }
      expect(find.text(r'Unlock all 729 prayers · $4.99 once'), findsOneWidget);
      Entitlement.instance.debugReset();
    });
  });

  group('1.2.1 copy', () {
    test('English unlock wording is exactly as approved', () {
      UiCopy.debugSystemCode = 'en';
      expect(
        UnlockCopy.lockTitle(needName: 'Prayer for Grief', locked: 2),
        'The other 2 prayers in “Prayer for Grief” are in Prayer Life Complete',
      );
      expect(
        UnlockCopy.lockTitle(),
        'This prayer is part of Prayer Life Complete',
      );
      expect(
        AppStrings.lockedSheetBody,
        "The first prayer in every chapter is free, along with today's prayer and the essential Catholic prayers. Unlock the rest with a lifetime purchase or a monthly subscription.",
      );
      expect(
        AppStrings.needPaywallBody(2),
        'The first prayer in every chapter is free. 2 prayers here, and the rest of the book, are in Prayer Life Complete.',
      );
      UiCopy.debugSystemCode = null;
    });

    test('no copy mentions AI; every language has every key', () {
      final RegExp ai = RegExp(
        r'\bAI\b|\bIA\b|artificial',
        caseSensitive: false,
      );
      for (final String code in UiCopy.supported) {
        for (final String k in UnlockCopy.keys) {
          expect(
            ai.hasMatch(UnlockCopy.raw(k, code)),
            isFalse,
            reason: '$code $k',
          );
        }
        for (final String k in ICloudCopy.keys) {
          final String t = ICloudCopy.raw(k, code);
          expect(ai.hasMatch(t), isFalse, reason: '$code $k');
          if (code != 'en') expect(t, isNot(ICloudCopy.raw(k, 'en')));
        }
      }
      expect(UnlockCopy.languages.toSet(), UiCopy.supported.toSet());
    });

    test('claims on the paywall exist in Complete', () {
      expect(Devotions.requiresComplete, isTrue); // novenas
      expect(
        FreeTier.freeIntentions,
        1,
      ); // unlimited intentions and candles in Complete
      expect(FreeTier.freeFavourites, 0); // favourites in Complete
      expect(
        File('lib/data/journal.dart').readAsStringSync(),
        contains('Prayer Life Complete'),
      );
      expect(
        File('lib/v12/strings.dart').readAsStringSync(),
        contains('Scripture for every need is part of Prayer Life Complete'),
      );
      expect(
        File('lib/v12/strings.dart').readAsStringSync(),
        contains('Longer times and music are part of Prayer Life Complete'),
      );
    });

    test('iCloud key-value entitlement is in the Runner target', () {
      expect(
        File('ios/Runner/Runner.entitlements').readAsStringSync(),
        contains('com.apple.developer.ubiquity-kvstore-identifier'),
      );
      expect(
        'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;'
            .allMatches(
              File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(),
            )
            .length,
        3,
      );
      expect(
        File('ios/Runner/AppDelegate.swift').readAsStringSync(),
        contains('NSUbiquitousKeyValueStore'),
      );
    });
  });
}
