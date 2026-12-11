import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../data/notification_service.dart';
import 'app_snack_bar.dart';

class SoftPromptDialog extends StatelessWidget {
  const SoftPromptDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (_) => const SoftPromptDialog(),
    );
    return yes ?? false;
  }

  /// [explained]: the screen already explains the reminder (onboarding),
  /// so iOS is asked without a second explanation dialog.
  static Future<bool> ensurePermission(
    BuildContext context, {
    bool explained = false,
  }) async {
    final NotificationService notifications = NotificationService.instance;
    if (await notifications.isPermissionGranted()) return true;

    if (await notifications.isPermanentlyBlocked()) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          AppStrings.reminderBlocked,
          actionLabel: AppStrings.reminderOpenSettings,
          onAction: notifications.openSystemSettings,
        );
      }
      return false;
    }

    if (!await notifications.shouldAsk()) return false;
    if (!context.mounted) return false;

    if (!explained && !await show(context)) {
      notifications.declineForSession();
      return false;
    }
    return notifications.requestPermission();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      title: Text(AppStrings.prePromptTitle, style: AppTextStyles.heading),
      content: Text(AppStrings.prePromptBody, style: AppTextStyles.body),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.gap8,
        0,
        AppSpacing.gap8,
        AppSpacing.gap8,
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            AppStrings.prePromptNo,
            style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            AppStrings.prePromptYes,
            style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
          ),
        ),
      ],
    );
  }
}
