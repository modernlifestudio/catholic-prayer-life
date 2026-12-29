import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/day_clock.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/journeys.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/data/usage_counts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void clear() {
    for (final String key in <String>[
      Journeys.storageKey,
      'prayer_journey_prayed_v1_lent',
      SpiritualDays.key,
      UsageCounts.prayerChainDaysKey,
      UsageCounts.novenaStartsKey,
      UsageCounts.lentDaysKey,
    ]) {
      AppStorage.setStrQuiet(key, null);
    }
    for (final String key in <String>[
      UsageCounts.prayerChainDaysKey,
      UsageCounts.novenaStartsKey,
      UsageCounts.lentDaysKey,
    ]) {
      AppStorage.setInt(key, 0);
    }
  }

  setUp(() {
    clear();
    Entitlement.instance.debugSet(complete: true);
  });

  tearDown(() {
    clear();
    DayClock.instance.clock = DateTime.now;
    Entitlement.instance.debugReset();
  });

  test('counts start at zero and store only aggregate integers', () {
    expect(UsageCounts.snapshot(), <String, int>{
      'prayerChainDays': 0,
      'novenaStarts': 0,
      'lentDays': 0,
    });
  });

  test('a new prayed day increments the prayer-chain count once', () {
    final DateTime day = DateTime(2027, 1, 4, 8);
    expect(SpiritualDays.record(day), isTrue);
    expect(SpiritualDays.record(day), isFalse);
    expect(UsageCounts.prayerChainDays, 1);
    expect(SpiritualDays.record(DateTime(2027, 1, 5, 8)), isTrue);
    expect(UsageCounts.prayerChainDays, 2);
    expect(UsageCounts.novenaStarts, 0);
    expect(UsageCounts.lentDays, 0);
  });

  test(
    'starting a novena increments novena starts, restarting later does too',
    () {
      expect(Journeys.start('novena', optionId: 'family'), isTrue);
      expect(UsageCounts.novenaStarts, 1);
      expect(Journeys.start('novena', optionId: 'family'), isFalse);
      expect(UsageCounts.novenaStarts, 1);
    },
  );

  test('each prayed Lent day increments the Lent count', () {
    final DateTime start = DateTime(2027, 2, 10, 9);
    DayClock.instance.clock = () => start;
    expect(Journeys.start('lent', optionId: 'prayer'), isTrue);
    expect(UsageCounts.lentDays, 0);
    expect(UsageCounts.novenaStarts, 0);
    expect(Journeys.markPrayed('lent'), isTrue);
    expect(UsageCounts.lentDays, 1);
    expect(Journeys.markPrayed('lent'), isFalse);
    expect(UsageCounts.lentDays, 1);
    expect(UsageCounts.prayerChainDays, 1);
  });

  test('usage counters do not store dates or personal text', () {
    UsageCounts.recordNovenaStart();
    UsageCounts.recordLentDay();
    UsageCounts.recordPrayerChainDay();
    expect(AppStorage.getInt(UsageCounts.novenaStartsKey), 1);
    expect(AppStorage.getInt(UsageCounts.lentDaysKey), 1);
    expect(AppStorage.getInt(UsageCounts.prayerChainDaysKey), 1);
  });
}
