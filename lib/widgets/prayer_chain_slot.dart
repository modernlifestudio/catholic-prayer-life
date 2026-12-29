import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/strings_130.dart';

/// 1.3.0: the place on Today reserved for the optional prayer chain.
/// Empty for now; the chain is added in the next part of 1.3.0.
class PrayerChainSlot extends StatelessWidget {
  const PrayerChainSlot({super.key, this.child});

  /// The prayer chain, once it exists. Null leaves the marked empty slot.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    if (child != null) {
      return KeyedSubtree(key: const Key('prayer-chain-slot'), child: child!);
    }
    return Semantics(
      container: true,
      label: '${S130.t('chainSlot')}. ${S130.t('chainSlotBody')}',
      child: ExcludeSemantics(
        child: Container(
          key: const Key('prayer-chain-slot'),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gap16,
            vertical: AppSpacing.gap12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            border: Border.all(color: AppColors.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                S130.t('chainSlot'),
                style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
              ),
              const SizedBox(height: AppSpacing.gap2),
              Text(S130.t('chainSlotBody'), style: AppTextStyles.meta),
            ],
          ),
        ),
      ),
    );
  }
}
