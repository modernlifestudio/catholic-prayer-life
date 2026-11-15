import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  static const Duration _slide = Duration(milliseconds: 150);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: SizedBox(
          width: AppSpacing.hitTarget,
          height: AppSpacing.hitTarget,
          child: Center(
            child: AnimatedContainer(
              duration: _slide,
              curve: Curves.easeOut,
              width: AppSpacing.switchTrackWidth,
              height: AppSpacing.switchTrackHeight,
              padding: const EdgeInsets.all(AppSpacing.switchThumbInset),
              decoration: BoxDecoration(
                color: value ? AppColors.seasonOrdinary : AppColors.hairline,
                borderRadius: BorderRadius.circular(AppSpacing.switchRadius),
              ),
              child: AnimatedAlign(
                duration: _slide,
                curve: Curves.easeOut,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: AppSpacing.switchThumbSize,
                  height: AppSpacing.switchThumbSize,
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
