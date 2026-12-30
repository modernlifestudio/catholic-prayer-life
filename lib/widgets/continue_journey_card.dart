import 'package:flutter/material.dart';

import '../core/app_refresh.dart';
import '../core/liturgical_theme.dart';
import '../core/app_text_styles.dart';
import '../core/day_clock.dart';
import '../core/journey_text.dart';
import '../data/journeys.dart';
import '../screens/journey_screen.dart';
import 'liturgical_look.dart';
import 'journeys_section.dart';

/// Shown on Today only while a journey is active.
class ContinueJourneyCard extends StatelessWidget {
  const ContinueJourneyCard({super.key, this.now});

  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        Journeys.changes,
        DayClock.instance.tick,
        AppRefresh.tick,
      ]),
      builder: (BuildContext context, _) {
        final JourneyProgress? p = Journeys.current;
        if (p == null) return const SizedBox.shrink();
        final JourneyDefinition d = Journeys.byId(p.journeyId)!;
        final DateTime at = now ?? DayClock.instance.now();
        final LiturgicalPalette look = LiturgicalTheme.paletteFor(at);
        return Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Semantics(
            button: true,
            child: LookCard(
              palette: look,
              key: const Key('today-continue-journey'),
              onTap: () => JourneyScreen.open(context, d.id),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          JourneyStrings.t('continue'),
                          style: LookText.style(
                            13,
                            color: look.accent,
                            weight: 600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gap4),
                        Text(
                          JourneyText.resolve(d.title),
                          style: LookText.style(
                            17,
                            color: look.ink,
                            serifFace: true,
                            weight: 500,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gap4),
                        Text(
                          journeyStatus(p, at),
                          style: LookText.style(
                            13,
                            color: look.muted,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gap8),
                        LinearProgressIndicator(
                          value: p.completed / d.length,
                          minHeight: 4,
                          borderRadius: BorderRadius.circular(2),
                          color: look.accent,
                          backgroundColor: look.line,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gap8),
                  Icon(Icons.chevron_right, color: look.muted),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
