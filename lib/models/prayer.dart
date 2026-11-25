class Prayer {
  const Prayer({
    required this.title,
    required this.attribution,
    required this.paragraphs,
    required this.aboutText,
    required this.category,
    this.contentLanguage = 'en',
    this.excerpt = false,
    this.bookId,
    this.replacedSource,
  });

  final String title;

  final String attribution;

  final List<String> paragraphs;

  final String aboutText;

  final String category;

  /// Language of this prayer's words. UI translations do not change it.
  final String contentLanguage;

  /// The manuscript prints an ellipsis. The missing words are not filled in.
  final bool excerpt;

  /// Set for a unit taken from the manuscript audit. Null for the original library.
  final String? bookId;

  /// Set when the app shows a public-domain or fresh translation instead of
  /// the printed wording (see docs/book-replacement-texts.md). Names the source.
  final String? replacedSource;

  static const String _paragraphBreak = '\n\n';

  String get spokenText => paragraphs.join(_paragraphBreak);

  int paragraphAt(int offset) {
    if (offset < 0 || paragraphs.isEmpty) return -1;
    int cursor = 0;
    for (int i = 0; i < paragraphs.length; i++) {
      final int end = cursor + paragraphs[i].length;
      if (offset < end) return i;
      cursor = end + _paragraphBreak.length;
    }
    return paragraphs.length - 1;
  }

  String get openingFragment {
    if (paragraphs.isEmpty) return '';
    final String opening = paragraphs.first.trim();
    for (final String stop in <String>[';', ',', '.']) {
      final int at = opening.indexOf(stop);
      if (at > 0 && at < _fragmentLimit) return opening.substring(0, at);
    }
    return opening;
  }

  static const int _fragmentLimit = 80;

  int get readingMinutes {
    final int words = paragraphs
        .expand((String p) => p.split(RegExp(r'\s+')))
        .where((String w) => w.isNotEmpty)
        .length;
    if (words == 0) return 1;
    final int minutes = (words / _wordsPerMinute).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  static const int _wordsPerMinute = 90;

  @override
  bool operator ==(Object other) => other is Prayer && other.title == title;

  @override
  int get hashCode => title.hashCode;
}
