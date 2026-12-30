import 'dart:async';
import 'personal_dates.dart';
import 'spiritual_days.dart';
import 'prayer_chain.dart';
import 'pray_with_me.dart';
import 'referral.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app_storage.dart';
import 'synced_preferences.dart';
import 'intention_reminders.dart';
import 'saints_catalog.dart';
import 'journeys.dart';
import 'learn_prayers.dart';
import 'custom_routines.dart';

/// 1.2.1: keeps the user's own prayer life in their own iCloud, through
/// Apple's iCloud key-value store (NSUbiquitousKeyValueStore), so it comes
/// back after deleting and reinstalling the app or on a new iPhone.
///
/// What syncs: saved prayers (favourites), intentions with their candles,
/// intention categories and reflections, private notes on prayers, the
/// family prayer names and the prayer journal. Nothing goes anywhere but
/// the user's own iCloud account; there is no server and no analytics.
///
/// Merge (on launch, on every change from iCloud and after local edits):
///  * the union of both sides, record by record, keyed by a stable id;
///  * for the same id the newest edit wins;
///  * a deletion is kept as a dated tombstone so it does not come back,
///    and it only wins over an edit older than itself;
///  * a side that is empty, missing or unreadable never wipes the other.
///
/// iCloud key-value storage allows 1 MB and 1024 keys per app. Each
/// collection is one key (5 keys in all). If the total would pass
/// [budgetBytes], the largest collections are left on the device only and
/// [tooLarge] lists them so Settings can say so.
class SyncDoc {
  SyncDoc({Map<String, SyncRecord>? records, Map<String, int>? tombstones})
    : records = records ?? <String, SyncRecord>{},
      tombstones = tombstones ?? <String, int>{};

  static const int version = 1;

  final Map<String, SyncRecord> records;
  final Map<String, int> tombstones;

  bool get isEmpty => records.isEmpty && tombstones.isEmpty;

  String encode() {
    final List<String> ids = records.keys.toList()..sort();
    final List<String> dead = tombstones.keys.toList()..sort();
    return jsonEncode(<String, Object>{
      'v': version,
      'r': <String, Object>{
        for (final String id in ids)
          id: <String, Object>{'t': records[id]!.t, 'v': records[id]!.value},
      },
      'd': <String, int>{for (final String id in dead) id: tombstones[id]!},
    });
  }

  /// Null when [raw] is missing, damaged or written by a newer version.
  static SyncDoc? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? j = jsonDecode(raw);
      if (j is! Map) return null;
      final Object? v = j['v'];
      if (v is! int || v > version) return null;
      final SyncDoc doc = SyncDoc();
      final Object? r = j['r'];
      if (r is Map) {
        r.forEach((Object? id, Object? e) {
          if (id is String && e is Map && e['t'] is int && e['v'] is String) {
            doc.records[id] = SyncRecord(e['t'] as int, e['v'] as String);
          }
        });
      }
      final Object? d = j['d'];
      if (d is Map) {
        d.forEach((Object? id, Object? t) {
          if (id is String && t is int) doc.tombstones[id] = t;
        });
      }
      return doc;
    } catch (_) {
      return null;
    }
  }

  /// Time given to records that were on the device before sync existed:
  /// older than any real edit, so a dated edit or deletion wins over them.
  static const int unknownAge = 1;

  /// This device's current state as a dated document. [base] is the state
  /// agreed at the last sync (null the first time): unchanged records keep
  /// their time, new or edited ones get [now], and records in [base] that
  /// are gone from [local] become tombstones dated [now].
  static SyncDoc fromLocal(Map<String, String> local, SyncDoc? base, int now) {
    final SyncDoc doc = SyncDoc();
    local.forEach((String id, String value) {
      final SyncRecord? before = base?.records[id];
      final int t = before != null && before.value == value
          ? before.t
          : (base == null ? unknownAge : now);
      doc.records[id] = SyncRecord(t, value);
    });
    if (base != null) {
      doc.tombstones.addAll(base.tombstones);
      for (final String id in base.records.keys) {
        if (!local.containsKey(id)) doc.tombstones[id] = now;
      }
      // Re-added since it was deleted: the record is newer, drop the stone.
      doc.tombstones.removeWhere(
        (String id, int t) => (doc.records[id]?.t ?? -1) > t,
      );
    }
    return doc;
  }

  /// Record-by-record union; newest edit wins; tombstones win only over
  /// older edits. Equal times pick the same winner on every device.
  ///
  /// [protectA] is set the first time a device syncs: what it already
  /// holds is kept even against an older deletion from another device,
  /// so turning sync on can never remove anything from this iPhone.
  static SyncDoc merge(
    SyncDoc a,
    SyncDoc? b, {
    int? pruneBefore,
    bool protectA = false,
  }) {
    final SyncDoc out = SyncDoc();
    final Set<String> ids = <String>{
      ...a.records.keys,
      ...a.tombstones.keys,
      if (b != null) ...b.records.keys,
      if (b != null) ...b.tombstones.keys,
    };
    for (final String id in ids) {
      final SyncRecord? ra = a.records[id];
      final SyncRecord? rb = b?.records[id];
      SyncRecord? rec;
      if (ra == null) {
        rec = rb;
      } else if (rb == null) {
        rec = ra;
      } else if (ra.t != rb.t) {
        rec = ra.t > rb.t ? ra : rb;
      } else {
        rec = ra.value.compareTo(rb.value) >= 0 ? ra : rb;
      }
      final int? ta = a.tombstones[id];
      final int? tb = b?.tombstones[id];
      final int? dead = ta == null
          ? tb
          : (tb == null ? ta : (ta > tb ? ta : tb));
      final bool protectedHere = protectA && rec != null && identical(rec, ra);
      if (dead != null && !protectedHere && (rec == null || dead >= rec.t)) {
        if (pruneBefore == null || dead >= pruneBefore) {
          out.tombstones[id] = dead;
        }
      } else if (rec != null) {
        out.records[id] = rec;
      }
    }
    return out;
  }
}

@immutable
class SyncRecord {
  const SyncRecord(this.t, this.value);

  /// Milliseconds since the epoch of the last edit.
  final int t;
  final String value;

  @override
  bool operator ==(Object other) =>
      other is SyncRecord && other.t == t && other.value == value;

  @override
  int get hashCode => Object.hash(t, value);
}

/// One kind of user content and how it is read from and written to the
/// device store. Values are the record's own stored JSON (or text).
abstract class SyncCollection {
  const SyncCollection();

  /// Short name; also part of the iCloud key and the base key.
  String get name;

  String get cloudKey => 'pl.sync.$name';

  /// Local records in display order (id → stored value).
  Map<String, String> read();

  /// Replaces the local records with [records], ordered by [order].
  void write(Map<String, String> records, List<String> order);

  /// Where records that arrived from another device go: true puts the
  /// newest first (favourites), false adds them at the end.
  bool get newFirst => false;
}

class _JsonListCollection extends SyncCollection {
  const _JsonListCollection(
    this.name,
    this.key,
    this.idOf, {
    this.newFirst = false,
  });

  @override
  final String name;
  final String key;
  final String? Function(Map<String, dynamic> item) idOf;
  @override
  final bool newFirst;

  @override
  Map<String, String> read() {
    final Map<String, String> out = <String, String>{};
    final String? raw = AppStorage.rawPref(key) ?? AppStorage.getStr(key);
    if (raw == null) return out;
    try {
      for (final Object? item in jsonDecode(raw) as List<dynamic>) {
        if (item is! Map<String, dynamic>) continue;
        final String? id = idOf(item);
        if (id == null || out.containsKey(id)) continue;
        out[id] = jsonEncode(item);
      }
    } catch (_) {
      // A damaged list reads as nothing to add; it is never overwritten
      // with less than the other side holds.
    }
    return out;
  }

  @override
  void write(Map<String, String> records, List<String> order) {
    final List<Object?> list = <Object?>[
      for (final String id in order)
        if (records[id] != null) jsonDecode(records[id]!),
    ];
    AppStorage.setStrQuiet(key, jsonEncode(list));
  }
}

class _KeyValueCollection extends SyncCollection {
  const _KeyValueCollection(this.name, this.prefixes, this.exactKeys);

  @override
  final String name;
  final List<String> prefixes;
  final List<String> exactKeys;

  bool owns(String key) =>
      exactKeys.contains(key) || prefixes.any(key.startsWith);

  @override
  Map<String, String> read() {
    final Map<String, String> out = <String, String>{};
    final List<String> keys = <String>[
      for (final String p in prefixes) ...AppStorage.keysWithPrefix(p),
      ...exactKeys,
    ]..sort();
    for (final String k in keys) {
      final String? v = AppStorage.getStr(k);
      if (v != null) out[k] = v;
    }
    return out;
  }

  @override
  void write(Map<String, String> records, List<String> order) {
    for (final String k in read().keys) {
      if (!records.containsKey(k)) AppStorage.setStrQuiet(k, null);
    }
    records.forEach(AppStorage.setStrQuiet);
  }
}

class _PreferencesCollection extends SyncCollection {
  const _PreferencesCollection(this.name, this.types);

  @override
  final String name;
  final Map<String, String> types;

  @override
  Map<String, String> read() => SyncedPreferences.read(types);

  @override
  void write(Map<String, String> records, List<String> order) =>
      SyncedPreferences.write(types, records);
}

class _FavouriteSaintsCollection extends SyncCollection {
  const _FavouriteSaintsCollection();

  @override
  String get name => 'favouritesaints';

  @override
  Map<String, String> read() => <String, String>{
    for (final String id in SaintsCatalog.favouriteIds()) id: '1',
  };

  @override
  void write(Map<String, String> records, List<String> order) {
    final List<String> ids = records.keys.toList()..sort();
    AppStorage.setStrQuiet(
      SaintsCatalog.favouritesKey,
      ids.isEmpty ? null : jsonEncode(ids),
    );
  }
}

class _JourneysCollection extends SyncCollection {
  const _JourneysCollection();

  @override
  String get name => 'journeys';

  @override
  Map<String, String> read() {
    final String? raw = AppStorage.getStr(Journeys.storageKey);
    if (raw == null) return <String, String>{};
    try {
      final Object? o = jsonDecode(raw);
      if (o is! Map) return <String, String>{};
      return <String, String>{
        for (final MapEntry<dynamic, dynamic> e in o.entries)
          if (e.key is String && e.value != null)
            e.key as String: jsonEncode(e.value),
      };
    } catch (_) {
      return <String, String>{};
    }
  }

  @override
  void write(Map<String, String> records, List<String> order) {
    AppStorage.setStrQuiet(
      Journeys.storageKey,
      jsonEncode(<String, Object?>{
        for (final MapEntry<String, String> e in records.entries)
          e.key: jsonDecode(e.value),
      }),
    );
    Journeys.changes.value++;
  }
}

class _StringMapCollection extends SyncCollection {
  const _StringMapCollection(this.name, this.key);
  @override
  final String name;
  final String key;

  @override
  Map<String, String> read() {
    final String? raw = AppStorage.getStr(key);
    if (raw == null) return <String, String>{};
    try {
      final Object? o = jsonDecode(raw);
      if (o is! Map) return <String, String>{};
      return <String, String>{
        for (final MapEntry<dynamic, dynamic> e in o.entries)
          if (e.key is String && e.value is String)
            e.key as String: e.value as String,
      };
    } on FormatException {
      return <String, String>{};
    }
  }

  @override
  void write(Map<String, String> records, List<String> order) {
    AppStorage.setStrQuiet(key, jsonEncode(records));
  }
}

/// 1.7.1: the best prayer chain, in its own iCloud key beside candledays.
/// Older app versions neither read nor write this key.
class _BestChainCollection extends SyncCollection {
  const _BestChainCollection();

  @override
  String get name => 'prayerchainbest';

  @override
  Map<String, String> read() {
    final int best = PrayerChain.storedBest;
    return best > 0 ? <String, String>{'best': '$best'} : <String, String>{};
  }

  @override
  void write(Map<String, String> records, List<String> order) {
    final int? value = int.tryParse(records['best'] ?? '');
    final int current = PrayerChain.storedBest;
    if (value != null && value > current) {
      AppStorage.applyingCloud(
        () => AppStorage.writeTypedQuiet(PrayerChain.bestKey, value),
      );
    }
  }
}

/// The native side (ios/Runner/AppDelegate.swift, "prayerlife/icloud").
abstract class CloudStore {
  /// Values for [keys]; a missing key is absent. Throws if unavailable.
  Future<Map<String, String>> getAll(List<String> keys);

  /// Writes [values]; returns false if iCloud refused (for example over quota).
  Future<bool> setAll(Map<String, String> values);

  /// Called with the keys iCloud changed from another device, and whether
  /// the change was a quota violation.
  set onExternalChange(void Function(List<String> keys, bool quota)? f);
}

class MethodChannelCloudStore implements CloudStore {
  MethodChannelCloudStore() {
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'changed') {
        final Map<dynamic, dynamic>? args =
            call.arguments as Map<dynamic, dynamic>?;
        final List<String> keys = <String>[
          for (final Object? k
              in (args?['keys'] as List<dynamic>? ?? <dynamic>[]))
            if (k is String) k,
        ];
        _onChange?.call(keys, args?['reason'] == 'quota');
      }
      return null;
    });
  }

  static const MethodChannel _channel = MethodChannel('prayerlife/icloud');

  void Function(List<String> keys, bool quota)? _onChange;

  @override
  set onExternalChange(void Function(List<String> keys, bool quota)? f) =>
      _onChange = f;

  @override
  Future<Map<String, String>> getAll(List<String> keys) async {
    final Map<dynamic, dynamic>? r = await _channel
        .invokeMethod<Map<dynamic, dynamic>>('getAll', <String, Object>{
          'keys': keys,
        });
    return <String, String>{
      if (r != null)
        for (final MapEntry<dynamic, dynamic> e in r.entries)
          if (e.key is String && e.value is String)
            e.key as String: e.value as String,
    };
  }

  @override
  Future<bool> setAll(Map<String, String> values) async =>
      await _channel.invokeMethod<bool>('setAll', <String, Object>{
        'values': values,
      }) ??
      false;
}

class CloudSync extends ChangeNotifier {
  CloudSync({CloudStore? store, int Function()? clock})
    : _store = store,
      _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  static CloudSync instance = CloudSync();

  /// Settings switch "Sync with iCloud"; on unless the user turns it off.
  static const String enabledKey = 'icloud_sync_on';
  static String baseKey(String name) => 'icloud_base:$name';

  /// Leaves headroom under Apple's 1 MB per app.
  static const int budgetBytes = 960 * 1024;

  /// Tombstones older than this are dropped (a year is plenty for every
  /// device to have seen them).
  static const Duration keepTombstones = Duration(days: 400);

  static const _KeyValueCollection _kv = _KeyValueCollection(
    'kv',
    <String>['note:', 'icat:', 'irefl:'],
    <String>['family_names', Referral.codeKey, Referral.invitedKey],
  );

  /// In upload priority: if iCloud space runs short, later ones stay local.
  static final List<SyncCollection> collections = <SyncCollection>[
    _JsonListCollection('intentions', AppStorage.intentionsKey, (
      Map<String, dynamic> i,
    ) {
      final Object? n = i['name'];
      return n is String && n.trim().isNotEmpty ? n.trim().toLowerCase() : null;
    }),
    _JsonListCollection('saved', AppStorage.savedKey, _savedId, newFirst: true),
    _kv,
    _JsonListCollection('mydates', PersonalDates.key, (Map<String, dynamic> d) {
      final Object? id = d['id'];
      return id is String && id.isNotEmpty ? id : null;
    }),
    _JsonListCollection('candledays', SpiritualDays.key, (
      Map<String, dynamic> d,
    ) {
      final Object? day = d['day'];
      return day is String ? day : null;
    }),
    const _BestChainCollection(),
    _JsonListCollection('praywithme', PrayWithMe.key, (Map<String, dynamic> d) {
      final Object? id = d['id'];
      return id is String && id.isNotEmpty ? id : null;
    }),
    _JsonListCollection('intentionreminders', IntentionReminders.storageKey, (
      Map<String, dynamic> r,
    ) {
      final IntentionReminderItem? item = IntentionReminderItem.fromJson(r);
      return item?.name.trim().toLowerCase();
    }),
    const _PreferencesCollection('settings', SyncedPreferences.settings),
    const _PreferencesCollection('reminders', SyncedPreferences.reminders),
    const _FavouriteSaintsCollection(),
    const _JourneysCollection(),
    _JsonListCollection(
      'customroutines',
      CustomRoutines.storageKey,
      (Map<String, dynamic> r) => CustomRoutine.fromJson(r)?.id,
    ),
    const _StringMapCollection(
      'customroutinedays',
      CustomRoutines.completedKey,
    ),
    const _StringMapCollection('learnprayers', LearnPrayers.progressKey),
    const _KeyValueCollection('learnreminders', <String>[], <String>[
      LearnPrayers.reminderKey,
      LearnPrayers.practisedKey,
    ]),
    _JsonListCollection('journal', 'journal_v1', (Map<String, dynamic> e) {
      final Object? at = e['at'];
      final Object? text = e['text'];
      if (at is! int || text is! String) return null;
      return '$at:${_hash(text)}';
    }),
  ];

  static String? _savedId(Map<String, dynamic> m) {
    final Object? title = m['title'];
    if (title is! String) return null;
    final Object? origin = m['origin'];
    final Object? id = m['bookId'];
    if (origin == 'manuscript') {
      if (id is String && id.isNotEmpty) return 'manuscript:$id';
      return 'manuscript-title:$title';
    }
    if (origin == 'original') return 'original:$title';
    return 'legacy:$title';
  }

  static String _hash(String s) {
    int h = 0x811c9dc5;
    for (final int c in utf8.encode(s)) {
      h = ((h ^ c) * 0x01000193) & 0xffffffff;
    }
    return h.toRadixString(16);
  }

  /// Keys whose writes should be synced.
  static bool isSyncedKey(String key) =>
      key == PrayerChain.bestKey ||
      key == AppStorage.savedKey ||
      key == AppStorage.intentionsKey ||
      key == 'journal_v1' ||
      key == PersonalDates.key ||
      key == SpiritualDays.key ||
      key == PrayWithMe.key ||
      key == IntentionReminders.storageKey ||
      key == SaintsCatalog.favouritesKey ||
      key == Journeys.storageKey ||
      key == CustomRoutines.storageKey ||
      key == CustomRoutines.completedKey ||
      key == LearnPrayers.progressKey ||
      key == LearnPrayers.reminderKey ||
      key == LearnPrayers.practisedKey ||
      SyncedPreferences.owns(key) ||
      _kv.owns(key);

  CloudStore? _store;
  final int Function() _clock;
  bool _started = false;
  bool _unavailable = false;
  Future<void>? _running;
  bool _again = false;
  Timer? _debounce;

  /// Collections kept on this device only because iCloud space ran out.
  Set<String> tooLarge = <String>{};

  /// When the last sync finished, or null.
  DateTime? lastSynced;

  /// Called after a merge changed local data (names of collections), so
  /// the screens can reload what they show.
  void Function(Set<String> changed)? onApplied;

  static bool get enabled => AppStorage.getFlag(enabledKey, fallback: true);

  /// True while sync is running for this launch.
  bool get active => _started && !_unavailable && enabled;

  /// Start syncing (on launch). Never throws; without iCloud (tests,
  /// simulators without an account) it quietly does nothing.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    AppStorage.onWrite = _onLocalWrite;
    try {
      _store ??= MethodChannelCloudStore();
      _store!.onExternalChange = (List<String> keys, bool quota) {
        if (quota) tooLarge = <String>{...tooLarge, 'quota'};
        if (enabled) unawaited(syncNow());
      };
    } catch (_) {
      _unavailable = true;
      return;
    }
    if (enabled) await syncNow();
  }

  /// The Settings switch. Turning it off stops syncing but keeps every
  /// copy (this iPhone's and iCloud's) as it is.
  Future<void> setEnabled(bool on) async {
    AppStorage.setFlag(enabledKey, on);
    notifyListeners();
    if (on) {
      if (!_started) {
        await start();
      } else {
        await syncNow();
      }
    }
  }

  void _onLocalWrite(String key) {
    if (!active || !isSyncedKey(key)) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 2), () => unawaited(syncNow()));
  }

  /// Merge this device with iCloud now.
  Future<void> syncNow() {
    if (_unavailable || !enabled || _store == null) return Future<void>.value();
    if (_running != null) {
      _again = true;
      return _running!;
    }
    final Completer<void> done = Completer<void>();
    _running = done.future;
    () async {
      try {
        do {
          _again = false;
          await _syncOnce();
        } while (_again);
      } catch (_) {
        // Keep the app working; try again on the next change or launch.
      } finally {
        _running = null;
        done.complete();
      }
    }();
    return done.future;
  }

  Future<void> _syncOnce() async {
    final CloudStore store = _store!;
    Map<String, String> remoteRaw;
    try {
      remoteRaw = await store.getAll(<String>[
        for (final SyncCollection c in collections) c.cloudKey,
      ]);
    } on MissingPluginException {
      _unavailable = true;
      return;
    }
    final int now = _clock();
    final int prune = now - keepTombstones.inMilliseconds;
    final Set<String> changed = <String>{};
    final Map<String, String> encoded = <String, String>{};
    final Set<String> skipped = <String>{};

    for (final SyncCollection c in collections) {
      final String? rawRemote = remoteRaw[c.cloudKey];
      final SyncDoc? remote = SyncDoc.decode(rawRemote);
      if (rawRemote != null && rawRemote.isNotEmpty && remote == null) {
        // Written by a newer version of the app, or damaged: leave both
        // sides exactly as they are.
        skipped.add(c.name);
        continue;
      }
      final Map<String, String> local = c.read();
      final SyncDoc? base = SyncDoc.decode(AppStorage.getStr(baseKey(c.name)));
      final SyncDoc mine = SyncDoc.fromLocal(local, base, now);
      final SyncDoc merged = SyncDoc.merge(
        mine,
        remote,
        pruneBefore: prune,
        protectA: base == null,
      );

      // A best chain only grows: two devices keep the larger of the two.
      if (c.name == 'prayerchainbest') {
        int highest = 0;
        int time = 0;
        for (final SyncDoc? doc in <SyncDoc?>[mine, remote]) {
          final SyncRecord? r = doc?.records['best'];
          final int value = int.tryParse(r?.value ?? '') ?? 0;
          if (r != null && value > highest) {
            highest = value;
            time = r.t;
          }
          if (r != null && r.t > time) time = r.t;
        }
        final int deleted =
            merged.tombstones['best'] ?? mine.tombstones['best'] ?? 0;
        final int deletedRemote = remote?.tombstones['best'] ?? 0;
        // Data is never reset by this app; keep any positive best chain.
        if (highest > 0) {
          int t = time;
          if (deleted >= t) t = deleted + 1;
          if (deletedRemote >= t) t = deletedRemote + 1;
          merged.records['best'] = SyncRecord(t, '$highest');
          merged.tombstones.remove('best');
        }
      }

      if (!mapEquals(_values(merged), local)) {
        c.write(_values(merged), _order(c, local, merged));
        changed.add(c.name);
      }
      final String enc = merged.encode();
      AppStorage.setStrQuiet(baseKey(c.name), enc);
      if (enc != rawRemote && !(merged.isEmpty && rawRemote == null)) {
        encoded[c.name] = enc;
      }
    }

    // Keep under Apple's limit: count what stays in iCloud as it is plus
    // what we are about to write, in priority order.
    final Map<String, String> upload = <String, String>{};
    final Set<String> over = <String>{};
    int used = 0;
    for (final SyncCollection c in collections) {
      final String? value = encoded[c.name] ?? remoteRaw[c.cloudKey];
      if (value == null) continue;
      final int size =
          utf8.encode(c.cloudKey).length + utf8.encode(value).length;
      if (used + size > budgetBytes) {
        over.add(c.name);
        continue;
      }
      used += size;
      if (encoded.containsKey(c.name)) upload[c.cloudKey] = value;
    }
    bool ok = true;
    if (upload.isNotEmpty) ok = await store.setAll(upload);
    tooLarge = <String>{...over, if (!ok) 'quota'};
    lastSynced = DateTime.fromMillisecondsSinceEpoch(now);
    if (changed.isNotEmpty) onApplied?.call(changed);
    notifyListeners();
  }

  static Map<String, String> _values(SyncDoc d) => <String, String>{
    for (final MapEntry<String, SyncRecord> e in d.records.entries)
      e.key: e.value.value,
  };

  /// Local order is kept; records from another device go first or last,
  /// newest first or in the order they were made.
  static List<String> _order(
    SyncCollection c,
    Map<String, String> local,
    SyncDoc merged,
  ) {
    final List<String> kept = <String>[
      for (final String id in local.keys)
        if (merged.records.containsKey(id)) id,
    ];
    final List<String> arrived =
        merged.records.keys
            .where((String id) => !local.containsKey(id))
            .toList()
          ..sort((String a, String b) {
            final int ta = merged.records[a]!.t;
            final int tb = merged.records[b]!.t;
            return c.newFirst ? tb.compareTo(ta) : ta.compareTo(tb);
          });
    return c.newFirst
        ? <String>[...arrived, ...kept]
        : <String>[...kept, ...arrived];
  }

  @visibleForTesting
  void debugStop() {
    _debounce?.cancel();
    if (identical(AppStorage.onWrite, _onLocalWrite)) AppStorage.onWrite = null;
    _started = false;
  }
}
