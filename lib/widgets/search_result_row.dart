import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/ui_copy.dart';
import '../data/prayer_repository.dart';
import '../data/content_l10n.dart';
import 'eyebrow_label.dart';

class SearchResultRow extends StatelessWidget {
  const SearchResultRow({
    super.key,
    required this.category,
    required this.title,
    required this.description,
    required this.query,
    this.onTap,
    this.showDivider = true,
    this.locked = false,
  });

  /// Shows a small lock: the prayer is part of Prayer Life Complete.
  final bool locked;

  final String category;
  final String title;
  final String description;

  final String query;

  final VoidCallback? onTap;

  final bool showDivider;

  static const int _minHighlightLength = 3;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.rowPaddingV,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Book section names are English only, so they are not
                // shown in other languages (1.2.0 UX audit).
                if (UiCopy.code == 'en') ...<Widget>[
                  EyebrowLabel(ContentL10n.needName(category)),
                  const SizedBox(height: AppSpacing.gap4),
                ],
                Row(
                  children: <Widget>[
                    Expanded(child: Text(title, style: AppTextStyles.rowTitle)),
                    if (locked)
                      Semantics(
                        label: AppStrings.lockedLabel,
                        child: Icon(
                          Icons.lock_outline,
                          size: 16,
                          color: AppColors.greyWarm,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gap2),
                Text.rich(
                  TextSpan(children: _describe()),
                  style: AppTextStyles.resultDescription,
                ),
              ],
            ),
          ),
          if (showDivider)
            Divider(
              height: AppSpacing.hairlineWidth,
              thickness: AppSpacing.hairlineWidth,
              color: AppColors.hairline,
            ),
        ],
      ),
    );
  }

  List<TextSpan> _describe() {
    final List<String> terms = PrayerRepository.queryTerms(
      query,
    ).where((String t) => t.length >= _minHighlightLength).toList();
    if (terms.isEmpty) {
      return <TextSpan>[
        TextSpan(text: description, style: AppTextStyles.resultDescription),
      ];
    }

    final String haystack = description.toLowerCase();
    final List<({int start, int end})> hits = <({int start, int end})>[];
    for (final String term in terms) {
      int from = 0;
      while (true) {
        final int at = haystack.indexOf(term, from);
        if (at < 0) break;
        hits.add((start: at, end: at + term.length));
        from = at + term.length;
      }
    }
    if (hits.isEmpty) {
      return <TextSpan>[
        TextSpan(text: description, style: AppTextStyles.resultDescription),
      ];
    }
    hits.sort((a, b) => a.start.compareTo(b.start));

    final List<TextSpan> spans = <TextSpan>[];
    int cursor = 0;
    for (final ({int start, int end}) hit in hits) {
      if (hit.end <= cursor) continue;
      final int start = hit.start < cursor ? cursor : hit.start;
      if (start > cursor) {
        spans.add(
          TextSpan(
            text: description.substring(cursor, start),
            style: AppTextStyles.resultDescription,
          ),
        );
      }
      spans.add(
        TextSpan(
          text: description.substring(start, hit.end),
          style: AppTextStyles.resultDescriptionMatch,
        ),
      );
      cursor = hit.end;
    }
    if (cursor < description.length) {
      spans.add(
        TextSpan(
          text: description.substring(cursor),
          style: AppTextStyles.resultDescription,
        ),
      );
    }
    return spans;
  }
}
