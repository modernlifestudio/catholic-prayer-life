import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/s12.dart';
import '../data/church_calendar.dart';
import '../widgets/eyebrow_label.dart';

Color liturgicalColour(String code) => switch (code) {
  'w' => const Color(0xFFD9CFB8),
  'r' => const Color(0xFFA0453D),
  'p' => const Color(0xFF6B5E85),
  'o' => const Color(0xFFC08A97),
  'k' => const Color(0xFF3A3530),
  _ => const Color(0xFF5F7D62),
};

/// Region picker shared by Settings and the calendar screen.
Future<String?> pickCalendarRegion(BuildContext context) {
  final String current = ChurchCalendar.region;
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.paper,
    isScrollControlled: true,
    builder: (BuildContext context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: <Widget>[
          for (final String r in ChurchCalendar.regions)
            ListTile(
              key: Key('region-$r'),
              title: Text(ChurchCalendar.regionLabel(r)),
              trailing: r == current ? Icon(Icons.check, color: AppColors.gilt) : null,
              onTap: () => Navigator.of(context).pop(r),
            ),
        ],
      ),
    ),
  );
}

/// Today's celebrations and the next 30 days, for the chosen calendar.
class ChurchCalendarScreen extends StatefulWidget {
  const ChurchCalendarScreen({super.key, this.now});

  final DateTime? now;

  static Route<void> route({DateTime? now}) => MaterialPageRoute<void>(
    builder: (_) => ChurchCalendarScreen(now: now),
  );

  @override
  State<ChurchCalendarScreen> createState() => _ChurchCalendarScreenState();
}

class _ChurchCalendarScreenState extends State<ChurchCalendarScreen> {
  DateTime get _now => widget.now ?? DateTime.now();

  Future<void> _changeRegion() async {
    final String? r = await pickCalendarRegion(context);
    if (r == null) return;
    ChurchCalendar.setRegion(r);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final DateTime start = DateTime(_now.year, _now.month, _now.day);
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(S12.t('calendarTitle'), style: AppTextStyles.heading),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: <Widget>[
          InkWell(
            key: const Key('calendar-region'),
            onTap: _changeRegion,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap8),
              child: Row(
                children: <Widget>[
                  Flexible(
                    child: Text(S12.t('calendarRegion'), style: AppTextStyles.settingsLabel),
                  ),
                  const SizedBox(width: AppSpacing.gap12),
                  Expanded(
                    child: Text(
                      ChurchCalendar.regionLabel(ChurchCalendar.region),
                      style: AppTextStyles.settingsValue,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.gap16),
          for (int i = 0; i < 30; i++)
            _day(DateTime(start.year, start.month, start.day + i), today: i == 0),
          const SizedBox(height: AppSpacing.gap16),
          Text(S12.t('calendarSource'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
        ],
      ),
    );
  }

  Widget _day(DateTime date, {required bool today}) {
    final Celebration? c = ChurchCalendar.principal(date);
    if (c == null) return const SizedBox.shrink();
    final List<Celebration> optional = ChurchCalendar.optionalOn(date);
    final bool holy = c.isUniversalHolyDay && date.weekday != DateTime.sunday;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.gap12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6, right: AppSpacing.gap8),
            decoration: BoxDecoration(color: liturgicalColour(c.colour), shape: BoxShape.circle),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                EyebrowLabel(today ? S12.t('churchToday') : AppStrings.dayLabel(date)),
                Text(c.name, style: AppTextStyles.body),
                Text(
                  c.rankLabel,
                  style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
                ),
                if (optional.isNotEmpty && c.rank == CelebrationRank.weekday)
                  Text(
                    S12.t('alsoToday', <Object>[optional.map((Celebration o) => o.name).join('; ')]),
                    style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
                  ),
                if (holy)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.gap4),
                    child: Text(
                      S12.t('holyDayNote'),
                      key: Key('holy-day-${date.month}-${date.day}'),
                      style: AppTextStyles.label.copyWith(color: AppColors.gilt),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
