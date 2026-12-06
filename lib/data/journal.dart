import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'app_storage.dart';

/// One private journal entry. Stays on the device.
class JournalEntry {
  const JournalEntry({required this.at, required this.kind, required this.text});

  final DateTime at;

  /// S12 key: kPraying, kStruggle, kThankful, kMoment or kRevisit.
  final String kind;
  final String text;

  Map<String, Object> toJson() => <String, Object>{
    'at': at.millisecondsSinceEpoch,
    'kind': kind,
    'text': text,
  };

  static JournalEntry? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? at = raw['at'];
    final Object? kind = raw['kind'];
    final Object? text = raw['text'];
    if (at is! int || kind is! String || text is! String) return null;
    return JournalEntry(
      at: DateTime.fromMillisecondsSinceEpoch(at),
      kind: Journal.kinds.contains(kind) ? kind : 'kMoment',
      text: text,
    );
  }
}

/// The private prayer journal (Prayer Life Complete), newest first.
class Journal extends ChangeNotifier {
  Journal._();

  static final Journal instance = Journal._();

  static const String _key = 'journal_v1';
  static const List<String> kinds = <String>[
    'kPraying', 'kStruggle', 'kThankful', 'kMoment', 'kRevisit',
  ];

  List<JournalEntry>? _cache;

  List<JournalEntry> get entries {
    if (_cache != null) return List<JournalEntry>.unmodifiable(_cache!);
    final List<JournalEntry> out = <JournalEntry>[];
    final String? raw = AppStorage.getStr(_key);
    if (raw != null) {
      try {
        for (final Object? e in jsonDecode(raw) as List<dynamic>) {
          final JournalEntry? j = JournalEntry.fromJson(e);
          if (j != null) out.add(j);
        }
      } catch (_) {
        // A damaged store reads as empty rather than crashing.
      }
    }
    out.sort((JournalEntry a, JournalEntry b) => b.at.compareTo(a.at));
    _cache = out;
    return List<JournalEntry>.unmodifiable(out);
  }

  void _write(List<JournalEntry> list) {
    _cache = list;
    AppStorage.setStr(
      _key,
      jsonEncode(<Map<String, Object>>[for (final JournalEntry e in list) e.toJson()]),
    );
    notifyListeners();
  }

  void add(String kind, String text, {DateTime? at}) {
    final String t = text.trim();
    if (t.isEmpty) return;
    final List<JournalEntry> list = <JournalEntry>[
      JournalEntry(at: at ?? DateTime.now(), kind: kinds.contains(kind) ? kind : 'kMoment', text: t),
      ...entries,
    ]..sort((JournalEntry a, JournalEntry b) => b.at.compareTo(a.at));
    _write(list);
  }

  void remove(JournalEntry entry) =>
      _write(entries.where((JournalEntry e) => !identical(e, entry) &&
          !(e.at == entry.at && e.text == entry.text)).toList());

  /// Read again from the device after an iCloud merge.
  void reload() {
    _cache = null;
    notifyListeners();
  }

  @visibleForTesting
  void debugReset() => _cache = null;
}
