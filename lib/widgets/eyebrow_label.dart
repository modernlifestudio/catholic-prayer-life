import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../v12/extras.dart';
import 'liturgical_look.dart';

/// Labels are set in sentence case (Tom, 25 Nov 2026: no all-caps menus).
/// Text that arrives in capitals (older saved data, book chapter names) is
/// shown in title case instead.
String displayLabel(String text) => sentenceCaseTitle(text.trim());

class EyebrowLabel extends StatelessWidget {
  const EyebrowLabel(this.text, {super.key, this.color = AppColors.giltLight});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final look = LookScope.maybeOf(context);
    if (look != null) {
      return LookEyebrow(displayLabel(text), color: look.accent);
    }
    return Text(
      displayLabel(text),
      style: AppTextStyles.eyebrow.copyWith(color: color),
    );
  }
}
