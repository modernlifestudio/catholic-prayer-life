import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/strings_130b.dart';
import 'package:catholic_prayer/core/strings_130.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/prayer_chain.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';

Set<DateTime> _days(List<DateTime> d) => d.toSet();

DateTime _d(int y, int m, int d) => DateTime(y, m, d);

void main() {
  PrayerChainState at(DateTime now, List<DateTime> prayed) =>
      PrayerChain.compute(now, prayed: _days(prayed));

  group('mercy-day logic', () {
    test('no prayed days: empty, not welcome back', () {
      final PrayerChainState s = at(_d(2027, 1, 10), <DateTime>[]);
      expect(s.days, 0);
      expect(s.everPrayed, isFalse);
      expect(s.welcomeBack, isFalse);
    });

    test('consecutive prayed days are counted', () {
      final PrayerChainState s = at(_d(2027, 1, 10), <DateTime>[
        for (int i = 4; i <= 10; i++) _d(2027, 1, i),
      ]);
      expect(s.days, 7);
      expect(s.mercyUsedRecently, isFalse);
    });

    test('today still open: not praying yet today does not end the chain', () {
      final PrayerChainState s = at(DateTime(2027, 1, 10, 21), <DateTime>[
        _d(2027, 1, 8),
        _d(2027, 1, 9),
      ]);
      expect(s.days, 2);
    });

    test('one missed day uses a mercy day', () {
      final PrayerChainState s = at(_d(2027, 1, 10), <DateTime>[
        _d(2027, 1, 6),
        _d(2027, 1, 7),
        _d(2027, 1, 9),
        _d(2027, 1, 10),
      ]);
      expect(s.days, 4);
      expect(s.mercyUsedRecently, isTrue);
      expect(s.mercyLeft, 1);
    });

    test('two missed days in a rolling week are both covered', () {
      final PrayerChainState s = at(_d(2027, 1, 10), <DateTime>[
        _d(2027, 1, 5),
        _d(2027, 1, 7),
        _d(2027, 1, 9),
        _d(2027, 1, 10),
      ]);
      expect(s.days, 4);
      expect(s.mercyLeft, 0);
    });

    test('three missed days inside seven days ends the chain', () {
      // Missed 4, 6 and 8 January; prayed again 9 and 10.
      final PrayerChainState s = at(_d(2027, 1, 10), <DateTime>[
        _d(2027, 1, 1),
        _d(2027, 1, 2),
        _d(2027, 1, 3),
        _d(2027, 1, 5),
        _d(2027, 1, 7),
        _d(2027, 1, 9),
        _d(2027, 1, 10),
      ]);
      expect(s.days, 2); // the chain begins again on 9 January
    });

    test('week boundary: misses seven days apart are in different weeks', () {
      // Missed 1 and 2 January (two mercy days), then missed 8 January,
      // seven days after 1 January: a new rolling week, so covered.
      final PrayerChainState s = at(_d(2027, 1, 12), <DateTime>[
        _d(2026, 12, 30),
        _d(2026, 12, 31),
        _d(2027, 1, 3),
        _d(2027, 1, 4),
        _d(2027, 1, 5),
        _d(2027, 1, 6),
        _d(2027, 1, 7),
        _d(2027, 1, 9),
        _d(2027, 1, 10),
        _d(2027, 1, 11),
        _d(2027, 1, 12),
      ]);
      expect(s.days, 11);
    });

    test('week boundary: a third miss six days after the first ends it', () {
      // Missed 1, 2 and 7 January: 7 January is six days after 1 January,
      // inside the same rolling seven days.
      final PrayerChainState s = at(_d(2027, 1, 12), <DateTime>[
        _d(2026, 12, 30),
        _d(2026, 12, 31),
        _d(2027, 1, 3),
        _d(2027, 1, 4),
        _d(2027, 1, 5),
        _d(2027, 1, 6),
        _d(2027, 1, 8),
        _d(2027, 1, 9),
        _d(2027, 1, 10),
        _d(2027, 1, 11),
        _d(2027, 1, 12),
      ]);
      expect(s.days, 5); // 8 to 12 January
    });

    test('month and year boundaries count calendar days', () {
      final PrayerChainState s = at(_d(2027, 1, 2), <DateTime>[
        _d(2026, 12, 29),
        _d(2026, 12, 30),
        _d(2027, 1, 1),
        _d(2027, 1, 2),
      ]);
      expect(s.days, 4);
      expect(s.mercyUsedRecently, isTrue); // 31 December kept it
    });

    test('longer gap: welcome back, and nothing earlier is lost', () {
      final PrayerChainState s = at(_d(2027, 1, 20), <DateTime>[
        _d(2027, 1, 1),
        _d(2027, 1, 2),
        _d(2027, 1, 3),
      ]);
      expect(s.days, 0);
      expect(s.welcomeBack, isTrue);
      // Praying again starts a fresh chain of one.
      final PrayerChainState again = at(_d(2027, 1, 20), <DateTime>[
        _d(2027, 1, 1),
        _d(2027, 1, 2),
        _d(2027, 1, 20),
      ]);
      expect(again.days, 1);
      expect(again.welcomeBack, isFalse);
    });

    test('days before the chain began are not mercy days', () {
      final PrayerChainState s = at(_d(2027, 1, 10), <DateTime>[
        _d(2027, 1, 10),
      ]);
      expect(s.days, 1);
      expect(s.mercyUsedRecently, isFalse);
      expect(s.mercyLeft, 2);
    });

    test('future days are ignored', () {
      final PrayerChainState s = at(_d(2027, 1, 10), <DateTime>[
        _d(2027, 1, 9),
        _d(2027, 1, 10),
        _d(2027, 1, 15),
      ]);
      expect(s.days, 2);
    });

    test('time zone: UTC and local inputs use their own calendar date', () {
      // A UTC instant late in the evening is still that UTC date; the app
      // passes local times, and the chain only reads year, month and day.
      final PrayerChainState utc = PrayerChain.compute(
        DateTime.utc(2027, 1, 10, 23, 30),
        prayed: _days(<DateTime>[
          DateTime.utc(2027, 1, 9, 0, 15),
          DateTime.utc(2027, 1, 10, 22),
        ]),
      );
      expect(utc.days, 2);
      final PrayerChainState local = PrayerChain.compute(
        DateTime(2027, 1, 10, 0, 5),
        prayed: _days(<DateTime>[
          DateTime(2027, 1, 8, 23, 50),
          DateTime(2027, 1, 9, 6),
        ]),
      );
      expect(local.days, 2); // today still open
    });

    test('clock changes do not shift days (spring forward, 28 March 2027)', () {
      final PrayerChainState s = at(DateTime(2027, 3, 30, 0, 30), <DateTime>[
        DateTime(2027, 3, 26, 23, 30),
        DateTime(2027, 3, 28, 3, 30),
        DateTime(2027, 3, 29, 12),
        DateTime(2027, 3, 30, 0, 10),
      ]);
      expect(s.days, 4); // 27 March was a mercy day
      expect(s.mercyUsedRecently, isTrue);
    });
  });

  group('stored prayed days and hide toggle', () {
    setUp(() async {
      AppStorage.debugClearMemory();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await AppStorage.init();
    });

    test('reads the days the Candle sanctuary stores', () {
      SpiritualDays.record(_d(2027, 1, 9));
      SpiritualDays.record(_d(2027, 1, 10));
      expect(PrayerChain.compute(_d(2027, 1, 10)).days, 2);
    });

    test('shown by default; the toggle hides and shows it', () {
      expect(PrayerChain.shown, isTrue);
      PrayerChain.setShown(false);
      expect(PrayerChain.shown, isFalse);
      PrayerChain.setShown(true);
      expect(PrayerChain.shown, isTrue);
    });
  });

  test('chain wording is kind and in every language', () {
    for (final String lang in <String>['en', 'es', 'fr', 'pt', 'it']) {
      for (final String key in strings130b['en']!.keys) {
        expect(strings130b[lang]![key], isNotNull, reason: '$lang $key');
        expect(strings130b[lang]![key], isNotEmpty, reason: '$lang $key');
      }
    }
    final String all = strings130b.values
        .expand((Map<String, String> m) => m.values)
        .join(' ')
        .toLowerCase();
    for (final String bad in <String>['lost', 'broke', 'streak', 'fail']) {
      expect(all.contains(bad), isFalse, reason: bad);
    }
    UiCopy.debugSystemCode = 'en';
    S130.debugAmerican = false;
    expect(S130b.t('chainDays', <Object>[7]), '7 days of prayer');
    S130.debugAmerican = null;
    UiCopy.debugSystemCode = null;
  });
}
