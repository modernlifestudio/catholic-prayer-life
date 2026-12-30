import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/day_clock.dart';
import '../core/liturgical_theme.dart';
import '../core/strings_130b.dart';
import '../core/strings_171.dart';
import '../data/prayer_chain.dart';
import '../screens/prayer_chain_detail_screen.dart';
import 'liturgical_look.dart';

/// 1.3.0: "Your prayer chain" on Today. A gentle count of the days of
/// prayer, built on the prayed days the Candle sanctuary stores, with two
/// mercy days in any rolling week. Kind wording only: no guilt, no loss.
/// 1.7.1: tapping the card opens the prayer chain detail.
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
    final DateTime at = now ?? DayClock.instance.now();
    final LiturgicalPalette p = LiturgicalTheme.paletteFor(at);
    final PrayerChainHistory h = PrayerChain.history(at);
    final PrayerChainState s = h.state;
    final int best = PrayerChain.bestChain(h);
    final bool active = s.everPrayed && !s.welcomeBack;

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
          ? S171.t('dayOne')
          : S171.t('days', <Object>[s.days]);
      if (s.mercyUsedRecently) note = S130b.t('chainMercy');
    }
    final String bestLabel = best == 1
        ? S171.t('bestOne')
        : S171.t('best', <Object>[best]);

    return Semantics(
      container: true,
      button: true,
      label: <String>[
        S130b.t('chainTitle'),
        headline,
        if (best > 0) bestLabel,
        ?note,
        S171.t('viewHistory'),
      ].join('. '),
      hint: S171.t('chainHint'),
      onTap: open,
      child: ExcludeSemantics(
        child: SizedBox(
          width: double.infinity,
          child: LookCard(
            key: const Key('prayer-chain-slot'),
            palette: p,
            onTap: open,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    final Widget summary = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        LookEyebrow(S130b.t('chainTitle'), color: p.accent),
                        const SizedBox(height: 5),
                        if (active)
                          Wrap(
                            spacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text(
                                headline,
                                key: const Key('prayer-chain-headline'),
                                style: LookText.style(
                                  25,
                                  color: p.ink,
                                  serifFace: true,
                                  weight: 600,
                                  height: 1.05,
                                ),
                              ),
                              Text(
                                bestLabel,
                                key: const Key('prayer-chain-best'),
                                style: LookText.style(13, color: p.muted),
                              ),
                            ],
                          )
                        else ...<Widget>[
                          Text(
                            headline,
                            key: const Key('prayer-chain-headline'),
                            style: LookText.style(
                              14,
                              color: p.ink,
                              height: 1.35,
                            ),
                          ),
                          if (best > 0)
                            Text(
                              bestLabel,
                              key: const Key('prayer-chain-best'),
                              style: LookText.style(13, color: p.muted),
                            ),
                        ],
                      ],
                    );
                    final Widget history = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            S171.t('viewHistory'),
                            textAlign: TextAlign.end,
                            style: LookText.style(
                              12.5,
                              color: p.accent,
                              weight: 600,
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right, size: 19, color: p.accent),
                      ],
                    );
                    final double scaled = MediaQuery.textScalerOf(
                      context,
                    ).scale(13);
                    if (scaled > 17 || (c.maxWidth < 300 && scaled > 14)) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          summary,
                          const SizedBox(height: 4),
                          history,
                        ],
                      );
                    }
                    return Row(
                      children: <Widget>[
                        Expanded(child: summary),
                        const SizedBox(width: 8),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: c.maxWidth * 0.42,
                          ),
                          child: history,
                        ),
                      ],
                    );
                  },
                ),
                if (note != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    note,
                    key: const Key('prayer-chain-mercy'),
                    style: LookText.style(12, color: p.muted),
                  ),
                ],
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    final double size = math.min(23, (c.maxWidth - 9 * 4) / 10);
                    return ChainBeadRow(
                      palette: p,
                      history: h,
                      days: h.lastDays(10),
                      size: math.max(12, size),
                    );
                  },
                ),
                const SizedBox(height: 6),
                ChainLegend(
                  palette: p,
                  labels: <String>[
                    S171.t('prayed'),
                    S171.t('mercyDay'),
                    S171.t('today'),
                  ],
                  trailing: Text(
                    S171.t('last10'),
                    style: LookText.style(11.5, color: p.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
