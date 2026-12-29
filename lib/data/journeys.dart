import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/day_clock.dart';
import '../core/day_math.dart';
import '../core/journey_text.dart';
import '../core/ui_copy.dart';
import 'app_storage.dart';
import 'notification_service.dart';
import 'review_prompt.dart' as review;
import 'spiritual_days.dart';

/// Text by language code. English is required; any other language may be
/// missing and then falls back to English.
typedef LocalizedJourneyText = Map<String, String>;

class JourneyText {
  const JourneyText._();

  static String resolve(LocalizedJourneyText? text, {String? language}) {
    if (text == null) return '';
    final String? value = text[language ?? UiCopy.code];
    if (value != null && value.trim().isNotEmpty) return value;
    return text['en'] ?? '';
  }
}

@immutable
class JourneySource {
  const JourneySource({
    required this.reference,
    required this.url,
    this.quote,
  });

  final LocalizedJourneyText reference;
  final String url;
  final LocalizedJourneyText? quote;
}

@immutable
class JourneyDay {
  const JourneyDay({required this.title, required this.prayer, this.source});

  final LocalizedJourneyText title;
  final LocalizedJourneyText prayer;
  final JourneySource? source;
}

/// A preset the person can choose when starting (an intention, or a Lenten
/// practice). [prayer] is added after each day's prayer.
@immutable
class JourneyOption {
  const JourneyOption({
    required this.id,
    required this.label,
    required this.prayer,
  });

  final String id;
  final LocalizedJourneyText label;
  final LocalizedJourneyText prayer;
}

@immutable
class JourneyDefinition {
  const JourneyDefinition({
    required this.id,
    required this.title,
    required this.summary,
    required this.intro,
    required this.completion,
    required this.days,
    required this.reminderBase,
    required this.reminderCapacity,
    this.options = const <JourneyOption>[],
    this.allowCustomOption = false,
    this.optionPrompt,
    this.source,
    this.availableFrom,
    this.restWeekdays = const <int>{},
  });

  /// Stable id, also used for storage and as `journeys/<id>`.
  final String id;
  final LocalizedJourneyText title;
  final LocalizedJourneyText summary;
  final LocalizedJourneyText intro;
  final LocalizedJourneyText completion;
  final List<JourneyDay> days;

  /// This journey owns notification ids from [reminderBase] for
  /// [reminderCapacity] ids. 9999 is the test reminder.
  final int reminderBase;
  final int reminderCapacity;

  /// When there are options, starting needs one of them or custom text.
  final List<JourneyOption> options;
  final bool allowCustomOption;
  final LocalizedJourneyText? optionPrompt;
  final JourneySource? source;

  /// First calendar day on which the journey can be prayed, if seasonal.
  final DateTime? availableFrom;

  /// Weekdays on which the journey rests ([DateTime.monday] to
  /// [DateTime.sunday]), for example Sundays in Lent.
  final Set<int> restWeekdays;

  int get length => days.length;
  bool get needsOption => options.isNotEmpty || allowCustomOption;
  String get path => 'journeys/$id';
  String get payload => 'open:$path';

  JourneyOption? option(String? optionId) {
    for (final JourneyOption o in options) {
      if (o.id == optionId) return o;
    }
    return null;
  }

  bool isBeforeStart(DateTime day) {
    final DateTime? from = availableFrom;
    return from != null && DayMath.daysBetween(from, day) < 0;
  }

  bool isRestDay(DateTime day) => restWeekdays.contains(day.weekday);
}

@immutable
class JourneyProgress {
  const JourneyProgress({
    required this.journeyId,
    required this.started,
    required this.prayedDays,
    required this.touched,
    this.optionId,
    this.customText,
    this.remindersOn = true,
  });

  final String journeyId;
  final String started;

  /// The calendar day on which each journey day was prayed, in order.
  final List<String> prayedDays;

  /// Milliseconds of the latest start, prayer or open; decides which journey
  /// the single Today card shows.
  final int touched;
  final String? optionId;
  final String? customText;
  final bool remindersOn;

  int get completed => prayedDays.length;
  bool isComplete(JourneyDefinition d) => completed >= d.length;

  /// True when this journey has already been prayed on [now]'s day (or the
  /// device clock has moved back before the last prayed day).
  bool prayedOn(DateTime now) =>
      prayedDays.isNotEmpty &&
      prayedDays.last.compareTo(SpiritualDays.dayKey(now)) >= 0;

  /// Index of the day to show: the one prayed today, otherwise the next.
  int displayIndex(JourneyDefinition d, DateTime now) {
    if (completed == 0) return 0;
    if (isComplete(d) || prayedOn(now)) return completed - 1;
    return completed;
  }

  JourneyProgress copyWith({int? touched, bool? remindersOn}) => JourneyProgress(
    journeyId: journeyId,
    started: started,
    prayedDays: prayedDays,
    touched: touched ?? this.touched,
    optionId: optionId,
    customText: customText,
    remindersOn: remindersOn ?? this.remindersOn,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'started': started,
    'days': prayedDays,
    'touched': touched,
    'option': optionId,
    'custom': customText,
    'reminders': remindersOn,
  };

  static JourneyProgress? fromJson(JourneyDefinition d, Object? o) {
    if (o is! Map) return null;
    final Object? started = o['started'];
    final Object? days = o['days'];
    if (started is! String || days is! List) return null;
    final List<String> prayed = <String>[
      for (final Object? day in days)
        if (day is String) day,
    ];
    if (prayed.length != days.length || prayed.length > d.length) return null;
    return JourneyProgress(
      journeyId: d.id,
      started: started,
      prayedDays: List<String>.unmodifiable(prayed),
      touched: o['touched'] is int ? o['touched'] as int : 0,
      optionId: o['option'] is String ? o['option'] as String : null,
      customText: o['custom'] is String ? o['custom'] as String : null,
      remindersOn: o['reminders'] == true,
    );
  }
}

/// What the reminder planner needs; never carries the private intention.
@immutable
class JourneyReminder {
  const JourneyReminder({
    required this.definition,
    required this.progress,
    required this.minute,
  });

  final JourneyDefinition definition;
  final JourneyProgress progress;
  final int minute;
}

/// 1.3.0 journeys: one short prayer a day. A missed day never resets a
/// journey; the next prayer simply waits. Everything stays on this device.
class Journeys {
  const Journeys._();

  static const String storageKey = 'prayer_journeys_v1';
  static const String novenaId = 'novena';
  static const int maxCustomLength = 140;
  static const int defaultReminderMinute = 7 * 60;

  /// Add new journeys here, each with its own reminder id range.
  static const List<JourneyDefinition> all = <JourneyDefinition>[
    JourneyContent.novena,
  ];

  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  static JourneyDefinition? byId(String? id) {
    for (final JourneyDefinition d in all) {
      if (d.id == id) return d;
    }
    return null;
  }

  static Map<String, JourneyProgress> _load() {
    final Map<String, JourneyProgress> out = <String, JourneyProgress>{};
    final String? raw = AppStorage.getStr(storageKey);
    if (raw == null) return out;
    try {
      final Object? o = jsonDecode(raw);
      if (o is! Map) return out;
      for (final JourneyDefinition d in all) {
        final JourneyProgress? p = JourneyProgress.fromJson(d, o[d.id]);
        if (p != null) out[d.id] = p;
      }
    } on FormatException {
      return out;
    }
    return out;
  }

  static void _save(
    Map<String, JourneyProgress> data, {
    bool reschedule = true,
  }) {
    AppStorage.setStrQuiet(
      storageKey,
      jsonEncode(<String, Object?>{
        for (final MapEntry<String, JourneyProgress> e in data.entries)
          e.key: e.value.toJson(),
      }),
    );
    changes.value++;
    if (reschedule) {
      unawaited(NotificationService.instance.reschedule());
    }
  }

  static int _touch(Map<String, JourneyProgress> data, DateTime now) {
    int latest = now.millisecondsSinceEpoch;
    for (final JourneyProgress p in data.values) {
      if (p.touched >= latest) latest = p.touched + 1;
    }
    return latest;
  }

  static JourneyProgress? progress(String id) => _load()[id];

  static List<JourneyProgress> get active {
    final List<JourneyProgress> out = <JourneyProgress>[
      for (final JourneyProgress p in _load().values)
        if (!p.isComplete(byId(p.journeyId)!)) p,
    ];
    out.sort(
      (JourneyProgress a, JourneyProgress b) => b.touched.compareTo(a.touched),
    );
    return out;
  }

  /// The one active journey shown on Today, or null.
  static JourneyProgress? get current {
    final List<JourneyProgress> a = active;
    return a.isEmpty ? null : a.first;
  }

  /// Starts a journey. An active one is never overwritten; a completed one
  /// may be started again.
  static bool start(
    String id, {
    DateTime? now,
    String? optionId,
    String? customText,
    bool remindersOn = true,
  }) {
    final JourneyDefinition? d = byId(id);
    if (d == null) return false;
    final Map<String, JourneyProgress> data = _load();
    final JourneyProgress? existing = data[id];
    if (existing != null && !existing.isComplete(d!)) return false;

    String? chosen;
    String? custom;
    if (d!.needsOption) {
      final String text = (customText ?? '').trim();
      if (text.isNotEmpty) {
        if (!d!.allowCustomOption) return false;
        custom = text.length > maxCustomLength
            ? text.substring(0, maxCustomLength)
            : text;
      } else if (d!.option(optionId) != null) {
        chosen = optionId;
      } else {
        return false;
      }
    }

    final DateTime at = now ?? DayClock.instance.now();
    data[id] = JourneyProgress(
      journeyId: id,
      started: SpiritualDays.dayKey(at),
      prayedDays: const <String>[],
      touched: _touch(data, at),
      optionId: chosen,
      customText: custom,
      remindersOn: remindersOn,
    );
    _save(data);
    return true;
  }

  static bool canPray(String id, {DateTime? now}) {
    final JourneyDefinition? d = byId(id);
    final JourneyProgress? p = progress(id);
    if (d == null || p == null) return false;
    final DateTime at = now ?? DayClock.instance.now();
    return !p.isComplete(d) &&
        !p.prayedOn(at) &&
        !d.isBeforeStart(at) &&
        !d.isRestDay(at);
  }

  /// Marks the current day as prayed and records today's date in
  /// [SpiritualDays]. Pass [day] (1-based) to ignore a tap for a day that is
  /// no longer the current one.
  static bool markPrayed(String id, {DateTime? now, int? day}) {
    final DateTime at = now ?? DayClock.instance.now();
    if (!canPray(id, now: at)) return false;
    final JourneyDefinition d = byId(id)!;
    final Map<String, JourneyProgress> data = _load();
    final JourneyProgress p = data[id]!;
    if (day != null && day != p.completed + 1) return false;
    final List<String> days = <String>[...p.prayedDays, SpiritualDays.dayKey(at)];
    SpiritualDays.record(at);
    review.recordCompletion(
      at,
      speaking: false,
      warmMoment: days.length >= d.length,
    );
    data[id] = JourneyProgress(
      journeyId: id,
      started: p.started,
      prayedDays: List<String>.unmodifiable(days),
      touched: _touch(data, at),
      optionId: p.optionId,
      customText: p.customText,
      remindersOn: p.remindersOn,
    );
    _save(data);
    return true;
  }

  /// Ends a journey and removes its saved intention. Prayed spiritual days
  /// remain.
  static void end(String id) {
    final Map<String, JourneyProgress> data = _load();
    if (data.remove(id) != null) _save(data);
  }

  static void setReminders(String id, bool on) {
    final Map<String, JourneyProgress> data = _load();
    final JourneyProgress? p = data[id];
    if (p == null) return;
    data[id] = p.copyWith(remindersOn: on);
    _save(data);
  }

  static void allRemindersOff() {
    final Map<String, JourneyProgress> data = _load();
    if (!data.values.any((JourneyProgress p) => p.remindersOn)) return;
    for (final String id in data.keys.toList()) {
      data[id] = data[id]!.copyWith(remindersOn: false);
    }
    _save(data, reschedule: false);
  }

  /// Shows this journey on Today when several are active.
  static void focus(String id) {
    final Map<String, JourneyProgress> data = _load();
    final JourneyProgress? p = data[id];
    if (p == null || active.length < 2) return;
    if (current?.journeyId == id) return;
    data[id] = p.copyWith(
      touched: _touch(data, DayClock.instance.now()),
    );
    _save(data, reschedule: false);
  }

  /// The person's chosen daily reminder time, as minutes after midnight.
  static int get reminderMinute {
    final t = AppStorage.reminderTime;
    return t == null
        ? defaultReminderMinute
        : t.hour * 60 + t.minute;
  }

  static List<JourneyReminder> reminders() {
    final int minute = reminderMinute;
    return <JourneyReminder>[
      for (final JourneyProgress p in active)
        if (p.remindersOn)
          JourneyReminder(
            definition: byId(p.journeyId)!,
            progress: p,
            minute: minute,
          ),
    ];
  }

  /// Upcoming reminder moments and the journey day each one expects, one a
  /// day, within this journey's id capacity and the planning window.
  static List<({DateTime when, int day})> reminderTimes(
    JourneyReminder r,
    DateTime now, {
    int windowDays = 14,
  }) {
    final JourneyDefinition d = r.definition;
    final JourneyProgress p = r.progress;
    final List<({DateTime when, int day})> out =
        <({DateTime when, int day})>[];
    int next = p.completed + 1;
    for (int i = 0; i <= windowDays; i++) {
      if (next > d.length || out.length >= d.reminderCapacity) break;
      final DateTime day = DayMath.addDays(now, i);
      if (d.isBeforeStart(day) || d.isRestDay(day)) continue;
      if (p.prayedOn(day)) continue;
      final DateTime at = DateTime(
        day.year,
        day.month,
        day.day,
        r.minute ~/ 60,
        r.minute % 60,
      );
      if (!at.isAfter(now)) continue;
      out.add((when: at, day: next));
      next++;
    }
    return out;
  }

  /// The intention as the person sees it.
  static String intentionLabel(JourneyProgress p) {
    if (p.customText != null) return p.customText!;
    return JourneyText.resolve(
      byId(p.journeyId)?.option(p.optionId)?.label,
    );
  }

  /// The line prayed after the day's prayer for the chosen intention.
  static String intentionPrayer(JourneyProgress p) {
    final String? custom = p.customText;
    if (custom != null) {
      return JourneyStrings.t('customPrayer', <Object>[custom]);
    }
    return JourneyText.resolve(
      byId(p.journeyId)?.option(p.optionId)?.prayer,
    );
  }
}
