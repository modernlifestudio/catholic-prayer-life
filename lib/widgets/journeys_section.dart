import 'package:flutter/material.dart';

import '../core/liturgical_theme.dart';
import '../core/app_refresh.dart';
import 'liturgical_look.dart';
import '../core/day_clock.dart';
import '../core/journey_text.dart';
import '../data/journeys.dart';
import '../screens/journey_screen.dart';
import '../screens/novena_catalogue_screen.dart';
import '../novenas/novena_catalogue.dart';
import '../novenas/novena_strings.dart';
import 'app_card.dart';
import 'eyebrow_label.dart';
import '../core/app_text_styles.dart' show AppSpacing;

String journeyStatus(JourneyProgress p, DateTime now) {
  final JourneyDefinition d = Journeys.byId(p.journeyId)!;
  if (p.isComplete(d)) return JourneyStrings.t('completed');
  if (d.isAfterEnd(now)) return JourneyStrings.t('ended');
  final JourneyDay? rest = d.restContent(now);
  if (rest != null) {
    return <String>[
      JourneyStrings.t('sunday'),
      JourneyText.resolve(
        Journeys.isLocked(d.id, now: now) ? d.title : rest.title,
      ),
    ].join(' · ');
  }
  final String day = JourneyStrings.t('dayOf', <Object>[
    p.displayIndex(d, now) + 1,
    d.length,
  ]);
  if (d.isBeforeStart(now)) {
    return JourneyStrings.t('begins', <Object>[journeyDate(d.availableFrom!)]);
  }
  if (p.prayedOn(now)) {
    return <String>[day, JourneyStrings.t('doneToday')].join(' · ');
  }
  if (d.isRestDay(now)) {
    return <String>[day, JourneyStrings.t('rest')].join(' · ');
  }
  return day;
}

class JourneysSection extends StatelessWidget {
  const JourneysSection({super.key, this.now});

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
        final DateTime at = now ?? DayClock.instance.now();
        final LiturgicalPalette look = LiturgicalTheme.paletteFor(at);
        final LookStyles styles = LookStyles(look);
        return LookScope(
          palette: look,
          child: Column(
            key: const Key('pray-journeys'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: EyebrowLabel(JourneyStrings.t('journeys')),
              ),
              const SizedBox(height: AppSpacing.gap8),
              for (final JourneyDefinition d in Journeys.all)
                if (!d.isHidden(at)) _entry(context, d, at),
              const SizedBox(height: AppSpacing.gap8),
              for (final JourneyProgress p in Journeys.active)
                if (NovenaCatalogue.forJourney(p.journeyId) != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.gap8),
                    child: AppCard(
                      key: Key('pray-journey-${p.journeyId}'),
                      onTap: () => JourneyScreen.open(context, p.journeyId),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  JourneyText.resolve(
                                    Journeys.byId(p.journeyId)!.title,
                                  ),
                                  style: styles.rowTitle,
                                ),
                                const SizedBox(height: AppSpacing.gap4),
                                Text(
                                  journeyStatus(p, at),
                                  style: styles.secondary,
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: look.muted),
                        ],
                      ),
                    ),
                  ),
              AppCard(
                key: const Key('pray-all-novenas'),
                onTap: () => Navigator.of(
                  context,
                  rootNavigator: true,
                ).push(NovenaCatalogueScreen.route()),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            NovenaStrings.t('catalogue'),
                            style: styles.rowTitle,
                          ),
                          const SizedBox(height: AppSpacing.gap4),
                          Text(
                            NovenaStrings.t('subtitle'),
                            style: styles.secondary,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: look.muted),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _entry(BuildContext context, JourneyDefinition d, DateTime now) {
    final LiturgicalPalette look = LiturgicalTheme.paletteFor(now);
    final LookStyles styles = LookStyles(look);
    final JourneyProgress? p = Journeys.progress(d.id);
    String status;
    if (p != null) {
      status = journeyStatus(p, now);
    } else if (d.isBeforeStart(now)) {
      status = JourneyStrings.t('begins', <Object>[
        journeyDate(d.availableFrom!),
      ]);
    } else if (d.isAfterEnd(now)) {
      status = JourneyStrings.t('ended');
    } else if (d.freeDays != null) {
      status = JourneyStrings.t('freeDays', <Object>[d.freeDays!]);
    } else {
      status = JourneyStrings.t('free');
    }
    return Padding(
      padding: EdgeInsets.only(
        bottom: d == Journeys.all.last ? 0 : AppSpacing.gap8,
      ),
      child: Semantics(
        button: true,
        child: AppCard(
          key: Key(['pray-journey', d.id].join('-')),
          onTap: () => JourneyScreen.open(context, d.id),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(JourneyText.resolve(d.title), style: styles.rowTitle),
                    const SizedBox(height: AppSpacing.gap4),
                    Text(
                      JourneyText.resolve(d.summary),
                      style: styles.secondary,
                    ),
                    const SizedBox(height: AppSpacing.gap6),
                    Text(
                      status,
                      style: styles.meta.copyWith(color: look.accent),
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
  }
}
