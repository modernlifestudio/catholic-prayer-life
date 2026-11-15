import 'prayer.dart';

class SearchResult {
  const SearchResult({
    required this.category,
    required this.title,
    required this.description,
    required this.prayer,
  });

  final String category;

  final String title;
  final String description;

  final Prayer prayer;

  @override
  bool operator ==(Object other) =>
      other is SearchResult && other.title == title;

  @override
  int get hashCode => title.hashCode;
}
