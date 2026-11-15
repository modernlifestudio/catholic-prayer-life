import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../widgets/back_button_row.dart';

/// A plain page of text: About, Sources & credits, Contact.
class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key, required this.title, required this.paragraphs});

  final String title;
  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            BackButtonRow(
              AppStrings.settingsTitle,
              onTap: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: AppTextStyles.title),
                    const SizedBox(height: AppSpacing.gap24),
                    for (final String p in paragraphs) ...<Widget>[
                      Text(p, style: AppTextStyles.prayerBody),
                      const SizedBox(height: AppSpacing.gap16),
                    ],

                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
