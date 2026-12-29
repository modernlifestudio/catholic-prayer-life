import 'package:flutter/material.dart';

import 'app_storage.dart';

/// 1.3.0: the three answers from the first open (what is on your heart,
/// the preferred time of day, the favourite prayer type) and the chosen
/// moment to pray. Kept on this phone only; never sent anywhere.
class Personalisation {
  const Personalisation._();

  static const String heartKey = 'cpl_onb_heart_v1';
  static const String timeOfDayKey = 'cpl_onb_time_of_day_v1';
  static const String prayerTypeKey = 'cpl_onb_prayer_type_v1';
  static const String prayWhenKey = 'cpl_onb_pray_when_v1';
  static const String firstPrayerKey = 'cpl_onb_first_prayer_v1';

  static const List<String> hearts = <String>[
    'peace',
    'family',
    'healing',
    'guidance',
    'gratitude',
    'beginning',
  ];
  static const List<String> timesOfDay = <String>[
    'morning',
    'midday',
    'evening',
    'night',
  ];
  static const List<String> prayerTypes = <String>[
    'short',
    'rosary',
    'novena',
    'beginner',
  ];

  /// Moments offered on "When will you pray?".
  static const List<String> prayWhens = <String>[
    'breakfast',
    'lunch',
    'bed',
    'custom',
  ];

  static const Map<String, TimeOfDay> prayWhenTimes = <String, TimeOfDay>{
    'breakfast': TimeOfDay(hour: 8, minute: 0),
    'lunch': TimeOfDay(hour: 12, minute: 30),
    'bed': TimeOfDay(hour: 21, minute: 0),
  };

  static String? _read(String key, List<String> allowed) {
    final String? v = AppStorage.getStr(key);
    return v != null && allowed.contains(v) ? v : null;
  }

  static String? get heart => _read(heartKey, hearts);
  static String? get timeOfDay => _read(timeOfDayKey, timesOfDay);
  static String? get prayerType => _read(prayerTypeKey, prayerTypes);
  static String? get prayWhen => _read(prayWhenKey, prayWhens);

  static void setHeart(String v) => AppStorage.setStr(heartKey, v);
  static void setTimeOfDay(String v) => AppStorage.setStr(timeOfDayKey, v);
  static void setPrayerType(String v) => AppStorage.setStr(prayerTypeKey, v);
  static void setPrayWhen(String v) => AppStorage.setStr(prayWhenKey, v);

  /// True once the 30-second first prayer has been prayed.
  static bool get firstPrayerDone => AppStorage.getFlag(firstPrayerKey);
  static void setFirstPrayerDone() => AppStorage.setFlag(firstPrayerKey, true);

  /// The moment suggested first, from the preferred time of day.
  static String? suggestedWhen(String? timeOfDay) => switch (timeOfDay) {
    'morning' => 'breakfast',
    'midday' => 'lunch',
    'evening' || 'night' => 'bed',
    _ => null,
  };
}
