/// Compile-time switches for content that is written but not yet released.
class FeatureFlags {
  const FeatureFlags._();

  /// Examination of conscience. OFF until a priest has reviewed the text in
  /// /workspace/aso/priest-review-1.2.0.md.
  static const bool examination = false;

  /// Teaching pages (Rosary, holy days, candles). OFF for the same reason.
  static const bool learnPages = false;

  static bool get anyLearn => examination || learnPages;
}
