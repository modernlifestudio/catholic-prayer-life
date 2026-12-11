import 'package:flutter/material.dart';

import '../data/prayer_l10n.dart';

import '../core/entitlement.dart';
import '../data/free_tier.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../data/prayer_repository.dart';
import '../models/need.dart';
import '../models/prayer.dart';
import '../models/search_result.dart';
import '../widgets/app_search_field.dart';
import '../widgets/empty_state_block.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/search_result_row.dart';
import '../widgets/season_ribbon.dart';
import '../widgets/suggestion_chip.dart';
import 'prayer_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery ?? '',
  );

  late List<SearchResult> _results = _find(_controller.text);

  static List<SearchResult> _find(String query) =>
      FreeTier.withTopicLead(PrayerRepository.search(query), query);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _runSearch(String query) {
    setState(() => _results = _find(query));
  }

  void _setQuery(String query) {
    _controller.text = query;
    _runSearch(query);
  }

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
                        AppSearchField.editable(
                          AppStrings.searchHint,
                          controller: _controller,
                          onChanged: _runSearch,
                          onClear: () => _setQuery(''),
                        ),
                        const SizedBox(height: AppSpacing.gap24),
                        if (_results.isEmpty) ...<Widget>[
                          _emptyState(),
                          const SizedBox(height: AppSpacing.gap40),
                        ] else ...<Widget>[
                          ..._resultList(),
                          const SizedBox(height: AppSpacing.gap24),
                        ],
                        EyebrowLabel(AppStrings.secPlainly),
                        const SizedBox(height: AppSpacing.gap12),
                        _suggestions(),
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

  List<Widget> _resultList() {
    return <Widget>[
      EyebrowLabel(AppStrings.searchResultsMetaFor(_results.length)),
      const SizedBox(height: AppSpacing.gap4),
      ..._results.map(
        (SearchResult r) => SearchResultRow(
          category: r.category,
          title: PrayerL10n.title(r.prayer),
          description: r.description,
          query: _controller.text,
          locked:
              !Entitlement.instance.isComplete && !FreeTier.isFree(r.prayer),
          onTap: () => _openResult(r),
        ),
      ),
    ];
  }

  void _openResult(SearchResult result) {
    final Prayer prayer = result.prayer;
    final ({Need need, int index})? located = PrayerRepository.locate(
      PrayerRepository.payloadFor(prayer),
    );

    final Need need =
        located?.need ??
        Need(
          name: prayer.category,
          description: prayer.attribution,
          prayers: <Prayer>[prayer],
        );

    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => PrayerDetailScreen(
          need: need,
          initialIndex: located?.index ?? 0,
          originLabel: AppStrings.backSearch,
        ),
      ),
    );
  }

  Widget _emptyState() {
    return EmptyStateBlock(
      line: AppStrings.emptyLine,
      prompt: AppStrings.emptyPrompt,
    );
  }

  Widget _suggestions() {
    return Wrap(
      spacing: AppSpacing.gap8,
      runSpacing: AppSpacing.gap8,
      children: <Widget>[
        SuggestionChip(
          AppStrings.chipMoney,
          onTap: () => _setQuery(AppStrings.chipMoney),
        ),
        SuggestionChip(
          AppStrings.chipIll,
          onTap: () => _setQuery(AppStrings.chipIll),
        ),
      ],
    );
  }
}
