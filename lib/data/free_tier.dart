import '../models/need.dart';
import '../models/prayer.dart';
import '../models/section.dart';
import 'advent_christmas.dart';
import 'lent_easter.dart';
import 'prayer_repository.dart';

/// What stays free without Prayer Life Complete.
///
/// Free, always: the prayer of the day; the whole Essential prayers chapter;
/// the first three prayers of every other chapter; the seasonal section while
/// its season lasts; search across everything (locked rows show a lock).
/// Limits: one intention (so one candle) and five favourites.
class FreeTier {
  const FreeTier._();

  static const int freePerChapter = 3;
  static const int freeIntentions = 1;
  static const int freeFavourites = 5;

  /// Prayers never locked: the hand-authored fallback library has no book
  /// ids and is only used if the manuscript cannot load.
  static bool isFree(Prayer prayer, {DateTime? now, List<Section>? library}) {
    final String? id = prayer.bookId;
    if (id == null || id.isEmpty) return true;
    final DateTime today = now ?? DateTime.now();
    if (_alwaysFree(library).contains(id)) return true;
    final Prayer? potd = PrayerRepository.prayerForDay(today);
    if (potd != null && potd.bookId == id) return true;
    if (AdventChristmas.isInSeason(today) &&
        AdventChristmas.bookIds.contains(id)) {
      return true;
    }
    if (LentEaster.isInSeason(today) && LentEaster.bookIds.contains(id)) {
      return true;
    }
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

  /// The first chapter (Essential prayers) in full, plus the first
  /// [freePerChapter] prayers of each other chapter, in book order.
  static Set<String> alwaysFreeIds(List<Section> sections) {
    final Set<String> out = <String>{};
    for (int s = 0; s < sections.length; s++) {
      final List<Prayer> prayers = <Prayer>[
        for (final Need n in sections[s].needs) ...n.prayers,
      ];
      final bool essential = s == 0 ||
          sections[s].name.toLowerCase().startsWith('essential');
      final Iterable<Prayer> free =
          essential ? prayers : prayers.take(freePerChapter);
      for (final Prayer p in free) {
        if (p.bookId != null) out.add(p.bookId!);
      }
    }
    return out;
  }

  static bool canAddIntention({required int current, required bool complete}) =>
      complete || current < freeIntentions;

  static bool canAddFavourite({required int current, required bool complete}) =>
      complete || current < freeFavourites;
}
