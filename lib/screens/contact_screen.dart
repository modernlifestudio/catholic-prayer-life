import 'package:catholic_prayer/core/app_colors.dart';
import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/app_text_styles.dart';
import 'package:catholic_prayer/widgets/back_button_row.dart';
import 'package:flutter/material.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                    pricacyPolicyText(
                      AppStrings.contactInfo,
                      AppStrings.aboutQuestion,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    Text(AppStrings.canHelp),
                    SizedBox(height: AppSpacing.gap12),
                    Divider(),
                    SizedBox(height: AppSpacing.gap12),
                    pricacyPolicyText(
                      AppStrings.catholicApps,
                      AppStrings.catholicAppText,
                    ),
                    SizedBox(height: AppSpacing.gap12),
                    pricacyPolicyText(
                      AppStrings.churchServices,
                      AppStrings.churchServicesText,
                    ),
                    SizedBox(height: AppSpacing.gap12),
                    pricacyPolicyText(AppStrings.books, AppStrings.booksText),
                    SizedBox(height: AppSpacing.gap12),
                    pricacyPolicyText(
                      AppStrings.preferWrite,
                      AppStrings.preferWriteText,
                    ),
                    SizedBox(height: AppSpacing.gap12),
                    Text(AppStrings.contactEmail),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget pricacyPolicyText(String title, String subTitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.title),
        SizedBox(height: AppSpacing.gap12),
        Text(subTitle, style: AppTextStyles.prayerBody),
      ],
    );
  }
}
