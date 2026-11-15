import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';

class SectionRow extends StatelessWidget {
  const SectionRow({
    super.key,
    this.numeral,
    required this.name,
    required this.subtitle,
    required this.count,
    this.onTap,
    this.showDivider = true,
  });

  final String? numeral;
  final String name;
  final String subtitle;
  final int count;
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
                if (numeral != null) ...<Widget>[
                  SizedBox(
                    width: AppSpacing.numeralColumnWidth,
                    child: Text(numeral!, style: AppTextStyles.numeral),
                  ),
                  const SizedBox(width: AppSpacing.gap12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(name, style: AppTextStyles.rowTitle),
                      const SizedBox(height: AppSpacing.gap2),
                      Text(subtitle, style: AppTextStyles.rowSubtitle),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.gap12),
                Text('$count', style: AppTextStyles.rowCount),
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
