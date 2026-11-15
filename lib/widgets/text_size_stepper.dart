import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

class TextSizeStepper extends StatelessWidget {
  const TextSizeStepper({
    super.key,
    required this.step,
    required this.steps,
    required this.onChanged,
  });

  final int step;

  final int steps;

  final ValueChanged<int> onChanged;

  bool get _canShrink => step > 0;
  bool get _canGrow => step < steps - 1;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        SizedBox(
          width: AppSpacing.stepperTrackWidth,
          height: AppSpacing.hitTarget,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              _track(),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _zone(
                      enabled: _canShrink,
                      onTap: () => onChanged(step - 1),
                      semanticLabel: AppStrings.stepperSmaller,
                    ),
                  ),
                  Expanded(
                    child: _zone(
                      enabled: _canGrow,
                      onTap: () => onChanged(step + 1),
                      semanticLabel: AppStrings.stepperLarger,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.gap4),
        _dots(),
      ],
    );
  }

  Widget _track() {
    return Container(
      width: AppSpacing.stepperTrackWidth,
      height: AppSpacing.stepperTrackHeight,
      padding: const EdgeInsets.all(
        AppSpacing.stepperInset - AppSpacing.hairlineWidth,
      ),
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(
          color: AppColors.hairline,
          width: AppSpacing.hairlineWidth,
        ),
      ),
      child: Row(
        children: <Widget>[
          _glyph(AppTextStyles.stepperSmall, _canShrink),
          _glyph(AppTextStyles.stepperLarge, _canGrow),
        ],
      ),
    );
  }

  Widget _glyph(TextStyle style, bool enabled) {
    return SizedBox(
      width: AppSpacing.stepperZoneWidth,
      height: AppSpacing.stepperZoneHeight,
      child: Center(
        child: Text(
          AppStrings.stepperGlyph,
          style: style.copyWith(
            color: enabled ? AppColors.ink : AppColors.greyWarm,
          ),
        ),
      ),
    );
  }

  Widget _zone({
    required bool enabled,
    required VoidCallback onTap,
    required String semanticLabel,
  }) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: const SizedBox(height: AppSpacing.hitTarget),
      ),
    );
  }

  Widget _dots() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(steps, (int i) {
        return Padding(
          padding: EdgeInsets.only(
            right: i == steps - 1 ? 0 : AppSpacing.stepDotGap,
          ),
          child: Container(
            width: AppSpacing.stepDotSize,
            height: AppSpacing.stepDotSize,
            decoration: BoxDecoration(
              color: i == step ? AppColors.ink : AppColors.hairline,
              borderRadius: BorderRadius.circular(AppSpacing.radiusDot),
            ),
          ),
        );
      }),
    );
  }
}
