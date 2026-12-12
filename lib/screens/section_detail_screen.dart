import 'package:flutter/material.dart';
import '../data/unlock_moments.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/entitlement.dart';
import '../core/app_text_styles.dart';
import '../models/need.dart';
import '../models/section.dart';
import '../widgets/back_button_row.dart';
import '../widgets/empty_state_block.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/need_row.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/season_ribbon.dart';
import '../data/free_tier.dart';
import '../data/prayer_l10n.dart';
import 'prayer_detail_screen.dart';
import '../v12/hubs.dart';
import '../data/content_l10n.dart';

class SectionDetailScreen extends StatefulWidget {
  const SectionDetailScreen({
    super.key,
    required this.section,
    this.originLabel,
  });

  final Section section;

  final String? originLabel;

  @override
  State<SectionDetailScreen> createState() => _SectionDetailScreenState();
}

class _SectionDetailScreenState extends State<SectionDetailScreen> {
  @override
  void initState() {
    super.initState();
    Entitlement.instance.addListener(_onEntitlement);
  }

  @override
  void dispose() {
    Entitlement.instance.removeListener(_onEntitlement);
    super.dispose();
  }

  void _onEntitlement() {
    if (mounted) setState(() {});
  }

  Future<void> _openUnlock({required String leadTitle, required int count}) {
    return PaywallSheet.show(
      context,
      leadTitle: leadTitle,
      leadBody: AppStrings.needPaywallBody(count),
      reason: UnlockReason.prayer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Section section = widget.section;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            const SeasonRibbon(),
            Column(
              children: <Widget>[
                BackButtonRow(
                  widget.originLabel ?? AppStrings.actionBack,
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
                        EyebrowLabel(
                          AppStrings.sectionEyebrowFor(section.numeral),
                        ),
                        const SizedBox(height: AppSpacing.gap8),
                        Text(
                          PrayerL10n.chapter(section.name),
                          style: AppTextStyles.title,
                        ),
                        const SizedBox(height: AppSpacing.gap2),
                        Text(
                          AppStrings.needsMeta(
                            section.needs.length,
                            section.prayersInNeeds,
                          ),
                          style: AppTextStyles.meta,
                        ),
                        if (!Entitlement.instance.isComplete &&
                            FreeTier.sectionIsLocked(section)) ...<Widget>[
                          const SizedBox(height: AppSpacing.gap12),
                          GestureDetector(
                            key: const Key('section-unlock'),
                            onTap: () => _openUnlock(
                              leadTitle: PrayerL10n.chapter(section.name),
                              count: FreeTier.lockedInSection(section),
                            ),
                            child: Text(
                              AppStrings.needUnlock,
                              style: AppTextStyles.labelStrong.copyWith(
                                color: AppColors.gilt,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.gap16),
                        if (section.needs.isEmpty)
                          _emptyState()
                        else
                          ..._needRows(section),
                        ScriptureBlock(chapter: section.name),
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

  Widget _emptyState() {
    return EmptyStateBlock(
      line: AppStrings.emptySectionLine,
      prompt: AppStrings.emptySectionPrompt,
      linkLabel: AppStrings.emptySectionLink,
      inlineLink: true,
      onLinkTap: () => Navigator.of(context).pop(),
    );
  }

  List<Widget> _needRows(Section section) {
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
              originLabel: PrayerL10n.chapter(section.name),
            ),
          ),
        ),
        showDivider: i != section.needs.length - 1,
      );
    });
  }
}
