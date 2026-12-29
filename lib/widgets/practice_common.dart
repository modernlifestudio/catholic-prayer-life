import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/strings_150.dart';
import '../data/unlock_moments.dart';
import 'app_card.dart';
import 'intention_actions.dart';
import 'paywall_sheet.dart';

class PracticeCommon {
  const PracticeCommon._();

  static bool get complete => Entitlement.instance.isComplete;

  static Future<bool> unlock(BuildContext context, String body) async {
    if (complete) return true;
    await PaywallSheet.show(
      context,
      leadBody: body,
      reason: UnlockReason.feature,
    );
    return complete;
  }

  static PreferredSizeWidget bar(String title, {List<Widget>? actions}) =>
      AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(title, style: AppTextStyles.heading),
        actions: actions,
      );

  static Future<int?> pickTime(BuildContext context, int minute) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }
}

class PracticeReminderCard extends StatelessWidget {
  const PracticeReminderCard({
    super.key,
    required this.label,
    required this.on,
    required this.minute,
    required this.onChanged,
    required this.onTime,
    this.busy = false,
    this.switchKey,
    this.timeKey,
  });

  final String label;
  final bool on;
  final int minute;
  final ValueChanged<bool> onChanged;
  final VoidCallback onTime;
  final bool busy;
  final Key? switchKey;
  final Key? timeKey;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(label, style: AppTextStyles.labelStrong)),
            Switch(
              key: switchKey,
              value: on,
              onChanged: busy ? null : onChanged,
            ),
          ],
        ),
        if (on)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: timeKey,
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: busy ? null : onTime,
              child: Text(
                S150.t('reminderTime', <Object>[
                  IntentionActions.time(context, minute),
                ]),
              ),
            ),
          ),
      ],
    ),
  );
}
