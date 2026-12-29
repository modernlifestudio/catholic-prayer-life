import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_refresh.dart';
import '../core/app_text_styles.dart';
import '../core/day_clock.dart';
import '../widgets/app_card.dart';
import 'saintle_controller.dart';
import 'saintle_game.dart';
import 'saintle_screen.dart';
import 'saintle_text.dart';

class SaintleEntry extends StatelessWidget {
  const SaintleEntry({super.key}) : compact = false;
  const SaintleEntry.today({super.key}) : compact = true;

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final SaintleController c = SaintleController.instance;
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        c,
        DayClock.instance.tick,
        AppRefresh.tick,
      ]),
      builder: (BuildContext context, _) {
        final bool played = c.streak.played(c.now);
        void open() => SaintleScreen.open(context);
        if (compact) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton.icon(
                key: const Key('today-saintle'),
                onPressed: open,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.inkSoft,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 44),
                ),
                icon: const Icon(Icons.extension_outlined, size: 18),
                label: Text(
                  SaintleText.t(played ? 'todayDone' : 'today'),
                  style: AppTextStyles.label.copyWith(color: AppColors.inkSoft),
                ),
              ),
            ),
          );
        }
        final int number = SaintleDaily.number(c.now);
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Semantics(
            button: true,
            child: AppCard(
              key: const Key('pray-saintle'),
              onTap: open,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Saintle #$number', style: AppTextStyles.rowTitle),
                        const SizedBox(height: 4),
                        Text(
                          SaintleText.t('summary'),
                          style: AppTextStyles.secondary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          SaintleText.t(played ? 'done' : 'play'),
                          style: AppTextStyles.meta.copyWith(
                            color: AppColors.gilt,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right, color: AppColors.inkSoft),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
