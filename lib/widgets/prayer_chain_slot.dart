import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/day_clock.dart';
import '../core/strings_130b.dart';
import '../core/strings_171.dart';
import '../data/prayer_chain.dart';
import '../screens/prayer_chain_detail_screen.dart';

/// 1.3.0: "Your prayer chain" on Today. A gentle count of the days of
/// prayer, built on the prayed days the Candle sanctuary stores, with two
/// mercy days in any rolling week. Kind wording only: no guilt, no loss.
/// Hidden entirely when the Settings toggle is off.
class PrayerChainSlot extends StatelessWidget {
  const PrayerChainSlot({super.key, this.child, this.now});

  /// Replaces the chain (kept for callers that pass their own content).
  final Widget? child;

  /// Injected in tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    if (child != null) {
      return KeyedSubtree(key: const Key('prayer-chain-slot'), child: child!);
    }
    if (!PrayerChain.shown) return const SizedBox.shrink();
    final PrayerChainHistory h = PrayerChain.history(
      now ?? DayClock.instance.now(),
    );
    final PrayerChainState s = h.state;
    PrayerChain.bestChain(h);

    void open() {
      Navigator.of(
        context,
        rootNavigator: true,
      ).push(PrayerChainDetailScreen.route(now: now));
    }

    final String headline;
    String? note;
    if (!s.everPrayed) {
      headline = S130b.t('chainEmpty');
    } else if (s.welcomeBack) {
      headline = S130b.t('chainWelcome');
    } else {
      headline = s.days == 1
          ? S130b.t('chainDaysOne')
          : S130b.t('chainDays', <Object>[s.days]);
      if (s.mercyUsedRecently) note = S130b.t('chainMercy');
    }

    return Semantics(
      container: true,
      button: true,
      label: <String>[S130b.t('chainTitle'), headline, ?note].join('. '),
      hint: S171.t('chainHint'),
      onTap: open,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: open,
          child: Container(
            key: const Key('prayer-chain-slot'),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gap16,
              vertical: AppSpacing.gap12,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              border: Border.all(color: AppColors.hairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  S130b.t('chainTitle'),
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.greyWarm,
                  ),
                ),
                const SizedBox(height: AppSpacing.gap2),
                Text(
                  headline,
                  key: const Key('prayer-chain-headline'),
                  style: s.everPrayed && !s.welcomeBack
                      ? AppTextStyles.body
                      : AppTextStyles.meta,
                ),
                if (note != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.gap2),
                  Text(
                    note,
                    key: const Key('prayer-chain-mercy'),
                    style: AppTextStyles.meta,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
