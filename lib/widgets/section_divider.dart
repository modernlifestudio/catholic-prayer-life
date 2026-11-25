import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import 'eyebrow_label.dart';

class SectionDivider extends StatelessWidget {
  const SectionDivider({
    super.key,
    this.label,
    this.indent = AppSpacing.pagePadding,
  });

  final String? label;
  final double indent;

  @override
  Widget build(BuildContext context) {
    Widget line = Expanded(
      child: Divider(height: 1, thickness: 1, color: AppColors.hairline),
    );

    if (label == null) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: indent),
        child: Row(children: <Widget>[line]),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: indent,
        vertical: AppSpacing.gap16,
      ),
      child: Row(
        children: <Widget>[
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gap16),
            child: Text(displayLabel(label!), style: AppTextStyles.eyebrow),
          ),
          line,
        ],
      ),
    );
  }
}
