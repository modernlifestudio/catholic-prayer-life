import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../data/prayer_repository.dart';
import '../data/upgrade_prompt.dart';
import 'paywall_sheet.dart';
import 'primary_button.dart';

/// Soft, once-a-day upgrade reminder. Easy to dismiss; never pushy.
class UpgradePromptDialog extends StatelessWidget {
  const UpgradePromptDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (_) => const UpgradePromptDialog(),
    );
    return yes ?? false;
  }

  /// Decide synchronously (so the review prompt can see the session flag
  /// in the same turn) and present the dialog if it should appear.
  /// Returns true when the prompt is being shown.
  static bool maybeStartOnHome(BuildContext context, DateTime now) {
    if (!UpgradePrompt.prepareToShow(now)) return false;
    _present(context);
    return true;
  }

  static Future<void> _present(BuildContext context) async {
    final bool see = await show(context);
    if (see && context.mounted) {
      await PaywallSheet.show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int count = PrayerRepository.uniquePrayerCount;
    final String price = AppStrings.displayPriceOrFallback(
      Entitlement.instance.displayPrice,
    );
    return AlertDialog(
      key: const Key('upgrade-prompt'),
      backgroundColor: AppColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      title: Text(AppStrings.upgradePromptTitle, style: AppTextStyles.heading),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(AppStrings.upgradePromptBody(count), style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.gap16),
          PrimaryButton(
            key: const Key('upgrade-prompt-unlock'),
            expand: true,
            label: AppStrings.unlockAllOnce(count, price),
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: AppSpacing.gap8),
          Center(
            child: TextButton(
              key: const Key('upgrade-prompt-dismiss'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                AppStrings.paywallDismiss,
                style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
