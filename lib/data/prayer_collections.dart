import 'package:flutter/widgets.dart';
import 'dart:convert';

import '../models/saved_prayer.dart';
import 'app_storage.dart';

class PrayerCollection {
  PrayerCollection({
    required this.id,
    required this.name,
    required List<SavedPrayer> prayers,
  }) : prayers = List<SavedPrayer>.unmodifiable(prayers);

  final String id;
  final String name;
  final List<SavedPrayer> prayers;

  bool contains(SavedPrayer p) =>
      prayers.any((SavedPrayer x) => x.identity == p.identity);

  List<SavedPrayer> available(List<SavedPrayer> saved) {
    final Map<String, SavedPrayer> byId = <String, SavedPrayer>{
      for (final SavedPrayer s in saved) s.identity: s,
    };
    return <SavedPrayer>[
      for (final SavedPrayer p in prayers) ?byId[p.identity],
    ];
  }

  Map<String, Object> toJson() => <String, Object>{
    'id': id,
    'name': name,
    'prayers': <Map<String, String>>[
      for (final SavedPrayer p in prayers) p.toJson(),
    ],
  };

  static PrayerCollection? fromJson(Object? o) {
    if (o is! Map) return null;
    final Object? id = o['id'];
    final Object? name = o['name'];
    final Object? list = o['prayers'];
    if (id is! String || id.isEmpty || name is! String || name.trim().isEmpty) {
      return null;
    }
    final List<SavedPrayer> prayers = <SavedPrayer>[];
    final Set<String> seen = <String>{};
    if (list is List) {
      for (final Object? p in list) {
        if (p is Map &&
            p['category'] is String &&
            p['title'] is String &&
            p['source'] is String &&
            (p['origin'] == null || p['origin'] is String) &&
            (p['bookId'] == null || p['bookId'] is String)) {
          final SavedPrayer s = SavedPrayer(
            category: p['category'] as String,
            title: p['title'] as String,
            source: p['source'] as String,
            origin: p['origin'] as String?,
            bookId: p['bookId'] as String?,
          );
          if (seen.add(s.identity)) prayers.add(s);
        }
      }
    }
    return PrayerCollection(id: id, name: name, prayers: prayers);
  }
}

enum CollectionNameError { empty, tooLong, duplicate }

/// Named groups of the person's saved prayers. A prayer can be in several.
class PrayerCollections {
  const PrayerCollections._();

  static const String storageKey = 'prayer_collections_v1';
  static const int maxName = 60;
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);
  static int _seq = 0;

  static List<PrayerCollection> load() {
    final String? raw = AppStorage.getStr(storageKey);
    if (raw == null) return <PrayerCollection>[];
    try {
      final Object? o = jsonDecode(raw);
      if (o is! List) return <PrayerCollection>[];
      final Set<String> seen = <String>{};
      final List<PrayerCollection> out = <PrayerCollection>[];
      for (final Object? e in o) {
        final PrayerCollection? c = PrayerCollection.fromJson(e);
        if (c != null && seen.add(c.id)) out.add(c);
      }
      return out;
    } on FormatException {
      return <PrayerCollection>[];
    }
  }

  static PrayerCollection? byId(String id) {
    for (final PrayerCollection c in load()) {
      if (c.id == id) return c;
    }
    return null;
  }

  static void _save(List<PrayerCollection> list) {
    AppStorage.setStr(
      storageKey,
      jsonEncode(<Object>[for (final PrayerCollection c in list) c.toJson()]),
    );
    changes.value++;
  }

  static String clean(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((String w) => w.isNotEmpty)
      .join(' ');

  static CollectionNameError? validate(String name, {String? except}) {
    final String n = clean(name);
    if (n.isEmpty) return CollectionNameError.empty;
    if (n.characters.length > maxName) return CollectionNameError.tooLong;
    for (final PrayerCollection c in load()) {
      if (c.id != except && clean(c.name).toLowerCase() == n.toLowerCase()) {
        return CollectionNameError.duplicate;
      }
    }
    return null;
  }

  static PrayerCollection? create(String name) {
    if (validate(name) != null) return null;
    final List<PrayerCollection> list = load();
    String id;
    do {
      id = '${DateTime.now().microsecondsSinceEpoch}-${_seq++}';
    } while (list.any((PrayerCollection c) => c.id == id));
    final PrayerCollection c = PrayerCollection(
      id: id,
      name: clean(name),
      prayers: const <SavedPrayer>[],
    );
    _save(<PrayerCollection>[...list, c]);
    return c;
  }

  static void _replace(
    String id,
    PrayerCollection Function(PrayerCollection c) change,
  ) {
    final List<PrayerCollection> list = load();
    final int i = list.indexWhere((PrayerCollection c) => c.id == id);
    if (i < 0) return;
    list[i] = change(list[i]);
    _save(list);
  }

  static bool rename(String id, String name) {
    if (byId(id) == null || validate(name, except: id) != null) return false;
    _replace(
      id,
      (PrayerCollection c) =>
          PrayerCollection(id: c.id, name: clean(name), prayers: c.prayers),
    );
    return true;
  }

  /// Deletes the collection only; the saved prayers themselves remain.
  static void delete(String id) =>
      _save(load().where((PrayerCollection c) => c.id != id).toList());

  static void setPrayers(String id, List<SavedPrayer> prayers) {
    final Set<String> seen = <String>{};
    _replace(
      id,
      (PrayerCollection c) => PrayerCollection(
        id: c.id,
        name: c.name,
        prayers: <SavedPrayer>[
          for (final SavedPrayer p in prayers)
            if (seen.add(p.identity)) p,
        ],
      ),
    );
  }

  static void toggle(String id, SavedPrayer p) {
    final PrayerCollection? c = byId(id);
    if (c == null) return;
    setPrayers(
      id,
      c.contains(p)
          ? c.prayers
                .where((SavedPrayer x) => x.identity != p.identity)
                .toList()
          : <SavedPrayer>[...c.prayers, p],
    );
  }

  /// Moves a prayer within the prayers currently shown.
  static void move(
    String id,
    SavedPrayer p,
    int delta,
    List<SavedPrayer> saved,
  ) {
    final PrayerCollection? c = byId(id);
    if (c == null) return;
    final List<SavedPrayer> shown = c.available(saved);
    final int i = shown.indexWhere((SavedPrayer x) => x.identity == p.identity);
    final int j = i + delta;
    if (i < 0 || j < 0 || j >= shown.length) return;
    final SavedPrayer other = shown[j];
    final List<SavedPrayer> all = List<SavedPrayer>.of(c.prayers);
    final int a = all.indexWhere((SavedPrayer x) => x.identity == p.identity);
    final int b = all.indexWhere(
      (SavedPrayer x) => x.identity == other.identity,
    );
    all[a] = other;
    all[b] = c.prayers[a];
    setPrayers(id, all);
  }

  /// Removes prayers that the person has just un-saved.
  static void forget(Set<String> identities) {
    if (identities.isEmpty || AppStorage.getStr(storageKey) == null) return;
    final List<PrayerCollection> list = load();
    bool changed = false;
    final List<PrayerCollection> next = <PrayerCollection>[];
    for (final PrayerCollection c in list) {
      final List<SavedPrayer> kept = c.prayers
          .where((SavedPrayer p) => !identities.contains(p.identity))
          .toList();
      if (kept.length != c.prayers.length) changed = true;
      next.add(PrayerCollection(id: c.id, name: c.name, prayers: kept));
    }
    if (changed) _save(next);
  }
}
