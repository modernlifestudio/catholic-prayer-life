import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/intention.dart';
import '../models/saved_prayer.dart';
import 'synced_preferences.dart';

/// Small on-device store for what the user chooses. Until [init] has run
/// (as in widget tests) reads return defaults and writes are ignored.
class AppStorage {
  const AppStorage._();

  static SharedPreferences? _prefs;

  static const String _savedKey = 'saved_prayers';
  static const String _intentionsKey = 'intentions';
  static const String _dailyOnKey = 'daily_on';
  static const String _reminderHourKey = 'reminder_hour';
  static const String _reminderMinuteKey = 'reminder_minute';
  static const String _appearanceKey = 'appearance';
  static const String _uiLanguageKey = 'ui_language';
  static const String _speechFactorKey = 'speech_factor';
  static const String _voiceIdKey = 'voice_id';
  static const String _reviewCompletedKey = 'review_completed';
  static const String _reviewDaysKey = 'review_days';
  static const String _reviewAskedKey = 'review_asked_ms';
  static const String _onboardSeenKey = 'onboard_seen';
  static const String _sanctuaryKey = 'sanctuary_on';
  static const String _sanctuaryTipKey = 'sanctuary_tip_seen';
  static const String _lastOpenKey = 'last_open_ms';
  static const String _ribbonIndexKey = 'ribbon_index';

  /// False until [init] has run (widget tests).
  static bool get isReady => _prefs != null;

  // 1.2.0: small key/value helpers. Values are mirrored in memory so the
  // features also work (and can be tested) before [init] has run.
  static final Map<String, Object?> _mem = <String, Object?>{};

  @visibleForTesting
  static void debugClearMemory() => _mem.clear();

  static String? getStr(String key) =>
      _prefs?.getString(key) ?? _mem[key] as String?;

  static void setStr(String key, String? value) {
    setStrQuiet(key, value);
    if (!SyncedPreferences.owns(key)) _notify(key);
  }

  /// 1.2.1: told about every write of user content (iCloud sync listens).
  static void Function(String key)? onWrite;

  static void _notify(String key) => onWrite?.call(key);

  static bool _applyingCloud = false;

  /// Applies merged values without starting another sync.
  static void applyingCloud(void Function() apply) {
    final bool before = _applyingCloud;
    _applyingCloud = true;
    try {
      apply();
    } finally {
      _applyingCloud = before;
    }
  }

  static Object? typedValue(String key) => _prefs?.get(key) ?? _mem[key];

  static void _preferenceChanged(String key) {
    if (!_applyingCloud && SyncedPreferences.owns(key)) _notify(key);
  }

  static void writeTypedQuiet(String key, Object? value) {
    _mem[key] = value;
    if (value == null) {
      _prefs?.remove(key);
    } else if (value is bool) {
      _prefs?.setBool(key, value);
    } else if (value is int) {
      _prefs?.setInt(key, value);
    } else if (value is double) {
      _prefs?.setDouble(key, value);
    } else if (value is String) {
      _prefs?.setString(key, value);
    }
  }

  /// Writes without telling [onWrite] (used when applying an iCloud merge).
  static void setStrQuiet(String key, String? value) {
    _mem[key] = value;
    if (value == null) {
      _prefs?.remove(key);
    } else {
      _prefs?.setString(key, value);
    }
    _preferenceChanged(key);
  }

  /// Keys currently holding a string value that start with [prefix].
  static Set<String> keysWithPrefix(String prefix) {
    final Set<String> out = <String>{};
    final SharedPreferences? prefs = _prefs;
    if (prefs != null) {
      for (final String k in prefs.getKeys()) {
        if (k.startsWith(prefix) && prefs.get(k) is String) out.add(k);
      }
    }
    _mem.forEach((String k, Object? v) {
      if (k.startsWith(prefix) && v is String) out.add(k);
      if (k.startsWith(prefix) && v == null) out.remove(k);
    });
    return out;
  }

  static const String savedKey = _savedKey;
  static const String intentionsKey = _intentionsKey;

  static bool getFlag(String key, {bool fallback = false}) =>
      _prefs?.getBool(key) ?? _mem[key] as bool? ?? fallback;

  static void setFlag(String key, bool value) {
    _mem[key] = value;
    _prefs?.setBool(key, value);
    _preferenceChanged(key);
  }

  static int getInt(String key, {int fallback = 0}) =>
      _prefs?.getInt(key) ?? _mem[key] as int? ?? fallback;

  static void setInt(String key, int value) {
    _mem[key] = value;
    _prefs?.setInt(key, value);
    _preferenceChanged(key);
  }

  static DateTime? _ms(Object? v) =>
      v is int ? DateTime.fromMillisecondsSinceEpoch(v) : null;

  static bool get onboardSeen => _prefs?.getBool(_onboardSeenKey) ?? false;
  static void setOnboardSeen() => _prefs?.setBool(_onboardSeenKey, true);

  static bool get sanctuaryOn => _prefs?.getBool(_sanctuaryKey) ?? false;
  static void setSanctuaryOn(bool on) { _prefs?.setBool(_sanctuaryKey, on); _preferenceChanged(_sanctuaryKey); }

  static bool get sanctuaryTipSeen =>
      _prefs?.getBool(_sanctuaryTipKey) ?? false;
  static void setSanctuaryTipSeen() => _prefs?.setBool(_sanctuaryTipKey, true);

  static DateTime? get lastOpen => _ms(_prefs?.getInt(_lastOpenKey));
  static void setLastOpen(DateTime when) =>
      _prefs?.setInt(_lastOpenKey, when.millisecondsSinceEpoch);

  static int get ribbonIndex => _prefs?.getInt(_ribbonIndexKey) ?? 0;
  static void setRibbonIndex(int i) => _prefs?.setInt(_ribbonIndexKey, i);

  static Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      _prefs = null;
    }
  }

  static List<SavedPrayer> loadSaved() {
    final String? raw = _prefs?.getString(_savedKey);
    if (raw == null) return const <SavedPrayer>[];
    try {
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      return <SavedPrayer>[
        for (final dynamic item in list)
          SavedPrayer(
            category: (item as Map<String, dynamic>)['category'] as String,
            title: item['title'] as String,
            source: item['source'] as String,
            origin: item['origin'] as String?,
            bookId: item['bookId'] as String?,
          ),
      ];
    } catch (_) {
      return const <SavedPrayer>[];
    }
  }

  static void saveSaved(List<SavedPrayer> prayers) {
    _prefs?.setString(
      _savedKey,
      jsonEncode(<Map<String, String>>[
        for (final SavedPrayer p in prayers) p.toJson(),
      ]),
    );
    _notify(_savedKey);
  }

  /// The stored JSON of [key] straight from the device store.
  static String? rawPref(String key) => _prefs?.getString(key);

  static List<Intention> loadIntentions() {
    final String? raw = _prefs?.getString(_intentionsKey);
    if (raw == null) return const <Intention>[];
    try {
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      return <Intention>[
        for (final dynamic item in list)
          Intention(
            name: (item as Map<String, dynamic>)['name'] as String,
            litCount: item['lit'] as int,
            lastLitAt: item['at'] == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(item['at'] as int),
            date: _ms(item['date']),
            answeredAt: _ms(item['answered']),
            addedAt: _ms(item['added']),
          ),
      ];
    } catch (_) {
      return const <Intention>[];
    }
  }

  static void saveIntentions(List<Intention> items) {
    _prefs?.setString(
      _intentionsKey,
      jsonEncode(<Map<String, Object?>>[
        for (final Intention i in items)
          <String, Object?>{
            'name': i.name,
            'lit': i.litCount,
            'at': i.lastLitAt?.millisecondsSinceEpoch,
            'date': i.date?.millisecondsSinceEpoch,
            'answered': i.answeredAt?.millisecondsSinceEpoch,
            'added': i.addedAt?.millisecondsSinceEpoch,
          },
      ]),
    );
    _notify(_intentionsKey);
  }

  /// Null until the user has flipped the switch at least once.
  /// Mirrored in memory (1.2.3) so the Reminders page works before [init].
  static bool? get dailyOn =>
      _prefs?.getBool(_dailyOnKey) ?? _mem[_dailyOnKey] as bool?;

  static void setDailyOn(bool on) {
    _mem[_dailyOnKey] = on;
    _prefs?.setBool(_dailyOnKey, on);
    _preferenceChanged(_dailyOnKey);
  }

  static TimeOfDay? get reminderTime {
    final int? hour =
        _prefs?.getInt(_reminderHourKey) ?? _mem[_reminderHourKey] as int?;
    final int? minute =
        _prefs?.getInt(_reminderMinuteKey) ?? _mem[_reminderMinuteKey] as int?;
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  static void setReminderTime(TimeOfDay time) {
    _mem[_reminderHourKey] = time.hour;
    _mem[_reminderMinuteKey] = time.minute;
    _prefs?.setInt(_reminderHourKey, time.hour);
    _prefs?.setInt(_reminderMinuteKey, time.minute);
    _preferenceChanged(_reminderMinuteKey);
  }

  /// system, light, or dark. New key. Does not replace reminder or saved data.
  static String get appearance => _prefs?.getString(_appearanceKey) ?? 'system';

  static void setAppearance(String mode) {
    _prefs?.setString(_appearanceKey, mode);
    _preferenceChanged(_appearanceKey);
  }

  /// Null follows the device. Prayer wording is not translated with this.
  static String? get uiLanguage => _prefs?.getString(_uiLanguageKey);

  static void setUiLanguage(String? code) {
    _mem[_uiLanguageKey] = null;
    if (code == null || code.isEmpty) {
      _prefs?.remove(_uiLanguageKey);
    } else {
      _prefs?.setString(_uiLanguageKey, code);
    }
    _preferenceChanged(_uiLanguageKey);
  }

  /// Listen uses the bundled natural-voice recordings where one exists.
  static bool get naturalVoice => getFlag('natural_voice', fallback: true);

  static void setNaturalVoice(bool on) => setFlag('natural_voice', on);

  static double get speechFactor => _prefs?.getDouble(_speechFactorKey) ?? 1;

  static void setSpeechFactor(double factor) {
    _prefs?.setDouble(_speechFactorKey, factor);
    _preferenceChanged(_speechFactorKey);
  }

  static String? get voiceId => _prefs?.getString(_voiceIdKey);

  static void setVoiceId(String? id) {
    if (id == null || id.isEmpty) {
      _prefs?.remove(_voiceIdKey);
    } else {
      _prefs?.setString(_voiceIdKey, id);
    }
  }

  static int get reviewCompleted => _prefs?.getInt(_reviewCompletedKey) ?? 0;

  static void setReviewCompleted(int count) =>
      _prefs?.setInt(_reviewCompletedKey, count);

  static List<String> get reviewDays {
    final String? raw = _prefs?.getString(_reviewDaysKey);
    if (raw == null || raw.isEmpty) return const <String>[];
    return raw.split(',');
  }

  static void setReviewDays(List<String> days) =>
      _prefs?.setString(_reviewDaysKey, days.join(','));

  static DateTime? get reviewAskedAt {
    final int? ms = _prefs?.getInt(_reviewAskedKey);
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  static void setReviewAskedAt(DateTime when) =>
      _prefs?.setInt(_reviewAskedKey, when.millisecondsSinceEpoch);
}
