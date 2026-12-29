import 'dart:convert';

import 'app_storage.dart';

/// User choices kept in the user's own iCloud. Purchases, onboarding, the
/// device's sync switch and device-specific voices stay on the device.
class SyncedPreferences {
  const SyncedPreferences._();

  // b = bool, i = int, d = double, s = string, j = JSON string
  static const Map<String, String> settings = <String, String>{
    'appearance': 's',
    'ui_language': 's',
    'natural_voice': 'b',
    'speech_factor': 'd',
    'sanctuary_on': 'b',
    'routine_minutes': 's',
    'church_calendar_region': 's',
    'moment_music': 'b',
    'prayer_chain_hidden': 'b',
    'cpl_onb_heart_v1': 's',
    'cpl_onb_time_of_day_v1': 's',
    'cpl_onb_prayer_type_v1': 's',
    'cpl_onb_pray_when_v1': 's',
  };

  static const Map<String, String> reminders = <String, String>{
    'daily_on': 'b',
    'reminder_hour': 'i',
    'reminder_minute': 'i',
    'evening_on': 'b',
    'evening_time': 's',
    'feast_reminders_on': 'b',
    'midday_on': 'b',
    'midday_time': 's',
    'meal_lunch_on': 'b',
    'meal_dinner_on': 'b',
    'intention_rem_on': 'b',
    'intention_rem_show': 'b',
    'gentle_on': 'b',
    'rem_frequency': 's',
    'quiet_on': 'b',
    'quiet_start': 's',
    'quiet_end': 's',
    'quiet_move': 'b',
    'novena_rem': 'j',
    'oneoff_reminders': 'j',
    'novena_remind': 's',
    'catalogue_novena_feast_reminders_v1': 'j',
    'cpl_rem_master_off': 'b',
    'cpl_rem_paused_until_ms': 'i',
    'cpl_rem_daily_prayer_on': 'b',
    'cpl_rem_daily_prayer_time': 's',
    'cpl_rem_scripture_on': 'b',
    'cpl_rem_scripture_time': 's',
    'cpl_rem_saint_on': 'b',
    'cpl_rem_saint_time': 's',
    'cpl_rem_programme_on': 'b',
    'cpl_rem_programme_time': 's',
    'cpl_rem_sunday_on': 'b',
    'cpl_rem_sunday_time': 's',
    'cpl_rem_advent_on': 'b',
    'cpl_rem_advent_time': 's',
    'cpl_rem_lent_on': 'b',
    'cpl_rem_lent_time': 's',
    'cpl_rem_easter_on': 'b',
    'cpl_rem_easter_time': 's',
    'cpl_rem_devotional_on': 'b',
    'cpl_rem_devotional_time': 's',
    'cpl_rem_reengage_on': 'b',
    'saintle_reminder_on_v1': 'b',
    'saintle_reminder_minute_v1': 'i',
    'examen_bedtime_v1': 's',
  };

  static String? typeOf(String key) => settings[key] ?? reminders[key];

  static bool owns(String key) =>
      settings.containsKey(key) || reminders.containsKey(key);

  static bool valid(String type, Object? v) {
    switch (type) {
      case 'b':
        return v is bool;
      case 'i':
        return v is int;
      case 'd':
        return v is num && v.isFinite;
      case 's':
        return v is String;
      case 'j':
        if (v is! String) return false;
        try {
          jsonDecode(v);
          return true;
        } on FormatException {
          return false;
        }
    }
    return false;
  }

  static Map<String, String> read(Map<String, String> types) {
    final Map<String, String> out = <String, String>{};
    types.forEach((String key, String type) {
      final Object? v = AppStorage.typedValue(key);
      if (v != null && valid(type, v)) {
        out[key] = jsonEncode(type == 'd' ? (v as num).toDouble() : v);
      }
    });
    return out;
  }

  static void write(Map<String, String> types, Map<String, String> records) {
    AppStorage.applyingCloud(() {
      for (final MapEntry<String, String> type in types.entries) {
        final String key = type.key;
        final String? raw = records[key];
        if (raw == null) {
          if (AppStorage.typedValue(key) != null) {
            AppStorage.writeTypedQuiet(key, null);
          }
          continue;
        }
        try {
          final Object? v = jsonDecode(raw);
          if (valid(type.value, v)) {
            AppStorage.writeTypedQuiet(
              key,
              type.value == 'd' ? (v as num).toDouble() : v,
            );
          }
        } on FormatException {
          // Ignore a damaged value from another device.
        }
      }
    });
  }
}
