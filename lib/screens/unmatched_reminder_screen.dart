import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

/// Shown when a reminder payload cannot be matched exactly.
/// A different prayer is never opened in its place.
class UnmatchedReminderScreen extends StatelessWidget {
  const UnmatchedReminderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                AppStrings.unmatchedReminderTitle,
                style: AppTextStyles.title,
              ),
              const SizedBox(height: AppSpacing.gap12),
              Text(AppStrings.unmatchedReminderBody, style: AppTextStyles.body),
              const SizedBox(height: AppSpacing.gap16),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(AppStrings.unmatchedReminderClose),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
