import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

class SettingsRow extends StatelessWidget {
  const SettingsRow(
    this.label, {
    super.key,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.tall = false,
  });

  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;

  final bool enabled;

  final bool tall;

  @override
  Widget build(BuildContext context) {
    final Widget row = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.settingsRowHeight,
          ),
          child: Padding(
            padding: EdgeInsets.only(
              top: AppSpacing.settingsRowPadTop,
              bottom: tall
                  ? AppSpacing.settingsRowPadBottom
                  : AppSpacing.settingsRowPadTop,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Text(label, style: AppTextStyles.settingsLabel),
                ),
                if (trailing != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.gap12),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
        Divider(
          height: AppSpacing.hairlineWidth,
          thickness: AppSpacing.hairlineWidth,
          color: AppColors.hairline,
        ),
      ],
    );

    if (!enabled) {
      return Opacity(opacity: 0.4, child: row);
    }

    return InkWell(onTap: onTap, child: row);
  }
}

class SettingsChevron extends StatelessWidget {
  const SettingsChevron({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(AppStrings.chevronGlyph, style: AppTextStyles.chevron);
  }
}
