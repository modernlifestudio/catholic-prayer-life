import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../data/app_storage.dart';
import '../data/guided_programmes.dart';
import '../data/notification_prompts.dart';
import '../data/notification_service.dart';
import '../data/reminder_plan.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/app_switch.dart';
import '../widgets/back_button_row.dart';
import '../widgets/contextual_notification_banner.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/primary_button.dart';
import '../widgets/settings_row.dart';
import '../data/daily_use_l10n.dart';

/// Directory of all Guided Prayer Programmes (Phase 6).
class ProgrammesScreen extends StatefulWidget {
  const ProgrammesScreen({super.key, this.now});

  final DateTime? now;

  static Route<void> route({DateTime? now}) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/programmes'),
    builder: (_) => ProgrammesScreen(now: now),
  );

  @override
  State<ProgrammesScreen> createState() => _ProgrammesScreenState();
}

class _ProgrammesScreenState extends State<ProgrammesScreen> {
  @override
  Widget build(BuildContext context) {
    final List<GuidedProgramme> all = GuidedProgrammes.all;
    final Map<String, ProgrammeProgress> progress =
        GuidedProgrammes.loadAllProgress();
    final bool isComplete = Entitlement.instance.isComplete;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            BackButtonRow(DailyUseL10n.t('Today'), onTap: () => Navigator.of(context).pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: <Widget>[
                  EyebrowLabel(DailyUseL10n.t('GUIDED PRAYER PROGRAMMES')),
                  const SizedBox(height: 6),
                  Text(DailyUseL10n.t('Daily Prayer Journeys'), style: AppTextStyles.title),
                  const SizedBox(height: 6),
                  Text(
                    DailyUseL10n.t('Structured multi-day Catholic journeys with Scripture, reflection, prayer and optional reminders.'),
                    style: AppTextStyles.meta,
                  ),
                  const SizedBox(height: 16),
                  for (final GuidedProgramme p in all) ...<Widget>[
                    _ProgrammeRowCard(
                      programme: p,
                      progress: progress[p.id],
                      unlocked: p.isFree || isComplete,
                      onTap: () async {
                        await Navigator.of(context).push(
                          ProgrammeDetailScreen.route(p.id, now: widget.now),
                        );
                        if (mounted) setState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgrammeRowCard extends StatelessWidget {
  const _ProgrammeRowCard({
    required this.programme,
    required this.progress,
    required this.unlocked,
    required this.onTap,
  });

  final GuidedProgramme programme;
  final ProgrammeProgress? progress;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String status;
    if (progress != null) {
      if (progress!.isFinished(programme.totalDays)) {
        status = DailyUseL10n.t('Completed');
      } else if (progress!.paused) {
        status =
            DailyUseL10n.f('Paused · {0}/{1} days', <Object>[progress!.completedDays.length, programme.totalDays]);
      } else {
        status =
            DailyUseL10n.f('Day {0} of {1}', <Object>[progress!.nextDay(programme.totalDays), programme.totalDays]);
      }
    } else {
      status = unlocked
          ? DailyUseL10n.f('{0} days · Free', <Object>[programme.totalDays])
          : DailyUseL10n.f('{0} days · Day 1 free', <Object>[programme.totalDays]);
    }

    return InkWell(
      key: Key('programme-card-${programme.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(DailyUseL10n.t(programme.title), style: AppTextStyles.heading),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    status,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.meta.copyWith(color: AppColors.gilt),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(DailyUseL10n.t(programme.subtitle), style: AppTextStyles.secondary),
          ],
        ),
      ),
    );
  }
}

/// Detail screen for a single Guided Prayer Programme.
class ProgrammeDetailScreen extends StatefulWidget {
  const ProgrammeDetailScreen({
    super.key,
    required this.programmeId,
    this.now,
  });

  final String programmeId;
  final DateTime? now;

  static Route<void> route(String programmeId, {DateTime? now}) =>
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/programme/$programmeId'),
        builder: (_) =>
            ProgrammeDetailScreen(programmeId: programmeId, now: now),
      );

  @override
  State<ProgrammeDetailScreen> createState() => _ProgrammeDetailScreenState();
}

class _ProgrammeDetailScreenState extends State<ProgrammeDetailScreen> {
  bool _justEnrolled = false;

  DateTime get _now => widget.now ?? DateTime.now();

  GuidedProgramme? get _programme => GuidedProgrammes.byId(widget.programmeId);

  Future<void> _openDay(GuidedProgramme p, int dayNumber) async {
    final bool canOpen =
        p.isFree || Entitlement.instance.isComplete || dayNumber == 1;
    if (!canOpen) {
      await PaywallSheet.show(context);
      if (mounted) setState(() {});
      return;
    }
    if (GuidedProgrammes.progressOf(p.id) == null) {
      GuidedProgrammes.enroll(p.id, now: _now);
      _justEnrolled = true;
    }
    await Navigator.of(context).push(
      ProgrammeSessionScreen.route(p.id, dayNumber, now: _now),
    );
    if (mounted) setState(() {});
  }

  Future<void> _togglePause(ProgrammeProgress pr) async {
    GuidedProgrammes.setPaused(pr.programmeId, !pr.paused);
    await NotificationService.instance.reschedule(now: _now);
    if (mounted) setState(() {});
  }

  Future<void> _toggleReminder(ProgrammeProgress pr, bool on) async {
    GuidedProgrammes.setReminderEnabled(pr.programmeId, on);
    if (on) {
      AppStorage.setFlag(ReminderStore.programmeOnKey, true);
    }
    await NotificationService.instance.reschedule(now: _now);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final GuidedProgramme? p = _programme;
    if (p == null) {
      return Scaffold(
        backgroundColor: AppColors.paper,
        body: SafeArea(
          child: BackButtonRow(DailyUseL10n.t('Back'), onTap: () => Navigator.of(context).pop()),
        ),
      );
    }
    final ProgrammeProgress? pr = GuidedProgrammes.progressOf(p.id);
    final int nextDay = pr?.nextDay(p.totalDays) ?? 1;
    final bool finished = pr?.isFinished(p.totalDays) ?? false;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            BackButtonRow(DailyUseL10n.t('Programmes'), onTap: () => Navigator.of(context).pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: <Widget>[
                  EyebrowLabel(DailyUseL10n.f('{0} · {1} DAYS', <Object>[DailyUseL10n.t(p.category).toUpperCase(), p.totalDays])),
                  const SizedBox(height: 6),
                  Text(DailyUseL10n.t(p.title), style: AppTextStyles.title),
                  const SizedBox(height: 10),
                  Text(DailyUseL10n.t(p.introduction), style: AppTextStyles.body),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    key: const Key('programme-primary-cta'),
                    label: pr == null
                        ? DailyUseL10n.t('Begin Day 1')
                        : finished
                        ? DailyUseL10n.f('Review Day {0}', <Object>[p.totalDays])
                        : pr.paused
                        ? DailyUseL10n.f('Resume Day {0}', <Object>[nextDay])
                        : DailyUseL10n.f('Continue Day {0}', <Object>[nextDay]),
                    onPressed: () => _openDay(p, nextDay), expand: true,
                  ),
                  if (_justEnrolled || pr != null)
                    ContextualNotificationBanner(
                      placement: NotificationPromptPlacement.programmeStarted,
                      onEnabled: () async {
                        AppStorage.setFlag(ReminderStore.programmeOnKey, true);
                        GuidedProgrammes.setReminderEnabled(p.id, true);
                      },
                    ),
                  if (pr != null) ...<Widget>[
                    const SizedBox(height: 16),
                    SettingsRow(
                      DailyUseL10n.t('Daily programme reminder'),
                      trailing: AppSwitch(
                        key: const Key('programme-reminder-switch'),
                        value: pr.reminderEnabled,
                        onChanged: (bool v) => _toggleReminder(pr, v),
                      ),
                    ),
                    SettingsRow(
                      pr.paused ? DailyUseL10n.t('Resume programme') : DailyUseL10n.t('Pause programme'),
                      key: const Key('programme-pause-row'),
                      subtitle: pr.paused
                          ? DailyUseL10n.t('Reminders are paused until you resume')
                          : DailyUseL10n.t('Take a break without losing your progress'),
                      onTap: () => _togglePause(pr),
                    ),
                  ],
                  const SizedBox(height: 16),
                  EyebrowLabel(DailyUseL10n.t('SESSIONS')),
                  const SizedBox(height: 8),
                  for (final ProgrammeDay d in p.days) ...<Widget>[
                    SettingsRow(
                      DailyUseL10n.f('Day {0}: {1}', <Object>[d.dayNumber, DailyUseL10n.t(d.title)]),
                      key: Key('programme-day-${d.dayNumber}'),
                      subtitle: (pr?.completedDays.contains(d.dayNumber) ?? false)
                          ? DailyUseL10n.t('Completed')
                          : (p.isFree || Entitlement.instance.isComplete || d.dayNumber == 1)
                          ? DailyUseL10n.ref(d.scriptureRef)
                          : DailyUseL10n.t('Complete unlock'),
                      onTap: () => _openDay(p, d.dayNumber),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One day's session inside a Guided Prayer Programme.
class ProgrammeSessionScreen extends StatefulWidget {
  const ProgrammeSessionScreen({
    super.key,
    required this.programmeId,
    required this.dayNumber,
    this.now,
  });

  final String programmeId;
  final int dayNumber;
  final DateTime? now;

  static Route<void> route(
    String programmeId,
    int dayNumber, {
    DateTime? now,
  }) => MaterialPageRoute<void>(
    settings: RouteSettings(name: '/programme/$programmeId/day/$dayNumber'),
    builder: (_) => ProgrammeSessionScreen(
      programmeId: programmeId,
      dayNumber: dayNumber,
      now: now,
    ),
  );

  @override
  State<ProgrammeSessionScreen> createState() => _ProgrammeSessionScreenState();
}

class _ProgrammeSessionScreenState extends State<ProgrammeSessionScreen> {
  DateTime get _now => widget.now ?? DateTime.now();

  Future<void> _complete() async {
    GuidedProgrammes.completeDay(
      widget.programmeId,
      widget.dayNumber,
      now: _now,
    );
    await NotificationService.instance.reschedule(now: _now);
    if (!mounted) return;
    setState(() {});
    showAppSnackBar(context, DailyUseL10n.f('Day {0} completed.', <Object>[widget.dayNumber]));
  }

  @override
  Widget build(BuildContext context) {
    final GuidedProgramme? p = GuidedProgrammes.byId(widget.programmeId);
    if (p == null) {
      return Scaffold(
        backgroundColor: AppColors.paper,
        body: SafeArea(
          child: BackButtonRow(DailyUseL10n.t('Back'), onTap: () => Navigator.of(context).pop()),
        ),
      );
    }
    final ProgrammeDay day = p.sessionFor(widget.dayNumber);
    final bool done =
        GuidedProgrammes.progressOf(p.id)?.completedDays.contains(day.dayNumber) ??
        false;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            BackButtonRow(DailyUseL10n.t(p.title), onTap: () => Navigator.of(context).pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: <Widget>[
                  EyebrowLabel(DailyUseL10n.f('DAY {0} OF {1}', <Object>[day.dayNumber, p.totalDays])),
                  const SizedBox(height: 6),
                  Text(DailyUseL10n.t(day.title), style: AppTextStyles.title),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('SCRIPTURE')),
                        const SizedBox(height: 8),
                        Text(
                          '“${DailyUseL10n.t(day.scriptureText)}”',
                          style: AppTextStyles.prayerBody.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(DailyUseL10n.ref(day.scriptureRef), style: AppTextStyles.meta),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('REFLECTION')),
                        const SizedBox(height: 8),
                        Text(DailyUseL10n.t(day.reflection), style: AppTextStyles.body),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('DAILY PRAYER')),
                        const SizedBox(height: 8),
                        Text(DailyUseL10n.t(day.prayer), style: AppTextStyles.prayerBody),
                      ],
                    ),
                  ),
                  if (day.suggestedAction != null) ...<Widget>[
                    const SizedBox(height: 12),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          EyebrowLabel(DailyUseL10n.t('SUGGESTED ACTION')),
                          const SizedBox(height: 8),
                          Text(DailyUseL10n.t(day.suggestedAction!), style: AppTextStyles.body),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  PrimaryButton(
                    key: const Key('programme-session-complete'),
                    label: done
                        ? DailyUseL10n.f('Day {0} Completed', <Object>[day.dayNumber])
                        : DailyUseL10n.f('Mark Day {0} Complete', <Object>[day.dayNumber]),
                    onPressed: done ? null : _complete, expand: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
