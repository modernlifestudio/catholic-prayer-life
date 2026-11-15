import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_text_styles.dart';

class DropCapText extends StatelessWidget {
  const DropCapText(
    this.text, {
    super.key,
    required this.bodyStyle,
    required this.capStyle,
  });

  final String text;

  final TextStyle bodyStyle;

  final TextStyle capStyle;

  static double measure(
    String glyph,
    TextStyle style, {
    TextScaler scaler = TextScaler.noScaling,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: glyph, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();

    final List<LineMetrics> lines = painter.computeLineMetrics();
    final double inkExtent = lines.isEmpty
        ? painter.height
        : lines.first.ascent + lines.first.descent;
    final double needed =
        math.max(painter.height, inkExtent) + AppSpacing.dropCapSlack;

    painter.dispose();
    return needed;
  }

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return Text(text, style: bodyStyle);

    final String cap = text.substring(0, 1);

    final TextStyle effectiveCap = DefaultTextStyle.of(
      context,
    ).style.merge(capStyle);
    final TextScaler scaler = MediaQuery.textScalerOf(context);

    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Padding(
              padding: const EdgeInsets.only(
                right: AppSpacing.gap8,
                top: AppSpacing.gap4,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: measure(cap, effectiveCap, scaler: scaler),
                ),
                child: Text(cap, style: effectiveCap),
              ),
            ),
          ),
          TextSpan(text: text.substring(1)),
        ],
      ),
      style: bodyStyle,
    );
  }
}
