import 'package:flutter/material.dart';

import '../core/app_assets.dart';
import '../core/day_clock.dart';
import '../core/liturgical_theme.dart';
import 'liturgical_look.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/strings_130.dart';
import 'app_icon.dart';

class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static List<({Widget Function(Color tint) icon, String label})> get _tabs =>
      <({Widget Function(Color tint) icon, String label})>[
        (icon: _cross, label: AppStrings.tabToday),
        (icon: _book, label: S130.t('tabPray')),
        (icon: _candle, label: S130.t('tabCandles')),
        (
          icon: _bookmark,
          label: [AppStrings.tabSaved, AppStrings.tabFind].join('/'),
        ),
      ];

  static Widget _cross(Color tint) =>
      AppIcon(AppAssets.crossGlyph, size: AppSpacing.iconSize, color: tint);

  static Widget _book(Color tint) =>
      Icon(Icons.menu_book_outlined, size: AppSpacing.iconSize, color: tint);

  static Widget _candle(Color tint) => Icon(
    Icons.local_fire_department_outlined,
    size: AppSpacing.iconSize,
    color: tint,
  );

  static Widget _bookmark(Color tint) =>
      Icon(Icons.bookmark_border, size: AppSpacing.iconSize, color: tint);

  @override
  Widget build(BuildContext context) {
    final LiturgicalPalette look = LiturgicalTheme.paletteFor(
      DayClock.instance.now(),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: look.background,
        border: Border(
          top: BorderSide(
            color: look.line,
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
                  final Color tint = active ? look.accent : look.muted;

                  return Expanded(
                    child: InkWell(
                      key: Key('tab-$i'),
                      onTap: () => onTap(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          _tabs[i].icon(tint),
                          const SizedBox(height: AppSpacing.gap4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _tabs[i].label,
                              maxLines: 1,
                              style: AppTextStyles.tabLabel.copyWith(
                                color: tint,
                                fontFamily: LookText.sans,
                              ),
                            ),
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
