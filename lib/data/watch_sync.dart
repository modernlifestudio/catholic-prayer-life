import 'dart:io' show Platform;

import 'package:flutter/services.dart';

import '../core/s12.dart';
import '../core/ui_copy.dart';
import '../models/intention.dart';
import '../models/prayer.dart';
import 'prayer_l10n.dart';
import 'prayer_repository.dart';
import 'rosary.dart';
import '../v12/strings.dart';

/// Sends what the Apple Watch companion shows (1.2.0).
///
/// The payload goes phone → watch over WatchConnectivity
/// (`updateApplicationContext`), directly between the user's own devices.
/// Nothing is sent to a server; the watch keeps the last payload on the watch.
///
/// Free/paid split: everything on the watch is free in the phone app too
/// (the prayer of the day, the Rosary, and reading the intentions the phone
/// already shows). The watch cannot add intentions or open locked prayers,
/// so it unlocks nothing; `complete` is sent only so the watch can say so.
class WatchSync {
  const WatchSync._();

  static const MethodChannel _channel = MethodChannel('prayerlife/watch');

  /// Days of prayer of the day sent ahead, so the watch stays right for a
  /// week without the phone app being opened.
  static const int daysAhead = 7;

  static const int schema = 1;

  static Map<String, Object?> payload({
    required DateTime now,
    required List<Intention> intentions,
    required bool complete,
  }) {
    final DateTime today = DateTime(now.year, now.month, now.day);
    final List<Map<String, Object?>> days = <Map<String, Object?>>[];
    for (int i = 0; i < daysAhead; i++) {
      final DateTime day = today.add(Duration(days: i));
      final Prayer? p = PrayerRepository.prayerForDay(day);
      if (p == null) continue;
      final Prayer shown = PrayerL10n.shown(p);
      days.add(<String, Object?>{
        'date': _ymd(day),
        'title': shown.title,
        'text': shown.paragraphs.join('\n\n'),
        'attribution': shown.attribution,
        'note': PrayerL10n.sourceLine(p) ?? '',
      });
    }
    final Map<String, Object?> sets = <String, Object?>{};
    for (final MysterySet set in MysterySet.values) {
      sets[set.name] = <String, Object?>{
        'name': Rosary.setName(set),
        'steps': <Map<String, Object?>>[
          for (final RosaryStep s in Rosary.steps(set))
            <String, Object?>{
              'label': s.label,
              'text': s.text,
              if (s.decade != null) 'decade': s.decade,
              if (s.bead != null) 'bead': s.bead,
              if (s.mystery != null) 'mystery': s.mystery!.name,
            },
        ],
      };
    }
    return <String, Object?>{
      'schema': schema,
      'sentAt': now.toUtc().toIso8601String(),
      'lang': UiCopy.code,
      'complete': complete,
      'prayers': days,
      'intentions': <Map<String, Object?>>[
        for (final Intention i in intentions)
          if (!i.answered)
            <String, Object?>{
              'name': i.name,
              if (i.date != null) 'date': _ymd(i.date!),
            },
      ],
      // Weekday (1 = Monday … 7 = Sunday) → mystery set, per Rosarium
      // Virginis Mariae 38; the watch picks by its own date.
      'rosaryByWeekday': <String, String>{
        for (int w = 1; w <= 7; w++)
          '$w': Rosary.forDay(DateTime(2024, 1, w)).name, // 1 Jan 2024 is a Monday
      },
      'rosary': sets,
      'labels': <String, String>{
        for (final String k in const <String>[
          'watchToday',
          'watchIntentions',
          'watchRosary',
          'watchNoIntentions',
          'watchStale',
          'watchNext',
          'watchRestart',
          'watchDone',
        ])
          k: S12.t(k),
        // 1.2.0 additions: candle, prayer timer, gentle reminder.
        for (final String k in const <String>[
          'watchCandle', 'watchBegin', 'watchEnd', 'watchAmen',
          'watchRemind', 'watchRemindBody', 'watchRemindTime',
        ])
          k: V12.t(k),
      },
    };
  }

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Best effort: no watch, no paired watch or an older build is fine.
  static Future<void> push({
    required List<Intention> intentions,
    required bool complete,
  }) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod<void>(
        'update',
        payload(now: DateTime.now(), intentions: intentions, complete: complete),
      );
    } on MissingPluginException {
      // Watch bridge not present.
    } on PlatformException {
      // Session not activated or no paired watch.
    }
  }
}
