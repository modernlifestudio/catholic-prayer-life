import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTextStyles {
  const AppTextStyles._();

  static const String serifFamily = 'EBGaramond';
  static const String? sansFamily = null;

  static List<FontVariation> _wght(double value) => <FontVariation>[
    FontVariation('wght', value),
  ];

  static TextStyle get title => TextStyle(
    fontFamily: serifFamily,
    fontSize: 18,
    height: 1.3,
    fontWeight: FontWeight.w500,
    fontVariations: _wght(500),
    color: AppColors.ink,
  );

  static TextStyle get heading => TextStyle(
    fontFamily: serifFamily,
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w500,
    fontVariations: _wght(500),
    color: AppColors.ink,
  );

  static TextStyle get prayerBody => TextStyle(
    fontFamily: serifFamily,
    fontSize: 16,
    height: 1.65,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.ink,
  );

  static TextStyle get excerpt => TextStyle(
    fontFamily: serifFamily,
    fontSize: 13,
    height: 1.5,
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.greyWarm,
  );

  static TextStyle get body => TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static TextStyle get secondary => TextStyle(
    fontFamily: sansFamily,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get label => TextStyle(
    fontFamily: sansFamily,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static TextStyle get labelStrong => TextStyle(
    fontFamily: sansFamily,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  static TextStyle get tabLabel => TextStyle(
    fontFamily: sansFamily,
    fontSize: 10,
    height: 1.2,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.6,
    color: AppColors.greyWarm,
  );

  static TextStyle get settingsLabel => TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static TextStyle get settingsValue => TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get stepArrow => TextStyle(
    fontFamily: sansFamily,
    fontSize: 18,
    height: 1,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get stepArrowDisabled => TextStyle(
    fontFamily: sansFamily,
    fontSize: 18,
    height: 1,
    fontWeight: FontWeight.w400,
    color: AppColors.hairlineDeep,
  );

  static TextStyle get chevron => TextStyle(
    fontFamily: sansFamily,
    fontSize: 18,
    height: 1,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get stepperSmall => TextStyle(
    fontFamily: serifFamily,
    fontSize: 13,
    height: 1,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.ink,
  );

  static TextStyle get stepperLarge => TextStyle(
    fontFamily: serifFamily,
    fontSize: 17,
    height: 1,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.ink,
  );

  static TextStyle get segmentLabel => TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get segmentLabelActive => TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  static TextStyle get sheetLabel => TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static TextStyle get swipeActionLabel => TextStyle(
    fontFamily: sansFamily,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.paper,
  );

  static TextStyle get emptyLine => TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static TextStyle get emptyLink => TextStyle(
    fontFamily: sansFamily,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: AppColors.gilt,
  );

  static TextStyle get emptyPrompt => TextStyle(
    fontFamily: sansFamily,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get emptyLinkInline => TextStyle(
    fontFamily: sansFamily,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.gilt,
  );

  static TextStyle get snackBarLabel => TextStyle(
    fontFamily: sansFamily,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.paper,
  );

  static TextStyle get prayLine => TextStyle(
    fontFamily: serifFamily,
    fontSize: 16,
    height: 2.0,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.ink,
  );

  static TextStyle get prayTimer => TextStyle(
    fontFamily: sansFamily,
    fontSize: 10,
    height: 1.2,
    fontWeight: FontWeight.w400,
    letterSpacing: 1.8,
    color: AppColors.greyWarm,
  );

  static TextStyle get prayAmen => TextStyle(
    fontFamily: serifFamily,
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.gilt,
  );

  static TextStyle get prayAction => TextStyle(
    fontFamily: sansFamily,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get prayerBodyLarge => TextStyle(
    fontFamily: serifFamily,
    fontSize: 16,
    height: 1.75,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.ink,
  );

  static TextStyle get prayerBodySpoken => TextStyle(
    fontFamily: serifFamily,
    fontSize: 16,
    height: 1.75,
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.gilt,
  );

  static TextStyle get dropCap => TextStyle(
    fontFamily: serifFamily,
    fontSize: 52,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.gilt,
  );

  static TextStyle get attribution => TextStyle(
    fontFamily: serifFamily,
    fontSize: 13,
    height: 1.4,
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.gilt,
  );

  static TextStyle get aboutBody => TextStyle(
    fontFamily: sansFamily,
    fontSize: 13,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get actionLabel => TextStyle(
    fontFamily: sansFamily,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get actionLabelPray => TextStyle(
    fontFamily: sansFamily,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.gilt,
  );

  static TextStyle get textSizeControl => TextStyle(
    fontFamily: serifFamily,
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.greyWarm,
  );

  static TextStyle get backGlyph => TextStyle(
    fontFamily: sansFamily,
    fontSize: 22,
    height: 1,
    fontWeight: FontWeight.w400,
    color: AppColors.gilt,
  );

  static TextStyle get backLabel => TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: AppColors.gilt,
  );

  static TextStyle get queryText => TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static TextStyle get clearGlyph => TextStyle(
    fontFamily: sansFamily,
    fontSize: 10,
    height: 1,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get resultDescription => TextStyle(
    fontFamily: sansFamily,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get resultDescriptionMatch => TextStyle(
    fontFamily: sansFamily,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static TextStyle get suggestionChip => TextStyle(
    fontFamily: serifFamily,
    fontSize: 14,
    height: 1.3,
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.inkSoft,
  );

  static TextStyle get searchPlaceholder => TextStyle(
    fontFamily: sansFamily,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get numeral => TextStyle(
    fontFamily: serifFamily,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w400,
    fontVariations: _wght(400),
    color: AppColors.gilt,
  );

  static TextStyle get rowTitle => TextStyle(
    fontFamily: serifFamily,
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w500,
    fontVariations: _wght(500),
    color: AppColors.ink,
  );

  static TextStyle get rowSubtitle => TextStyle(
    fontFamily: sansFamily,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get rowCount => TextStyle(
    fontFamily: sansFamily,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  static TextStyle get meta => TextStyle(
    fontFamily: sansFamily,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: AppColors.greyWarm,
  );

  /// Section labels: sentence case, never capitals (1.2.0).
  static TextStyle get eyebrow => TextStyle(
    fontFamily: sansFamily,
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: AppColors.gilt,
  );
}

class AppSpacing {
  const AppSpacing._();

  static const double pagePadding = 16;
  static const double cardPadding = 12;
  static const double scrollTopPadding = 8;

  static const double radiusCard = 8;
  static const double radiusChip = 20;
  static const double radiusIndicator = 2;

  static const double gap2 = 2;
  static const double gap4 = 4;
  static const double gap6 = 6;
  static const double gap8 = 8;
  static const double gap12 = 12;
  static const double gap16 = 16;
  static const double gap24 = 24;
  static const double gap32 = 32;
  static const double gap40 = 40;

  static const double hairlineWidth = 1;
  static const double ribbonWidth = 3;
  static const double seasonDotSize = 6;
  static const double iconSize = 20;
  static const double hitTarget = 44;

  static const double searchFieldHeight = 44;
  static const double searchIconSize = 16;
  static const double numeralColumnWidth = 26;
  static const double rowPaddingV = 12;

  static const double settingsRowHeight = 52;
  static const double settingsRowPadTop = 12;
  static const double settingsRowPadBottom = 8;

  static const double stepperTrackWidth = 132;
  static const double stepperTrackHeight = 32;
  static const double stepperZoneWidth = 64;
  static const double stepperZoneHeight = 28;
  static const double stepperInset = 2;
  static const double stepDotSize = 4;
  static const double stepDotGap = 6;
  static const double radiusDot = 2;

  static const double switchTrackWidth = 44;
  static const double switchTrackHeight = 26;
  static const double switchThumbSize = 22;
  static const double switchThumbInset = 2;
  static const double switchRadius = 13;

  static const double segmentTrackHeight = 40;
  static const double segmentInset = 3;
  static const double radiusSegment = 8;
  static const double radiusSegmentThumb = 6;

  static const double segmentThumbHeight =
      segmentTrackHeight - 2 * (hairlineWidth + segmentInset);

  static const double segmentThumbInset = hairlineWidth + segmentInset;

  static const Duration segmentSlide = Duration(milliseconds: 200);

  static const double segmentShadowBlur = 3;
  static const Offset segmentShadowOffset = Offset(0, 1);

  static const double sheetRowHeight = 52;
  static const double radiusSheet = 8;
  static const double swipeActionWidth = 88;
  static const double intentionMarkSize = 6;
  static const double emptyStateTopGap = 56;

  static const double washDiameter = 480;
  static const double washCentreY = 176;
  static const double glowDiameter = 120;
  static const double flameTop = 160;
  static const double flameWidth = 14;
  static const double flameHeight = 22;
  static const double flameBlurSigma = 0.4;
  static const double wickWidth = 2;
  static const double wickHeight = 5;
  static const double prayBlockTop = 280;
  static const double prayBlockPaddingH = 32;
  static const double prayBlockMaxWidth = 326;
  static const double prayActionsBottom = 32;

  static const double actionIconSize = 18;

  static const Duration snackBarDuration = Duration(seconds: 3);
  static const double giltRuleWidth = 2;

  static const double dropCapSlack = 4;

  static const double backRowHeight = 44;

  static const Duration pageFade = Duration(milliseconds: 160);

  static const Duration spokenFade = Duration(milliseconds: 180);

  static const double clearButtonSize = 16;
  static const double emptyStateTopPadding = 56;
  static const double emptyStateSidePadding = 32;

  static const double chipHeight = 36;
  static const double chipPaddingH = 14;

  static const double navRowHeight = 50;
  static const double navBottomPadding = 5;

  static const double homeIndicatorWidth = 120;
  static const double homeIndicatorHeight = 4;

  static const double gearOffsetX = 10;
  static const double gearOffsetY = 6;
}
