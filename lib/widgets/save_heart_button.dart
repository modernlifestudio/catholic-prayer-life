import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

class SaveHeartButton extends StatelessWidget {
  const SaveHeartButton({super.key, required this.isSaved, this.onTap});

  final bool isSaved;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: isSaved,
      label: AppStrings.saveTooltip,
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
            ],
          ),
        ),
      ),
    );
  }
}
