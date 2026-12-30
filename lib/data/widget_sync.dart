import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';

import '../core/day_math.dart';
import '../core/strings_126.dart';
import '../core/ui_copy.dart';
import '../models/prayer.dart';
import 'app_storage.dart';
import 'daily_use_l10n.dart';
import 'free_tier.dart';
import 'prayer_l10n.dart';
import 'prayer_repository.dart';
import 'saints_catalog.dart';

/// The iOS home-screen widget's prayer (1.2.6).
///
/// Default: Automatic (the Morning Offering until 15:00, then the Evening
/// Offering). The user may pick one key prayer instead in Settings. The app
/// writes what the widget shows (in the app's language) to a shared Keychain
/// item over the "prayerlife/widget" channel and asks WidgetKit to reload.
/// Free prayers (and everything with Prayer Life Complete) show in full;
/// a locked prayer shows its opening only.
///
/// 1.7.1: the full text is sent so the widget can fit or scale it, rather
/// than cutting it off beforehand. Configurable widgets also receive the
/// prayer of the day and saint of the day for the next 14 days, and the
/// prayers that can be chosen on the widget itself.
class WidgetSync {
  const WidgetSync._();

  static const MethodChannel _channel = MethodChannel('prayerlife/widget');
  static const String storageKey = 'widget_prayer';
  static const String auto = 'auto';
  static const int schema = 2;

  /// Days of daily prayers and saints sent ahead for configurable widgets.
  static const int daysAhead = 14;

  /// Choice key → book id. Order is the order shown in Settings.
  static const Map<String, String> choices = <String, String>{
    'our-father': 'cpl-0007',
    'hail-mary': 'cpl-0004',
    'glory-be': 'cpl-0011',
    'morning': 'cpl-0077',
    'evening': 'cpl-0132',
    'st-michael': 'cpl-0298',
    'memorare': 'cpl-0005',
    'guardian-angel': 'cpl-0301',
    'hail-holy-queen': 'cpl-0006',
  };

  static String get choice {
    final String? c = AppStorage.getStr(storageKey);
    return (c != null && choices.containsKey(c)) ? c : auto;
  }

  /// Saved on this device only (not iCloud): each device has its own widget.
  static Future<void> setChoice(String key, {required bool complete}) async {
    AppStorage.setStrQuiet(storageKey, choices.containsKey(key) ? key : null);
    await push(complete: complete);
  }

  static String choiceLabel(String key) =>
      key == auto ? S126.t('widgetAutoShort') : S126.t('w_$key');

  static String _flat(String t) => t.replaceAll(RegExp(r'\s+'), ' ').trim();

  static String _trimEnd(String s) => s.replaceAll(RegExp(r'[,;:]+$'), '');

  /// The opening for the small and lock-screen sizes.
  static String opening(String text, [int limit = 110]) {
    final String t = _flat(text);
    if (t.length <= limit) return t;
    String cut = t.substring(0, limit);
    final int sp = cut.lastIndexOf(' ');
    if (sp > 0) cut = cut.substring(0, sp);
    return '${_trimEnd(cut)}…';
  }

  /// A longer opening, cut at a sentence or phrase end where possible.
  static String passage(String text, [int limit = 230]) {
    final String t = _flat(text);
    if (t.length <= limit) return t;
    final String head = t.substring(0, limit);
    for (final String stop in const <String>['. ', '; ', ': ', ', ']) {
      final int k = head.lastIndexOf(stop);
      if (k > limit * 0.6) {
        final String part = head.substring(0, k + 1);
        return stop == '. ' ? '$part …' : '${_trimEnd(part)}…';
      }
    }
    return opening(t, limit);
  }

  static Prayer? prayer(String bookId) {
    final at = PrayerRepository.locate(
      PrayerRepository.bookPayloadPrefix + bookId,
    );
    if (at == null) return null;
    return at.need.prayers[at.index];
  }

  static Map<String, Object?>? entry(
    String bookId, {
    required String label,
    String? title,
    required bool complete,
    DateTime? now,
  }) {
    final Prayer? p = prayer(bookId);
    if (p == null) return null;
    final Prayer shown = PrayerL10n.shown(p);
    final String text = shown.paragraphs
        .map(_flat)
        .where((String p) => p.isNotEmpty)
        .join('\n\n');
    final bool full = complete || FreeTier.isFree(p, now: now);
    return <String, Object?>{
      'id': bookId,
      'label': label,
      'title': title ?? shown.title,
      'opening': opening(text),
      'passage': passage(text),
      // Large size: the whole prayer when it is open to the user.
      'large': full ? text : passage(text),
      // 1.7.1: complete text for fitting and scaling in the widget.
      'body': full ? text : opening(text),
      'link': 'catholicprayerlife://prayer/$bookId',
      'full': full,
    };
  }

  static String _dayKey(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  static Map<String, String> _labels(Map<String, String> values) =>
      <String, String>{
        for (final String lang in UiCopy.supported)
          lang: values[lang] ?? values['en']!,
      };

  /// Content for the configurable medium and large widgets. Dates use the
  /// phone's local calendar, as the prayer and saint of the day do in the app.
  static Map<String, Object?> configurable({
    required bool complete,
    DateTime? now,
  }) {
    final DateTime at = now ?? DateTime.now();
    final DateTime today = DateTime(at.year, at.month, at.day);
    final List<Map<String, Object?>> daily = <Map<String, Object?>>[];
    final List<Map<String, Object?>> saints = <Map<String, Object?>>[];
    for (int i = 0; i < daysAhead; i++) {
      final DateTime day = DayMath.addDays(today, i);
      final Prayer? prayer = PrayerRepository.prayerForDay(day);
      if (prayer?.bookId case final String id) {
        final Map<String, Object?>? item = entry(
          id,
          label: S126.t('widgetLabel'),
          complete: complete,
          now: day,
        );
        if (item != null) {
          daily.add(<String, Object?>{'day': _dayKey(day), ...item});
        }
      }
      final SaintEntry saint = SaintsCatalog.forDay(day);
      saints.add(<String, Object?>{
        'day': _dayKey(day),
        'id': saint.id,
        'title': DailyUseL10n.t(saint.name),
        'body': DailyUseL10n.t(saint.biography),
        'link': 'catholicprayerlife://saint/${saint.id}',
        'full': true,
      });
    }
    final List<Map<String, Object?>> prayers = <Map<String, Object?>>[];
    for (final MapEntry<String, String> choice in choices.entries) {
      final Map<String, Object?>? item = entry(
        choice.value,
        label: S126.t('widgetLabel'),
        title: S126.t('w_${choice.key}'),
        complete: complete,
        now: at,
      );
      if (item != null) {
        prayers.add(<String, Object?>{'key': choice.key, ...item});
      }
    }
    return <String, Object?>{
      'daily': daily,
      'saints': saints,
      'prayers': prayers,
      'labels': <String, Object?>{
        'daily': _labels(<String, String>{
          'en': 'Prayer of the day',
          'es': 'Oración del día',
          'fr': 'Prière du jour',
          'pt': 'Oração do dia',
          'it': 'Preghiera del giorno',
        }),
        'saint': _labels(<String, String>{
          'en': 'Saint of the day',
          'es': 'Santo del día',
          'fr': 'Saint du jour',
          'pt': 'Santo do dia',
          'it': 'Santo del giorno',
        }),
        'continue': _labels(<String, String>{
          'en': 'Continue in app',
          'es': 'Continuar en la app',
          'fr': 'Continuer dans l’app',
          'pt': 'Continuar na app',
          'it': 'Continua nell’app',
        }),
      },
    };
  }

  static Map<String, Object?> payload({
    required bool complete,
    String? choiceKey,
    DateTime? now,
  }) {
    final String c = choiceKey ?? choice;
    final Map<String, Object?> out = <String, Object?>{
      'schema': schema,
      'lang': UiCopy.code,
      'mode': c == auto ? 'auto' : 'fixed',
      'morning': entry(
        'cpl-0077',
        label: S126.t('widgetMorning'),
        complete: complete,
        now: now,
      ),
      'evening': entry(
        'cpl-0132',
        label: S126.t('widgetEvening'),
        complete: complete,
        now: now,
      ),
    };
    if (c != auto) {
      out['fixed'] = entry(
        choices[c]!,
        label: S126.t('widgetLabel'),
        title: S126.t('w_$c'),
        complete: complete,
        now: now,
      );
    }
    out.addAll(configurable(complete: complete, now: now));
    return out;
  }

  /// Best effort: off iOS, or on an older build, nothing happens.
  static Future<void> push({required bool complete}) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod<void>(
        'update',
        jsonEncode(payload(complete: complete)),
      );
    } on MissingPluginException {
      // Widget bridge not present.
    } on PlatformException {
      // Keychain unavailable; the widget keeps its bundled default.
    }
  }
}
