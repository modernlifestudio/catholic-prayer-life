import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:catholic_prayer/core/day_clock.dart';
import 'package:catholic_prayer/core/day_math.dart';
import 'package:catholic_prayer/data/advent_christmas.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/watch_sync.dart';
import 'package:catholic_prayer/main.dart';
import 'package:catholic_prayer/models/prayer.dart';

void main() {
  setUpAll(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    PrayerRepository.install(
      BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync()),
    );
  });
  tearDownAll(() {
    PrayerRepository.resetInstalled();
    DayClock.instance.clock = DateTime.now;
  });

  group('prayer of the day is chosen by the local date', () {
    test('same all day, different the next day, for a year', () {
      DateTime day = DateTime(2026, 1, 1);
      int changes = 0;
      for (int i = 0; i < 366; i++) {
        final DateTime next = DayMath.addDays(day, 1);
        final Prayer? morning = PrayerRepository.prayerForDay(day);
        final Prayer? late = PrayerRepository.prayerForDay(
          DateTime(day.year, day.month, day.day, 23, 59, 59),
        );
        expect(morning, isNotNull);
        expect(identical(morning, late), isTrue, reason: '$day');
        if (!identical(morning, PrayerRepository.prayerForDay(next))) changes++;
        day = next;
      }
      // Advent Sundays may repeat a book prayer a week apart, never on
      // consecutive days.
      expect(changes, 366);
    });

    test('a UTC time and a local time on the same calendar date agree', () {
      expect(
        identical(
          PrayerRepository.prayerForDay(DateTime(2026, 7, 3, 0, 5)),
          PrayerRepository.prayerForDay(DateTime.utc(2026, 7, 3, 23, 5)),
        ),
        isTrue,
      );
    });

    test('Advent Sundays and Christmas use the seasonal prayers', () {
      expect(AdventChristmas.firstSundayOfAdvent(2026), DateTime(2026, 11, 29));
      expect(AdventChristmas.firstSundayOfAdvent(2027), DateTime(2027, 11, 28));
      expect(AdventChristmas.firstSundayOfAdvent(2028), DateTime(2028, 12, 3));
      expect(AdventChristmas.firstSundayOfAdvent(2025), DateTime(2025, 11, 30));
      final Prayer? sunday = PrayerRepository.prayerForDay(DateTime(2026, 11, 29, 8));
      expect(sunday?.bookId, AdventChristmas.adventBookIds.first);
      final Prayer? christmas = PrayerRepository.prayerForDay(DateTime(2026, 12, 25));
      expect(christmas?.bookId, AdventChristmas.christmasBookIds.first);
    });
  });

  group('calendar-day arithmetic ignores clock changes', () {
    test('DayMath', () {
      expect(DayMath.addDays(DateTime(2026, 10, 25), 1), DateTime(2026, 10, 26));
      expect(DayMath.addDays(DateTime(2026, 3, 28, 22), 2), DateTime(2026, 3, 30));
      expect(DayMath.daysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 30, 0, 1)), 2);
      expect(DayMath.daysBetween(DateTime(2026, 10, 24, 23), DateTime(2026, 10, 26)), 2);
      expect(DayMath.daysBetween(DateTime(2026, 12, 31), DateTime(2027, 1, 1)), 1);
    });

    test('daily reminders keep their wall-clock time across a clock change', () {
      tzdata.initializeTimeZones();
      final tz.Location london = tz.getLocation('Europe/London');
      final tz.TZDateTime first = tz.TZDateTime(london, 2026, 10, 20, 7);
      for (int d = 0; d < 30; d++) {
        final tz.TZDateTime t = NotificationService.nextDay(first, d);
        expect(t.hour, 7, reason: '$t');
        expect(t.day, DateTime(2026, 10, 20 + d).day);
      }
      final tz.Location sydney = tz.getLocation('Australia/Sydney');
      final tz.TZDateTime s = NotificationService.nextDay(
        tz.TZDateTime(sydney, 2026, 10, 3, 21),
        1,
      );
      expect((s.day, s.hour), (4, 21));
    });

    test('the watch gets fourteen distinct consecutive dates (1.2.6)', () {
      final Map<String, Object?> p = WatchSync.payload(
        now: DateTime(2026, 10, 22, 12),
        intentions: const [],
        complete: false,
      );
      final List<String> dates = <String>[
        for (final Object? d in p['prayers']! as List<Object?>)
          (d! as Map<String, Object?>)['date']! as String,
      ];
      expect(dates, <String>[
        '2026-10-22', '2026-10-23', '2026-10-24', '2026-10-25',
        '2026-10-26', '2026-10-27', '2026-10-28', '2026-10-29',
        '2026-10-30', '2026-10-31', '2026-11-01', '2026-11-02',
        '2026-11-03', '2026-11-04',
      ]);
    });
  });

  group('DayClock', () {
    test('fires only when the date changes; timer aims just past midnight', () {
      DateTime fake = DateTime(2026, 6, 10, 23, 59, 30);
      final DayClock clock = DayClock(now: () => fake);
      int fired = 0;
      clock.date.addListener(() => fired++);
      expect(clock.check(), isFalse);
      expect(clock.untilNextMidnight(), const Duration(seconds: 31));
      fake = DateTime(2026, 6, 10, 23, 59, 59);
      expect(clock.check(), isFalse);
      fake = DateTime(2026, 6, 11, 0, 0, 1);
      expect(clock.check(), isTrue);
      expect(fired, 1);
      expect(clock.date.value, DateTime(2026, 6, 11));
      clock.stop();
    });
  });

  group('Today moves on at midnight', () {
    String titleFor(DateTime d) =>
        PrayerL10n.title(PrayerRepository.prayerForDay(d)!);

    testWidgets('while the app stays open (midnight timer)', (
      WidgetTester tester,
    ) async {
      final DateTime start = DateTime(2026, 6, 10, 23, 59, 50);
      final DateTime t0 = tester.binding.clock.now();
      DayClock.instance.clock =
          () => start.add(tester.binding.clock.now().difference(t0));
      await tester.pumpWidget(const CatholicPrayerApp());
      await tester.pump();
      final String day1 = titleFor(DateTime(2026, 6, 10));
      final String day2 = titleFor(DateTime(2026, 6, 11));
      expect(day1, isNot(day2));
      expect(find.text(day1), findsWidgets);
      await tester.pump(const Duration(seconds: 15));
      await tester.pump();
      await tester.pump();
      expect(find.text(day2), findsWidgets);
      expect(find.text(day1), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('when it comes back from the background on a later day', (
      WidgetTester tester,
    ) async {
      DateTime fake = DateTime(2026, 6, 20, 21);
      DayClock.instance.clock = () => fake;
      await tester.pumpWidget(const CatholicPrayerApp());
      await tester.pump();
      final String before = titleFor(DateTime(2026, 6, 20));
      final String after = titleFor(DateTime(2026, 6, 22));
      expect(find.text(before), findsWidgets);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      fake = DateTime(2026, 6, 22, 7, 30);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();
      expect(find.text(after), findsWidgets);
      expect(find.text(before), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
