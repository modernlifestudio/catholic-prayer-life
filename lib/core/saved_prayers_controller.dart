import '../data/prayer_collections.dart';
import 'package:flutter/material.dart';

import '../data/prayer_repository.dart';
import '../models/prayer.dart';
import '../models/saved_prayer.dart';

class SavedPrayersController extends ChangeNotifier {
  SavedPrayersController({
    List<SavedPrayer> initial = const <SavedPrayer>[],
    this.onChanged,
  }) : _saved = List<SavedPrayer>.of(initial) {
    _known = <String>{for (final SavedPrayer s in initial) s.identity};
  }

  late Set<String> _known;

  final List<SavedPrayer> _saved;

  /// Called after every change, so the list can be kept on the device.
  final void Function(List<SavedPrayer> saved)? onChanged;

  @override
  void notifyListeners() {
    final Set<String> now = <String>{
      for (final SavedPrayer s in _saved) s.identity,
    };
    final Set<String> removed = _known.difference(now);
    _known = now;
    onChanged?.call(saved);
    PrayerCollections.forget(removed);
    super.notifyListeners();
  }

  List<SavedPrayer> get saved => List<SavedPrayer>.unmodifiable(_saved);

  bool isSaved(String title) => _saved.any((SavedPrayer s) => s.title == title);

  /// True only for this prayer's own save, not another text with the same title.
  bool isSavedPrayer(Prayer prayer) =>
      _saved.any((SavedPrayer s) => s.matchesPrayer(prayer));

  void toggle(Prayer prayer) {
    final int existing = _saved.indexWhere(
      (SavedPrayer s) => s.matchesPrayer(prayer),
    );
    if (existing >= 0) {
      _saved.removeAt(existing);
      notifyListeners();
      return;
    }
    _saved.insert(
      0,
      SavedPrayer(
        category: prayer.category,
        title: prayer.title,
        source: prayer.attribution,
        origin: prayer.bookId == null ? 'original' : 'manuscript',
        bookId: prayer.bookId,
      ),
    );
    notifyListeners();
  }

  /// Replaces the list after an iCloud merge (already stored).
  void replaceAll(List<SavedPrayer> saved) {
    _saved
      ..clear()
      ..addAll(saved);
    _known = <String>{for (final SavedPrayer s in saved) s.identity};
    super.notifyListeners();
  }

  /// Removes one list row. A manuscript save with the same title is left alone.
  void removeSaved(SavedPrayer row) {
    final int index = _saved.indexWhere((SavedPrayer s) => identical(s, row));
    if (index < 0) return;
    _saved.removeAt(index);
    notifyListeners();
  }

  /// Removes hand-authored and legacy rows of this title.
  /// Manuscript rows are a separate save and are not removed.
  void remove(String title) {
    final int before = _saved.length;
    _saved.removeWhere(
      (SavedPrayer s) => s.title == title && s.origin != 'manuscript',
    );
    if (_saved.length != before) notifyListeners();
  }
}

class SavedPrayersScope extends InheritedNotifier<SavedPrayersController> {
  const SavedPrayersScope({
    super.key,
    required SavedPrayersController controller,
    required super.child,
  }) : super(notifier: controller);

  static SavedPrayersController of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<SavedPrayersScope>()
          ?.notifier ??
      _fallback;

  static SavedPrayersController _fallback = _seeded();

  static SavedPrayersController _seeded() =>
      SavedPrayersController(initial: PrayerRepository.savedPrayers);

  @visibleForTesting
  static void debugReset() => _fallback = _seeded();
}
