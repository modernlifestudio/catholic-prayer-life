import 'search_synonyms.dart';
import 'package:flutter/foundation.dart';

import '../models/need.dart';
import '../models/prayer.dart';
import 'advent_christmas.dart';
import '../models/saved_prayer.dart';
import '../models/search_result.dart';
import '../models/section.dart';
import 'prayer_library.dart';

class PrayerRepository {
  const PrayerRepository._();

  static const List<Section> sections = PrayerLibrary.sections;

  static List<Section>? _installed;

  /// The library the running app browses. Tests leave this unset, so they
  /// keep using the original hand-authored sections.
  static List<Section> get activeSections => _installed ?? sections;

  static void install(List<Section> sections) {
    _installed = sections;
  }

  @visibleForTesting
  static void resetInstalled() {
    _installed = null;
  }

  static Section? section(String numeral) {
    for (final Section s in activeSections) {
      if (s.numeral == numeral) return s;
    }
    return null;
  }

  static List<Prayer> get allPrayers {
    final List<Prayer> out = <Prayer>[];
    for (final Section s in activeSections) {
      for (final Need n in s.needs) {
        for (final Prayer p in n.prayers) {
          // The original library files one prayer under more than one need.
          // Title equality keeps that count stable. The manuscript keeps
          // every placement, including repeated titles.
          if (_installed == null) {
            if (!out.contains(p)) out.add(p);
          } else {
            out.add(p);
          }
        }
      }
    }
    return out;
  }

  /// Unique prayers in the active library. Book placements can repeat a
  /// prayer under more than one need; this counts each book id once, so
  /// paywall copy matches the corpus rather than a typed-in figure.
  static int get uniquePrayerCount {
    final Set<String> ids = <String>{};
    int withoutId = 0;
    for (final Prayer p in allPrayers) {
      final String? id = p.bookId;
      if (id == null || id.isEmpty) {
        withoutId++;
      } else {
        ids.add(id);
      }
    }
    return ids.length + withoutId;
  }

  static Prayer? prayerForDay(DateTime day) {
    final List<Prayer> all = allPrayers;
    if (all.isEmpty) return null;
    final String? seasonal = AdventChristmas.prayerOfDayBookId(day);
    if (seasonal != null) {
      for (final Prayer p in all) {
        if (p.bookId == seasonal) return p;
      }
    }
    final int index =
        DateTime.utc(
          day.year,
          day.month,
          day.day,
        ).difference(DateTime.utc(2000)).inDays %
        all.length;
    return all[index];
  }

  static const String bookPayloadPrefix = 'cpl:book:';

  static const String originalPayloadPrefix = 'cpl:original:';

  /// New reminders store a stable id. Manuscript units use their book id.
  /// Hand-authored prayers use their title, which is unique in that library.
  static String payloadFor(Prayer prayer) {
    final String? bookId = prayer.bookId;
    if (bookId != null && bookId.isNotEmpty) {
      return '$bookPayloadPrefix$bookId';
    }
    return '$originalPayloadPrefix${prayer.title}';
  }

  /// Resolves a reminder payload.
  ///
  /// `need|index` is the format already scheduled on devices. It is read
  /// only from the hand-authored library, never from the manuscript, so a
  /// reused need name cannot open a different prayer. A payload that does
  /// not match exactly resolves to null.
  static ({Need need, int index})? locate(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    if (payload.startsWith(bookPayloadPrefix)) {
      return _locateBookId(payload.substring(bookPayloadPrefix.length));
    }
    if (payload.startsWith(originalPayloadPrefix)) {
      return _locateOriginalTitle(
        payload.substring(originalPayloadPrefix.length),
      );
    }
    return _locateLegacyNeedIndex(payload);
  }

  static ({Need need, int index})? _locateBookId(String bookId) {
    if (bookId.isEmpty || _installed == null) return null;
    for (final Section s in _installed!) {
      for (final Need n in s.needs) {
        final int index = n.prayers.indexWhere(
          (Prayer p) => p.bookId == bookId,
        );
        if (index >= 0) return (need: n, index: index);
      }
    }
    return null;
  }

  static ({Need need, int index})? _locateOriginalTitle(String title) {
    if (title.isEmpty) return null;
    for (final Section s in sections) {
      for (final Need n in s.needs) {
        final int index = n.prayers.indexWhere(
          (Prayer p) => p.bookId == null && p.title == title,
        );
        if (index >= 0) return (need: n, index: index);
      }
    }
    return null;
  }

  static ({Need need, int index})? _locateLegacyNeedIndex(String payload) {
    final int cut = payload.lastIndexOf('|');
    if (cut <= 0 || cut == payload.length - 1) return null;
    final String name = payload.substring(0, cut);
    final int? index = int.tryParse(payload.substring(cut + 1));
    if (index == null) return null;
    for (final Section s in sections) {
      for (final Need n in s.needs) {
        if (n.name == name && index >= 0 && index < n.prayers.length) {
          final Prayer prayer = n.prayers[index];
          if (prayer.bookId != null) return null;
          return (need: n, index: index);
        }
      }
    }
    return null;
  }

  static const List<SavedPrayer> savedPrayers = <SavedPrayer>[
    SavedPrayer(
      category: 'ANXIETY',
      title: 'Do Not Look Forward in Fear',
      source: 'St. Francis de Sales, 1567–1622',
    ),
    SavedPrayer(
      category: 'TURNING TO OUR LADY',
      title: 'The Memorare',
      source: 'Attributed to St. Bernard of Clairvaux',
    ),
    SavedPrayer(
      category: 'SLEEPLESSNESS',
      title: 'Compline',
      source: 'Liturgy of the Hours',
    ),
    SavedPrayer(
      category: 'THANKSGIVING',
      title: 'Canticle of the Sun',
      source: 'St. Francis of Assisi, 1224',
    ),
    SavedPrayer(
      category: 'AGAINST EVIL',
      title: 'Prayer to St. Michael',
      source: 'Pope Leo XIII, 1886',
    ),
  ];

  static List<SearchResult> get searchIndex => <SearchResult>[
    for (final Prayer p in allPrayers)
      SearchResult(
        category: p.category,
        title: p.title,
        description: p.aboutText,
        prayer: p,
      ),
  ];

  static List<SearchResult> search(String query) {
    final List<String> terms = meaningfulTerms(query);
    if (terms.isEmpty) return const <SearchResult>[];

    final List<({SearchResult result, int score})> hits =
        <({SearchResult result, int score})>[];
    for (final SearchResult r in searchIndex) {
      final int score = _scoreFor(r.prayer, terms);
      if (score > 0) hits.add((result: r, score: score));
    }

    hits.sort(
      (
        ({SearchResult result, int score}) a,
        ({SearchResult result, int score}) b,
      ) => b.score.compareTo(a.score),
    );

    return hits
        .map((({SearchResult result, int score}) h) => h.result)
        .toList();
  }

  static List<String> meaningfulTerms(String query) => queryTerms(query)
      .where((String t) => t.length >= _minTermLength)
      .where((String t) => !_stopWords.contains(t))
      .toList();

  static const int _minTermLength = 3;

  static const Set<String> _stopWords = <String>{
    'and',
    'the',
    'for',
    'you',
    'your',
    'our',
    'his',
    'her',
    'their',
    'with',
    'from',
    'that',
    'this',
    'these',
    'those',
    'about',
    'when',
    'what',
    'who',
    'why',
    'how',
    'not',
    'but',
    'are',
    'was',
    'were',
    'been',
    'have',
    'has',
    'had',
    'can',
    "can't",
    'cannot',
    'will',
    'would',
    'should',
    'someone',
    'something',
    'anyone',
    'please',
    'need',
    'want',
    'feel',
    'feeling',
    'very',
    'just',
    'all',
    'any',
    'now',
    'get',
    'got',
  };

  static int _scoreFor(Prayer p, List<String> terms) {
    final Set<String> title = _wordsIn(p.title);
    final Set<String> labels = <String>{
      ..._wordsIn(p.attribution),
      ..._wordsIn(p.category),
    };
    final Set<String> body = <String>{
      ..._wordsIn(p.aboutText),
      for (final String paragraph in p.paragraphs) ..._wordsIn(paragraph),
    };

    int scoreTerm(String term) {
      if (_startsAWord(title, term)) return _titleWeight;
      if (_startsAWord(labels, term)) return _labelWeight;
      if (_startsAWord(body, term)) return _bodyWeight;
      return 0;
    }

    int score = 0;
    for (final String term in terms) {
      final int direct = scoreTerm(term);
      if (direct > 0) {
        score += direct;
        continue;
      }
      // Related words count for a little less than the word itself.
      int best = 0;
      for (final String related in SearchSynonyms.forTerm(term)) {
        final int s = scoreTerm(related);
        if (s > best) best = s;
      }
      if (best > 0) score += best > 1 ? best - 1 : 1;
    }
    return score;
  }

  static const int _titleWeight = 3;
  static const int _labelWeight = 2;
  static const int _bodyWeight = 1;

  static Set<String> _wordsIn(String text) => text
      .toLowerCase()
      .split(RegExp(r"[^\p{L}\p{N}']+", unicode: true))
      .where((String w) => w.isNotEmpty)
      .toSet();

  static bool _startsAWord(Set<String> words, String term) =>
      words.any((String w) => w.startsWith(term));

  static List<String> queryTerms(String query) => query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((String t) => t.isNotEmpty)
      .toList();
}
