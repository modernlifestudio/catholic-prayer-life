import 'package:flutter/material.dart';

import '../core/app_text_styles.dart';
import '../core/strings_150.dart';
import '../data/cloud_sync.dart';
import '../data/prayer_streak.dart';
import '../data/spiritual_days.dart';
import 'app_card.dart';
import '../core/liturgical_theme.dart';
import 'liturgical_look.dart';

class PrayerDaysCard extends StatefulWidget {
  const PrayerDaysCard({super.key, required this.now, this.onChanged});

  final DateTime now;
  final VoidCallback? onChanged;

  @override
  State<PrayerDaysCard> createState() => _PrayerDaysCardState();
}

class _PrayerDaysCardState extends State<PrayerDaysCard> {
  @override
  void initState() {
    super.initState();
    CloudSync.instance.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    CloudSync.instance.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LiturgicalPalette? look = LookScope.maybeOf(context);
    final PrayerStreak s = PrayerStreak.current(widget.now);
    final String title = s.days == 1
        ? S150.t('daysOne')
        : S150.t('daysMany', <Object>[s.days]);
    final String note = s.days == 0
        ? S150.t(s.hasPrayed ? 'daysReturn' : 'daysEmpty')
        : S150.t(s.graceRecent ? 'daysGrace' : 'daysNote');
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        key: const Key('journey-prayer-days'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (s.days > 0) ...<Widget>[
              Text(
                title,
                style: (look == null
                    ? AppTextStyles.heading
                    : LookStyles(look).heading),
              ),
              const SizedBox(height: 4),
            ],
            Text(
              note,
              style: (look == null
                  ? AppTextStyles.secondary
                  : LookStyles(look).secondary),
            ),
            const SizedBox(height: 4),
            if (s.prayedToday)
              Text(
                S150.t('prayedToday'),
                style: (look == null
                    ? AppTextStyles.meta
                    : LookStyles(look).meta),
              )
            else
              TextButton(
                key: const Key('journey-mark-prayed'),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () {
                  SpiritualDays.record(widget.now);
                  setState(() {});
                  widget.onChanged?.call();
                },
                child: Text(
                  S150.t('markPrayed'),
                  style: look == null ? null : LookStyles(look).labelStrong,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
