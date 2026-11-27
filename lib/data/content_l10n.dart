import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/ui_copy.dart';

/// Translations of the app's own content in es, fr, pt and it: the book's
/// chapter topic headings, the teaching pages and the traditional devotions.
///
/// Built by tool/l10n_content/build.py into assets/data/content_l10n.json.
/// Anything missing for a language is shown in English, as before.
class ContentL10n {
  const ContentL10n._();

  static const String assetPath = 'assets/data/content_l10n.json';

  static Map<String, dynamic> _data = <String, dynamic>{};

  static Future<void> load() async {
    try {
      install(await rootBundle.loadString(assetPath));
    } catch (_) {
      // English only if the asset cannot be read.
    }
  }

  static void install(String raw) {
    _data = jsonDecode(raw) as Map<String, dynamic>;
  }

  @visibleForTesting
  static void reset() => _data = <String, dynamic>{};

  static Map<String, dynamic>? _area(String area) {
    final String code = UiCopy.code;
    if (code == 'en') return null;
    return (_data[area] as Map<String, dynamic>?)?[code] as Map<String, dynamic>?;
  }

  static final RegExp _number = RegExp(r'^(\d+\.\s+)(.*)$');

  /// A chapter topic heading (a book "need") in the app language. The book
  /// numbers some headings ("1. Prayer for Strength"); the number is kept.
  static String needName(String english) {
    final Map<String, dynamic>? m = _area('needs');
    if (m == null) return english;
    final String? whole = m[english] as String?;
    if (whole != null) return whole;
    // A heading the book repeats in another chapter is stored as
    // "Chapter — Heading"; the chapter page already says which chapter.
    const String dash = ' — ';
    final int i = english.indexOf(dash);
    if (i > 0) {
      final String head = english.substring(i + dash.length);
      final String shown = needName(head);
      return shown == head ? english : shown;
    }
    final RegExpMatch? n = _number.firstMatch(english);
    if (n != null) {
      final String? rest = m[n.group(2)!] as String?;
      if (rest != null) return '${n.group(1)}$rest';
    }
    return english;
  }

  /// The translated fields of a teaching page, or null to show English.
  static Map<String, dynamic>? learn(String id) =>
      _area('learn')?[id] as Map<String, dynamic>?;

  /// The translated fields of a devotion, or null to show English.
  static Map<String, dynamic>? devotion(String id) =>
      _area('devotions')?[id] as Map<String, dynamic>?;

  /// For tests: every key per area and language.
  @visibleForTesting
  static Map<String, dynamic> get debugData => _data;
}
