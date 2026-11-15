import 'prayer.dart';

class SavedPrayer {
  const SavedPrayer({
    required this.category,
    required this.title,
    required this.source,
    this.origin,
    this.bookId,
  });

  final String category;

  final String title;

  final String source;

  /// Null means a save from before the manuscript library.
  /// `original` is the hand-authored text. `manuscript` is the book text.
  final String? origin;

  /// Manuscript unit id, such as `cpl-0005`. Absent on legacy rows.
  final String? bookId;

  /// Stable identity. Legacy rows stay keyed by title and are not rewritten.
  /// A manuscript unit is keyed by its book id so it cannot stand in for
  /// an older save of the same title.
  String get identity {
    if (origin == 'manuscript') {
      final String? id = bookId;
      if (id != null && id.isNotEmpty) return 'manuscript:$id';
      return 'manuscript-title:$title';
    }
    if (origin == 'original') return 'original:$title';
    return 'legacy:$title';
  }

  /// Whether this row is the save for [prayer], not merely the same title.
  bool matchesPrayer(Prayer prayer) {
    final String? id = prayer.bookId;
    if (id != null && id.isNotEmpty) {
      return origin == 'manuscript' && bookId == id;
    }
    if (origin == 'manuscript') return false;
    return title == prayer.title;
  }

  Map<String, String> toJson() => <String, String>{
    'category': category,
    'title': title,
    'source': source,
    'origin': ?origin,
    'bookId': ?bookId,
  };

  @override
  bool operator ==(Object other) =>
      other is SavedPrayer &&
      other.identity == identity &&
      other.category == category &&
      other.source == source &&
      other.title == title;

  @override
  int get hashCode => Object.hash(identity, category, source, title);
}
