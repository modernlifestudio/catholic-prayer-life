class Intention {
  const Intention({
    required this.name,
    this.litCount = 0,
    this.lastLitAt,
  });

  final String name;

  /// How many candles have been lit for this person or cause.
  final int litCount;

  /// When a candle was last lit, or null if none has been yet.
  final DateTime? lastLitAt;

  Intention lit(DateTime when) =>
      Intention(name: name, litCount: litCount + 1, lastLitAt: when);

  @override
  bool operator ==(Object other) => other is Intention && other.name == name;

  @override
  int get hashCode => name.hashCode;
}
