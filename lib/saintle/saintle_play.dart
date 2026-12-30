import '../core/strings_171.dart';
import 'saintle_game.dart';

class SaintleGame {
  SaintleGame({required this.day, required this.answer});

  static const int maxClues = 6;
  static const String appStoreUrl = 'https://apps.apple.com/app/id6820480958';

  final String day;
  final SaintleSaint answer;
  final List<SaintleTurn> _turns = <SaintleTurn>[];
  SaintleStatus status = SaintleStatus.playing;

  List<SaintleTurn> get turns => List<SaintleTurn>.unmodifiable(_turns);
  bool get finished => status != SaintleStatus.playing;

  int get revealedCount {
    if (status == SaintleStatus.won) return _turns.length;
    if (status == SaintleStatus.lost) return maxClues;
    return (_turns.length + 1).clamp(1, maxClues);
  }

  List<SaintleClueKind> get revealed =>
      SaintleClueKind.values.take(revealedCount).toList(growable: false);

  int get score => status == SaintleStatus.won ? scoreFor(revealedCount) : 0;

  static int scoreFor(int clues) {
    if (clues < 1 || clues > maxClues) {
      throw RangeError.range(clues, 1, maxClues);
    }
    return (maxClues + 1 - clues) * 100;
  }

  bool alreadyGuessed(String id) =>
      _turns.any((SaintleTurn t) => t.guessId == id);

  SaintleMove guess(String id) {
    if (finished || alreadyGuessed(id)) return SaintleMove.ignored;
    _turns.add(SaintleTurn(guessId: id));
    if (id == answer.id) {
      status = SaintleStatus.won;
      return SaintleMove.correct;
    }
    if (_turns.length >= maxClues) status = SaintleStatus.lost;
    return SaintleMove.wrong;
  }

  bool get canReveal => !finished && revealedCount < maxClues;

  SaintleMove revealNext() {
    if (!canReveal) return SaintleMove.ignored;
    _turns.add(const SaintleTurn());
    return SaintleMove.revealed;
  }

  String get grid {
    if (!finished) return '';
    return <String>[
      for (int i = 0; i < maxClues; i++)
        if (i >= _turns.length)
          '⬜'
        else if (status == SaintleStatus.won && i == _turns.length - 1)
          '🟩'
        else if (_turns[i].skipped)
          '🟨'
        else
          '🟥',
    ].join();
  }

  String shareText() {
    if (!finished) {
      throw StateError('Only a finished puzzle can be shared');
    }
    final String result = status == SaintleStatus.won
        ? '$revealedCount/$maxClues'
        : 'X/$maxClues';
    final String date = S171.shortDate(SaintleDaily.parseDay(day));
    return 'Saintle · $date $result\n$grid\n$appStoreUrl';
  }

  Map<String, Object> toJson() => <String, Object>{
    'day': day,
    'answer': answer.id,
    'turns': <String>[for (final SaintleTurn t in _turns) t.guessId ?? ''],
  };

  static SaintleGame restore(Object? raw, SaintleGame fresh) {
    if (raw is! Map ||
        raw['day'] != fresh.day ||
        raw['answer'] != fresh.answer.id) {
      return fresh;
    }
    final Object? turns = raw['turns'];
    if (turns is! List || turns.length > maxClues) return fresh;
    final SaintleGame g = SaintleGame(day: fresh.day, answer: fresh.answer);
    for (final Object? t in turns) {
      if (t is! String) return fresh;
      final SaintleMove m = t.isEmpty ? g.revealNext() : g.guess(t);
      if (m == SaintleMove.ignored) return fresh;
    }
    return g;
  }
}

class SaintleStreak {
  SaintleStreak();

  factory SaintleStreak.restore(Object? raw) {
    final SaintleStreak s = SaintleStreak();
    if (raw is List) {
      for (final Object? d in raw) {
        if (d is String && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(d)) {
          final DateTime? parsed = DateTime.tryParse('${d}T00:00:00Z');
          if (parsed != null && SaintleDaily.dayKey(parsed) == d) {
            s.record(d);
          }
        }
      }
    }
    return s;
  }

  final Set<String> _days = <String>{};

  void record(String day) => _days.add(day);

  bool played(DateTime instant) => _days.contains(SaintleDaily.dayKey(instant));

  int _lengthEnding(DateTime day) {
    int count = 0;
    DateTime d = day;
    while (_days.contains(SaintleDaily.dayKey(d))) {
      count++;
      d = d.subtract(const Duration(days: 1));
    }
    return count;
  }

  int current(DateTime now) {
    final DateTime today = SaintleDaily.utcDay(now);
    if (played(today)) return _lengthEnding(today);
    return _lengthEnding(today.subtract(const Duration(days: 1)));
  }

  bool returning(DateTime now) => _days.isNotEmpty && current(now) == 0;

  int get total => _days.length;

  List<String> toJson() => _days.toList()..sort();
}
