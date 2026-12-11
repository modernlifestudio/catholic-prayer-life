import '../models/need.dart';
import '../models/prayer.dart';
import '../models/search_result.dart';
import '../models/section.dart';
import '../v12/extras.dart';
import 'prayer_repository.dart';

/// What stays free without Prayer Life Complete (1.1.1; 1.2.0 adds the
/// prayer offered with Today in the Church; 1.2.1-chapters adds the first
/// prayer listed in every chapter; 1.2.2 adds the first prayer of each
/// "What do you need today?" topic on Today).
///
/// Free, always: the prayer of the day, the whole Essential prayers
/// chapter, the first prayer listed in every chapter of the book, and the
/// first prayer of each of the six Today topics (QA TC-04: Anxiety and Grief
/// are topics inside bigger chapters, so they had no free prayer). Freedom
/// is decided per prayer (book id), so a prayer is free or locked the same
/// way wherever it appears; being first in one chapter never opens the other
/// prayers of that chapter. One intention (so one candle). Search, browsing and titles stay
/// free; locked rows show a lock. Favourites need Complete; favourites saved
/// under 1.1.0 stay visible and are never deleted.
/// Accessibility (read-aloud, text size, dark mode, Sanctuary), reminders,
/// share, Restore, privacy and contact are never locked.
class FreeTier {
  const FreeTier._();

  static const int freeIntentions = 1;
  static const int freeFavourites = 0;

  /// 1.2.2 (QA TC-04): the six "What do you need today?" topics on Today
  /// (AppStrings.needsEn), each mapped to the book's own need of that name.
  /// Anxiety and Grief are needs inside the Mental and emotional wellbeing
  /// chapter, not chapters, so the chapter rule never reached them. The first
  /// prayer of each of these needs is free, and it is shown first when the
  /// topic is opened (see [withTopicLead]).
  static const Map<String, String> topicNeeds = <String, String>{
    'Anxiety': 'Prayer for Anxiety',
    'Grief': 'Prayer for Grief',
    'Healing': 'Prayer for Physical Healing',
    'Guidance': 'Prayer for Wisdom',
    'Gratitude': 'Prayer of Gratitude',
    'Protection': 'Prayer for Protection',
  };

  /// Prayers never locked: the hand-authored fallback library has no book
  /// ids and is only used if the manuscript cannot load.
  static bool isFree(Prayer prayer, {DateTime? now, List<Section>? library}) {
    final String? id = prayer.bookId;
    if (id == null || id.isEmpty) return true;
    final DateTime today = now ?? DateTime.now();
    if (_alwaysFree(library).contains(id)) return true;
    final Prayer? potd = PrayerRepository.prayerForDay(today);
    if (potd != null && potd.bookId == id) return true;
    // 1.2.0: the prayer offered with Today in the Church is free that day.
    if (ChurchDayPrayer.freeIdFor(today) == id) return true;
    return false;
  }

  static List<Section>? _cachedFor;
  static Set<String> _cached = <String>{};

  static Set<String> _alwaysFree(List<Section>? library) {
    final List<Section> sections = library ?? PrayerRepository.activeSections;
    if (identical(sections, _cachedFor)) return _cached;
    _cached = alwaysFreeIds(sections);
    _cachedFor = sections;
    return _cached;
  }

  /// The Essential prayers chapter (the first chapter), in full, plus the
  /// first prayer listed in every chapter (1.2.1-chapters) and the first
  /// prayer of each Today topic (1.2.2).
  static Set<String> alwaysFreeIds(List<Section> sections) => <String>{
    ...essentialIds(sections),
    ...firstInChapterIds(sections),
    ...firstInTopicIds(sections),
  };

  /// 1.2.2: the first prayer of the book's need behind each Today topic.
  static Set<String> firstInTopicIds(List<Section> sections) {
    final Set<String> out = <String>{};
    for (final String topic in topicNeeds.keys) {
      final String? id = topicLeadId(topic, sections);
      if (id != null) out.add(id);
    }
    return out;
  }

  /// The book id of the free first prayer of [topic] (a Today topic such as
  /// "Anxiety"), or null when [topic] is not one or the need is missing.
  static String? topicLeadId(String topic, [List<Section>? library]) =>
      _topicLead(topic, library)?.prayer.bookId;

  static ({Need need, Prayer prayer})? _topicLead(
    String topic,
    List<Section>? library,
  ) {
    final String? needName = topicNeeds[topic];
    if (needName == null) return null;
    for (final Section s in library ?? PrayerRepository.activeSections) {
      for (final Need n in s.needs) {
        if (n.name != needName || n.prayers.isEmpty) continue;
        final String? id = n.prayers.first.bookId;
        if (id != null && id.isNotEmpty) {
          return (need: n, prayer: n.prayers.first);
        }
      }
    }
    return null;
  }

  /// Search results for [query] with the topic's free lead prayer first when
  /// [query] is one of the Today topics, so the free prayer is the first thing
  /// seen after tapping Anxiety, Grief and the rest (added at the top if the
  /// search did not find it, as happens for Guidance). Any other query is
  /// returned unchanged.
  static List<SearchResult> withTopicLead(
    List<SearchResult> results,
    String query, {
    List<Section>? library,
  }) {
    final String q = query.trim().toLowerCase();
    for (final String topic in topicNeeds.keys) {
      if (topic.toLowerCase() != q) continue;
      final ({Need need, Prayer prayer})? lead = _topicLead(topic, library);
      if (lead == null) return results;
      final int at = results.indexWhere(
        (SearchResult r) => r.prayer.bookId == lead.prayer.bookId,
      );
      if (at < 0) {
        return <SearchResult>[
          SearchResult(
            category: lead.need.name,
            title: lead.prayer.title,
            description: lead.prayer.aboutText,
            prayer: lead.prayer,
          ),
          ...results,
        ];
      }
      if (at == 0) return results;
      return <SearchResult>[
        results[at],
        ...results.take(at),
        ...results.skip(at + 1),
      ];
    }
    return results;
  }

  /// 1.2.1-chapters: the first prayer listed in each chapter of the book.
  /// Only that first placement counts; the rest of the chapter stays locked.
  static Set<String> firstInChapterIds(List<Section> sections) {
    final Set<String> out = <String>{};
    for (final Section s in sections) {
      for (final Need n in s.needs) {
        if (n.prayers.isEmpty) continue;
        final String? id = n.prayers.first.bookId;
        if (id != null && id.isNotEmpty) {
          out.add(id);
          break;
        }
      }
    }
    return out;
  }

  /// The Essential prayers chapter (the first chapter), in full.
  static Set<String> essentialIds(List<Section> sections) {
    final Set<String> out = <String>{};
    for (int s = 0; s < sections.length; s++) {
      final bool essential =
          s == 0 || sections[s].name.toLowerCase().startsWith('essential');
      if (!essential) continue;
      for (final Need n in sections[s].needs) {
        for (final Prayer p in n.prayers) {
          if (p.bookId != null) out.add(p.bookId!);
        }
      }
    }
    return out;
  }

  static bool canAddIntention({required int current, required bool complete}) =>
      complete || current < freeIntentions;

  static bool canAddFavourite({required int current, required bool complete}) =>
      complete || current < freeFavourites;

  /// How many prayers in [need] a free user would find locked.
  static int lockedCount(Need need, {DateTime? now, List<Section>? library}) {
    int n = 0;
    for (final Prayer p in need.prayers) {
      if (!isFree(p, now: now, library: library)) n++;
    }
    return n;
  }

  /// How many prayers in [section] a free user would find locked.
  static int lockedInSection(
    Section section, {
    DateTime? now,
    List<Section>? library,
  }) {
    int n = 0;
    for (final Need need in section.needs) {
      n += lockedCount(need, now: now, library: library);
    }
    return n;
  }

  /// The book's own need with this name and these prayers, or null when
  /// [need] is a list the app put together (search, hubs, seasons).
  static Need? bookNeed(Need need, {List<Section>? library}) {
    for (final Section s in library ?? PrayerRepository.activeSections) {
      for (final Need n in s.needs) {
        if (n.name != need.name || n.prayers.length != need.prayers.length) {
          continue;
        }
        bool same = true;
        for (int i = 0; i < n.prayers.length; i++) {
          if (n.prayers[i].bookId != need.prayers[i].bookId ||
              n.prayers[i].title != need.prayers[i].title) {
            same = false;
            break;
          }
        }
        if (same) return n;
      }
    }
    return null;
  }

  /// True when a free user would find at least one locked prayer in [need].
  static bool needIsLocked(Need need, {DateTime? now, List<Section>? library}) {
    for (final Prayer p in need.prayers) {
      if (!isFree(p, now: now, library: library)) return true;
    }
    return false;
  }

  /// True when a free user would find at least one locked prayer in [section].
  static bool sectionIsLocked(
    Section section, {
    DateTime? now,
    List<Section>? library,
  }) {
    for (final Need need in section.needs) {
      if (needIsLocked(need, now: now, library: library)) return true;
    }
    return false;
  }
}
