import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

class SwipeToRemove extends StatelessWidget {
  const SwipeToRemove({
    super.key,
    required this.itemKey,
    required this.onRemoved,
    required this.child,
  });

  final String itemKey;

  final VoidCallback onRemoved;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey<String>(itemKey),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemoved(),
      background: const ColoredBox(color: AppColors.swipeRemove),
      secondaryBackground: ColoredBox(
        color: AppColors.swipeRemove,
        child: Align(
          alignment: Alignment.centerRight,
          child: SizedBox(
            width: AppSpacing.swipeActionWidth,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  Icons.delete_outline,
                  size: AppSpacing.actionIconSize,
                  color: AppColors.paper,
                ),
                const SizedBox(height: AppSpacing.gap4),
                Text(
                  AppStrings.swipeRemove,
                  style: AppTextStyles.swipeActionLabel,
                ),
              ],
            ),
          ),
        ),
      ),
      child: child,
    );
  }
}
