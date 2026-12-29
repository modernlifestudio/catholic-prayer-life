import 'dart:convert';
import 'saintle_play.dart';

enum SaintleClueKind { century, region, patronage, symbol, feastMonth, fact }

class SaintleSaint {
  const SaintleSaint({
    required this.id,
    required this.name,
    required this.century,
    required this.region,
    required this.patronage,
    required this.symbol,
    required this.feastMonth,
    required this.fact,
    this.source,
    this.sourceName,
    this.names = const <String, String>{},
  });

  factory SaintleSaint.fromJson(Map<String, dynamic> j) => SaintleSaint(
    id: j['id'] as String,
    name: j['name'] as String,
    century: j['century'] as int,
    region: j['region'] as String,
    patronage: j['patronage'] as String,
    symbol: j['symbol'] as String,
    feastMonth: j['feastMonth'] as int,
    fact: j['fact'] as String,
    source: j['source'] as String?,
    sourceName: j['sourceName'] as String?,
    names: Map<String, String>.from(j['names'] as Map? ?? const {}),
  );

  final String id;
  final String name;
  final int century;
  final String region;
  final String patronage;
  final String symbol;
  final int feastMonth;
  final String fact;
  final String? source;
  final String? sourceName;
  final Map<String, String> names;

  String localizedName(String language) => names[language] ?? name;
}

enum SaintleStatus { playing, won, lost }

enum SaintleMove { correct, wrong, ignored, revealed }

class SaintleTurn {
  const SaintleTurn({this.guessId});

  final String? guessId;
  bool get skipped => guessId == null;
}

class SaintleDaily {
  SaintleDaily(List<SaintleSaint> saints)
    : saints = List<SaintleSaint>.unmodifiable(
        List<SaintleSaint>.of(saints)
          ..sort((SaintleSaint a, SaintleSaint b) => a.id.compareTo(b.id)),
      ) {
    if (saints.isEmpty) {
      throw ArgumentError('Saintle needs at least one saint');
    }
    if (saints.map((SaintleSaint s) => s.id).toSet().length != saints.length) {
      throw ArgumentError('Saintle ids must be unique');
    }
    byId = <String, SaintleSaint>{
      for (final SaintleSaint s in this.saints) s.id: s,
    };
  }

  static const String asset = 'assets/data/saintle.json';

  factory SaintleDaily.decode(String raw) => SaintleDaily(<SaintleSaint>[
    for (final Object? o in jsonDecode(raw) as List<dynamic>)
      SaintleSaint.fromJson(Map<String, dynamic>.from(o as Map)),
  ]);

  static final DateTime epoch = DateTime.utc(2026, 12, 29);

  final List<SaintleSaint> saints;
  late final Map<String, SaintleSaint> byId;
  final Map<int, List<SaintleSaint>> _cycles = <int, List<SaintleSaint>>{};

  static DateTime utcDay(DateTime instant) {
    final DateTime u = instant.toUtc();
    return DateTime.utc(u.year, u.month, u.day);
  }

  static String dayKey(DateTime instant) {
    final DateTime d = utcDay(instant);
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  static int dayIndex(DateTime instant) =>
      utcDay(instant).difference(epoch).inDays;

  static int number(DateTime instant) => dayIndex(instant) + 1;

  static DateTime nextReset(DateTime instant) =>
      utcDay(instant).add(const Duration(days: 1));

  static DateTime parseDay(String key) => DateTime.parse('${key}T00:00:00Z');

  static int seedFor(String text) {
    int h = 2166136261;
    for (final int c in utf8.encode(text)) {
      h = ((h ^ c) * 16777619) & 0xffffffff;
    }
    return h == 0 ? 1 : h;
  }

  List<SaintleSaint> _shuffled(int cycle) {
    final List<SaintleSaint> out = List<SaintleSaint>.of(saints);
    int state = seedFor('saintle-v1:$cycle');
    int next() {
      state ^= (state << 13) & 0xffffffff;
      state ^= state >> 17;
      state ^= (state << 5) & 0xffffffff;
      state &= 0xffffffff;
      return state;
    }

    for (int i = out.length - 1; i > 0; i--) {
      final int j = next() % (i + 1);
      final SaintleSaint t = out[i];
      out[i] = out[j];
      out[j] = t;
    }
    return out;
  }

  List<SaintleSaint> cycleOrder(int cycle) {
    final List<SaintleSaint>? cached = _cycles[cycle];
    if (cached != null) return cached;
    final List<SaintleSaint> out = _shuffled(cycle);
    if (out.length > 2) {
      final String previousLast = _shuffled(cycle - 1).last.id;
      if (out.first.id == previousLast) {
        final SaintleSaint t = out[0];
        out[0] = out[1];
        out[1] = t;
      }
    }
    if (_cycles.length > 4) _cycles.clear();
    return _cycles[cycle] = List<SaintleSaint>.unmodifiable(out);
  }

  SaintleSaint saintFor(DateTime instant) {
    final int day = dayIndex(instant);
    final int n = saints.length;
    final int position = day % n;
    final int cycle = (day - position) ~/ n;
    return cycleOrder(cycle)[position];
  }

  SaintleGame gameFor(DateTime instant) =>
      SaintleGame(day: dayKey(instant), answer: saintFor(instant));

  static String normalize(String s) {
    const String from =
        'àáâãäåāăąçćčďèéêëēėęěìíîïīłñńňòóôõöøōœřśšşťùúûüūůýÿžźż';
    const List<String> to = <String>[
      'a',
      'a',
      'a',
      'a',
      'a',
      'a',
      'a',
      'a',
      'a',
      'c',
      'c',
      'c',
      'd',
      'e',
      'e',
      'e',
      'e',
      'e',
      'e',
      'e',
      'e',
      'i',
      'i',
      'i',
      'i',
      'i',
      'l',
      'n',
      'n',
      'n',
      'o',
      'o',
      'o',
      'o',
      'o',
      'o',
      'o',
      'oe',
      'r',
      's',
      's',
      's',
      't',
      'u',
      'u',
      'u',
      'u',
      'u',
      'u',
      'y',
      'y',
      'z',
      'z',
      'z',
    ];
    final StringBuffer b = StringBuffer();
    for (final String ch in s.toLowerCase().split('')) {
      final int i = from.indexOf(ch);
      b.write(i < 0 ? ch : (i < to.length ? to[i] : ch));
    }
    return b.toString().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
  }

  List<SaintleSaint> search(String query, {String language = 'en'}) {
    const Set<String> prefixes = <String>{
      'st',
      'sts',
      'saint',
      'sainte',
      'saints',
      'san',
      'santa',
      'santo',
      'sao',
      'sant',
    };
    final List<String> terms = normalize(query)
        .split(' ')
        .where((String t) => t.isNotEmpty && !prefixes.contains(t))
        .toList();
    final List<SaintleSaint> found = <SaintleSaint>[
      for (final SaintleSaint s in saints)
        if (terms.every(
          (String t) => normalize(
            <String>[s.name, ...s.names.values].join(' '),
          ).contains(t),
        ))
          s,
    ];
    found.sort(
      (SaintleSaint a, SaintleSaint b) => normalize(
        a.localizedName(language),
      ).compareTo(normalize(b.localizedName(language))),
    );
    return found;
  }
}
