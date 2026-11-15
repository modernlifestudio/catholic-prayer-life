import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';

class WarmWash extends StatelessWidget {
  final double scale;

  /// Vertical centre of the wash; defaults to the Pray-screen position.
  final double? centreY;
  const WarmWash({super.key, this.scale = 1, this.centreY});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    return Positioned(
      left: width / 2 - (AppSpacing.washDiameter * scale) / 2,
      top:
          (centreY ?? AppSpacing.washCentreY) -
          (AppSpacing.washDiameter * scale) / 2,
      width: AppSpacing.washDiameter * scale,
      height: AppSpacing.washDiameter * scale,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              AppColors.washWarm.withValues(alpha: 0.10),
              AppColors.washWarm.withValues(alpha: 0.04),
              AppColors.washWarm.withValues(alpha: 0),
            ],
            stops: const <double>[0.0, 0.45, 0.70],
          ),
        ),
      ),
    );
  }
}

class FlameMark extends StatelessWidget {
  final double scale;

  /// Top of the flame; defaults to the Pray-screen position.
  final double? top;
  const FlameMark({
    super.key,
    required this.controller,
    required this.glowRest,
    this.scale = 1,
    this.top,
  });

  final AnimationController? controller;
  final double glowRest;

  static final Animatable<double> _scaleY =
      TweenSequence<double>(<TweenSequenceItem<double>>[
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 1.00, end: 1.06),
          weight: 35,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 1.06, end: 0.97),
          weight: 25,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.97, end: 1.00),
          weight: 40,
        ),
      ]).chain(CurveTween(curve: Curves.easeInOut));

  static final Animatable<double> _shiftX =
      TweenSequence<double>(<TweenSequenceItem<double>>[
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.0, end: 0.5),
          weight: 35,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.5, end: -0.5),
          weight: 25,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: -0.5, end: 0.0),
          weight: 40,
        ),
      ]).chain(CurveTween(curve: Curves.easeInOut));

  static final Animatable<double> _glow =
      TweenSequence<double>(<TweenSequenceItem<double>>[
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.18, end: 0.22),
          weight: 35,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.22, end: 0.16),
          weight: 25,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.16, end: 0.18),
          weight: 40,
        ),
      ]).chain(CurveTween(curve: Curves.easeInOut));

  @override
  Widget build(BuildContext context) {
    final AnimationController? c = controller;
    if (c == null) return _mark(scale: scale, scaleY: 1, shiftX: 0, glow: glowRest);

    return AnimatedBuilder(
      animation: c,
      builder: (_, _) => _mark(
        scale: scale,
        scaleY: _scaleY.evaluate(c),
        shiftX: _shiftX.evaluate(c),
        glow: _glow.evaluate(c),
      ),
    );
  }

  Widget _mark({
    required double scale,
    required double scaleY,
    required double shiftX,
    required double glow,
  }) {
    return Positioned(
      top: top ?? AppSpacing.flameTop,
      left: 0,
      right: 0,
      child: SizedBox(
        height: (AppSpacing.flameHeight + AppSpacing.wickHeight) * scale,
        child: Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned(
              top: (AppSpacing.flameHeight * scale) / 2 -
                  (AppSpacing.glowDiameter * scale) / 2,
              child: IgnorePointer(
                child: Container(
                  width: AppSpacing.glowDiameter * scale,
                  height: AppSpacing.glowDiameter * scale,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: <Color>[
                        AppColors.washWarm.withValues(alpha: glow),
                        AppColors.washWarm.withValues(alpha: 0),
                      ],
                      stops: const <double>[0.0, 0.65],
                    ),
                  ),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Transform.translate(
                  offset: Offset(shiftX, 0),
                  child: Transform.scale(
                    scaleY: scaleY,
                    alignment: Alignment.bottomCenter,
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(
                        sigmaX: AppSpacing.flameBlurSigma * scale,
                        sigmaY: AppSpacing.flameBlurSigma * scale,
                      ),
                      child: Container(
                        width: AppSpacing.flameWidth * scale,
                        height: AppSpacing.flameHeight * scale,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.elliptical(
                              AppSpacing.flameWidth * scale * 0.5,
                              AppSpacing.flameHeight * scale * 0.5,
                            ),
                            topRight: Radius.elliptical(
                              AppSpacing.flameWidth * scale * 0.5,
                              AppSpacing.flameHeight * scale * 0.5,
                            ),
                            bottomLeft: Radius.elliptical(
                              AppSpacing.flameWidth * scale * 0.45,
                              AppSpacing.flameHeight * scale * 0.45,
                            ),
                            bottomRight: Radius.elliptical(
                              AppSpacing.flameWidth * scale * 0.45,
                              AppSpacing.flameHeight * scale * 0.45,
                            ),
                          ),
                          gradient: RadialGradient(
                            center: const Alignment(0, 0.5),
                            colors: <Color>[
                              AppColors.flameCore,
                              AppColors.flameEdge,
                              AppColors.flameEdge.withValues(alpha: 0.4),
                            ],
                            stops: const <double>[0.0, 0.55, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: AppSpacing.wickWidth * scale,
                  height: AppSpacing.wickHeight * scale,
                  color: AppColors.wick,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
