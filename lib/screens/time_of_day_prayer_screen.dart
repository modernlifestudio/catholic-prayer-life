import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../data/app_storage.dart';
import '../data/daily_prayer.dart';
import '../data/notification_prompts.dart';
import '../data/notification_service.dart';
import '../data/reminder_plan.dart';
import '../widgets/app_card.dart';
import '../widgets/app_segmented_control.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/back_button_row.dart';
import '../widgets/contextual_notification_banner.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/primary_button.dart';
import '../data/daily_use_l10n.dart';

/// Morning, Midday and Evening Prayer experiences (Phase 4).
class TimeOfDayPrayerScreen extends StatefulWidget {
  const TimeOfDayPrayerScreen({
    super.key,
    required this.initialSlot,
    this.now,
  });

  final PrayerTimeSlot initialSlot;
  final DateTime? now;

  static Route<void> route(PrayerTimeSlot slot, {DateTime? now}) =>
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/prayer-time/${slot.name}'),
        builder: (_) => TimeOfDayPrayerScreen(initialSlot: slot, now: now),
      );

  @override
  State<TimeOfDayPrayerScreen> createState() => _TimeOfDayPrayerScreenState();
}

class _TimeOfDayPrayerScreenState extends State<TimeOfDayPrayerScreen> {
  late PrayerTimeSlot _slot;
  bool _justCompleted = false;

  DateTime get _day => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _slot = widget.initialSlot;
  }

  Future<void> _markCompleted() async {
    DailyPrayerService.markSlotCompleted(_slot, _day);
    setState(() => _justCompleted = true);
    await NotificationService.instance.reschedule(now: _day);
    if (!mounted) return;
    showAppSnackBar(
      context,
      DailyUseL10n.f('{0} marked as prayed.', <Object>[DailyUseL10n.t(DailyPrayerService.forSlot(_slot, _day).title)]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TimeOfDayPrayer prayer = DailyPrayerService.forSlot(_slot, _day);
    final bool done = DailyPrayerService.isSlotCompleted(_slot, _day);
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            BackButtonRow(DailyUseL10n.t('Today'), onTap: () => Navigator.of(context).pop()),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
              child: AppSegmentedControl(
                labels: <String>[DailyUseL10n.t('Morning'), DailyUseL10n.t('Midday'), DailyUseL10n.t('Evening')],
                selectedIndex: _slot.index,
                onChanged: (int i) => setState(() {
                  _slot = PrayerTimeSlot.values[i];
                  _justCompleted = false;
                }),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
                children: <Widget>[
                  Text(DailyUseL10n.t(prayer.title), style: AppTextStyles.title),
                  const SizedBox(height: 4),
                  Text(DailyUseL10n.t(prayer.subtitle), style: AppTextStyles.meta),
                  const SizedBox(height: 16),
                  for (final TimePrayerSection sec in prayer.sections) ...<Widget>[
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          EyebrowLabel(DailyUseL10n.t(sec.heading).toUpperCase()),
                          const SizedBox(height: 8),
                          Text(DailyUseL10n.t(sec.body), style: AppTextStyles.prayerBody),
                          if (sec.citation != null) ...<Widget>[
                            const SizedBox(height: 6),
                            Text(DailyUseL10n.ref(sec.citation!), style: AppTextStyles.meta),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 8),
                  PrimaryButton(
                    key: Key('slot-mark-prayed-${_slot.name}'),
                    label: done ? DailyUseL10n.t('Prayed Today') : DailyUseL10n.t('Mark as Prayed'),
                    onPressed: done ? null : _markCompleted, expand: true,
                  ),
                  if (_justCompleted)
                    ContextualNotificationBanner(
                      placement:
                          NotificationPromptPlacement.firstPrayerCompleted,
                      onEnabled: () async {
                        if (_slot == PrayerTimeSlot.morning) {
                          AppStorage.setDailyOn(true);
                        } else if (_slot == PrayerTimeSlot.midday) {
                          AppStorage.setFlag(ReminderStore.middayOnKey, true);
                        } else {
                          NotificationService.saveEvening(on: true);
                        }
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
