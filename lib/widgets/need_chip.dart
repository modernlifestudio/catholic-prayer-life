import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';

class NeedChip extends StatelessWidget {
  const NeedChip(this.label, {super.key, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(AppSpacing.radiusChip);

    return SizedBox(
      height: AppSpacing.hitTarget,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Center(
            widthFactor: 1,
            child: Container(
              height: AppSpacing.chipHeight,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.chipPaddingH,
              ),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: AppColors.hairline,
                  width: AppSpacing.hairlineWidth,
                ),
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: AppTextStyles.secondary.copyWith(
                    color: AppColors.inkSoft,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
