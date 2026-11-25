import 'package:flutter/material.dart';

class TextScaleController extends ChangeNotifier {
  static const List<double> scales = <double>[0.9, 0.95, 1.0, 1.1, 1.2];

  static const int defaultStep = 2;

  static int get stepCount => scales.length;

  int _step = defaultStep;
  int get step => _step;

  double get scale => scales[_step];

  set step(int value) {
    if (value == _step || value < 0 || value >= scales.length) return;
    _step = value;
    notifyListeners();
  }

  /// One step larger than the user's setting (Sanctuary); beyond the
  /// largest step it goes to 1.3.
  TextStyle scaledUp(TextStyle style) {
    final double? size = style.fontSize;
    if (size == null) return style;
    final double up = _step + 1 < scales.length ? scales[_step + 1] : 1.3;
    return style.copyWith(fontSize: size * up);
  }

  TextStyle scaled(TextStyle style) {
    final double? size = style.fontSize;
    if (size == null) return style;
    return style.copyWith(fontSize: size * scale);
  }
}

class TextScaleScope extends InheritedNotifier<TextScaleController> {
  const TextScaleScope({
    super.key,
    required TextScaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static TextScaleController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TextScaleScope>()?.notifier ??
      _fallback;

  static final TextScaleController _fallback = TextScaleController();
}
