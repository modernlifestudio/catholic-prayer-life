import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import 'section_row.dart';

class NeedRow extends StatelessWidget {
  const NeedRow({
    super.key,
    required this.name,
    required this.description,
    required this.count,
    this.onTap,
    this.onUnlock,
    this.unlockKey,
    this.showDivider = true,
  });

  final String name;
  final String description;
  final int count;
  final VoidCallback? onTap;
  final VoidCallback? onUnlock;
  final Key? unlockKey;

  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    if (onUnlock == null) {
      return SectionRow(
        name: name,
        subtitle: description,
        count: count,
        onTap: onTap,
        showDivider: showDivider,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.rowPaddingV,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(name, style: AppTextStyles.rowTitle),
                      const SizedBox(height: AppSpacing.gap2),
                      Text(description, style: AppTextStyles.rowSubtitle),
                      const SizedBox(height: AppSpacing.gap6),
                      GestureDetector(
                        key: unlockKey ?? const Key('need-unlock'),
                        onTap: onUnlock,
                        child: Text(
                          AppStrings.needUnlock,
                          style: AppTextStyles.labelStrong.copyWith(
                            color: AppColors.gilt,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.gap12),
                Text('$count', style: AppTextStyles.rowCount),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: AppSpacing.hairlineWidth,
            thickness: AppSpacing.hairlineWidth,
            color: AppColors.hairline,
          ),
      ],
    );
  }
}
