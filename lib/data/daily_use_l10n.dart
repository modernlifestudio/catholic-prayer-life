import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/ui_copy.dart';
import 'scripture_daily.dart';

/// Translations of the daily-use features added in the daily-use release
/// (Daily Prayer, Morning/Midday/Evening prayer, guided programmes, Saint of
/// the Day, Scripture of the Day, Personal Prayer Journey, reminder
/// preferences, notification prompts and messages, re-engagement copy) in
/// Spanish, French, Portuguese and Italian.
///
/// assets/data/daily_use_l10n.json maps each English source string to its
/// translation per language. Stored content (completion history, saved
/// Scripture, programme titles) stays English; it is translated here only
/// when shown. Anything missing for a language is shown in English.
class DailyUseL10n {
  const DailyUseL10n._();

  static const String assetPath = 'assets/data/daily_use_l10n.json';

  static Map<String, Map<String, String>> _data = <String, Map<String, String>>{};

  static Future<void> load() async {
    try {
      install(await rootBundle.loadString(assetPath));
    } catch (_) {
      // English only if the asset cannot be read.
    }
  }

  static void install(String raw) {
    final Map<String, dynamic> decoded = jsonDecode(raw) as Map<String, dynamic>;
    _data = <String, Map<String, String>>{
      for (final MapEntry<String, dynamic> e in decoded.entries)
        e.key: <String, String>{
          for (final MapEntry<String, dynamic> t
              in (e.value as Map<String, dynamic>).entries)
            t.key: t.value as String,
        },
    };
  }

  @visibleForTesting
  static void reset() => _data = <String, Map<String, String>>{};

  @visibleForTesting
  static Map<String, Map<String, String>> get debugData => _data;

  static final RegExp _daySuffix = RegExp(r'^(.*) \(Day (\d+)\)$');
  static const String _explPrefix = 'This passage from ';
  static const String _explTemplate =
      'This passage from {0} is read in the tradition of the Catholic Church as a living word of encouragement and guidance for daily discipleship.';

  /// [english] in the app language. English, or a string with no
  /// translation, is returned unchanged.
  static String t(String english) {
    final String code = UiCopy.code;
    if (code == 'en' || english.isEmpty) return english;
    final Map<String, String>? m = _data[code];
    if (m == null) return english;
    final String? hit = m[english];
    if (hit != null) return hit;
    // Programme day titles repeated with a " (Day N)" suffix.
    final RegExpMatch? day = _daySuffix.firstMatch(english);
    if (day != null) {
      final String? base = m[day.group(1)!];
      final String? suffix = m[' (Day {0})'];
      if (base != null && suffix != null) {
        return base + suffix.replaceAll('{0}', day.group(2)!);
      }
    }
    return english;
  }

  /// The translation of the template [english] with {0}, {1}… replaced by
  /// [args]. Arguments are used as given; translate them before passing.
  static String f(String english, List<Object> args) {
    String s = t(english);
    for (int i = 0; i < args.length; i++) {
      s = s.replaceAll('{$i}', args[i].toString());
    }
    return s;
  }

  /// A Scripture reference as shown: translated book name, and for other
  /// languages no "(Douay-Rheims)" tag, because the verse is rendered from
  /// the Douay-Rheims in that language rather than quoted from it.
  static String ref(String english) {
    final String code = UiCopy.code;
    if (code == 'en') return english;
    final String? hit = _data[code]?[english];
    if (hit != null) return _withoutTag(hit);
    const String tag = ' (Douay-Rheims)';
    if (english.endsWith(tag)) {
      final String bare = english.substring(0, english.length - tag.length);
      final String? b = _data[code]?[bare];
      if (b != null) return b;
    }
    return english;
  }

  static String _withoutTag(String translated) {
    const String tag = ' (Douay-Rheims)';
    return translated.endsWith(tag)
        ? translated.substring(0, translated.length - tag.length)
        : translated;
  }

  /// The Scripture of the Day explanation, built from an English [ref].
  static String explanation(String ref) {
    final String english =
        'This passage from $ref is read in the tradition of the Catholic Church as a living word of encouragement and guidance for daily discipleship.';
    if (UiCopy.code == 'en') return english;
    final String tpl = t(_explTemplate);
    if (!english.startsWith(_explPrefix)) return english;
    return tpl.replaceAll('{0}', DailyUseL10n.ref(ref));
  }

  /// A completion-history title stored in English, shown in the app language.
  static String historyTitle(String stored) {
    if (UiCopy.code == 'en') return stored;
    const String dailyPrefix = 'Daily Prayer — ';
    if (stored.startsWith(dailyPrefix)) {
      return f('Daily Prayer — {0}', <Object>[
        t(stored.substring(dailyPrefix.length)),
      ]);
    }
    final RegExpMatch? prog = RegExp(r'^(.*) — Day (\d+)$').firstMatch(stored);
    if (prog != null) {
      return f('{0} — Day {1}', <Object>[t(prog.group(1)!), prog.group(2)!]);
    }
    return t(stored);
  }
  /// Scripture share text in the app language (English unchanged).
  static String scriptureShareText(DailyScriptureEntry entry) {
    if (UiCopy.code == 'en') return ScriptureDailyService.shareText(entry);
    return '“${t(entry.text)}”\n— ${ref(entry.ref)} (${t(entry.translation)})\n\n${t('Shared from Catholic Prayer Life')}\n${ScriptureDailyService.appStoreUrl}';
  }
}
