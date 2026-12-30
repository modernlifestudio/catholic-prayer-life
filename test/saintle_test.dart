import 'dart:io';

import 'package:catholic_prayer/saintle/saintle_game.dart';
import 'package:catholic_prayer/saintle/saintle_play.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final SaintleDaily daily = SaintleDaily.decode(
    File('assets/data/saintle.json').readAsStringSync(),
  );
  final DateTime day = DateTime.utc(2027, 1, 2, 12);

  String wrong(SaintleGame g, [int n = 0]) => daily.saints
      .where((SaintleSaint s) => s.id != g.answer.id)
      .elementAt(n)
      .id;

  test('data contains at least 100 distinct saints with all clues', () {
    expect(daily.saints.length, greaterThanOrEqualTo(100));
    expect(
      daily.saints.map((SaintleSaint s) => s.name).toSet().length,
      daily.saints.length,
    );
    for (final SaintleSaint s in daily.saints) {
      expect(s.century, inInclusiveRange(1, 21));
      expect(s.feastMonth, inInclusiveRange(1, 12));
      expect(s.region, isNotEmpty);
      expect(s.patronage, isNotEmpty);
      expect(s.fact, isNotEmpty);
      expect(s.source, startsWith('https://'));
    }
  });

  group('daily selection', () {
    test('same UTC day gives the same saint in every time zone', () {
      final DateTime a = DateTime.parse('2027-01-02T00:00:00Z');
      final DateTime b = DateTime.parse('2027-01-02T23:59:59Z');
      final DateTime c = DateTime.parse('2027-01-03T08:59:59+09:00');
      final DateTime d = DateTime.parse('2027-01-01T16:00:00-08:00');
      final String id = daily.saintFor(a).id;
      expect(daily.saintFor(b).id, id);
      expect(daily.saintFor(c).id, id);
      expect(daily.saintFor(d).id, id);
      expect(
        daily.saintFor(DateTime.parse('2027-01-03T00:00:00Z')).id,
        isNot(id),
      );
    });

    test('selection is stable and independent of input order', () {
      final SaintleDaily reversed = SaintleDaily(
        daily.saints.reversed.toList(),
      );
      for (int i = -3; i < 20; i++) {
        final DateTime t = SaintleDaily.epoch.add(Duration(days: i));
        expect(reversed.saintFor(t).id, daily.saintFor(t).id);
      }
      expect(SaintleDaily.seedFor(''), 2166136261);
      expect(
        SaintleDaily.seedFor('saintle-v1:0'),
        SaintleDaily.seedFor('saintle-v1:0'),
      );
      expect(SaintleDaily.number(SaintleDaily.epoch), 1);
      expect(SaintleDaily.number(day), 5);
    });

    test('every cycle uses each saint once and cycles are reshuffled', () {
      final int n = daily.saints.length;
      final List<String> ids = <String>[
        for (int i = 0; i < n * 3; i++)
          daily.saintFor(SaintleDaily.epoch.add(Duration(days: i))).id,
      ];
      for (int c = 0; c < 3; c++) {
        expect(ids.sublist(c * n, (c + 1) * n).toSet().length, n);
      }
      for (int i = 1; i < ids.length; i++) {
        expect(ids[i], isNot(ids[i - 1]));
      }
      expect(ids.sublist(0, n), isNot(ids.sublist(n, 2 * n)));
      expect(
        daily.saintFor(SaintleDaily.epoch.subtract(const Duration(days: 1))).id,
        isNot(ids.first),
      );
    });

    test('next puzzle starts at UTC midnight, including leap day', () {
      expect(
        SaintleDaily.nextReset(DateTime.utc(2028, 2, 28, 23)),
        DateTime.utc(2028, 2, 29),
      );
    });

    test('search ignores case, accents and titles and finds local names', () {
      expect(
        daily.search('SAINT therese').map((SaintleSaint s) => s.name),
        contains('St Thérèse of Lisieux'),
      );
      expect(
        daily.search('Francesco').map((SaintleSaint s) => s.name),
        contains('St Francis of Assisi'),
      );
      expect(daily.search('').length, daily.saints.length);
      expect(daily.search('zzzzzz'), isEmpty);
      expect(
        SaintleDaily.normalize('àáâãäą č ď é ě ī ł ñ ö œ ř š ť ú ů ý ž'),
        'aaaaaa c d e e i l n o oe r s t u u y z',
      );
      for (final String ch
          in 'àáâãäåāăąçćčďèéêëēėęěìíîïīłñńňòóôõöøōœřśšşťùúûüūůýÿžźż'.split(
            '',
          )) {
        expect(
          SaintleDaily.normalize(ch),
          matches(RegExp(r'^[a-z]+$')),
          reason: ch,
        );
      }
    });
  });

  group('clues and scoring', () {
    test('clues appear one at a time in the required order', () {
      final SaintleGame g = daily.gameFor(day);
      expect(g.revealed, <SaintleClueKind>[SaintleClueKind.century]);
      expect(g.guess(wrong(g)), SaintleMove.wrong);
      while (g.canReveal) {
        final int before = g.revealedCount;
        expect(g.revealNext(), SaintleMove.revealed);
        expect(g.revealedCount, before + 1);
      }
      expect(g.revealed, <SaintleClueKind>[
        SaintleClueKind.century,
        SaintleClueKind.region,
        SaintleClueKind.patronage,
        SaintleClueKind.symbol,
        SaintleClueKind.feastMonth,
        SaintleClueKind.fact,
      ]);
      expect(g.revealNext(), SaintleMove.ignored);
      expect(g.status, SaintleStatus.playing);
    });

    test('fewer clues give a higher score', () {
      int previous = 1000;
      for (int clues = 1; clues <= 6; clues++) {
        final SaintleGame g = daily.gameFor(day);
        expect(g.score, 0);
        for (int i = 1; i < clues; i++) {
          g.revealNext();
        }
        expect(g.guess(g.answer.id), SaintleMove.correct);
        expect(g.status, SaintleStatus.won);
        expect(g.score, (7 - clues) * 100);
        expect(g.score, lessThan(previous));
        previous = g.score;
        expect(g.guess(wrong(g)), SaintleMove.ignored);
      }
    });

    test('six wrong guesses lose; duplicate guesses do not count', () {
      final SaintleGame g = daily.gameFor(day);
      g.guess(wrong(g));
      expect(g.guess(wrong(g)), SaintleMove.ignored);
      expect(g.revealedCount, 2);
      for (int i = 1; i < 6; i++) {
        g.guess(wrong(g, i));
      }
      expect(g.status, SaintleStatus.lost);
      expect(g.score, 0);
      expect(g.revealedCount, 6);
      expect(g.guess(g.answer.id), SaintleMove.ignored);
    });

    test('saved progress restores and mismatched saves are discarded', () {
      final SaintleGame g = daily.gameFor(day);
      g.guess(wrong(g));
      g.revealNext();
      final SaintleGame restored = SaintleGame.restore(
        g.toJson(),
        daily.gameFor(day),
      );
      expect(restored.revealedCount, 3);
      expect(restored.alreadyGuessed(wrong(g)), isTrue);
      final SaintleGame other = daily.gameFor(day.add(const Duration(days: 1)));
      expect(SaintleGame.restore(g.toJson(), other).turns, isEmpty);
    });
  });

  group('sharing', () {
    test('winning share shows the result without naming the saint', () {
      final SaintleGame g = daily.gameFor(day);
      expect(g.shareText, throwsStateError);
      g.guess(wrong(g));
      g.revealNext();
      g.guess(g.answer.id);
      expect(
        g.shareText(),
        'Saintle · 2 Jan 3/6\n🟥🟨🟩⬜⬜⬜\nhttps://apps.apple.com/app/id6820480958',
      );
      expect(g.shareText(), isNot(contains(g.answer.name)));
    });

    test('losing share uses X/6', () {
      final SaintleGame g = daily.gameFor(day);
      for (int i = 0; i < 6; i++) {
        g.guess(wrong(g, i));
      }
      expect(
        g.shareText(),
        'Saintle · 2 Jan X/6\n🟥🟥🟥🟥🟥🟥\nhttps://apps.apple.com/app/id6820480958',
      );
    });
  });

  group('streaks', () {
    test('consecutive UTC days build a streak and duplicates count once', () {
      final SaintleStreak s = SaintleStreak();
      expect(s.current(day), 0);
      s.record('2026-12-31');
      s.record('2027-01-01');
      s.record('2027-01-01');
      expect(s.current(day), 2);
      expect(s.played(day), isFalse);
      s.record('2027-01-02');
      expect(s.current(day), 3);
      expect(s.played(day), isTrue);
    });

    test('a missed day resets the current streak but keeps history', () {
      final SaintleStreak s = SaintleStreak();
      s.record('2026-12-30');
      s.record('2026-12-31');
      expect(s.current(day), 0);
      expect(s.returning(day), isTrue);
      s.record('2027-01-02');
      expect(s.current(day), 1);
      expect(s.returning(day), isFalse);
      expect(s.total, 3);
      final SaintleStreak restored = SaintleStreak.restore(<Object>[
        ...s.toJson(),
        'bad',
        4,
        '2027-02-31',
      ]);
      expect(restored.toJson(), s.toJson());
    });
  });
}
