/// Compile-time switches for content that is written but not yet released.
class FeatureFlags {
  const FeatureFlags._();

  /// Examination of conscience. ON in 1.2.0 (Tom, 25 Nov 13:50): sourced
  /// from the Catechism, Vatican documents and bishops' conferences, with a
  /// link to every source, so no priest sign-off is needed. Sources list:
  /// /workspace/aso/priest-review-1.2.0.md.
  static const bool examination = true;

  /// Teaching pages (Prepare, Family, Remember, Rosary, holy days, candles).
  /// ON in 1.2.0 for the same reason.
  static const bool learnPages = true;

  static bool get anyLearn => examination || learnPages;
}
