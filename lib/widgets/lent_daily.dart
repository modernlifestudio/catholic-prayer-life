import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_refresh.dart';
import '../core/day_clock.dart';
import '../core/entitlement.dart';
import '../core/liturgical_theme.dart';
import '../data/app_storage.dart';
import '../data/journeys.dart';
import '../data/lent_practices.dart';
import '../data/notification_service.dart';
import '../data/prayer_chain.dart';
import '../data/reminder_plan.dart';
import '../screens/journey_screen.dart';
import '../screens/prayer_chain_detail_screen.dart';
import 'app_switch.dart';
import 'continue_journey_card.dart';
import 'lent_offer_card.dart';
import 'liturgical_look.dart';
import 'settings_row.dart';
import 'soft_prompt_dialog.dart';

/// Home journey cards. From Ash Wednesday to Easter, one card shows today's
/// reflection from the existing Lent journey.
class HomeJourneyCards extends StatelessWidget {
  const HomeJourneyCards({super.key, this.now});

  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        Journeys.changes,
        LentPractices.changes,
        DayClock.instance.tick,
        AppRefresh.tick,
        Entitlement.instance,
      ]),
      builder: (BuildContext context, _) {
        final DateTime at = now ?? DayClock.instance.now();
        if (!LentPractices.inSeason(at)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ContinueJourneyCard(now: now),
              LentOfferCard(now: now),
            ],
          );
        }
        final JourneyDefinition d = LentPractices.journey;
        final JourneyProgress? current = Journeys.current;
        final LiturgicalPalette p = LiturgicalTheme.paletteFor(at);
        final bool locked = Journeys.isLocked(d.id, now: at);
        final JourneyDay day = LentPractices.content(at);
        final String label = d.isLastDay(at)
            ? JourneyText.resolve(d.title)
            : d.isRestDay(at)
            ? LentPractices.t('sunday')
            : LentPractices.t('day', <Object>[
                d.calendarIndex(at) + 1,
                d.length,
              ]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (current != null && current.journeyId != d.id)
              ContinueJourneyCard(now: now),
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Semantics(
                button: true,
                child: LookCard(
                  palette: p,
                  key: const Key('today-lent-daily'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 14,
                  ),
                  onTap: () => JourneyScreen.open(context, d.id),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              label,
                              style: LookText.style(
                                13,
                                color: p.accent,
                                weight: 600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              locked
                                  ? JourneyText.resolve(d.title)
                                  : JourneyText.resolve(day.title),
                              style: LookText.style(
                                17,
                                color: p.ink,
                                serifFace: true,
                                weight: 500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              LentPractices.t('read'),
                              style: LookText.style(13, color: p.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.chevron_right, color: p.accent),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class LentPracticesTracker extends StatelessWidget {
  const LentPracticesTracker({super.key});

  static const String sourceUrl =
      'https://www.vatican.va/archive/ENG0015/__P4X.HTM';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        LentPractices.changes,
        DayClock.instance.tick,
        AppRefresh.tick,
      ]),
      builder: (BuildContext context, _) {
        final DateTime now = DayClock.instance.now();
        if (!LentPractices.inSeason(now)) return const SizedBox.shrink();
        final LiturgicalPalette p = LiturgicalTheme.paletteFor(now);
        final bool fasting = LentPractices.canRecord(LentPractice.fasting, now);

        Widget check(LentPractice practice) {
          final String key = practice.name;
          return Material(
            type: MaterialType.transparency,
            child: CheckboxListTile(
              key: Key('lent-track-$key'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: p.accent,
              checkColor: p.onAccent,
              value: LentPractices.done(practice, now),
              onChanged: (bool? v) => LentPractices.set(practice, v ?? false),
              title: Text(
                LentPractices.t(key),
                style: LookText.style(15, color: p.ink, weight: 500),
              ),
              subtitle: Text(
                LentPractices.t(
                  practice == LentPractice.fasting
                      ? 'fastingSub'
                      : 'almsgivingSub',
                ),
                style: LookText.style(13, color: p.muted, height: 1.35),
              ),
            ),
          );
        }

        Widget link(String key, VoidCallback onPressed, Color color) =>
            TextButton(
              key: Key('lent-track-$key'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(44, 44),
                foregroundColor: color,
              ),
              onPressed: onPressed,
              child: Text(
                LentPractices.t(key == 'chain' ? 'viewChain' : 'source'),
              ),
            );

        return Padding(
          padding: const EdgeInsets.only(top: 24),
          child: LookCard(
            key: const Key('lent-tracker'),
            palette: p,
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    LentPractices.t('tracker'),
                    style: LookText.style(
                      17,
                      color: p.ink,
                      serifFace: true,
                      weight: 500,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                if (fasting)
                  check(LentPractice.fasting)
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      LentPractices.t('rest'),
                      style: LookText.style(13, color: p.muted),
                    ),
                  ),
                check(LentPractice.almsgiving),
                const SizedBox(height: 6),
                Text(
                  LentPractices.t('totals', <Object>[
                    LentPractices.count(LentPractice.fasting),
                    LentPractices.count(LentPractice.almsgiving),
                  ]),
                  key: const Key('lent-track-totals'),
                  style: LookText.style(13, color: p.ink, height: 1.35),
                ),
                if (PrayerChain.shown) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    LentPractices.t('chain'),
                    style: LookText.style(13, color: p.muted, height: 1.35),
                  ),
                ],
                Wrap(
                  spacing: 16,
                  children: <Widget>[
                    if (PrayerChain.shown)
                      link(
                        'chain',
                        () => Navigator.of(
                          context,
                        ).push(PrayerChainDetailScreen.route()),
                        p.accent,
                      ),
                    link('source', () async {
                      try {
                        await launchUrl(
                          Uri.parse(sourceUrl),
                          mode: LaunchMode.externalApplication,
                        );
                      } catch (_) {
                        // The link could not be opened.
                      }
                    }, p.muted),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class LentFridayReminderSetting extends StatefulWidget {
  const LentFridayReminderSetting({super.key, this.onChanged});

  final VoidCallback? onChanged;

  @override
  State<LentFridayReminderSetting> createState() =>
      _LentFridayReminderSettingState();
}

class _LentFridayReminderSettingState extends State<LentFridayReminderSetting> {
  bool _busy = false;
  bool _denied = false;

  Future<void> _set(bool on) async {
    if (_busy) return;
    _busy = true;
    try {
      if (on) {
        bool granted = false;
        try {
          granted = await SoftPromptDialog.ensurePermission(context);
        } catch (_) {
          granted = false;
        }
        if (!mounted) return;
        if (!granted) {
          setState(() => _denied = true);
          return;
        }
      }
      AppStorage.setFlag(LentPractices.fridayReminderKey, on);
      _denied = false;
      if (mounted) setState(() {});
      await NotificationService.instance.reschedule();
      if (mounted) widget.onChanged?.call();
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool on = LentPractices.fridayReminderOn;
    final String subtitle = <String>[
      LentPractices.t('reminderSub'),
      if (_denied) LentPractices.t('denied'),
      if (on && !ReminderStore.masterOn) LentPractices.t('paused'),
    ].join('\n');
    return SettingsRow(
      LentPractices.t('reminder'),
      key: const Key('lent-friday-row'),
      subtitle: subtitle,
      onTap: () => unawaited(_set(!on)),
      trailing: Semantics(
        label: LentPractices.t('reminder'),
        child: AppSwitch(
          key: const Key('lent-friday-switch'),
          value: on,
          onChanged: (bool v) => unawaited(_set(v)),
        ),
      ),
    );
  }
}
