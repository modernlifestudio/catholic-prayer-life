import 'package:flutter/material.dart';

import '../data/prayer_l10n.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../data/advent_christmas.dart';
import '../models/need.dart';
import '../models/section.dart';
import '../widgets/back_button_row.dart';
import '../widgets/empty_state_block.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/need_row.dart';
import '../widgets/season_ribbon.dart';
import '../data/content_l10n.dart';
import 'prayer_detail_screen.dart';

/// Seasonal Advent and Christmas prayers from the book library.
class AdventChristmasScreen extends StatelessWidget {
  const AdventChristmasScreen({
    super.key,
    required this.section,
    this.originLabel,
  });

  final Section section;

  final String? originLabel;

  static MaterialPageRoute<void> route({
    RouteSettings? settings,
    String? originLabel,
    List<Section>? library,
  }) {
    return MaterialPageRoute<void>(
      settings: settings ?? const RouteSettings(name: AdventChristmas.routeName),
      builder: (_) => AdventChristmasScreen(
        section: AdventChristmas.section(library)!,
        originLabel: originLabel,
      ),
    );
  }

  /// The same seasonal layout for another book collection (Lent & Easter).
  static MaterialPageRoute<void> sectionRoute(
    Section section, {
    required String name,
    String? originLabel,
  }) {
    return MaterialPageRoute<void>(
      settings: RouteSettings(name: name),
      builder: (_) =>
          AdventChristmasScreen(section: section, originLabel: originLabel),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            SeasonRibbon(color: AppColors.seasonAdvent),
            Column(
              children: <Widget>[
                BackButtonRow(
                  originLabel ?? AppStrings.actionBack,
                  onTap: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pagePadding,
                      AppSpacing.pagePadding,
                      AppSpacing.pagePadding,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(AppStrings.eyebrowSeason),
                        const SizedBox(height: AppSpacing.gap8),
                        Text(section.name, style: AppTextStyles.title),
                        const SizedBox(height: AppSpacing.gap2),
                        Text(
                          AppStrings.needsMeta(
                            section.needs.length,
                            section.prayersInNeeds,
                          ),
                          style: AppTextStyles.meta,
                        ),
                        const SizedBox(height: AppSpacing.gap16),
                        if (section.needs.isEmpty)
                          EmptyStateBlock(
                            line: AppStrings.emptySectionLine,
                            prompt: AppStrings.emptySectionPrompt,
                            linkLabel: AppStrings.emptySectionLink,
                            inlineLink: true,
                            onLinkTap: () => Navigator.of(context).pop(),
                          )
                        else
                          ..._needRows(context, section),
                        const SizedBox(height: AppSpacing.gap24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _needRows(BuildContext context, Section section) {
    return List<Widget>.generate(section.needs.length, (int i) {
      final Need need = section.needs[i];
      return NeedRow(
        name: ContentL10n.needName(need.name),
        description: PrayerL10n.needDescription(need),
        count: need.prayerCount,
        onTap: () => Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute<void>(
            builder: (_) => PrayerDetailScreen(
              need: need,
              originLabel: section.name,
            ),
          ),
        ),
        showDivider: i != section.needs.length - 1,
      );
    });
  }
}
