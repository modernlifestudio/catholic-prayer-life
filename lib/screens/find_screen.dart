import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/strings_130.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../data/prayer_repository.dart';
import '../models/section.dart';
import 'section_detail_screen.dart';
import '../widgets/app_search_field.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/season_ribbon.dart';
import '../widgets/section_row.dart';
import '../data/prayer_l10n.dart';
import 'search_screen.dart';

class FindScreen extends StatefulWidget {
  const FindScreen({super.key, this.showTitle = true});

  final bool showTitle;

  @override
  State<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends State<FindScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            const SeasonRibbon(),
            Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pagePadding,
                      AppSpacing.scrollTopPadding,
                      AppSpacing.pagePadding,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _header(),
                        const SizedBox(height: AppSpacing.gap16),
                        AppSearchField(
                          AppStrings.searchHint,
                          onTap: _openSearch,
                        ),
                        const SizedBox(height: AppSpacing.gap32),
                        PrayerLibrarySection(label: AppStrings.secByNeed),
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

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SearchScreen(initialQuery: ''),
      ),
    );
  }

  Widget _header() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (widget.showTitle) ...<Widget>[
          Text(AppStrings.findTitle, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.gap2),
        ],
        Text(
          AppStrings.findMeta(
            PrayerRepository.allPrayers.length,
            PrayerRepository.activeSections.length,
          ),
          style: AppTextStyles.meta,
        ),
      ],
    );
  }
}

/// The prayer library, shared by Pray and Saved/Find.
class PrayerLibrarySection extends StatelessWidget {
  const PrayerLibrarySection({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        EyebrowLabel(label ?? S130.t('library')),
        const SizedBox(height: AppSpacing.gap4),
        ..._sectionRows(context),
      ],
    );
  }

  List<Widget> _sectionRows(BuildContext context) {
    final List<Section> sections = PrayerRepository.activeSections;
    return List<Widget>.generate(sections.length, (int i) {
      final Section section = sections[i];
      return SectionRow(
        numeral: section.numeral,
        name: PrayerL10n.chapter(section.name),
        subtitle: PrayerL10n.sectionSubtitle(section, essential: i == 0),
        count: section.count,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SectionDetailScreen(
              section: section,
              originLabel: AppStrings.backFind,
            ),
          ),
        ),
        showDivider: i != sections.length - 1,
      );
    });
  }
}
