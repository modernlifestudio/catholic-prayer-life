import '../models/need.dart';
import '../models/prayer.dart';
import '../models/saved_prayer.dart';
import 'prayer_library.dart';
import 'prayer_repository.dart';

/// How a saved title is opened after the manuscript library is installed.
class SavedResolution {
  const SavedResolution._({this.prayer, required this.kept});

  /// The text to open. Null when the title is stored but the words are not
  /// in either library. The saved row is still kept.
  final Prayer? prayer;

  /// True when this save is opened from the hand-authored library rather
  /// than replaced by a manuscript prayer of the same or different name.
  final bool kept;

  bool get canOpen => prayer != null;
}

class LibraryMigration {
  const LibraryMigration._();

  static SavedResolution resolve(SavedPrayer saved) {
    if (saved.origin == 'manuscript') {
      final Prayer? byId = _bookById(saved.bookId);
      if (byId != null) {
        return SavedResolution._(prayer: byId, kept: false);
      }
      if (saved.bookId != null && saved.bookId!.isNotEmpty) {
        // The stored unit is gone. Do not substitute another text.
        return const SavedResolution._(kept: true);
      }
      final Prayer? book = _bookByTitle(saved.title);
      if (book != null) {
        return SavedResolution._(prayer: book, kept: false);
      }
      return const SavedResolution._(kept: true);
    }

    final Prayer? original = _originalByTitle(saved.title);
    if (original != null) {
      return SavedResolution._(prayer: original, kept: true);
    }
    // A legacy or hand-authored row whose title is not in that library
    // stays as the user left it, even when the book has the same title.
    return const SavedResolution._(kept: true);
  }

  static Need needFor(SavedPrayer saved, Prayer prayer) {
    return Need(
      name: saved.category,
      description: saved.source,
      prayers: <Prayer>[prayer],
    );
  }

  static Prayer? _originalByTitle(String title) {
    for (final section in PrayerLibrary.sections) {
      for (final need in section.needs) {
        for (final prayer in need.prayers) {
          if (prayer.title == title) return prayer;
        }
      }
    }
    return null;
  }

  static Prayer? _bookById(String? bookId) {
    if (bookId == null || bookId.isEmpty) return null;
    if (PrayerRepository.activeSections == PrayerRepository.sections) {
      return null;
    }
    for (final section in PrayerRepository.activeSections) {
      for (final need in section.needs) {
        for (final prayer in need.prayers) {
          if (prayer.bookId == bookId) return prayer;
        }
      }
    }
    return null;
  }

  static Prayer? _bookByTitle(String title) {
    if (PrayerRepository.activeSections == PrayerRepository.sections) {
      return null;
    }
    for (final section in PrayerRepository.activeSections) {
      for (final need in section.needs) {
        for (final prayer in need.prayers) {
          if (prayer.bookId != null && prayer.title == title) return prayer;
        }
      }
    }
    return null;
  }
}
