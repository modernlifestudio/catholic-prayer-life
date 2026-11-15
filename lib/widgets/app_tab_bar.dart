import 'package:flutter/material.dart';

import '../core/app_assets.dart';
import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import 'app_icon.dart';

class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<({Widget Function(Color tint) icon, String label})> _tabs =
      <({Widget Function(Color tint) icon, String label})>[
        (icon: _cross, label: AppStrings.tabToday),
        (icon: _search, label: AppStrings.tabFind),
        (icon: _bookmark, label: AppStrings.tabSaved),
      ];

  static Widget _cross(Color tint) =>
      AppIcon(AppAssets.crossGlyph, size: AppSpacing.iconSize, color: tint);

  static Widget _search(Color tint) =>
      Icon(Icons.search, size: AppSpacing.iconSize, color: tint);

  static Widget _bookmark(Color tint) =>
      Icon(Icons.bookmark_border, size: AppSpacing.iconSize, color: tint);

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
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Row(
                children: List<Widget>.generate(_tabs.length, (int i) {
                  final bool active = i == currentIndex;
                  final Color tint = active
                      ? AppColors.gilt
                      : AppColors.greyWarm;

                  return Expanded(
                    child: InkWell(
                      onTap: () => onTap(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          _tabs[i].icon(tint),
                          const SizedBox(height: AppSpacing.gap4),
                          Text(
                            _tabs[i].label,
                            style: AppTextStyles.tabLabel.copyWith(color: tint),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.navBottomPadding),
        ],
      ),
    );
  }
}
