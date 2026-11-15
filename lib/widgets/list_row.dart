import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';

class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.accentColor,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pagePadding,
          vertical: AppSpacing.gap16,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (accentColor != null) ...<Widget>[
              Container(width: 2, height: 28, color: accentColor),
              const SizedBox(width: AppSpacing.gap16),
            ],
            if (leading != null) ...<Widget>[
              leading!,
              const SizedBox(width: AppSpacing.gap16),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppTextStyles.heading),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.gap4),
                    Text(subtitle!, style: AppTextStyles.secondary),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: AppSpacing.gap8),
              trailing!,
            ] else if (onTap != null)
              Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.greyWarm,
              ),
          ],
        ),
      ),
    );
  }
}
