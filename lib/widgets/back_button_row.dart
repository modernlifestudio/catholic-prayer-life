import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

class BackButtonRow extends StatelessWidget {
  const BackButtonRow(this.label, {super.key, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minWidth: AppSpacing.hitTarget,
            minHeight: AppSpacing.backRowHeight,
          ),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.gap8,
            horizontal: AppSpacing.pagePadding,
          ),
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Text(AppStrings.backGlyph, style: AppTextStyles.backGlyph),
              const SizedBox(width: AppSpacing.gap4),
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.backLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
