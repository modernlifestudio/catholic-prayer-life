import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/strings_160.dart';
import '../data/app_analytics.dart';
import '../data/cloud_sync.dart';
import '../data/learn_prayers.dart';
import '../data/notification_service.dart';
import '../widgets/intention_actions.dart';
import '../widgets/practice_common.dart';
import 'learn_prayer_practice_screen.dart';

class LearnPrayersScreen extends StatefulWidget {
  const LearnPrayersScreen({super.key, this.now});
  final DateTime? now;

  static Route<void> route({DateTime? now}) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/learn-by-heart'),
    builder: (_) => LearnPrayersScreen(now: now),
  );

  @override
  State<LearnPrayersScreen> createState() => _LearnPrayersScreenState();
}

class _LearnPrayersScreenState extends State<LearnPrayersScreen> {
  String _query = '';
  int _filter = 0;
  bool _busy = false;
  late final Listenable _changes = Listenable.merge(<Listenable>[
    Entitlement.instance,
    CloudSync.instance,
  ]);

  @override
  void initState() {
    super.initState();
    _changes.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _changes.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _open(LearnPrayer p) async {
    if (!LearnPrayers.allowed(p.id, complete: PracticeCommon.complete)) {
      if (!await PracticeCommon.unlock(context, S160.t('learnLock'))) return;
      if (!mounted) return;
    }
    AppAnalytics.track('learn_prayer_open', AnalyticsCategory.engagement);
    await Navigator.of(
      context,
    ).push(LearnPrayerPracticeScreen.route(p.id, now: widget.now));
    if (mounted) setState(() {});
  }

  Future<void> _toggle(bool on) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (on && !await IntentionActions.requestPermission(context)) return;
      LearnPrayers.setReminder(on);
      unawaited(NotificationService.instance.reschedule(now: widget.now));
      if (on && mounted) {
        IntentionActions.notice(context, LearnPrayers.reminderMinute);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _time() async {
    final int? m = await PracticeCommon.pickTime(
      context,
      LearnPrayers.reminderMinute,
    );
    if (m == null || !mounted) return;
    setState(
      () => LearnPrayers.setReminder(LearnPrayers.reminderOn, minute: m),
    );
    unawaited(NotificationService.instance.reschedule(now: widget.now));
    IntentionActions.notice(context, m);
  }

  @override
  Widget build(BuildContext context) {
    final List<LearnPrayer> all = LearnPrayers.all();
    final Map<String, String> progress = LearnPrayers.rawProgress();
    final bool complete = PracticeCommon.complete;
    final int mastered = all
        .where(
          (LearnPrayer p) => progress[p.progressId]?.endsWith('|1') ?? false,
        )
        .length;
    final String q = _query.trim().toLowerCase();
    final List<LearnPrayer> shown = <LearnPrayer>[
      for (final LearnPrayer p in all)
        if ((q.isEmpty || p.title.toLowerCase().contains(q)) &&
            (_filter == 0 ||
                (_filter == 1 &&
                    progress.containsKey(p.progressId) &&
                    !progress[p.progressId]!.endsWith('|1')) ||
                (_filter == 2 &&
                    (progress[p.progressId]?.endsWith('|1') ?? false))))
          p,
    ];
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: PracticeCommon.bar(S160.t('learn')),
      body: SafeArea(
        child: CustomScrollView(
          key: const Key('learn-list'),
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(S160.t('learnIntro'), style: AppTextStyles.body),
                    const SizedBox(height: 16),
                    Text(
                      S160.t('masteredCount', <Object>[mastered]),
                      key: const Key('learn-mastered-count'),
                      style: AppTextStyles.labelStrong,
                    ),
                    const SizedBox(height: 12),
                    PracticeReminderCard(
                      label: S160.t('practiceReminder'),
                      on: LearnPrayers.reminderOn,
                      minute: LearnPrayers.reminderMinute,
                      busy: _busy,
                      onChanged: _toggle,
                      onTime: _time,
                      switchKey: const Key('learn-reminder'),
                      timeKey: const Key('learn-reminder-time'),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      key: const Key('learn-search'),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: S160.t('learnSearch'),
                      ),
                      onChanged: (String v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: <Widget>[
                        for (int i = 0; i < 3; i++)
                          ChoiceChip(
                            key: Key('learn-filter-$i'),
                            label: Text(
                              S160.t(
                                const <String>[
                                  'all',
                                  'learning',
                                  'mastered',
                                ][i],
                              ),
                            ),
                            selected: _filter == i,
                            onSelected: (_) => setState(() => _filter = i),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (shown.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    S160.t('noResults'),
                    style: AppTextStyles.secondary,
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              sliver: SliverList.builder(
                itemCount: shown.length,
                itemBuilder: (BuildContext context, int i) {
                  final LearnPrayer p = shown[i];
                  final bool allowed = LearnPrayers.allowed(
                    p.id,
                    complete: complete,
                  );
                  final String? pr = progress[p.progressId];
                  final bool done = pr?.endsWith('|1') ?? false;
                  String status = done
                      ? S160.t('mastered')
                      : pr != null
                      ? S160.t('learning')
                      : S160.t('notStarted');
                  if (!complete && p.id == LearnPrayers.freePrayer) {
                    status = '${S160.t('freeTaster')} · $status';
                  }
                  return ListTile(
                    key: Key('learn-prayer-${p.id}'),
                    leading: Icon(
                      !allowed
                          ? Icons.lock_outline
                          : done
                          ? Icons.check_circle_outline
                          : Icons.menu_book_outlined,
                      color: AppColors.gilt,
                    ),
                    title: Text(p.title, style: AppTextStyles.labelStrong),
                    subtitle: Text(status, style: AppTextStyles.secondary),
                    onTap: () => _open(p),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
