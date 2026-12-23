import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../v12/extras.dart';
import 'app_analytics.dart';
import 'app_storage.dart';
import 'daily_prayer.dart';

/// Complete Scripture of the Day entry (Phase 9).
@immutable
class DailyScriptureEntry {
  const DailyScriptureEntry({
    required this.ref,
    required this.text,
    required this.translation,
    required this.explanation,
    required this.reflection,
    required this.relatedPrayer,
  });

  final String ref;
  final String text;
  final String translation;
  final String explanation;
  final String reflection;
  final String relatedPrayer;

  Map<String, Object> toJson() => <String, Object>{
    'ref': ref,
    'text': text,
    'tr': translation,
    'ex': explanation,
    'rf': reflection,
    'pr': relatedPrayer,
  };

  static DailyScriptureEntry? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? ref = raw['ref'];
    final Object? text = raw['text'];
    if (ref is! String || text is! String) return null;
    return DailyScriptureEntry(
      ref: ref,
      text: text,
      translation: (raw['tr'] as String?) ?? 'Douay-Rheims (Public Domain)',
      explanation: (raw['ex'] as String?) ?? '',
      reflection: (raw['rf'] as String?) ?? '',
      relatedPrayer: (raw['pr'] as String?) ?? '',
    );
  }
}

/// Scripture of the Day service with save & share support (free for all users).
class ScriptureDailyService {
  const ScriptureDailyService._();

  static const String savedKey = 'cpl_saved_scripture_v1';
  static const String appStoreUrl =
      'https://apps.apple.com/app/id6820480958';

  static DailyScriptureEntry forDay(DateTime day) {
    final Passage? p = Scripture.forDay(day);
    final DailyPrayerEntry dp = DailyPrayerService.forDay(day);
    final String ref = p?.ref ?? dp.scriptureRef;
    final String text = p?.text ?? dp.scriptureText;

    return DailyScriptureEntry(
      ref: ref,
      text: text,
      translation: 'Douay-Rheims Bible (Public Domain)',
      explanation:
          'This passage from $ref is read in the tradition of the Catholic Church as a living word of encouragement and guidance for daily discipleship.',
      reflection: dp.reflection,
      relatedPrayer: dp.closingPrayer,
    );
  }

  static List<DailyScriptureEntry> saved() {
    final String? raw = AppStorage.getStr(savedKey);
    if (raw == null) return <DailyScriptureEntry>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <DailyScriptureEntry>[];
      return <DailyScriptureEntry>[
        for (final Object? item in decoded)
          if (DailyScriptureEntry.fromJson(item)
              case final DailyScriptureEntry e)
            e,
      ];
    } catch (_) {
      return <DailyScriptureEntry>[];
    }
  }

  static bool isSaved(String ref) =>
      saved().any((DailyScriptureEntry e) => e.ref == ref);

  static bool toggleSaved(DailyScriptureEntry entry, {DateTime? now}) {
    final List<DailyScriptureEntry> list = saved();
    final int idx = list.indexWhere((DailyScriptureEntry e) => e.ref == entry.ref);
    final bool nowSaved;
    if (idx >= 0) {
      list.removeAt(idx);
      nowSaved = false;
    } else {
      list.insert(0, entry);
      nowSaved = true;
    }
    AppStorage.setStr(
      savedKey,
      jsonEncode(<Map<String, Object>>[
        for (final DailyScriptureEntry e in list) e.toJson(),
      ]),
    );
    AppAnalytics.track(
      'scripture_saved_toggled',
      AnalyticsCategory.engagement,
      properties: <String, Object>{'ref': entry.ref, 'saved': nowSaved},
      now: now,
    );
    return nowSaved;
  }

  /// Formatted branded share text with subtle Catholic Prayer Life link.
  static String shareText(DailyScriptureEntry entry) =>
      '“${entry.text}”\n— ${entry.ref} (${entry.translation})\n\nShared from Catholic Prayer Life\n$appStoreUrl';
}
