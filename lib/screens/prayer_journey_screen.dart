import '../widgets/practice_170.dart';
import '../core/strings_170.dart';
import 'prayer_year_screen.dart';
import 'package:flutter/material.dart';

import '../core/liturgical_theme.dart';
import '../widgets/liturgical_look.dart';
import '../core/intentions_controller.dart';
import '../core/saved_prayers_controller.dart';
import '../data/app_analytics.dart';
import '../data/daily_prayer.dart';
import '../data/guided_programmes.dart';
import '../data/intention_extras.dart';
import '../data/intention_reminders.dart';
import '../data/notification_prompts.dart';
import '../data/notification_service.dart';
import '../data/spiritual_days.dart';
import '../models/intention.dart';
import '../widgets/add_intention_dialog.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/app_switch.dart';
import '../widgets/back_button_row.dart';
import '../widgets/contextual_notification_banner.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/primary_button.dart';
import '../data/daily_use_l10n.dart';
import '../core/ui_copy.dart';
import '../core/strings_150.dart';
import '../core/entitlement.dart';
import '../widgets/intention_actions.dart';
import '../widgets/prayer_days_card.dart';

/// Personal Prayer Journey Dashboard (Phase 5).
class PrayerJourneyScreen extends StatefulWidget {
  const PrayerJourneyScreen({super.key, this.focusIntention, this.now});

  final String? focusIntention;
  final DateTime? now;

  static Route<void> route({String? focusIntention, DateTime? now}) =>
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/prayer-journey'),
        builder: (_) =>
            PrayerJourneyScreen(focusIntention: focusIntention, now: now),
      );

  @override
  State<PrayerJourneyScreen> createState() => _PrayerJourneyScreenState();
}

class _PrayerJourneyScreenState extends State<PrayerJourneyScreen> {
  bool _justAddedIntention = false;

  @override
  void initState() {
    super.initState();
    Entitlement.instance.addListener(_onEntitlement);
  }

  void _onEntitlement() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    Entitlement.instance.removeListener(_onEntitlement);
    super.dispose();
  }

  DateTime get _now => widget.now ?? DateTime.now();
  LiturgicalPalette get _p => LiturgicalTheme.paletteFor(_now);
  LookStyles get _s => LookStyles(_p);

  String _formatDate(DateTime? d) {
    if (d == null) return DailyUseL10n.t('Recorded earlier');
    const List<String> m = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${UiCopy.month(d.month, m[d.month - 1])} ${d.year}';
  }

  Future<void> _addIntention() async {
    final String? name = await AddIntentionDialog.show(context);
    if (name == null || !mounted) return;
    final String? added = IntentionsScope.of(context).add(name);
    if (added != null) {
      AppAnalytics.trackOnce(
        'first_intention_created',
        AnalyticsCategory.activation,
        now: _now,
      );
      AppAnalytics.track(
        'intention_created',
        AnalyticsCategory.engagement,
        now: _now,
      );
      setState(() => _justAddedIntention = true);
    }
  }

  Future<void> _toggleIntentionReminder(String name, bool on) async {
    if (on) {
      await IntentionActions.chooseReminder(context, name, showExisting: false);
    } else {
      await IntentionActions.turnOff(name);
    }
    if (mounted) setState(() {});
  }

  Future<void> _editReminder(String name) async {
    await IntentionActions.chooseReminder(context, name);
    if (mounted) setState(() {});
  }

  Future<void> _toggleAnswered(IntentionsController ctrl, Intention i) async {
    String message;
    if (i.answered) {
      ctrl.setAnswered(i.name, false);
      message = 'Returned to ongoing intentions.';
    } else {
      final DateTime? at = await IntentionActions.answeredDate(
        context,
        i,
        now: _now,
      );
      if (at == null || !mounted) return;
      ctrl.setAnswered(i.name, true, at: at);
      message = 'Recorded in answered prayers with gratitude.';
    }
    if (IntentionReminders.isEnabled(i.name)) {
      await NotificationService.instance.reschedule(now: _now);
    }
    if (!mounted) return;
    showAppSnackBar(context, DailyUseL10n.t(message));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final IntentionsController ctrl = IntentionsScope.of(context);
    final List<Intention> all = ctrl.items;
    final List<Intention> ongoing = all
        .where((Intention i) => !i.answered)
        .toList();
    final bool complete = Entitlement.instance.isComplete;
    final List<Intention> answered =
        all.where((Intention i) => i.answered).toList()..sort(
          (Intention a, Intention b) => b.answeredAt!.compareTo(a.answeredAt!),
        );
    final List<Intention> listed = complete ? ongoing : all;
    final int daysPrayed = SpiritualDays.load().length;
    final int savedCount = SavedPrayersScope.of(context).saved.length;
    final List<PrayerCompletionRecord> history =
        DailyPrayerService.completionHistory();
    final activeProg = GuidedProgrammes.active();

    return LookScope(
      palette: _p,
      child: Scaffold(
        backgroundColor: _p.background,
        body: SafeArea(
          child: Column(
            children: <Widget>[
              BackButtonRow(
                DailyUseL10n.t('Back'),
                onTap: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  children: <Widget>[
                    EyebrowLabel(DailyUseL10n.t('PERSONAL PRAYER JOURNEY')),
                    const SizedBox(height: 6),
                    Text(DailyUseL10n.t('Your Prayer Life'), style: _s.title),
                    const SizedBox(height: 4),
                    Text(
                      DailyUseL10n.t(
                        'Private on this device. Revisit your intentions, prayer history and quiet milestones.',
                      ),
                      style: _s.meta,
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: <Widget>[
                          Flexible(
                            child: _Stat(
                              label: DailyUseL10n.t('Days Prayed'),
                              value: '$daysPrayed',
                            ),
                          ),
                          Flexible(
                            child: _Stat(
                              label: DailyUseL10n.t('Ongoing'),
                              value: '${ongoing.length}',
                            ),
                          ),
                          Flexible(
                            child: _Stat(
                              label: DailyUseL10n.t('Answered'),
                              value: '${answered.length}',
                            ),
                          ),
                          Flexible(
                            child: _Stat(
                              label: DailyUseL10n.t('Saved'),
                              value: '$savedCount',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Entry170(
                      key: const Key('prayer-year-card'),
                      title: S170.t('yearTitle'),
                      subtitle: S170.t('yearSub'),
                      onTap: () => Navigator.of(
                        context,
                        rootNavigator: true,
                      ).push(PrayerYearScreen.route(now: widget.now)),
                    ),
                    const SizedBox(height: 12),
                    PrayerDaysCard(
                      now: _now,
                      onChanged: () {
                        if (mounted) setState(() {});
                      },
                    ),
                    if (activeProg != null) ...<Widget>[
                      const SizedBox(height: 12),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            EyebrowLabel(DailyUseL10n.t('ACTIVE PROGRAMME')),
                            const SizedBox(height: 4),
                            Text(
                              DailyUseL10n.t(activeProg.programme.title),
                              style: _s.heading,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DailyUseL10n.f('Day {0} of {1}', <Object>[
                                activeProg.progress.nextDay(
                                  activeProg.programme.totalDays,
                                ),
                                activeProg.programme.totalDays,
                              ]),
                              style: _s.meta,
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    PrimaryButton(
                      key: const Key('journey-add-intention'),
                      label: DailyUseL10n.t('Add Prayer Intention'),
                      onPressed: _addIntention,
                      expand: true,
                    ),
                    if (_justAddedIntention)
                      const ContextualNotificationBanner(
                        placement: NotificationPromptPlacement.intentionCreated,
                      ),
                    const SizedBox(height: 20),
                    EyebrowLabel(
                      DailyUseL10n.f('ONGOING INTENTIONS ({0})', <Object>[
                        ongoing.length,
                      ]),
                    ),
                    const SizedBox(height: 8),
                    if (listed.isEmpty)
                      AppCard(
                        child: Text(
                          DailyUseL10n.t(
                            'No ongoing intentions yet. Add a person or situation you wish to hold in prayer.',
                          ),
                          style: _s.secondary,
                        ),
                      )
                    else
                      for (final Intention i in listed) ...<Widget>[
                        _IntentionJourneyCard(
                          intention: i,
                          createdLabel: i.answered
                              ? S150.t('answered')
                              : _formatDate(i.addedAt),
                          reflection: IntentionExtras.reflection(i.name),
                          reminderOn:
                              complete && IntentionReminders.isEnabled(i.name),
                          reminderLabel:
                              complete &&
                                  IntentionReminders.forName(i.name) != null
                              ? S150.t('reminderTime', <Object>[
                                  IntentionActions.time(
                                    context,
                                    IntentionReminders.forName(
                                      i.name,
                                    )!.minuteOfDay,
                                  ),
                                ])
                              : null,
                          onReminderEdit: () => _editReminder(i.name),
                          highlighted:
                              widget.focusIntention != null &&
                              i.name.toLowerCase() ==
                                  widget.focusIntention!.toLowerCase(),
                          onReminderToggle: i.answered
                              ? null
                              : (bool v) => _toggleIntentionReminder(i.name, v),
                          onToggleAnswered: () => _toggleAnswered(ctrl, i),
                        ),
                        const SizedBox(height: 10),
                      ],
                    if (!complete) ...<Widget>[
                      const SizedBox(height: 16),
                      AppCard(
                        key: const Key('journey-answered-locked'),
                        onTap: () => IntentionActions.ensureComplete(
                          context,
                          S150.t('historyLock'),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.lock_outline, color: _p.muted),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                S150.t('historyLock'),
                                style: _s.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...<Widget>[
                      const SizedBox(height: 16),
                      EyebrowLabel(
                        DailyUseL10n.f('ANSWERED PRAYERS ({0})', <Object>[
                          answered.length,
                        ]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DailyUseL10n.t(
                          'God hears every prayer in His wisdom, even when the answer comes in an unexpected form. Record moments of grace and gratitude here.',
                        ),
                        style: _s.meta,
                      ),
                      const SizedBox(height: 8),
                      if (answered.isEmpty)
                        AppCard(
                          child: Text(
                            DailyUseL10n.t(
                              'Intentions you mark as answered will appear here as a quiet record of gratitude.',
                            ),
                            style: _s.secondary,
                          ),
                        )
                      else
                        for (final Intention i in answered) ...<Widget>[
                          _IntentionJourneyCard(
                            intention: i,
                            createdLabel: DailyUseL10n.f(
                              'Added {0} · Noted {1}',
                              <Object>[
                                _formatDate(i.addedAt),
                                _formatDate(i.answeredAt),
                              ],
                            ),
                            reflection: IntentionExtras.reflection(i.name),
                            reminderOn: false,
                            highlighted: false,
                            onReminderToggle: null,
                            onToggleAnswered: () => _toggleAnswered(ctrl, i),
                          ),
                          const SizedBox(height: 10),
                        ],
                    ],
                    const SizedBox(height: 16),
                    EyebrowLabel(
                      DailyUseL10n.f('RECENT PRAYER HISTORY ({0})', <Object>[
                        history.length,
                      ]),
                    ),
                    const SizedBox(height: 8),
                    if (history.isEmpty)
                      AppCard(
                        child: Text(
                          DailyUseL10n.t(
                            'Completed Daily Prayers, Morning/Midday/Evening Prayers and Guided Programme sessions will appear here.',
                          ),
                          style: _s.secondary,
                        ),
                      )
                    else
                      for (final PrayerCompletionRecord r in history.take(
                        15,
                      )) ...<Widget>[
                        AppCard(
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      DailyUseL10n.historyTitle(r.title),
                                      style: _s.body,
                                    ),
                                    Text(_formatDate(r.at), style: _s.meta),
                                  ],
                                ),
                              ),
                              Text(
                                DailyUseL10n.t(r.kind).toUpperCase(),
                                style: _s.meta.copyWith(color: _p.accent),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final LiturgicalPalette look = LookScope.maybeOf(context)!;
    final LookStyles styles = LookStyles(look);
    return Column(
      children: <Widget>[
        Text(value, style: styles.title),
        const SizedBox(height: 2),
        Text(label, style: styles.meta, textAlign: TextAlign.center),
      ],
    );
  }
}

class _IntentionJourneyCard extends StatelessWidget {
  const _IntentionJourneyCard({
    required this.intention,
    required this.createdLabel,
    required this.reflection,
    required this.reminderOn,
    required this.highlighted,
    required this.onReminderToggle,
    required this.onToggleAnswered,
    this.reminderLabel,
    this.onReminderEdit,
  });

  final String? reminderLabel;
  final VoidCallback? onReminderEdit;

  final Intention intention;
  final String createdLabel;
  final String? reflection;
  final bool reminderOn;
  final bool highlighted;
  final ValueChanged<bool>? onReminderToggle;
  final VoidCallback? onToggleAnswered;

  @override
  Widget build(BuildContext context) {
    final LiturgicalPalette look = LookScope.maybeOf(context)!;
    final LookStyles styles = LookStyles(look);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  intention.name,
                  style: styles.heading.copyWith(
                    color: highlighted ? look.accent : look.ink,
                  ),
                ),
              ),
              if (onToggleAnswered != null)
                Flexible(
                  child: TextButton(
                    key: Key('intention-answer-${intention.name}'),
                    onPressed: onToggleAnswered,
                    child: Text(
                      intention.answered
                          ? DailyUseL10n.t('Reopen')
                          : DailyUseL10n.t('Note Answered'),
                      style: styles.meta.copyWith(color: look.accent),
                    ),
                  ),
                ),
            ],
          ),
          Text(createdLabel, style: styles.meta),
          if (reflection != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(reflection!, style: styles.secondary),
          ],
          if (onReminderToggle != null) ...<Widget>[
            const SizedBox(height: 8),
            Divider(height: 1, thickness: 1, color: look.line),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Text(
                    DailyUseL10n.t('Remind me about this intention'),
                    style: styles.meta,
                  ),
                ),
                AppSwitch(
                  key: Key('intention-rem-${intention.name}'),
                  value: reminderOn,
                  onChanged: onReminderToggle!,
                ),
              ],
            ),
            if (reminderOn && reminderLabel != null)
              LookRow(
                key: Key('intention-rem-time-${intention.name}'),
                palette: look,
                title: reminderLabel!,
                onTap: onReminderEdit,
              ),
          ],
        ],
      ),
    );
  }
}
