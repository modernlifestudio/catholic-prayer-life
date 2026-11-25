import '../models/need.dart';
import '../models/prayer.dart';
import '../models/section.dart';
import 'app_storage.dart';
import 'prayer_repository.dart';

/// Private notes on a prayer (on the device only) and related prayers.
class PrayerNotes {
  const PrayerNotes._();

  static String _key(Prayer p) => 'note:${p.bookId ?? p.title}';

  static String? note(Prayer p) {
    final String? n = AppStorage.getStr(_key(p));
    return (n == null || n.trim().isEmpty) ? null : n;
  }

  static void setNote(Prayer p, String? text) => AppStorage.setStr(
    _key(p),
    (text == null || text.trim().isEmpty) ? null : text.trim(),
  );

  /// Up to [count] prayers from the same section of the book but other
  /// needs, chosen the same way every time for the same prayer.
  static List<({Need need, int index})> related(Prayer p, {int count = 3}) {
    Section? home;
    Need? own;
    for (final Section s in PrayerRepository.activeSections) {
      for (final Need n in s.needs) {
        if (n.prayers.contains(p)) {
          home = s;
          own = n;
          break;
        }
      }
      if (home != null) break;
    }
    if (home == null) return const <({Need need, int index})>[];
    final List<({Need need, int index})> pool = <({Need need, int index})>[
      for (final Need n in home.needs)
        if (!identical(n, own))
          for (int i = 0; i < n.prayers.length; i++)
            if (n.prayers[i].title != p.title) (need: n, index: i),
    ];
    if (pool.isEmpty) return const <({Need need, int index})>[];
    final int seed = (p.bookId ?? p.title).codeUnits.fold<int>(
      7,
      (int h, int c) => (h * 31 + c) & 0x7fffffff,
    );
    final List<({Need need, int index})> out = <({Need need, int index})>[];
    final Set<String> titles = <String>{};
    for (int k = 0; out.length < count && k < pool.length; k++) {
      final ({Need need, int index}) pick =
          pool[(seed + k * 7919) % pool.length];
      if (titles.add(pick.need.prayers[pick.index].title)) out.add(pick);
    }
    return out;
  }
}
