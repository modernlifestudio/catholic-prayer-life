import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import 'app_icon.dart';

class AppAction {
  const AppAction({
    required this.glyph,
    required this.label,
    this.onTap,
    this.emphasised = false,
    this.anchorKey,
  });

  final GlobalKey? anchorKey;

  final String glyph;

  final String label;
  final VoidCallback? onTap;

  final bool emphasised;
}

class AppActionBar extends StatelessWidget {
  const AppActionBar(this.actions, {super.key});

  final List<AppAction> actions;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border(
          top: BorderSide(
            color: AppColors.hairline,
            width: AppSpacing.hairlineWidth,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            height: AppSpacing.navRowHeight,
            child: Row(
              children: actions.map((AppAction a) {
                final Color tint = a.emphasised
                    ? AppColors.gilt
                    : AppColors.greyWarm;
                return Expanded(
                  child: InkWell(
                    key: a.anchorKey,
                    onTap: a.onTap,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        AppIcon(
                          a.glyph,
                          size: AppSpacing.actionIconSize,
                          color: tint,
                        ),
                        const SizedBox(height: AppSpacing.gap4),
                        // Like the iOS tab bar, these labels grow only a
                        // little with Dynamic Type (1.2.0 UX audit).
                        MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.3,
                          child: Text(
                            a.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: a.emphasised
                                ? AppTextStyles.actionLabelPray
                                : AppTextStyles.actionLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.navBottomPadding),
        ],
      ),
    );
  }
}
