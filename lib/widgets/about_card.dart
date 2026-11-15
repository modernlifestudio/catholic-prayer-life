
import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import 'eyebrow_label.dart';

class AboutCard extends StatelessWidget {
  const AboutCard({super.key, required this.eyebrow, required this.body});

  final String eyebrow;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(AppSpacing.radiusCard),
          bottomRight: Radius.circular(AppSpacing.radiusCard),
        ),
        border: Border(
          left: BorderSide(
            color: AppColors.gilt,
            width: AppSpacing.giltRuleWidth,
          ),
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          EyebrowLabel(eyebrow),
          const SizedBox(height: AppSpacing.gap6),
          Text(body, style: AppTextStyles.aboutBody),
        ],
      ),
    );
  }
}
