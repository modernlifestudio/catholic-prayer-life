import 'package:flutter/material.dart';

import '../core/app_text_styles.dart';
import '../data/app_storage.dart';
import '../data/notification_service.dart';
import '../data/reminder_plan.dart';
import 'saintle_text.dart';

class SaintleReminders {
  const SaintleReminders._();

  static const String enabledKey = 'saintle_reminder_on_v1';
  static const String minuteKey = 'saintle_reminder_minute_v1';
  static const int defaultMinute = 12 * 60;

  static bool get enabled => AppStorage.getFlag(enabledKey);

  static int get minute {
    final int m = AppStorage.getInt(minuteKey, fallback: defaultMinute);
    return m >= 0 && m < 24 * 60 ? m : defaultMinute;
  }

  static void disable() => AppStorage.setFlag(enabledKey, false);

  static Future<bool> setEnabled(bool on) async {
    if (on) {
      bool granted = false;
      try {
        granted = await NotificationService.instance.requestPermission();
      } catch (_) {
        granted = false;
      }
      if (!granted) {
        disable();
        await NotificationService.instance.reschedule();
        return false;
      }
    }
    AppStorage.setFlag(enabledKey, on);
    await NotificationService.instance.reschedule();
    return true;
  }

  static Future<void> setMinute(int value) async {
    if (value < 0 || value >= 24 * 60) return;
    AppStorage.setInt(minuteKey, value);
    await NotificationService.instance.reschedule();
  }
}

class SaintleReminderPanel extends StatefulWidget {
  const SaintleReminderPanel({super.key});

  @override
  State<SaintleReminderPanel> createState() => _SaintleReminderPanelState();
}

class _SaintleReminderPanelState extends State<SaintleReminderPanel> {
  bool _busy = false;
  bool _denied = false;

  Future<void> _toggle(bool on) async {
    setState(() => _busy = true);
    final bool ok = await SaintleReminders.setEnabled(on);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _denied = !ok;
    });
  }

  Future<void> _pick() async {
    final int m = SaintleReminders.minute;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
    );
    if (picked == null) return;
    await SaintleReminders.setMinute(picked.hour * 60 + picked.minute);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bool on = SaintleReminders.enabled;
    final int m = SaintleReminders.minute;
    final DateTime? pause = ReminderStore.pausedUntil;
    final bool paused =
        !ReminderStore.masterOn ||
        (pause != null && pause.isAfter(DateTime.now()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SwitchListTile.adaptive(
          key: const Key('saintle-reminder'),
          contentPadding: EdgeInsets.zero,
          title: Text(SaintleText.t('reminder'), style: AppTextStyles.body),
          value: on,
          onChanged: _busy ? null : _toggle,
        ),
        if (on)
          ListTile(
            key: const Key('saintle-reminder-time'),
            contentPadding: EdgeInsets.zero,
            title: Text(
              SaintleText.t('reminderTime'),
              style: AppTextStyles.secondary,
            ),
            trailing: Text(
              MaterialLocalizations.of(context).formatTimeOfDay(
                TimeOfDay(hour: m ~/ 60, minute: m % 60),
                alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(
                  context,
                ),
              ),
            ),
            onTap: _pick,
          ),
        if (_denied)
          Text(SaintleText.t('reminderDenied'), style: AppTextStyles.secondary),
        if (on && paused)
          Text(SaintleText.t('reminderPaused'), style: AppTextStyles.secondary),
      ],
    );
  }
}
