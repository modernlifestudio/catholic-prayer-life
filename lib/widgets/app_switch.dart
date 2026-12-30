import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import 'liturgical_look.dart';

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  static const Duration _slide = Duration(milliseconds: 150);

  @override
  Widget build(BuildContext context) {
    final look = LookScope.maybeOf(context);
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
                color: value
                    ? (look?.accent ?? AppColors.seasonOrdinary)
                    : (look?.line ?? AppColors.hairline),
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
                    color: look == null
                        ? AppColors.paper
                        : (value ? look.card : look.muted),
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
