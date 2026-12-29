import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/entitlement.dart';
import '../core/strings_150.dart';
import '../data/intention_reminders.dart';
import '../data/notification_service.dart';
import '../data/reminder_plan.dart';
import '../data/unlock_moments.dart';
import '../models/intention.dart';
import 'app_snack_bar.dart';
import 'paywall_sheet.dart';

class IntentionActions {
  const IntentionActions._();

  static bool get complete => Entitlement.instance.isComplete;

  static String time(BuildContext context, int minute) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );

  static Future<bool> ensureComplete(BuildContext context, String body) async {
    if (complete) return true;
    final bool unlocked = await PaywallSheet.show(
      context,
      leadBody: body,
      reason: UnlockReason.intentions,
    );
    return unlocked && complete;
  }

  static Future<DateTime?> pickAnsweredDate(
    BuildContext context,
    Intention intention, {
    DateTime? now,
  }) async {
    final DateTime at = now ?? DateTime.now();
    final DateTime today = DateTime(at.year, at.month, at.day);
    DateTime initial = intention.answeredAt ?? at;
    initial = DateTime(initial.year, initial.month, initial.day);
    if (initial.isAfter(today)) initial = today;
    DateTime first = DateTime(2000);
    if (initial.isBefore(first)) first = initial;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: today,
      helpText: S150.t('answeredDate'),
    );
    if (picked == null) return null;
    if (picked.year == today.year &&
        picked.month == today.month &&
        picked.day == today.day) {
      return at;
    }
    return DateTime(picked.year, picked.month, picked.day, 12);
  }

  static Future<DateTime?> answeredDate(
    BuildContext context,
    Intention intention, {
    DateTime? now,
  }) async {
    if (!complete) return now ?? DateTime.now();
    return pickAnsweredDate(context, intention, now: now);
  }

  /// Shows notices that would stop a reminder the user just chose.
  static void notice(BuildContext context, int minute, {bool bedtime = false}) {
    String? key;
    final DateTime? paused = ReminderStore.pausedUntil;
    if (!ReminderStore.masterOn) {
      key = 'masterOff';
    } else if (paused != null && paused.isAfter(DateTime.now())) {
      key = 'paused';
    } else if (!bedtime &&
        ReminderStore.quietOn &&
        QuietHours(
          startMinute: ReminderStore.quietStart,
          endMinute: ReminderStore.quietEnd,
        ).contains(minute)) {
      key = 'quietNote';
    }
    if (key != null && context.mounted) {
      showAppSnackBar(context, S150.t(key));
    }
  }

  static Future<bool> requestPermission(BuildContext context) async {
    bool granted = false;
    try {
      granted = await NotificationService.instance.requestPermission();
    } catch (_) {
      granted = false;
    }
    if (!granted && context.mounted) {
      showAppSnackBar(context, S150.t('denied'));
    }
    return granted;
  }

  static Future<void> chooseReminder(
    BuildContext context,
    String name, {
    bool showExisting = true,
  }) async {
    final IntentionReminderItem? existing = IntentionReminders.forName(name);
    if (!complete) {
      if (existing != null && showExisting) {
        final String? choice = await showModalBottomSheet<String>(
          context: context,
          builder: (BuildContext context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ListTile(
                  key: const Key('intention-reminder-unlock'),
                  leading: const Icon(Icons.lock_outline),
                  title: Text(S150.t('complete')),
                  subtitle: Text(S150.t('reminderLock')),
                  onTap: () => Navigator.pop(context, 'unlock'),
                ),
                ListTile(
                  key: const Key('intention-reminder-off'),
                  title: Text(S150.t('removeReminder')),
                  onTap: () => Navigator.pop(context, 'off'),
                ),
              ],
            ),
          ),
        );
        if (choice == 'off') {
          await turnOff(name);
          return;
        }
        if (choice != 'unlock' || !context.mounted) return;
      }
      if (!await ensureComplete(context, S150.t('reminderLock'))) return;
      if (!context.mounted) return;
    }

    if (existing != null && showExisting) {
      final String? choice = await showModalBottomSheet<String>(
        context: context,
        builder: (BuildContext context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                key: const Key('intention-reminder-time'),
                leading: const Icon(Icons.schedule),
                title: Text(S150.t('chooseTime')),
                subtitle: Text(
                  S150.t('reminderTime', <Object>[
                    time(context, existing.minuteOfDay),
                  ]),
                ),
                onTap: () => Navigator.pop(context, 'time'),
              ),
              ListTile(
                key: const Key('intention-reminder-off'),
                leading: const Icon(Icons.notifications_off_outlined),
                title: Text(S150.t('removeReminder')),
                onTap: () => Navigator.pop(context, 'off'),
              ),
            ],
          ),
        ),
      );
      if (choice == 'off') {
        await turnOff(name);
        return;
      }
      if (choice != 'time' || !context.mounted) return;
    }

    final int m = existing?.minuteOfDay ?? IntentionReminders.defaultMinute;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
    );
    if (picked == null || !context.mounted) return;
    if (!await requestPermission(context)) return;
    if (!complete) return;
    final int minute = picked.hour * 60 + picked.minute;
    IntentionReminders.set(name, minuteOfDay: minute);
    await NotificationService.instance.reschedule();
    if (context.mounted) notice(context, minute);
  }

  static Future<void> turnOff(String name) async {
    IntentionReminders.remove(name);
    await NotificationService.instance.reschedule();
  }

  static String date(DateTime d) => AppStrings.shortDate(d);
}
