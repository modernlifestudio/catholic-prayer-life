import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/ui_copy.dart';
import '../core/app_text_styles.dart';
import '../core/s12.dart';
import '../data/intention_extras.dart';
import '../widgets/candle_flame.dart';

/// Full-screen candle lit for someone: the same flame as Pray mode.
class CandleScreen extends StatefulWidget {
  const CandleScreen({super.key, this.name});

  final String? name;

  static const Duration _fade = Duration(milliseconds: 250);

  static Route<void> route([String? name]) {
    return PageRouteBuilder<void>(
      transitionDuration: _fade,
      reverseTransitionDuration: _fade,
      pageBuilder: (_, _, _) => CandleScreen(name: name),
      transitionsBuilder: (_, Animation<double> animation, _, Widget child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }

  @override
  State<CandleScreen> createState() => _CandleScreenState();
}

class _CandleScreenState extends State<CandleScreen>
    with SingleTickerProviderStateMixin {
  static const Duration _flicker = Duration(milliseconds: 2800);
  static const double _glowRest = 0.18;

  /// How much bigger the flame is than on the Pray screen.
  static const double _scale = 5;
  static const double _washScale = 3;

  AnimationController? _flame;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) return;
    _flame ??= AnimationController(vsync: this, duration: _flicker)..repeat();
  }

  @override
  void dispose() {
    _flame?.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final bool named = widget.name != null && widget.name!.trim().isNotEmpty;
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: Stack(
        children: <Widget>[
          GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _close,
        onVerticalDragEnd: (DragEndDetails d) {
          if ((d.primaryVelocity ?? 0) > 0) _close();
        },
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            // A big candle in the middle of the screen, name beneath it.
            final double blockHeight =
                (AppSpacing.flameHeight + AppSpacing.wickHeight) * _scale;
            final double flameTop = box.maxHeight * 0.38 - blockHeight / 2;
            final double flameCentre =
                flameTop + AppSpacing.flameHeight * _scale / 2;

            return Stack(
              children: <Widget>[
                WarmWash(scale: _washScale, centreY: flameCentre),
                FlameMark(
                  controller: _flame,
                  glowRest: _glowRest,
                  scale: _scale,
                  top: flameTop,
                ),
                Positioned(
                  top: flameTop + blockHeight + AppSpacing.gap40,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.prayBlockPaddingH,
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          named
                              ? AppStrings.candleLitFor(widget.name!)
                              : '',
                          style: AppTextStyles.prayLine,
                          textAlign: TextAlign.center,
                        ),
                        // For the departed, the Church's ancient prayer.
                        if (named &&
                            IntentionExtras.category(widget.name!) ==
                                'catDeparted') ...<Widget>[
                          const SizedBox(height: AppSpacing.gap16),
                          Text(
                            S12.t('eternalRest'),
                            key: const Key('candle-eternal-rest'),
                            style: AppTextStyles.body,
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.gap24),
                        Text(
                          S12.t('candleNote'),
                          key: const Key('candle-note'),
                          style: AppTextStyles.label,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: AppSpacing.prayActionsBottom,
                  child: Center(
                    child: Text(
                      AppStrings.actAmen,
                      style: AppTextStyles.prayAmen,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Semantics(
                label: UiCopy.t('candleLabel'),
                button: true,
                child: TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: _close,
                  child: Text(UiCopy.t('close')),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
