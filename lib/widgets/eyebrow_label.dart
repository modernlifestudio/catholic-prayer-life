import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';

class EyebrowLabel extends StatelessWidget {
  const EyebrowLabel(this.text, {super.key, this.color = AppColors.giltLight});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.eyebrow.copyWith(color: color),
    );
  }
}
