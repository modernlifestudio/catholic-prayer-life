class Intention {
  const Intention({
    required this.name,
    this.litCount = 0,
    this.lastLitAt,
    this.date,
    this.answeredAt,
    this.addedAt,
  });

  final String name;

  /// How many candles have been lit for this person or cause.
  final int litCount;

  /// When a candle was last lit, or null if none has been yet.
  final DateTime? lastLitAt;

  /// Optional date the user attached (a surgery, an exam). Null for
  /// intentions saved before 1.1.1 and for any without a date.
  final DateTime? date;

  /// When the user marked this prayer as answered, or null.
  final DateTime? answeredAt;

  /// When the intention was added. Null for intentions saved before 1.1.1.
  final DateTime? addedAt;

  bool get answered => answeredAt != null;

  /// After the attached date has passed, offer "Let them know you prayed".
  bool showLetThemKnow(DateTime now) {
    final DateTime? d = date;
    if (d == null) return false;
    final DateTime day = DateTime(d.year, d.month, d.day);
    final DateTime today = DateTime(now.year, now.month, now.day);
    return today.isAfter(day);
  }

  Intention copyWith({
    int? litCount,
    DateTime? lastLitAt,
    DateTime? date,
    bool clearDate = false,
    DateTime? answeredAt,
    bool clearAnswered = false,
  }) =>
      Intention(
        name: name,
        litCount: litCount ?? this.litCount,
        lastLitAt: lastLitAt ?? this.lastLitAt,
        date: clearDate ? null : (date ?? this.date),
        answeredAt: clearAnswered ? null : (answeredAt ?? this.answeredAt),
        addedAt: addedAt,
      );

  Intention lit(DateTime when) =>
      copyWith(litCount: litCount + 1, lastLitAt: when);

  @override
  bool operator ==(Object other) => other is Intention && other.name == name;

  @override
  int get hashCode => name.hashCode;
}
