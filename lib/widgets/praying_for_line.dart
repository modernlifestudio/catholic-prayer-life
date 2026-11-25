import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/intentions_controller.dart';
import '../data/app_storage.dart';
import '../data/review_prompt.dart';
import '../models/intention.dart';
import '../screens/candle_screen.dart';

/// "Praying for {name}": one quiet line at the end of a prayer. Tapping it
/// lights a candle for that intention. Shows nothing when there are no
/// open intentions. With several (Complete), it rotates one per prayer.
class PrayingForLine extends StatelessWidget {
  const PrayingForLine({super.key, required this.slot, this.center = false});

  /// Which open intention to show (taken from [nextSlot] once per prayer).
  final int slot;
  final bool center;

  /// Advances the rotation and returns the slot for the prayer being shown.
  static int nextSlot() {
    final int i = AppStorage.ribbonIndex;
    AppStorage.setRibbonIndex(i + 1);
    return i;
  }

  @override
  Widget build(BuildContext context) {
    final IntentionsController store = IntentionsScope.of(context);
    final Intention? intention = store.nextForRibbon(index: slot);
    if (intention == null) return const SizedBox.shrink();
    return Semantics(
      button: true,
      child: InkWell(
        key: const Key('praying-for'),
        onTap: () {
          store.light(intention.name);
          recordCandleLit(DateTime.now());
          Navigator.of(
            context,
            rootNavigator: true,
          ).push(CandleScreen.route(intention.name));
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap12),
          child: Row(
            mainAxisSize: center ? MainAxisSize.min : MainAxisSize.max,
            mainAxisAlignment:
                center ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.local_fire_department_outlined,
                  size: 16, color: AppColors.gilt),
              const SizedBox(width: AppSpacing.gap6),
              Flexible(
                child: Text(
                  AppStrings.prayingFor(intention.name),
                  style: AppTextStyles.secondary,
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
