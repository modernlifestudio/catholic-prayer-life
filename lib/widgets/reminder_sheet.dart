import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

enum ReminderChoice { inAnHour, thisEvening, tomorrowMorning, pick }

class ReminderSheet extends StatelessWidget {
  const ReminderSheet({super.key});

  static Future<ReminderChoice?> show(BuildContext context) {
    return showModalBottomSheet<ReminderChoice>(
      context: context,
      backgroundColor: AppColors.paper,
      isScrollControlled: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (BuildContext context) => const ReminderSheet(),
    );
  }

  static const List<({ReminderChoice choice, String label})> _options =
      <({ReminderChoice choice, String label})>[
        (choice: ReminderChoice.inAnHour, label: AppStrings.remindInAnHour),
        (
          choice: ReminderChoice.thisEvening,
          label: AppStrings.remindThisEvening,
        ),
        (
          choice: ReminderChoice.tomorrowMorning,
          label: AppStrings.remindTomorrowMorning,
        ),
        (choice: ReminderChoice.pick, label: AppStrings.remindPickTime),
      ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(_options.length, (int i) {
          return _row(
            context,
            _options[i],
            showDivider: i != _options.length - 1,
          );
        }),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    ({ReminderChoice choice, String label}) option, {
    required bool showDivider,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).pop(option.choice),
      child: Column(
        children: <Widget>[
          SizedBox(
            height: AppSpacing.sheetRowHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(option.label, style: AppTextStyles.sheetLabel),
              ),
            ),
          ),
          if (showDivider)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
              child: Divider(
                height: AppSpacing.hairlineWidth,
                thickness: AppSpacing.hairlineWidth,
                color: AppColors.hairline,
              ),
            ),
        ],
      ),
    );
  }
}
