import '../models/need.dart';
import '../models/prayer.dart';
import '../models/section.dart';
import '../v12/extras.dart';
import 'prayer_repository.dart';

/// What stays free without Prayer Life Complete (1.1.1; 1.2.0 adds the
/// prayer offered with Today in the Church).
///
/// Free, always: the prayer of the day and the whole Essential prayers
/// chapter. One intention (so one candle). Search, browsing and titles stay
/// free; locked rows show a lock. Favourites need Complete; favourites saved
/// under 1.1.0 stay visible and are never deleted.
/// Accessibility (read-aloud, text size, dark mode, Sanctuary), reminders,
/// share, Restore, privacy and contact are never locked.
class FreeTier {
  const FreeTier._();

  static const int freeIntentions = 1;
  static const int freeFavourites = 0;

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

  /// The Essential prayers chapter (the first chapter), in full.
  static Set<String> alwaysFreeIds(List<Section> sections) {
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
