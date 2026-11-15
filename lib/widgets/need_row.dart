import 'package:flutter/material.dart';

import 'section_row.dart';

class NeedRow extends StatelessWidget {
  const NeedRow({
    super.key,
    required this.name,
    required this.description,
    required this.count,
    this.onTap,
    this.showDivider = true,
  });

  final String name;
  final String description;
  final int count;
  final VoidCallback? onTap;

  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return SectionRow(
      name: name,
      subtitle: description,
      count: count,
      onTap: onTap,
      showDivider: showDivider,
    );
  }
}
