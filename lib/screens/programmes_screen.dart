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
            BackButtonRow('Today', onTap: () => Navigator.of(context).pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: <Widget>[
                  const EyebrowLabel('GUIDED PRAYER PROGRAMMES'),
                  const SizedBox(height: 6),
                  Text('Daily Prayer Journeys', style: AppTextStyles.title),
                  const SizedBox(height: 6),
                  Text(
                    'Structured multi-day Catholic journeys with Scripture, reflection, prayer and optional reminders.',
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
        status = 'Completed';
      } else if (progress!.paused) {
        status =
            'Paused · ${progress!.completedDays.length}/${programme.totalDays} days';
      } else {
        status =
            'Day ${progress!.nextDay(programme.totalDays)} of ${programme.totalDays}';
      }
    } else {
      status = unlocked
          ? '${programme.totalDays} days · Free'
          : '${programme.totalDays} days · Day 1 free';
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
                  child: Text(programme.title, style: AppTextStyles.heading),
                ),
                Text(
                  status,
                  style: AppTextStyles.meta.copyWith(color: AppColors.gilt),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(programme.subtitle, style: AppTextStyles.secondary),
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
          child: BackButtonRow('Back', onTap: () => Navigator.of(context).pop()),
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
            BackButtonRow('Programmes', onTap: () => Navigator.of(context).pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: <Widget>[
                  EyebrowLabel('${p.category.toUpperCase()} · ${p.totalDays} DAYS'),
                  const SizedBox(height: 6),
                  Text(p.title, style: AppTextStyles.title),
                  const SizedBox(height: 10),
                  Text(p.introduction, style: AppTextStyles.body),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    key: const Key('programme-primary-cta'),
                    label: pr == null
                        ? 'Begin Day 1'
                        : finished
                        ? 'Review Day ${p.totalDays}'
                        : pr.paused
                        ? 'Resume Day $nextDay'
                        : 'Continue Day $nextDay',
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
                      'Daily programme reminder',
                      trailing: AppSwitch(
                        key: const Key('programme-reminder-switch'),
                        value: pr.reminderEnabled,
                        onChanged: (bool v) => _toggleReminder(pr, v),
                      ),
                    ),
                    SettingsRow(
                      pr.paused ? 'Resume programme' : 'Pause programme',
                      key: const Key('programme-pause-row'),
                      subtitle: pr.paused
                          ? 'Reminders are paused until you resume'
                          : 'Take a break without losing your progress',
                      onTap: () => _togglePause(pr),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const EyebrowLabel('SESSIONS'),
                  const SizedBox(height: 8),
                  for (final ProgrammeDay d in p.days) ...<Widget>[
                    SettingsRow(
                      'Day ${d.dayNumber}: ${d.title}',
                      key: Key('programme-day-${d.dayNumber}'),
                      subtitle: (pr?.completedDays.contains(d.dayNumber) ?? false)
                          ? 'Completed'
                          : (p.isFree || Entitlement.instance.isComplete || d.dayNumber == 1)
                          ? d.scriptureRef
                          : 'Complete unlock',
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
    showAppSnackBar(context, 'Day ${widget.dayNumber} completed.');
  }

  @override
  Widget build(BuildContext context) {
    final GuidedProgramme? p = GuidedProgrammes.byId(widget.programmeId);
    if (p == null) {
      return Scaffold(
        backgroundColor: AppColors.paper,
        body: SafeArea(
          child: BackButtonRow('Back', onTap: () => Navigator.of(context).pop()),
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
            BackButtonRow(p.title, onTap: () => Navigator.of(context).pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: <Widget>[
                  EyebrowLabel('DAY ${day.dayNumber} OF ${p.totalDays}'),
                  const SizedBox(height: 6),
                  Text(day.title, style: AppTextStyles.title),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const EyebrowLabel('SCRIPTURE'),
                        const SizedBox(height: 8),
                        Text(
                          '“${day.scriptureText}”',
                          style: AppTextStyles.prayerBody.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(day.scriptureRef, style: AppTextStyles.meta),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const EyebrowLabel('REFLECTION'),
                        const SizedBox(height: 8),
                        Text(day.reflection, style: AppTextStyles.body),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const EyebrowLabel('DAILY PRAYER'),
                        const SizedBox(height: 8),
                        Text(day.prayer, style: AppTextStyles.prayerBody),
                      ],
                    ),
                  ),
                  if (day.suggestedAction != null) ...<Widget>[
                    const SizedBox(height: 12),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const EyebrowLabel('SUGGESTED ACTION'),
                          const SizedBox(height: 8),
                          Text(day.suggestedAction!, style: AppTextStyles.body),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  PrimaryButton(
                    key: const Key('programme-session-complete'),
                    label: done
                        ? 'Day ${day.dayNumber} Completed'
                        : 'Mark Day ${day.dayNumber} Complete',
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
