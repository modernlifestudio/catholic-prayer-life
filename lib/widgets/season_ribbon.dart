import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';

class SeasonRibbon extends StatelessWidget {
  const SeasonRibbon({super.key, this.color = AppColors.seasonOrdinaryLight});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: AppSpacing.ribbonWidth,
        height: double.infinity,
        child: ColoredBox(color: color),
      ),
    );
  }
}
