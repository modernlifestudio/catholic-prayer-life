import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';

class AppSegmentedControl extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.hitTarget,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          const double inset = AppSpacing.segmentThumbInset;
          final double segment =
              (constraints.maxWidth - inset * 2) / labels.length;

          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              _groove(),
              _pill(segment, inset),
              _targets(inset),
            ],
          );
        },
      ),
    );
  }

  Widget _groove() {
    return Center(
      child: Container(
        height: AppSpacing.segmentTrackHeight,
        decoration: BoxDecoration(
          color: AppColors.ivory,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSegment),
          border: Border.all(
            color: AppColors.hairline,
            width: AppSpacing.hairlineWidth,
          ),
        ),
      ),
    );
  }

  Widget _pill(double segment, double inset) {
    return AnimatedPositioned(
      duration: AppSpacing.segmentSlide,
      curve: Curves.easeOut,
      left: inset + selectedIndex * segment,
      width: segment,
      top: (AppSpacing.hitTarget - AppSpacing.segmentThumbHeight) / 2,
      height: AppSpacing.segmentThumbHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSegmentThumb),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: AppColors.liftShadow,
              blurRadius: AppSpacing.segmentShadowBlur,
              offset: AppSpacing.segmentShadowOffset,
            ),
          ],
        ),
      ),
    );
  }

  Widget _targets(double inset) {
    return Positioned(
      left: inset,
      right: inset,
      top: 0,
      bottom: 0,
      child: Row(
        children: List<Widget>.generate(labels.length, (int i) {
          final bool active = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(i),
              child: Center(
                child: Text(
                  labels[i],
                  style: active
                      ? AppTextStyles.segmentLabelActive
                      : AppTextStyles.segmentLabel,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
