import '../core/liturgical_theme.dart';
import 'package:flutter/material.dart';

import '../core/app_refresh.dart';
import '../core/app_text_styles.dart';
import '../core/day_clock.dart';
import '../core/lent_journey.dart';
import '../core/journey_text.dart';
import '../data/journeys.dart';
import '../screens/journey_screen.dart';
import 'liturgical_look.dart';

/// Invites people to the seasonal Lent journey until they begin it.
class LentOfferCard extends StatelessWidget {
  const LentOfferCard({super.key, this.now});

  final DateTime? now;

  static bool visible(DateTime now) {
    final JourneyDefinition d = LentJourney.lent;
    return !d.isHidden(now) &&
        !d.isAfterEnd(now) &&
        Journeys.progress(d.id) == null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        Journeys.changes,
        DayClock.instance.tick,
        AppRefresh.tick,
      ]),
      builder: (BuildContext context, _) {
        final DateTime at = now ?? DayClock.instance.now();
        if (!visible(at)) return const SizedBox.shrink();
        final JourneyDefinition d = LentJourney.lent;
        final bool before = d.isBeforeStart(at);
        final bool easter = d.isLastDay(at);
        final LiturgicalPalette p = LiturgicalTheme.paletteFor(at);
        return Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Semantics(
            button: true,
            child: LookCard(
              palette: p,
              key: Key(before ? 'today-lent-offer' : 'today-lent-start'),
              onTap: () => JourneyScreen.open(context, d.id),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          easter
                              ? JourneyText.resolve(d.restDays.last.title)
                              : JourneyStrings.t(
                                  before ? 'offerTitle' : 'offerOpen',
                                ),
                          style: LookText.style(
                            17,
                            color: p.ink,
                            serifFace: true,
                            weight: 500,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gap4),
                        if (!easter)
                          Text(
                            before
                                ? JourneyStrings.t('offerBody', <Object>[
                                    journeyDate(d.availableFrom!),
                                    d.freeDays!,
                                  ])
                                : JourneyStrings.t('offerOpenBody'),
                            style: LookText.style(
                              13,
                              color: p.muted,
                              height: 1.35,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gap8),
                  Icon(Icons.chevron_right, color: p.muted),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
