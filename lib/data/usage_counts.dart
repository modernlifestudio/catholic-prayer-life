import 'app_storage.dart';

/// Anonymous on-device totals for 1.3.0.
///
/// Only three integers are kept: prayer-chain days, novena starts and Lent
/// days prayed. No dates, names, intentions or identifiers are stored, and
/// nothing is sent anywhere.
class UsageCounts {
  const UsageCounts._();

  static const String prayerChainDaysKey = 'usage_prayer_chain_days_v1';
  static const String novenaStartsKey = 'usage_novena_starts_v1';
  static const String lentDaysKey = 'usage_lent_days_v1';

  static int get prayerChainDays => AppStorage.getInt(prayerChainDaysKey);

  static int get novenaStarts => AppStorage.getInt(novenaStartsKey);

  static int get lentDays => AppStorage.getInt(lentDaysKey);

  static void recordPrayerChainDay() => _bump(prayerChainDaysKey);

  static void recordNovenaStart() => _bump(novenaStartsKey);

  static void recordLentDay() => _bump(lentDaysKey);

  static Map<String, int> snapshot() => <String, int>{
    'prayerChainDays': prayerChainDays,
    'novenaStarts': novenaStarts,
    'lentDays': lentDays,
  };

  static void _bump(String key) {
    AppStorage.setInt(key, AppStorage.getInt(key) + 1);
  }
}
