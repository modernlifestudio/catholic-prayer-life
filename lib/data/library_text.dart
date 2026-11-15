/// Helpers for manuscript prayer text as it appears in the app.
class LibraryText {
  const LibraryText._();

  /// Removes a leading book heading that only restates [title].
  ///
  /// The extract sometimes keeps the typographic heading as the first line
  /// of the prayer text, for example "The Our Father" above the prayer
  /// itself. The app already shows the title separately. Leaving that line
  /// in the body makes the drop cap take the heading's first letter, so
  /// "The Our Father" renders as a giant "T" plus "he Our Father".
  ///
  /// Only a standalone first line that matches the title (with an optional
  /// leading "The", a leading number such as "1.", or a parenthetical
  /// subtitle on the title) is removed. A body that merely begins with the
  /// title words, such as "The Rosary is not a single prayer…", is kept.
  static String stripLeadingTitleHeading(String text, String title) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty || title.trim().isEmpty) return trimmed;

    final int breakAt = trimmed.indexOf('\n');
    if (breakAt <= 0) return trimmed;

    final String first = trimmed.substring(0, breakAt).trim();
    final String rest = trimmed.substring(breakAt + 1).trimLeft();
    if (first.isEmpty || rest.isEmpty) return trimmed;
    if (!_isTitleHeading(first, title)) return trimmed;
    return rest.trim();
  }

  static bool _isTitleHeading(String line, String title) {
    final String heading = _normalize(line);
    final String named = _normalize(title);
    if (heading.isEmpty || named.isEmpty) return false;
    if (heading == named) return true;
    if (heading == 'the $named' || named == 'the $heading') return true;

    final String namedCore = _stripParenthetical(named);
    if (namedCore.isNotEmpty && namedCore != named) {
      if (heading == namedCore || heading == 'the $namedCore') return true;
      if (namedCore == 'the $heading') return true;
    }
    return false;
  }

  static String _normalize(String raw) {
    String s = raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    s = s.replaceFirst(RegExp(r'^\d+\.\s*'), '');
    s = s.replaceFirst(RegExp(r'[.:]+$'), '');
    return s.trim();
  }

  static String _stripParenthetical(String normalized) {
    return normalized.replaceFirst(RegExp(r'\s*\(.*\)\s*$'), '').trim();
  }
}
