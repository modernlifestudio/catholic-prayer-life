import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../data/store_links.dart';
import '../data/app_storage.dart';
import '../data/daily_prayer.dart';
import '../data/notification_prompts.dart';
import '../data/notification_service.dart';
import '../data/reminder_plan.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/back_button_row.dart';
import '../widgets/contextual_notification_banner.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/primary_button.dart';
import '../data/daily_use_l10n.dart';

/// Central Daily Prayer experience (Phase 3): 2–5 minutes, free for all users.
class DailyPrayerScreen extends StatefulWidget {
  const DailyPrayerScreen({super.key, this.now});

  final DateTime? now;

  static Route<void> route({DateTime? now}) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/daily-prayer'),
    builder: (_) => DailyPrayerScreen(now: now),
  );

  @override
  State<DailyPrayerScreen> createState() => _DailyPrayerScreenState();
}

class _DailyPrayerScreenState extends State<DailyPrayerScreen> {
  late bool _completed;
  bool _justCompleted = false;

  DateTime get _day => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _completed = DailyPrayerService.isDailyCompleted(_day);
  }

  Future<void> _markPrayed() async {
    DailyPrayerService.markDailyCompleted(_day);
    setState(() {
      _completed = true;
      _justCompleted = true;
    });
    await NotificationService.instance.reschedule(now: _day);
    if (!mounted) return;
    showAppSnackBar(context, DailyUseL10n.t('Marked as prayed for today.'));
  }

  Future<void> _share(DailyPrayerEntry entry) async {
    final String text =
        '${DailyUseL10n.t(entry.title)} (${DailyUseL10n.t(entry.theme)})\n\n${DailyUseL10n.t(entry.prayerText)}\n\n“${DailyUseL10n.t(entry.scriptureText)}” — ${DailyUseL10n.ref(entry.scriptureRef)}\n\n${DailyUseL10n.t('Shared from Catholic Prayer Life')}\n${StoreLinks.shareUrl('daily')}';
    StoreLinks.recordShareTap('daily');
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final DailyPrayerEntry entry = DailyPrayerService.forDay(_day);
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: BackButtonRow(
                    DailyUseL10n.t('Today'),
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: TextButton(
                      key: const Key('daily-prayer-share'),
                      onPressed: () => _share(entry),
                      child: Text(
                        DailyUseL10n.t('Share'),
                        style: AppTextStyles.label,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: <Widget>[
                  EyebrowLabel(
                    DailyUseL10n.f('DAILY PRAYER · {0}', <Object>[
                      DailyUseL10n.t(entry.theme).toUpperCase(),
                    ]),
                  ),
                  const SizedBox(height: 6),
                  Text(DailyUseL10n.t(entry.title), style: AppTextStyles.title),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('PRAYER OF THE DAY')),
                        const SizedBox(height: 8),
                        Text(
                          DailyUseL10n.t(entry.prayerText),
                          style: AppTextStyles.prayerBody,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('SCRIPTURE')),
                        const SizedBox(height: 8),
                        Text(
                          '“${DailyUseL10n.t(entry.scriptureText)}”',
                          style: AppTextStyles.prayerBody.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          DailyUseL10n.ref(entry.scriptureRef),
                          style: AppTextStyles.meta,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('SHORT REFLECTION')),
                        const SizedBox(height: 8),
                        Text(
                          DailyUseL10n.t(entry.reflection),
                          style: AppTextStyles.body,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('DAILY INTENTION')),
                        const SizedBox(height: 8),
                        Text(
                          DailyUseL10n.t(entry.dailyIntention),
                          style: AppTextStyles.body,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('CLOSING PRAYER')),
                        const SizedBox(height: 8),
                        Text(
                          DailyUseL10n.t(entry.closingPrayer),
                          style: AppTextStyles.prayerBody,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    key: const Key('daily-prayer-mark-prayed'),
                    label: _completed
                        ? DailyUseL10n.t('Prayed Today')
                        : DailyUseL10n.t('Mark as Prayed'),
                    onPressed: _completed ? null : _markPrayed,
                    expand: true,
                  ),
                  ContextualNotificationBanner(
                    placement: _justCompleted
                        ? NotificationPromptPlacement.firstPrayerCompleted
                        : NotificationPromptPlacement.dailyPrayerViewed,
                    onEnabled: () async {
                      AppStorage.setFlag(ReminderStore.dailyPrayerOnKey, true);
                    },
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
