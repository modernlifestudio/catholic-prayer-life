import '../core/email_strings.dart';
import '../data/email_updates.dart';
import '../core/strings_130.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/day_clock.dart';
import '../core/entitlement.dart';
import '../widgets/candle_sanctuary_hero.dart';
import 'main_shell.dart';
import 'saved_screen.dart';
import 'send_candle_screen.dart';
import '../widgets/email_updates.dart';
import '../v12/hubs.dart';
import '../v12/strings.dart';
import '../core/intentions_controller.dart';
import '../models/intention.dart';

class CandlesScreen extends StatefulWidget {
  const CandlesScreen({super.key, this.now});

  final DateTime? now;

  @override
  State<CandlesScreen> createState() => _CandlesScreenState();
}

class _CandlesScreenState extends State<CandlesScreen> {
  DateTime get _now => widget.now ?? DayClock.instance.now();

  @override
  void initState() {
    super.initState();
    Entitlement.instance.addListener(_redraw);
    DayClock.instance.tick.addListener(_redraw);
    MainShell.tabRefresh.addListener(_redraw);
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    Entitlement.instance.removeListener(_redraw);
    DayClock.instance.tick.removeListener(_redraw);
    MainShell.tabRefresh.removeListener(_redraw);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SavedScreen(
      key: const Key('candles-tab-screen'),
      mode: SavedScreenMode.candles,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(S130.t('tabCandles'), style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.gap16),
          CandleSanctuaryHero(now: _now),
          const SizedBox(height: AppSpacing.gap12),
          _intentionsBox(),
          const SizedBox(height: AppSpacing.gap12),
          HubRow(
            key: const Key('candles-send-a-candle'),
            title: 'Send a Candle',
            onTap: () => Navigator.of(
              context,
              rootNavigator: true,
            ).push(SendCandleScreen.route()),
          ),
          const SizedBox(height: AppSpacing.gap24),
        ],
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          EmailUpdatesPrompt(now: widget.now),
          ValueListenableBuilder<int>(
            valueListenable: EmailUpdates.changes,
            builder: (BuildContext context, int value, Widget? child) {
              if (EmailUpdates.subscribed || EmailUpdates.canShow(_now)) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.gap16),
                child: HubRow(
                  key: const Key('candles-email-updates'),
                  title: EmailStrings.t('title'),
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const EmailUpdatesScreen(),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// The heart of Today with the prayer of the day: the people you pray
  /// for, each one tap from a lit candle.
  /// One box, a little more prominent than the need chips and in the
  /// candle's warm accent, that opens the full list of intentions in Saved.
  Widget _intentionsBox() {
    final IntentionsController store = IntentionsScope.of(context);
    final int open = store.items.where((Intention i) => !i.answered).length;
    final BorderRadius radius = BorderRadius.circular(AppSpacing.radiusCard);
    void toIntentions() {
      SavedScreen.segmentRequest.value = 1;
      MainShell.tabRequest.value = MainShell.candlesTab;
    }

    return Semantics(
      button: true,
      label: open > 0
          ? '${V12.t('yourIntentions')}, $open'
          : V12.t('yourIntentions'),
      excludeSemantics: true,
      child: Material(
        key: const Key('today-intentions'),
        color: AppColors.washWarm.withValues(
          alpha: AppColors.dark ? 0.16 : 0.12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: AppColors.flameEdge.withValues(alpha: 0.55),
            width: 1,
          ),
        ),
        child: InkWell(
          key: const Key('today-intentions-open'),
          onTap: toIntentions,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gap16,
                vertical: AppSpacing.gap8,
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.local_fire_department_outlined,
                    size: 20,
                    color: AppColors.dark
                        ? AppColors.flameCore
                        : AppColors.flameEdge,
                  ),
                  const SizedBox(width: AppSpacing.gap12),
                  Expanded(
                    child: Text(
                      V12.t('yourIntentions'),
                      style: AppTextStyles.body.copyWith(color: AppColors.ink),
                    ),
                  ),
                  if (open > 0) ...<Widget>[
                    const SizedBox(width: AppSpacing.gap8),
                    Text(
                      '$open',
                      key: const Key('today-intentions-count'),
                      style: AppTextStyles.secondary.copyWith(
                        color: AppColors.greyWarm,
                      ),
                    ),
                  ],
                  const SizedBox(width: AppSpacing.gap4),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: AppColors.greyWarm,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}