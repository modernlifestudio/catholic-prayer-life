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
    this.meta,
    this.onOptions,
    this.chipLabel,
    this.onChip,
  });

  /// Replaces the candle count line when set (answered prayers).
  final String? meta;

  /// Shows a "more" button that opens the intention's options.
  final VoidCallback? onOptions;

  /// A small action chip under the row ("Let them know you prayed").
  final String? chipLabel;
  final VoidCallback? onChip;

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
                        meta ?? AppStrings.intentionMeta(litCount, lastLit),
                        style: AppTextStyles.rowSubtitle,
                      ),
                      if (chipLabel != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.gap6),
                        ActionChip(
                          key: const Key('intention-chip'),
                          label: Text(chipLabel!, style: AppTextStyles.label),
                          onPressed: onChip,
                        ),
                      ],
                    ],
                  ),
                ),
                if (onOptions != null)
                  IconButton(
                    key: Key('intention-options-$name'),
                    tooltip: AppStrings.intentionOptions,
                    icon: Icon(Icons.more_horiz, color: AppColors.greyWarm),
                    onPressed: onOptions,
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
