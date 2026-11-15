import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

class IntentionRow extends StatelessWidget {
  const IntentionRow({
    super.key,
    required this.name,
    required this.litCount,
    required this.lastLit,
    this.onTap,
    this.showDivider = true,
  });

  final String name;
  final int litCount;
  final String lastLit;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.rowPaddingV,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.gap8),
                  child: Container(
                    width: AppSpacing.intentionMarkSize,
                    height: AppSpacing.intentionMarkSize,
                    decoration: BoxDecoration(
                      color: AppColors.gilt,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.gap12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(name, style: AppTextStyles.rowTitle),
                      const SizedBox(height: AppSpacing.gap2),
                      Text(
                        AppStrings.intentionMeta(litCount, lastLit),
                        style: AppTextStyles.rowSubtitle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (showDivider)
            Divider(
              height: AppSpacing.hairlineWidth,
              thickness: AppSpacing.hairlineWidth,
              color: AppColors.hairline,
            ),
        ],
      ),
    );
  }
}
