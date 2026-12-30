import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/app_strings.dart';
import '../core/s12.dart';
import '../core/strings_123.dart';
import '../models/intention.dart';
import '../v12/strings.dart';
import 'app_storage.dart';
import 'church_calendar.dart';
import 'personal_dates.dart';
import '../core/strings_125.dart';
import '../core/strings_trial.dart';
import '../core/entitlement.dart';
import '../core/trial.dart';
import '../core/ui_copy.dart';
import 'daily_prayer.dart';
import 'guided_programmes.dart';
import 'intention_reminders.dart';
import 'journeys.dart';
import 'lent_practices.dart';
import 'novena_circles.dart';
import 'spiritual_days.dart';
import '../core/circle_strings.dart';
import '../novenas/novena_catalogue.dart';
import '../core/day_math.dart';
import '../saintle/saintle_controller.dart';
import '../saintle/saintle_game.dart';
import '../saintle/saintle_reminders.dart';
import '../saintle/saintle_text.dart';
import '../core/journey_text.dart';
import 'liturgical_calendar.dart';
import 'notification_messages.dart';
import 'prayer_repository.dart';
import 'reengagement.dart';
import 'daily_use_l10n.dart';
import 'examen.dart';
import '../core/strings_150.dart';
import 'learn_prayers.dart';
import '../core/strings_160.dart';
import 'custom_routines.dart';

/// What a reminder is for. The order is the priority used when a day or the
/// whole schedule is full: earlier kinds are kept first.
enum ReminderKind {
  /// 1.2.5: the day-5 note before the 7-day free trial ends.
  trial,
  oneOff,
  novena,
  journey,
  novenaStart,
  personal,
  feast,
  morning,
  evening,
  midday,
  meal,
  intention,
  dailyPrayer,
  scripture,
  saint,
  saintle,
  programme,
  sunday,
  advent,
  lent,
  easter,
  devotional,
  intentionSpecific,
  bedtime,
  prayerPractice,
  customRoutine,
  lentFriday,
  reengage,
  gentle,
}

/// How often the optional reminders (midday, meals, intentions) come.
enum ReminderFrequency { daily, weekdays, sundays }

/// What happens to a reminder whose time falls inside quiet hours.
enum QuietMode { skip, move }

/// Notification id ranges, one per kind (1.2.0 ranges kept as they were).
class ReminderIds {
  const ReminderIds._();

  static const int morning = 1000;

  /// 1.2.3 one-offs. 2000 to 2099 held one-offs scheduled by 1.2.2 and
  /// earlier; those are left to fire and counted against the budget.
  static const int oneOff = 2100;
  static const int legacyOneOffStart = 2000;
  static const int evening = 3000;
  static const int feast = 4000;
  static const int novena = 5000;
  static const int midday = 6000;
  static const int meal = 7000;
  static const int intention = 8000;
  static const int gentle = 8500;

  /// 1.2.5 notes of thanks on personal spiritual dates.
  static const int personal = 8800;

  /// 1.2.5 the day-5 note before the free trial ends (one at a time).
  static const int trial = 8900;

  /// Daily-use companion reminder id ranges.
  static const int dailyPrayer = 9000;
  static const int scripture = 9100;
  static const int saint = 9200;
  static const int programme = 9300;
  static const int sunday = 9400;
  static const int advent = 9500;
  static const int lent = 9550;
  static const int easter = 9600;
  static const int devotional = 9650;
  static const int intentionSpecific = 9700;
  static const int reengage = 9800;

  /// 1.3.0 journeys: 9900 to 9998, split between journeys.
  static const int journey = 9900;

  /// Saintle: 12000 to 12099 reserved; at most 12000 to 12014 are used.
  static const int saintle = 12000;

  /// Used only by the debug "fire a test reminder" helper.
  static const int test = 9999;

  /// Additional catalogue novena reminders. 12000 to 12099 is reserved for Saintle.
  static const int novenaStartOverflow = 13000;
  static const int catalogueNovena = NovenaCatalogue.dailyBase;

  /// 1.5.0 Nightly Examen bedtime reminder: 14000 to 14099.
  static const int bedtime = 14000;

  static const int prayerPractice = 15000;

  static const int customRoutine = 16000;

  static const int lentFriday = 18000;

  /// Size of every id range.
  static const int rangeSize = 100;

  static int baseFor(ReminderKind kind) => switch (kind) {
    ReminderKind.morning => morning,
    ReminderKind.oneOff => oneOff,
    ReminderKind.evening => evening,
    ReminderKind.feast => feast,
    ReminderKind.novena => novena,
    ReminderKind.midday => midday,
    ReminderKind.meal => meal,
    ReminderKind.intention => intention,
    ReminderKind.gentle => gentle,
    ReminderKind.personal => personal,
    ReminderKind.trial => trial,
    ReminderKind.dailyPrayer => dailyPrayer,
    ReminderKind.scripture => scripture,
    ReminderKind.saint => saint,
    ReminderKind.saintle => saintle,
    ReminderKind.programme => programme,
    ReminderKind.sunday => sunday,
    ReminderKind.advent => advent,
    ReminderKind.lent => lent,
    ReminderKind.easter => easter,
    ReminderKind.devotional => devotional,
    ReminderKind.intentionSpecific => intentionSpecific,
    ReminderKind.bedtime => bedtime,
    ReminderKind.prayerPractice => prayerPractice,
    ReminderKind.customRoutine => customRoutine,
    ReminderKind.lentFriday => lentFriday,
    ReminderKind.reengage => reengage,
    ReminderKind.journey => journey,
    ReminderKind.novenaStart => novenaStartOverflow,
  };

  static bool isLegacyOneOff(int id) =>
      id >= legacyOneOffStart && id < legacyOneOffStart + rangeSize;

  /// The kind an id belongs to, or null for ids the app does not manage.
  static ReminderKind? kindOf(int id) {
    if (id >= novenaStartOverflow && id < novenaStartOverflow + rangeSize) {
      return ReminderKind.novenaStart;
    }
    if (id >= catalogueNovena && id < catalogueNovena + rangeSize) {
      return ReminderKind.journey;
    }
    for (final ReminderKind k in ReminderKind.values) {
      if (k == ReminderKind.journey && id == test) continue;
      if (k == ReminderKind.novenaStart) continue;
      final int base = baseFor(k);
      if (id >= base && id < base + rangeSize) return k;
    }
    return null;
  }
}

class ReminderPayloads {
  const ReminderPayloads._();

  static const String today = 'open:today';
  static const String intentions = 'open:intentions';
  static const String routine = 'open:routine';
  static const String moment = 'open:moment';
  static const String calendar = 'open:calendar';
  static const String family = 'open:hub/family';
  static String novena(String id) => 'open:novena/$id';
  static const String daily = 'open:daily';
  static const String morning = 'open:morning';
  static const String midday = 'open:midday';
  static const String evening = 'open:evening';
  static const String scripture = 'open:scripture';
  static const String saint = 'open:saint';
  static const String saintle = 'open:saintle';
  static const String programmes = 'open:programmes';
  static const String journey = 'open:journey';
  static String programme(String id) => 'open:programme/$id';
  static const String examen = 'open:examen';
  static const String learnByHeart = 'open:learn-by-heart';
  static String customRoutine(String id) =>
      'open:my-routines/${Uri.encodeComponent(id)}';
  static String intention(String name) =>
      'open:intention/${Uri.encodeComponent(name)}';
}

/// Quiet hours, as minutes after midnight. [startMinute] after
/// [endMinute] means the quiet time runs across midnight (21:30 to 07:00).
@immutable
class QuietHours {
  const QuietHours({
    required this.startMinute,
    required this.endMinute,
    this.mode = QuietMode.skip,
  });

  final int startMinute;
  final int endMinute;
  final QuietMode mode;

  static const int defaultStart = 21 * 60 + 30;
  static const int defaultEnd = 7 * 60;

  bool contains(int minuteOfDay) {
    if (startMinute == endMinute) return false;
    if (startMinute < endMinute) {
      return minuteOfDay >= startMinute && minuteOfDay < endMinute;
    }
    return minuteOfDay >= startMinute || minuteOfDay < endMinute;
  }

  /// [when] itself when outside quiet hours; otherwise null (skip) or the
  /// moment quiet hours end (move).
  DateTime? adjust(DateTime when) {
    final int m = when.hour * 60 + when.minute;
    if (!contains(m)) return when;
    if (mode == QuietMode.skip) return null;
    final int addDays = (startMinute > endMinute && m >= startMinute) ? 1 : 0;
    return DateTime(
      when.year,
      when.month,
      when.day + addDays,
      endMinute ~/ 60,
      endMinute % 60,
    );
  }
}

/// A one-off reminder for a single prayer, chosen on the prayer's page.
@immutable
class OneOffReminder {
  const OneOffReminder({
    required this.payload,
    required this.title,
    required this.when,
  });

  final String payload;
  final String title;
  final DateTime when;

  Map<String, Object> toJson() => <String, Object>{
    'p': payload,
    't': title,
    'w': when.millisecondsSinceEpoch,
  };

  static OneOffReminder? fromJson(Object? o) {
    if (o is! Map) return null;
    final Object? p = o['p'];
    final Object? t = o['t'];
    final Object? w = o['w'];
    if (p is! String || t is! String || w is! int) return null;
    return OneOffReminder(
      payload: p,
      title: t,
      when: DateTime.fromMillisecondsSinceEpoch(w),
    );
  }
}

/// The novena being prayed with reminders on.
@immutable
class NovenaReminder {
  const NovenaReminder({required this.title, required this.started, this.id});

  final String title;
  final DateTime started;
  final String? id;
}

/// Everything the person chose on the Reminders page. Times are minutes
/// after midnight; null means that reminder is off.
@immutable
class ReminderSettings {
  const ReminderSettings({
    this.morningMinute,
    this.middayMinute,
    this.mealLunch = false,
    this.mealDinner = false,
    this.eveningMinute,
    this.intentionOn = false,
    this.intentionText,
    this.hasIntention = false,
    this.feastsOn = false,
    this.gentleOn = false,
    this.frequency = ReminderFrequency.daily,
    this.quiet,
    this.novena,
    this.oneOffs = const <OneOffReminder>[],
    this.personal = const <PersonalDate>[],
    this.trialReminder,
    this.masterOn = true,
    this.pausedUntil,
    this.dailyPrayerMinute,
    this.scriptureMinute,
    this.saintMinute,
    this.programmeMinute,
    this.activeProgrammeId,
    this.activeProgrammeTitle,
    this.sundayMinute,
    this.adventMinute,
    this.lentMinute,
    this.easterMinute,
    this.devotionalMinute,
    this.intentionReminders = const <IntentionReminderItem>[],
    this.reengagementOn = false,
    this.dailyCompletedToday = false,
    this.morningCompletedToday = false,
    this.middayCompletedToday = false,
    this.eveningCompletedToday = false,
    this.journeys = const <JourneyReminder>[],
    this.novenaFeastStarts = const <String>{},
    this.saintleMinute,
    this.saintleCompletedDays = const <String>{},
    this.bedtimeMinute,
    this.examenCompletedDay,
    this.practiceMinute,
    this.practisedDay,
    this.customRoutines = const <CustomRoutine>[],
    this.customRoutinesCompleted = const <String, String>{},
    this.lentFridayOn = false,
  });

  final int? morningMinute;
  final int? middayMinute;
  final bool mealLunch;
  final bool mealDinner;
  final int? eveningMinute;
  final bool intentionOn;

  /// The intention to name in the reminder, only when the person chose to
  /// show it (lock screens are visible to others).
  final String? intentionText;
  final bool hasIntention;
  final bool feastsOn;
  final bool gentleOn;
  final ReminderFrequency frequency;
  final QuietHours? quiet;
  final NovenaReminder? novena;
  final List<OneOffReminder> oneOffs;

  /// Personal spiritual dates (only those with a note on are scheduled).
  final List<PersonalDate> personal;

  /// 1.2.5: when to say the free trial ends in 2 days (null: no trial).
  final DateTime? trialReminder;
  final bool masterOn;
  final DateTime? pausedUntil;
  final int? dailyPrayerMinute;
  final int? scriptureMinute;
  final int? saintMinute;
  final int? programmeMinute;
  final String? activeProgrammeId;
  final String? activeProgrammeTitle;
  final int? sundayMinute;
  final int? adventMinute;
  final int? lentMinute;
  final int? easterMinute;
  final int? devotionalMinute;
  final List<IntentionReminderItem> intentionReminders;
  final bool reengagementOn;
  final List<JourneyReminder> journeys;
  final Set<String> novenaFeastStarts;
  final int? saintleMinute;
  final Set<String> saintleCompletedDays;
  final int? bedtimeMinute;
  final String? examenCompletedDay;
  final int? practiceMinute;
  final String? practisedDay;
  final List<CustomRoutine> customRoutines;
  final Map<String, String> customRoutinesCompleted;
  final bool lentFridayOn;
  final bool dailyCompletedToday;
  final bool morningCompletedToday;
  final bool middayCompletedToday;
  final bool eveningCompletedToday;

  static const int lunchMinute = 12 * 60 + 30;
  static const int dinnerMinute = 18 * 60;

  /// The time of the single "after time away" note.
  static const int gentleMinute = 10 * 60;

  /// Every switchable reminder on at once: the worst case for the budget.
  static ReminderSettings everything({
    DateTime? novenaStart,
    List<OneOffReminder> oneOffs = const <OneOffReminder>[],
    QuietHours? quiet,
    ReminderFrequency frequency = ReminderFrequency.daily,
  }) => ReminderSettings(
    morningMinute: 7 * 60,
    middayMinute: 12 * 60,
    mealLunch: true,
    mealDinner: true,
    eveningMinute: 21 * 60,
    intentionOn: true,
    hasIntention: true,
    feastsOn: true,
    gentleOn: true,
    frequency: frequency,
    quiet: quiet,
    novena: novenaStart == null
        ? null
        : NovenaReminder(title: 'Novena', started: novenaStart, id: 'n'),
    oneOffs: oneOffs,
  );

  /// How many reminder types are on (for the Settings summary).
  int get activeCount => !masterOn
      ? 0
      : <bool>[
          morningMinute != null,
          middayMinute != null,
          mealLunch || mealDinner,
          eveningMinute != null,
          intentionOn,
          feastsOn,
          gentleOn,
          novena != null,
          personal.any((PersonalDate d) => d.remind),
          dailyPrayerMinute != null,
          scriptureMinute != null,
          saintMinute != null,
          programmeMinute != null,
          sundayMinute != null,
          adventMinute != null,
          lentMinute != null,
          easterMinute != null,
          devotionalMinute != null,
          reengagementOn,
          intentionReminders.isNotEmpty,
          journeys.isNotEmpty,
          novenaFeastStarts.isNotEmpty,
          saintleMinute != null,
          bedtimeMinute != null,
          practiceMinute != null,
          customRoutines.isNotEmpty,
          lentFridayOn,
        ].where((bool b) => b).length;
}

/// One notification to schedule.
@immutable
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.kind,
    required this.when,
    required this.title,
    required this.body,
    required this.payload,
  });

  final int id;
  final ReminderKind kind;
  final DateTime when;
  final String title;
  final String body;
  final String payload;

  PlannedReminder copyWith({int? id, DateTime? when}) => PlannedReminder(
    id: id ?? this.id,
    kind: kind,
    when: when ?? this.when,
    title: title,
    body: body,
    payload: payload,
  );

  @override
  String toString() => 'PlannedReminder($id, $kind, $when, $payload)';
}

/// Builds the rolling reminder schedule.
///
/// iOS keeps at most 64 pending local notifications per app and silently
/// drops the rest. The plan never holds more than [maxPending]: repeating
/// reminders cover a rolling [windowDays] window that is topped up on every
/// launch, new day and settings change, no day carries more than
/// [maxPerDay], and when the budget is tight the soonest reminders win.
class ReminderPlanner {
  const ReminderPlanner._();

  /// The iOS ceiling on pending local notifications per app.
  static const int iosPendingLimit = 64;

  /// Our own ceiling: 4 below iOS, so the debug test reminder and any
  /// system rounding never push us over.
  static const int maxPending = 60;

  /// Days ahead that repeating reminders are scheduled.
  static const int windowDays = 14;

  /// At most this many reminders on any one day, however many are on.
  static const int maxPerDay = 6;

  /// One-off prayer reminders kept at once.
  static const int maxOneOffs = 12;

  static const int feastCapacity = 20;
  static const int novenaDays = 9;

  static bool frequencyAllows(ReminderFrequency f, DateTime day) => switch (f) {
    ReminderFrequency.daily => true,
    ReminderFrequency.weekdays => day.weekday <= DateTime.friday,
    ReminderFrequency.sundays => day.weekday == DateTime.sunday,
  };

  /// Days since 1 Jan 2000 for [day]: a stable seed for rotating copy.
  static int daySeed(DateTime day) => DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2000)).inDays;

  /// Great-feast reminders: universal holy days on weekdays in the next 120
  /// days, two days before at 6pm, only while that moment is still ahead.
  static List<({DateTime when, String body})> feastPlan(DateTime now) {
    return <({DateTime when, String body})>[
      for (final ({DateTime date, Celebration celebration}) e
          in ChurchCalendar.weekdayHolyDays(now, days: 120))
        if (DateTime(e.date.year, e.date.month, e.date.day - 2, 18)
            case final DateTime at when at.isAfter(now))
          (
            when: at,
            body: S12.t('feastNotifBody', <Object>[
              AppStrings.dayLabel(e.date),
              e.celebration.name,
            ]),
          ),
    ].take(feastCapacity).toList();
  }

  /// One gentle reminder a day, at 7pm, for the novena days still to come.
  static List<({DateTime when, String body})> novenaPlan(
    String title,
    DateTime started,
    DateTime now,
  ) {
    return <({DateTime when, String body})>[
      for (int d = 0; d < novenaDays; d++)
        if (DateTime(started.year, started.month, started.day + d, 19)
            case final DateTime at when at.isAfter(now))
          (when: at, body: V12.t('novenaNotifBody', <Object>[d + 1, title])),
    ];
  }

  static String _morningPayload(DateTime when) {
    try {
      final prayer = PrayerRepository.prayerForDay(when);
      if (prayer != null) return PrayerRepository.payloadFor(prayer);
    } catch (_) {
      // The library may not be loaded yet; Today is always a safe place.
    }
    return ReminderPayloads.today;
  }

  /// Every reminder the settings ask for, before quiet hours and budgets.
  @visibleForTesting
  static List<PlannedReminder> candidates(ReminderSettings s, DateTime now) {
    if (!s.masterOn) return <PlannedReminder>[];
    final List<PlannedReminder> out = <PlannedReminder>[];
    void add(
      ReminderKind kind,
      DateTime when,
      String title,
      String body,
      String payload,
    ) {
      if (!when.isAfter(now)) return;
      out.add(
        PlannedReminder(
          id: -1,
          kind: kind,
          when: when,
          title: title,
          body: body,
          payload: payload,
        ),
      );
    }

    DateTime at(DateTime day, int minute) =>
        DateTime(day.year, day.month, day.day, minute ~/ 60, minute % 60);

    // Repeating reminders: [windowDays] days from now, no further.
    final DateTime windowEnd = DateTime(
      now.year,
      now.month,
      now.day + windowDays,
      now.hour,
      now.minute,
    );
    for (int d = 0; d <= windowDays; d++) {
      final DateTime day = DateTime(now.year, now.month, now.day + d);
      final int seed = daySeed(day);
      void addIn(
        ReminderKind kind,
        int minute,
        String title,
        String body,
        String payload,
      ) {
        final DateTime when = at(day, minute);
        if (when.isAfter(windowEnd)) return;
        add(kind, when, title, body, payload);
      }

      if (s.morningMinute case final int m) {
        if (!(d == 0 && s.morningCompletedToday)) {
          addIn(
            ReminderKind.morning,
            m,
            AppStrings.notifTitle,
            S123.rotate('nMorning', seed),
            _morningPayload(at(day, m)),
          );
        }
      }
      if (s.eveningMinute case final int m) {
        if (!(d == 0 && s.eveningCompletedToday)) {
          addIn(
            ReminderKind.evening,
            m,
            S12.t('eveningTitle'),
            S123.rotate('nEvening', seed),
            ReminderPayloads.routine,
          );
        }
      }
      if (s.saintleMinute case final int m) {
        if (!s.saintleCompletedDays.contains(SaintleDaily.dayKey(at(day, m)))) {
          addIn(
            ReminderKind.saintle,
            m,
            SaintleText.t('title'),
            SaintleText.t('reminderBody'),
            ReminderPayloads.saintle,
          );
        }
      }
      if (s.bedtimeMinute case final int m) {
        if (s.examenCompletedDay != SpiritualDays.dayKey(day)) {
          addIn(
            ReminderKind.bedtime,
            m,
            S150.t('examen'),
            S150.t('bedtimeBody'),
            ReminderPayloads.examen,
          );
        }
      }
      if (s.practiceMinute case final int m) {
        if (s.practisedDay != SpiritualDays.dayKey(day)) {
          addIn(
            ReminderKind.prayerPractice,
            m,
            S160.t('learn'),
            S160.t('practiceBody'),
            ReminderPayloads.learnByHeart,
          );
        }
      }
      for (final CustomRoutine r in s.customRoutines) {
        final int? m = r.minute;
        if (m == null || !r.reminder || r.steps.isEmpty) continue;
        if (!r.weekdays.contains(day.weekday)) continue;
        if (s.customRoutinesCompleted[r.id] == SpiritualDays.dayKey(day)) {
          continue;
        }
        addIn(
          ReminderKind.customRoutine,
          m,
          S160.t('routines'),
          S160.t('routineBody'),
          ReminderPayloads.customRoutine(r.id),
        );
      }
      if (s.dailyPrayerMinute case final int m) {
        if (!(d == 0 && s.dailyCompletedToday)) {
          addIn(
            ReminderKind.dailyPrayer,
            m,
            DailyUseL10n.t('Daily Prayer'),
            DailyUseL10n.t(
              NotificationMessages.pick(NotificationMessages.dailyPrayer, day),
            ),
            ReminderPayloads.daily,
          );
        }
      }
      if (s.scriptureMinute case final int m) {
        addIn(
          ReminderKind.scripture,
          m,
          DailyUseL10n.t('Scripture of the Day'),
          DailyUseL10n.t(
            NotificationMessages.pick(NotificationMessages.scripture, day),
          ),
          ReminderPayloads.scripture,
        );
      }
      if (s.saintMinute case final int m) {
        addIn(
          ReminderKind.saint,
          m,
          DailyUseL10n.t('Saint of the Day'),
          DailyUseL10n.t(
            NotificationMessages.pick(NotificationMessages.saint, day),
          ),
          ReminderPayloads.saint,
        );
      }
      if (s.programmeMinute case final int m) {
        final String? pid = s.activeProgrammeId;
        if (pid != null && pid.isNotEmpty) {
          addIn(
            ReminderKind.programme,
            m,
            DailyUseL10n.t(s.activeProgrammeTitle ?? 'Guided Prayer Programme'),
            DailyUseL10n.t(
              NotificationMessages.pick(NotificationMessages.programmes, day),
            ),
            ReminderPayloads.programme(pid),
          );
        }
      }
      if (s.sundayMinute case final int m) {
        if (day.weekday == DateTime.sunday) {
          addIn(
            ReminderKind.sunday,
            m,
            DailyUseL10n.t('Sunday Prayer'),
            DailyUseL10n.t(
              NotificationMessages.pick(NotificationMessages.sunday, day),
            ),
            ReminderPayloads.daily,
          );
        }
      }
      final LiturgicalSeason season = LiturgicalCalendar.seasonFor(day);
      if (s.adventMinute case final int m) {
        if (season.key == 'advent') {
          addIn(
            ReminderKind.advent,
            m,
            DailyUseL10n.t('Advent Prayer'),
            DailyUseL10n.t(
              NotificationMessages.pick(NotificationMessages.advent, day),
            ),
            ReminderPayloads.daily,
          );
        }
      }
      if (s.lentMinute case final int m) {
        if (season.key == 'lent') {
          addIn(
            ReminderKind.lent,
            m,
            DailyUseL10n.t('Lent Prayer'),
            DailyUseL10n.t(
              NotificationMessages.pick(NotificationMessages.lent, day),
            ),
            ReminderPayloads.daily,
          );
        }
      }
      if (s.easterMinute case final int m) {
        if (season.key == 'easter') {
          addIn(
            ReminderKind.easter,
            m,
            DailyUseL10n.t('Easter Prayer'),
            DailyUseL10n.t(
              NotificationMessages.pick(NotificationMessages.easter, day),
            ),
            ReminderPayloads.daily,
          );
        }
      }
      if (s.devotionalMinute case final int m) {
        if (frequencyAllows(s.frequency, day)) {
          addIn(
            ReminderKind.devotional,
            m,
            DailyUseL10n.t('Catholic Devotion'),
            DailyUseL10n.t(
              NotificationMessages.pick(NotificationMessages.devotional, day),
            ),
            ReminderPayloads.today,
          );
        }
      }
      for (final IntentionReminderItem ir in s.intentionReminders) {
        addIn(
          ReminderKind.intentionSpecific,
          ir.minuteOfDay,
          DailyUseL10n.t('Prayer Intention'),
          DailyUseL10n.f('Take a moment to pray for {0}.', <Object>[ir.name]),
          ReminderPayloads.intention(ir.name),
        );
      }
      if (!frequencyAllows(s.frequency, day)) continue;
      if (s.middayMinute case final int m) {
        if (!(d == 0 && s.middayCompletedToday)) {
          addIn(
            ReminderKind.midday,
            m,
            S123.t('remMidday'),
            S123.rotate('nMidday', seed),
            ReminderPayloads.moment,
          );
        }
      }
      if (s.mealLunch) {
        addIn(
          ReminderKind.meal,
          ReminderSettings.lunchMinute,
          S123.t('remMeal'),
          S123.rotate('nMeal', seed),
          ReminderPayloads.family,
        );
      }
      if (s.mealDinner) {
        addIn(
          ReminderKind.meal,
          ReminderSettings.dinnerMinute,
          S123.t('remMeal'),
          S123.rotate('nMeal', seed + 1),
          ReminderPayloads.family,
        );
      }
      if (s.intentionOn && s.hasIntention) {
        final String? text = s.intentionText?.trim();
        addIn(
          ReminderKind.intention,
          s.middayMinute == null ? 12 * 60 : 15 * 60,
          S123.t('nIntentionTitle'),
          (text != null && text.isNotEmpty)
              ? S123.t('nIntentionNamed', <Object>[text])
              : S123.rotate('nIntention', seed),
          ReminderPayloads.intentions,
        );
      }
    }

    if (s.feastsOn) {
      for (final ({DateTime when, String body}) f in feastPlan(now)) {
        add(
          ReminderKind.feast,
          f.when,
          S12.t('feastNotifTitle'),
          f.body,
          ReminderPayloads.calendar,
        );
      }
    }
    if (s.novena case final NovenaReminder n) {
      for (final ({DateTime when, String body}) e in novenaPlan(
        n.title,
        n.started,
        now,
      )) {
        add(
          ReminderKind.novena,
          e.when,
          V12.t('novenaNotifTitle'),
          e.body,
          n.id == null
              ? ReminderPayloads.today
              : ReminderPayloads.novena(n.id!),
        );
      }
    }
    for (final ({DateTime when, String body}) p in PersonalDates.plan(
      s.personal,
      now,
    )) {
      add(
        ReminderKind.personal,
        p.when,
        S125.t('pdNotifTitle'),
        p.body,
        ReminderPayloads.today,
      );
    }
    if (s.gentleOn) {
      // One note a week ahead; every launch pushes it back, so it only
      // arrives after a week away, and only once.
      final DateTime day = DateTime(now.year, now.month, now.day + 7);
      add(
        ReminderKind.gentle,
        at(day, ReminderSettings.gentleMinute),
        AppStrings.appName,
        S123.t('nGentle'),
        ReminderPayloads.today,
      );
    }
    if (s.reengagementOn) {
      for (final ({DateTime when, String title, String body, String payload}) re
          in ReengagementService.plannedNotifications(now)) {
        add(ReminderKind.reengage, re.when, re.title, re.body, re.payload);
      }
    }
    final DateTime? trialAt = s.trialReminder;
    if (trialAt != null) {
      add(
        ReminderKind.trial,
        trialAt,
        STrial.inLanguage(UiCopy.code, 'notifTitle'),
        STrial.inLanguage(UiCopy.code, 'notifBody'),
        ReminderPayloads.today,
      );
    }
    final List<OneOffReminder> oneOffs = <OneOffReminder>[
      for (final OneOffReminder o in s.oneOffs)
        if (o.when.isAfter(now)) o,
    ]..sort((OneOffReminder a, OneOffReminder b) => a.when.compareTo(b.when));
    for (final OneOffReminder o in oneOffs.take(maxOneOffs)) {
      add(
        ReminderKind.oneOff,
        o.when,
        AppStrings.notifOneOffTitle,
        o.title,
        o.payload,
      );
    }
    if (s.lentFridayOn) {
      // Opt-in Friday reminders. If the person opts in before Lent, keep the
      // first Friday scheduled even when it is beyond the rolling window.
      int upcoming = 0;
      for (final DateTime day in LentPractices.fridays()) {
        final DateTime last = at(day, 15 * 60);
        if (!last.isAfter(now)) continue;
        upcoming++;
        if (day.isAfter(windowEnd) && upcoming > 1) break;
        final String payload = LentPractices.journey.payload;
        if (LentPractices.abstinenceRequired(day)) {
          add(
            ReminderKind.lentFriday,
            at(day, 8 * 60),
            LentPractices.t('abstinenceTitle'),
            LentPractices.t('abstinenceBody'),
            payload,
          );
        }
        add(
          ReminderKind.lentFriday,
          last,
          LentPractices.t('stationsTitle'),
          LentPractices.t('stationsBody'),
          payload,
        );
      }
    }
    for (final JourneyReminder j in s.journeys) {
      for (final ({DateTime when, int day}) e in Journeys.reminderTimes(
        j,
        now,
        windowDays: windowDays,
      )) {
        add(
          ReminderKind.journey,
          e.when,
          JourneyText.resolve(j.definition.title),
          JourneyStrings.t('notificationBody', <Object>[
            e.day,
            j.definition.length,
          ]),
          j.definition.payload,
        );
      }
    }
    if (s.novenaFeastStarts.isNotEmpty) {
      final List<NovenaStartReminder> starts = NovenaCatalogue.startReminders(
        now: now,
        chosen: s.novenaFeastStarts,
      );
      for (final NovenaStartReminder r in starts.take(12)) {
        add(ReminderKind.novenaStart, r.when, r.title, r.body, r.payload);
      }
    }
    return out;
  }

  /// One-offs and the trial note keep the exact time they were given: no
  /// quiet-hours shift, no per-day cap.
  static bool _exempt(ReminderKind k) =>
      k == ReminderKind.oneOff || k == ReminderKind.trial;

  static int byTimeThenPriority(PlannedReminder a, PlannedReminder b) {
    final int t = a.when.compareTo(b.when);
    return t != 0 ? t : a.kind.index.compareTo(b.kind.index);
  }

  /// The schedule to hand to the system: at most [maxPending] reminders,
  /// sorted by time, each with an id in its kind's range.
  static List<PlannedReminder> build(
    ReminderSettings s,
    DateTime now, {
    int budget = maxPending,
  }) {
    if (!s.masterOn) return <PlannedReminder>[];
    final DateTime? pauseUntil = s.pausedUntil;
    // 1. Temporary pause + Quiet hours + Deduplication.
    final List<PlannedReminder> adjusted = <PlannedReminder>[];
    final Set<String> seenKeys = <String>{};
    for (final PlannedReminder r in candidates(s, now)) {
      DateTime when = r.when;
      final QuietHours? q = s.quiet;
      if (q != null && !_exempt(r.kind) && r.kind != ReminderKind.bedtime) {
        final DateTime? shifted = q.adjust(when);
        if (shifted == null || !shifted.isAfter(now)) continue;
        when = shifted;
      }
      if (pauseUntil != null && !when.isAfter(pauseUntil)) continue;
      // Quiet hours must not move a seasonal journey reminder onto a rest
      // day, a different calendar prayer, or beyond the end of the season.
      if (r.kind == ReminderKind.journey) {
        bool movedAway = false;
        for (final JourneyReminder j in s.journeys) {
          final JourneyDefinition d = j.definition;
          if (d.calendarBased &&
              d.payload == r.payload &&
              (!DayMath.sameDay(when, r.when) ||
                  d.isAfterEnd(when) ||
                  d.isRestDay(when))) {
            movedAway = true;
          }
        }
        if (movedAway) continue;
      }
      if ((r.kind == ReminderKind.novenaStart ||
              r.kind == ReminderKind.lentFriday) &&
          !DayMath.sameDay(when, r.when)) {
        continue;
      }
      final String dedup =
          '${r.kind.name}|${when.year}-${when.month}-${when.day}|${when.hour}:${when.minute}|${r.payload}';
      if (!seenKeys.add(dedup)) continue;
      adjusted.add(r.copyWith(when: when));
    }

    // 2. No more than [maxPerDay] on any day; the most personal kinds win.
    // One-offs are exempt: the person asked for each of them.
    final Map<DateTime, List<PlannedReminder>> byDay =
        <DateTime, List<PlannedReminder>>{};
    final List<PlannedReminder> capped = <PlannedReminder>[
      for (final PlannedReminder r in adjusted)
        if (_exempt(r.kind)) r,
    ];
    for (final PlannedReminder r in adjusted) {
      if (_exempt(r.kind)) continue;
      byDay
          .putIfAbsent(
            DateTime(r.when.year, r.when.month, r.when.day),
            () => <PlannedReminder>[],
          )
          .add(r);
    }
    for (final List<PlannedReminder> day in byDay.values) {
      day.sort((PlannedReminder a, PlannedReminder b) {
        final int p = a.kind.index.compareTo(b.kind.index);
        return p != 0 ? p : a.when.compareTo(b.when);
      });
      capped.addAll(day.take(maxPerDay));
    }

    // 3. The overall budget. One-offs and the single "time away" note are
    // kept first; the rest fill what is left, soonest first. Anything later
    // is scheduled by a later top-up.
    bool reservedKind(PlannedReminder r) =>
        _exempt(r.kind) || r.kind == ReminderKind.gentle;
    final List<PlannedReminder> reserved = capped.where(reservedKind).toList();
    final List<PlannedReminder> rest =
        capped.where((PlannedReminder r) => !reservedKind(r)).toList()
          ..sort(byTimeThenPriority);
    final int room = budget.clamp(0, maxPending);
    // Keep the next few feast-start reminders even when daily reminders fill
    // the rolling schedule.
    final List<PlannedReminder> feastStarts = <PlannedReminder>[
      for (final PlannedReminder r in rest)
        if (r.kind == ReminderKind.novenaStart) r,
    ];
    final int feastRoom = (room - reserved.length).clamp(0, room);
    final List<PlannedReminder> keptStarts = feastStarts
        .take(feastRoom < 3 ? feastRoom : 3)
        .toList();
    rest.removeWhere(
      (PlannedReminder r) =>
          keptStarts.any((PlannedReminder k) => identical(k, r)),
    );
    final List<PlannedReminder> chosen = <PlannedReminder>[
      ...reserved.take(room),
      ...keptStarts,
      ...rest.take((room - reserved.length - keptStarts.length).clamp(0, room)),
    ]..sort(byTimeThenPriority);

    // The journey reminder takes the place of the ordinary daily reminder
    // when both would arrive at the same moment, so only one is sent.
    final Set<DateTime> journeyTimes = <DateTime>{
      for (final PlannedReminder r in chosen)
        if (r.kind == ReminderKind.journey) r.when,
    };
    chosen.removeWhere(
      (PlannedReminder r) =>
          r.kind == ReminderKind.morning && journeyTimes.contains(r.when),
    );

    // 4. Ids: each kind counts up from the start of its own range.
    final Map<ReminderKind, int> next = <ReminderKind, int>{};
    final Map<String, int> journeyNext = <String, int>{};
    final List<PlannedReminder> out = <PlannedReminder>[];
    for (final PlannedReminder r in chosen) {
      if (r.kind == ReminderKind.novenaStart) {
        continue;
      }
      if (r.kind == ReminderKind.journey) {
        JourneyDefinition? d;
        for (final JourneyReminder j in s.journeys) {
          if (j.definition.payload == r.payload) d = j.definition;
        }
        if (d == null) continue;
        final int n = journeyNext[d.id] ?? 0;
        if (n >= d.reminderCapacity) continue;
        if (NovenaCatalogue.forJourney(d.id) != null) {
          final int shared = journeyNext['__catalogue__'] ?? 0;
          if (shared >= NovenaCatalogue.dailyCapacity) continue;
          journeyNext['__catalogue__'] = shared + 1;
          journeyNext[d.id] = n + 1;
          out.add(r.copyWith(id: NovenaCatalogue.dailyBase + shared));
          continue;
        }
        journeyNext[d.id] = n + 1;
        out.add(r.copyWith(id: d.reminderBase + n));
        continue;
      }
      final int n = next[r.kind] ?? 0;
      next[r.kind] = n + 1;
      out.add(r.copyWith(id: ReminderIds.baseFor(r.kind) + n));
    }
    final Set<int> used = <int>{for (final PlannedReminder r in out) r.id};
    final List<int> startIds = <int>[
      for (int id = 9900; id <= 9919; id++)
        if (!used.contains(id)) id,
      for (int i = 0; i < ReminderIds.rangeSize; i++)
        ReminderIds.novenaStartOverflow + i,
    ];
    int startIndex = 0;
    bool addedStart = false;
    for (final PlannedReminder r in chosen) {
      if (r.kind != ReminderKind.novenaStart) continue;
      if (startIndex >= startIds.length) break;
      out.add(r.copyWith(id: startIds[startIndex++]));
      addedStart = true;
    }
    if (addedStart) out.sort(byTimeThenPriority);
    return NovenaCircleReminders.add(out, s, now, budget: budget);
  }
}

/// Novena Circles daily reminders, ids 17000 to 17099.
///
/// One reminder a day for each circle whose reminder is on, at the novena
/// reminder time, while the circle's novena is running and this member has
/// not yet marked today as prayed. They follow the master switch and pauses,
/// and never push the schedule past its budget.
class NovenaCircleReminders {
  const NovenaCircleReminders._();

  static const int base = 17000;
  static const int capacity = 15;
  static const String payload = 'open:circle';

  static List<PlannedReminder> add(
    List<PlannedReminder> plan,
    ReminderSettings s,
    DateTime now, {
    int budget = ReminderPlanner.maxPending,
  }) {
    if (!s.masterOn) return plan;
    final List<CircleMembership> circles = NovenaCircles.reminderCircles(now);
    if (circles.isEmpty) return plan;
    final int minute = Journeys.reminderMinute;
    final String today = SpiritualDays.dayKey(now);
    final String me = NovenaCircles.deviceId();
    final List<PlannedReminder> extra = <PlannedReminder>[];
    final Set<String> days = <String>{};
    for (int i = 0; i < ReminderPlanner.windowDays; i++) {
      if (extra.length >= capacity) break;
      final DateTime day = DateTime(now.year, now.month, now.day + i);
      final DateTime at = DateTime(
        day.year,
        day.month,
        day.day,
        minute ~/ 60,
        minute % 60,
      );
      if (!at.isAfter(now)) continue;
      if (s.pausedUntil != null && !at.isAfter(s.pausedUntil!)) continue;
      bool wanted = false;
      for (final CircleMembership m in circles) {
        final CircleState c = m.cached!;
        if (c.finished(day) || c.notStarted(day)) continue;
        if (SpiritualDays.dayKey(day) == today &&
            (c.member(me)?.prayedOn(day) ?? false)) {
          continue;
        }
        wanted = true;
      }
      if (!wanted || !days.add(SpiritualDays.dayKey(day))) continue;
      extra.add(
        PlannedReminder(
          id: base + extra.length,
          kind: ReminderKind.journey,
          when: at,
          title: CircleStrings.t('notifTitle'),
          body: CircleStrings.t('notifBody'),
          payload: payload,
        ),
      );
    }
    final int room = budget.clamp(0, ReminderPlanner.maxPending) - plan.length;
    if (room <= 0) return plan;
    return <PlannedReminder>[...plan, ...extra.take(room)]
      ..sort(ReminderPlanner.byTimeThenPriority);
  }
}

/// Reads and writes the reminder choices. Synced through the user's own
/// iCloud since 1.5.0: times as "h:m", switches as flags.
class ReminderStore {
  const ReminderStore._();

  static const String middayOnKey = 'midday_on';
  static const String middayTimeKey = 'midday_time';
  static const String mealLunchKey = 'meal_lunch_on';
  static const String mealDinnerKey = 'meal_dinner_on';
  static const String intentionOnKey = 'intention_rem_on';
  static const String intentionShowKey = 'intention_rem_show';
  static const String gentleOnKey = 'gentle_on';
  static const String frequencyKey = 'rem_frequency';
  static const String quietOnKey = 'quiet_on';
  static const String quietStartKey = 'quiet_start';
  static const String quietEndKey = 'quiet_end';
  static const String quietMoveKey = 'quiet_move';
  static const String novenaKey = 'novena_rem';
  static const String oneOffsKey = 'oneoff_reminders';
  static const String masterOffKey = 'cpl_rem_master_off';
  static const String pausedUntilMsKey = 'cpl_rem_paused_until_ms';
  static const String dailyPrayerOnKey = 'cpl_rem_daily_prayer_on';
  static const String dailyPrayerTimeKey = 'cpl_rem_daily_prayer_time';
  static const String scriptureOnKey = 'cpl_rem_scripture_on';
  static const String scriptureTimeKey = 'cpl_rem_scripture_time';
  static const String saintOnKey = 'cpl_rem_saint_on';
  static const String saintTimeKey = 'cpl_rem_saint_time';
  static const String programmeOnKey = 'cpl_rem_programme_on';
  static const String programmeTimeKey = 'cpl_rem_programme_time';
  static const String sundayOnKey = 'cpl_rem_sunday_on';
  static const String sundayTimeKey = 'cpl_rem_sunday_time';
  static const String adventOnKey = 'cpl_rem_advent_on';
  static const String adventTimeKey = 'cpl_rem_advent_time';
  static const String lentOnKey = 'cpl_rem_lent_on';
  static const String lentTimeKey = 'cpl_rem_lent_time';
  static const String easterOnKey = 'cpl_rem_easter_on';
  static const String easterTimeKey = 'cpl_rem_easter_time';
  static const String devotionalOnKey = 'cpl_rem_devotional_on';
  static const String devotionalTimeKey = 'cpl_rem_devotional_time';
  static const String reengageOnKey = 'cpl_rem_reengage_on';

  static const int defaultDailyPrayerMinute = 9 * 60;
  static const int defaultScriptureMinute = 8 * 60 + 30;
  static const int defaultSaintMinute = 9 * 60 + 30;
  static const int defaultProgrammeMinute = 19 * 60;
  static const int defaultSundayMinute = 8 * 60;
  static const int defaultSeasonalMinute = 8 * 60;
  static const int defaultDevotionalMinute = 15 * 60;

  static const int defaultMiddayMinute = 12 * 60;

  static int? parseMinute(String? raw) {
    final List<String> parts = (raw ?? '').split(':');
    if (parts.length != 2) return null;
    final int? h = int.tryParse(parts[0]);
    final int? m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return h * 60 + m;
  }

  static String formatMinute(int minute) {
    final int h = minute ~/ 60;
    final int m = minute % 60;
    return '$h:$m';
  }

  static int minuteOr(String key, int fallback) =>
      parseMinute(AppStorage.getStr(key)) ?? fallback;

  static void setMinute(String key, int minute) =>
      AppStorage.setStrQuiet(key, formatMinute(minute));

  static bool get middayOn => AppStorage.getFlag(middayOnKey);
  static int get middayMinute => minuteOr(middayTimeKey, defaultMiddayMinute);
  static bool get mealLunch => AppStorage.getFlag(mealLunchKey);
  static bool get mealDinner => AppStorage.getFlag(mealDinnerKey);
  static bool get intentionOn => AppStorage.getFlag(intentionOnKey);
  static bool get intentionShow => AppStorage.getFlag(intentionShowKey);
  static bool get gentleOn => AppStorage.getFlag(gentleOnKey);
  static bool get masterOn => !AppStorage.getFlag(masterOffKey);
  static void setMasterOn(bool on) => AppStorage.setFlag(masterOffKey, !on);
  static DateTime? get pausedUntil {
    final int ms = AppStorage.getInt(pausedUntilMsKey, fallback: 0);
    return ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  static void setPausedUntil(DateTime? until) =>
      AppStorage.setInt(pausedUntilMsKey, until?.millisecondsSinceEpoch ?? 0);
  static bool get dailyPrayerOn => AppStorage.getFlag(dailyPrayerOnKey);
  static int get dailyPrayerMinute =>
      minuteOr(dailyPrayerTimeKey, defaultDailyPrayerMinute);
  static bool get scriptureOn => AppStorage.getFlag(scriptureOnKey);
  static int get scriptureMinute =>
      minuteOr(scriptureTimeKey, defaultScriptureMinute);
  static bool get saintOn => AppStorage.getFlag(saintOnKey);
  static int get saintMinute => minuteOr(saintTimeKey, defaultSaintMinute);
  static bool get programmeOn => AppStorage.getFlag(programmeOnKey);
  static int get programmeMinute =>
      minuteOr(programmeTimeKey, defaultProgrammeMinute);
  static bool get sundayOn => AppStorage.getFlag(sundayOnKey);
  static int get sundayMinute => minuteOr(sundayTimeKey, defaultSundayMinute);
  static bool get adventOn => AppStorage.getFlag(adventOnKey);
  static int get adventMinute => minuteOr(adventTimeKey, defaultSeasonalMinute);
  static bool get lentOn => AppStorage.getFlag(lentOnKey);
  static int get lentMinute => minuteOr(lentTimeKey, defaultSeasonalMinute);
  static bool get easterOn => AppStorage.getFlag(easterOnKey);
  static int get easterMinute => minuteOr(easterTimeKey, defaultSeasonalMinute);
  static bool get devotionalOn => AppStorage.getFlag(devotionalOnKey);
  static int get devotionalMinute =>
      minuteOr(devotionalTimeKey, defaultDevotionalMinute);
  static bool get reengageOn => AppStorage.getFlag(reengageOnKey);
  static bool get quietOn => AppStorage.getFlag(quietOnKey);
  static int get quietStart => minuteOr(quietStartKey, QuietHours.defaultStart);
  static int get quietEnd => minuteOr(quietEndKey, QuietHours.defaultEnd);
  static QuietMode get quietMode =>
      AppStorage.getFlag(quietMoveKey) ? QuietMode.move : QuietMode.skip;

  static ReminderFrequency get frequency {
    final String? raw = AppStorage.getStr(frequencyKey);
    for (final ReminderFrequency f in ReminderFrequency.values) {
      if (f.name == raw) return f;
    }
    return ReminderFrequency.daily;
  }

  static void setFrequency(ReminderFrequency f) =>
      AppStorage.setStrQuiet(frequencyKey, f.name);

  static NovenaReminder? get novena {
    final String? raw = AppStorage.getStr(novenaKey);
    if (raw == null) return null;
    try {
      final Object? o = jsonDecode(raw);
      if (o is! Map) return null;
      final Object? title = o['title'];
      final Object? start = o['start'];
      final Object? id = o['id'];
      if (title is! String || start is! int) return null;
      return NovenaReminder(
        title: title,
        started: DateTime.fromMillisecondsSinceEpoch(start),
        id: id is String ? id : null,
      );
    } catch (_) {
      return null;
    }
  }

  static void setNovena(NovenaReminder? n) => AppStorage.setStrQuiet(
    novenaKey,
    n == null
        ? null
        : jsonEncode(<String, Object?>{
            'title': n.title,
            'start': n.started.millisecondsSinceEpoch,
            'id': n.id,
          }),
  );

  static List<OneOffReminder> get oneOffs {
    final String? raw = AppStorage.getStr(oneOffsKey);
    if (raw == null) return <OneOffReminder>[];
    try {
      final Object? list = jsonDecode(raw);
      if (list is! List) return <OneOffReminder>[];
      return <OneOffReminder>[
        for (final Object? o in list)
          if (OneOffReminder.fromJson(o) case final OneOffReminder r) r,
      ];
    } catch (_) {
      return <OneOffReminder>[];
    }
  }

  static void setOneOffs(List<OneOffReminder> items) => AppStorage.setStrQuiet(
    oneOffsKey,
    items.isEmpty
        ? null
        : jsonEncode(<Object>[
            for (final OneOffReminder r in items) r.toJson(),
          ]),
  );

  /// The first intention still being prayed for, if any.
  static Intention? _firstOpenIntention() {
    try {
      for (final Intention i in AppStorage.loadIntentions()) {
        if (i.answeredAt == null && i.name.trim().isNotEmpty) return i;
      }
    } catch (_) {}
    return null;
  }

  /// The current choices, as the planner needs them.
  static ReminderSettings load({
    required bool morningOn,
    required int morningMinute,
    required bool eveningOn,
    required int eveningMinute,
    required bool feastsOn,
    DateTime? now,
  }) {
    final DateTime ref = now ?? DateTime.now();
    final Intention? first = _firstOpenIntention();
    final activeProg = GuidedProgrammes.active();
    final bool progRemind =
        programmeOn || (activeProg?.progress.reminderEnabled ?? false);
    return ReminderSettings(
      masterOn: masterOn,
      journeys: Journeys.reminders(),
      novenaFeastStarts: NovenaCatalogue.selected,
      saintleMinute: SaintleReminders.enabled ? SaintleReminders.minute : null,
      saintleCompletedDays: SaintleReminders.enabled
          ? SaintleController.instance.streak.toJson().toSet()
          : const <String>{},
      bedtimeMinute: Examen.reminderOn ? Examen.minute : null,
      examenCompletedDay: Examen.completedDay,
      practiceMinute: LearnPrayers.reminderOn ? LearnPrayers.reminderMinute : null,
      practisedDay: LearnPrayers.practisedDay,
      customRoutines: Entitlement.instance.isComplete
          ? <CustomRoutine>[
              for (final CustomRoutine r in CustomRoutines.all())
                if (r.reminder) r,
            ]
          : const <CustomRoutine>[],
      customRoutinesCompleted: CustomRoutines.completed(),
      pausedUntil: pausedUntil,
      dailyPrayerMinute: dailyPrayerOn ? dailyPrayerMinute : null,
      scriptureMinute: scriptureOn ? scriptureMinute : null,
      saintMinute: saintOn ? saintMinute : null,
      programmeMinute: (progRemind && activeProg != null)
          ? programmeMinute
          : null,
      activeProgrammeId: activeProg?.programme.id,
      activeProgrammeTitle: activeProg?.programme.title,
      sundayMinute: sundayOn ? sundayMinute : null,
      adventMinute: adventOn ? adventMinute : null,
      lentMinute: lentOn ? lentMinute : null,
      lentFridayOn: AppStorage.getFlag(LentPractices.fridayReminderKey),
      easterMinute: easterOn ? easterMinute : null,
      devotionalMinute: devotionalOn ? devotionalMinute : null,
      intentionReminders: Entitlement.instance.isComplete
          ? IntentionReminders.active()
          : const <IntentionReminderItem>[],
      reengagementOn: reengageOn,
      dailyCompletedToday: DailyPrayerService.isDailyCompleted(ref),
      morningCompletedToday: DailyPrayerService.isSlotCompleted(
        PrayerTimeSlot.morning,
        ref,
      ),
      middayCompletedToday: DailyPrayerService.isSlotCompleted(
        PrayerTimeSlot.midday,
        ref,
      ),
      eveningCompletedToday: DailyPrayerService.isSlotCompleted(
        PrayerTimeSlot.evening,
        ref,
      ),
      morningMinute: morningOn ? morningMinute : null,
      middayMinute: middayOn ? middayMinute : null,
      mealLunch: mealLunch,
      mealDinner: mealDinner,
      eveningMinute: eveningOn ? eveningMinute : null,
      intentionOn: intentionOn,
      hasIntention: first != null,
      intentionText: intentionShow ? first?.name : null,
      feastsOn: feastsOn,
      gentleOn: gentleOn,
      frequency: frequency,
      quiet: quietOn
          ? QuietHours(
              startMinute: quietStart,
              endMinute: quietEnd,
              mode: quietMode,
            )
          : null,
      novena: novena,
      oneOffs: oneOffs,
      personal: PersonalDates.load(),
      trialReminder: Entitlement.instance.hasPaidAccess
          ? null
          : Trial.instance.reminderAt,
    );
  }

  /// Turns the switches kept here off (the "Turn all reminders off" row).
  static void allOff() {
    for (final String k in <String>[
      middayOnKey,
      mealLunchKey,
      mealDinnerKey,
      intentionOnKey,
      gentleOnKey,
      dailyPrayerOnKey,
      scriptureOnKey,
      saintOnKey,
      programmeOnKey,
      sundayOnKey,
      adventOnKey,
      lentOnKey,
      LentPractices.fridayReminderKey,
      easterOnKey,
      devotionalOnKey,
      reengageOnKey,
    ]) {
      AppStorage.setFlag(k, false);
    }
    setNovena(null);
    Journeys.allRemindersOff();
    NovenaCatalogue.clearReminders();
    SaintleReminders.disable();
    setOneOffs(<OneOffReminder>[]);
    PersonalDates.allRemindersOff();
  }
}
