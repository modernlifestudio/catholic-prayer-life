import 'package:flutter/material.dart';

import 'search_result_row.dart';

class SavedPrayerRow extends StatelessWidget {
  const SavedPrayerRow({
    super.key,
    required this.category,
    required this.title,
    required this.source,
    this.onTap,
    this.showDivider = true,
  });

  final String category;
  final String title;
  final String source;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return SearchResultRow(
      category: category,
      title: title,
      description: source,
      query: '',
      onTap: onTap,
      showDivider: showDivider,
    );
  }
}
