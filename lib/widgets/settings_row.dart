import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

class SettingsRow extends StatelessWidget {
  const SettingsRow(
    this.label, {
    super.key,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.tall = false,
  });

  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  final bool enabled;

  final bool tall;

  Widget _title() {
    if (subtitle == null || subtitle!.isEmpty) {
      return Text(label, style: AppTextStyles.settingsLabel);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppTextStyles.settingsLabel),
        const SizedBox(height: AppSpacing.gap2),
        Text(subtitle!, style: AppTextStyles.secondary),
      ],
    );
  }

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
            // At large accessibility text sizes the control goes under the
            // label instead of squeezing it (1.2.0 UX audit).
            child:
                MediaQuery.textScalerOf(context).scale(10) > 14 &&
                    trailing != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _title(),
                      const SizedBox(height: AppSpacing.gap8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: trailing!,
                      ),
                    ],
                  )
                : LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints box) => Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(child: _title()),
                        if (trailing != null) ...<Widget>[
                          const SizedBox(width: AppSpacing.gap12),
                          // A long value (a calendar name, a language) wraps
                          // instead of pushing the row off the screen.
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: box.maxWidth * 0.6,
                            ),
                            child: trailing!,
                          ),
                        ],
                      ],
                    ),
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

/// A value shown at the end of a settings row, optionally with a chevron.
/// Wraps onto a second line rather than overflowing.
class SettingsValue extends StatelessWidget {
  const SettingsValue(this.text, {super.key, this.chevron = false});

  final String text;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(
          child: Text(
            text,
            style: AppTextStyles.settingsValue,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (chevron) ...<Widget>[
          const SizedBox(width: AppSpacing.gap8),
          const SettingsChevron(),
        ],
      ],
    );
  }
}
