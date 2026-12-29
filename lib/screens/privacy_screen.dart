import 'package:catholic_prayer/core/app_colors.dart';
import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/app_text_styles.dart';
import 'package:catholic_prayer/widgets/back_button_row.dart';
import 'package:flutter/material.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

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
                    Text(
                      AppStrings.privacyPolicyText,
                      style: AppTextStyles.title,
                    ),
                    SizedBox(height: AppSpacing.gap12),
                    pricacyPolicyRow(AppStrings.effective, AppStrings.date),
                    SizedBox(height: AppSpacing.gap12),
                    Text(AppStrings.personalInformation),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.summary,
                      AppStrings.summaryText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.informationCollect,
                      AppStrings.informationText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.informationStored,
                      AppStrings.informationStoredText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyRow(
                      AppStrings.savedPrayers,
                      AppStrings.choose,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyRow(
                      AppStrings.prayerIntentions,
                      AppStrings.prayerIntentionsText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyRow(AppStrings.candle, AppStrings.candleText),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyRow(AppStrings.journalRow, AppStrings.journalRowText),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyRow(
                      AppStrings.settingsTitle,
                      AppStrings.settingText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    Text(
                      AppStrings.thisInformation,
                      style: AppTextStyles.prayerBody,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    Text(
                      AppStrings.pleaseRemember,
                      style: AppTextStyles.prayerBody,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.notification,
                      AppStrings.notificationText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.sharing,
                      AppStrings.sharingText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.textSpeech,
                      AppStrings.textSpeechText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.purchases,
                      AppStrings.purchasesText,
                    ),



                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.circlesPrivacy,
                      AppStrings.circlesPrivacyText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.thirdParty,
                      AppStrings.thirdPartyText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.childrenPrivacy,
                      AppStrings.childrenPrivacyText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.yourRights,
                      AppStrings.yourRightsText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.internationalUser,
                      AppStrings.internationalUserText,
                    ),
                     SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.changesPolicy,
                      AppStrings.changesPolicyText,
                    ),
                    SizedBox(height: AppSpacing.gap16),
                    pricacyPolicyText(
                      AppStrings.contact,
                      AppStrings.contactText,
                    ),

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

  Widget pricacyPolicyRow(String title, String subTitle) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$title  ', style: AppTextStyles.title),
          TextSpan(text: subTitle, style: AppTextStyles.prayerBody),
        ],
      ),
      textAlign: TextAlign.start,
    );
  }
}
