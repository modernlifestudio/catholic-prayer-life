import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/strings_123.dart';

class SaveHeartButton extends StatelessWidget {
  const SaveHeartButton({
    super.key,
    required this.isSaved,
    this.onTap,
    this.locked = false,
  });

  final bool isSaved;
  final VoidCallback? onTap;

  /// 1.2.3 (QA TC-11): favourites are part of Prayer Life Complete. A small
  /// lock on the heart says so before the tap, so the unlock sheet is never
  /// a surprise.
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: isSaved,
      label: locked
          ? '${AppStrings.saveTooltip}. ${S123.t('paidOnly')}'
          : AppStrings.saveTooltip,
      child: InkResponse(
        onTap: onTap,
        radius: AppSpacing.hitTarget / 2,
        child: SizedBox(
          width: AppSpacing.hitTarget,
          height: AppSpacing.hitTarget,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              if (isSaved)
                Icon(
                  Icons.favorite,
                  size: AppSpacing.actionIconSize,
                  color: AppColors.gilt,
                ),
              Icon(
                Icons.favorite_border,
                size: AppSpacing.actionIconSize,
                color: isSaved ? AppColors.gilt : AppColors.greyWarm,
              ),
              if (locked)
                Positioned(
                  right: 6,
                  bottom: 7,
                  child: Container(
                    key: const Key('heart-lock'),
                    padding: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.lock, size: 10, color: AppColors.gilt),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
