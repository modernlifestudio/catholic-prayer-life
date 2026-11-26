import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

/// A small, dismissible prompt when a newer version is on the App Store.
/// Never blocks use of the app: the barrier can be dismissed, and both
/// buttons close it.
class UpdateAvailableDialog extends StatelessWidget {
  const UpdateAvailableDialog({super.key});

  /// `true` if the user chose Update, `false` or null if they chose Not now
  /// or dismissed the barrier.
  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => const UpdateAvailableDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('update-available'),
      backgroundColor: AppColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      title: Text(AppStrings.updateAvailableTitle, style: AppTextStyles.heading),
      content: Text(AppStrings.updateAvailableBody, style: AppTextStyles.body),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.gap8,
        0,
        AppSpacing.gap8,
        AppSpacing.gap8,
      ),
      actions: <Widget>[
        TextButton(
          key: const Key('update-available-later'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            AppStrings.updateAvailableLater,
            style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
          ),
        ),
        TextButton(
          key: const Key('update-available-action'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            AppStrings.updateAvailableAction,
            style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
          ),
        ),
      ],
    );
  }
}
