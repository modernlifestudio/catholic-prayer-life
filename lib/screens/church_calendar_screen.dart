import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/s12.dart';
import '../core/strings_125.dart';
import '../core/ui_copy.dart';
import '../data/church_calendar.dart';
import '../data/liturgical_calendar.dart';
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

/// The Church's year, month by month (2026 to 2032), with the Holy Days of
/// Obligation on a second, quiet tab.
class ChurchCalendarScreen extends StatefulWidget {
  const ChurchCalendarScreen({super.key, this.now, this.initialTab = 0});

  final DateTime? now;
  final int initialTab;

  static const int firstYear = 2026;
  static const int lastYear = 2032;

  static Route<void> route({DateTime? now, int initialTab = 0}) =>
      MaterialPageRoute<void>(
        builder: (_) => ChurchCalendarScreen(now: now, initialTab: initialTab),
      );

  /// Each universal holy day and its date in [year] for the chosen calendar.
  static List<({DateTime date, Celebration celebration})> holyDaysIn(int year) {
    final List<({DateTime date, Celebration celebration})> out =
        <({DateTime date, Celebration celebration})>[];
    final Set<String> seen = <String>{};
    for (DateTime d = DateTime(year); d.year == year; d = DateTime(d.year, d.month, d.day + 1)) {
      for (final Celebration c in ChurchCalendar.on(d)) {
        if (c.isUniversalHolyDay && seen.add(c.id)) {
          out.add((date: d, celebration: c));
        }
      }
    }
    return out;
  }

  /// A short history or explanation for a day, if there is one.
  static String? explanation(DateTime date, Celebration c) {
    if (c.isUniversalHolyDay) return S125.t('hdH_${c.id}');
    final String key = 'season_${LiturgicalCalendar.seasonFor(date).key}';
    if (strings125['en']!.containsKey(key)) return S125.t(key);
    return null;
  }

  @override
  State<ChurchCalendarScreen> createState() => _ChurchCalendarScreenState();
}

class _ChurchCalendarScreenState extends State<ChurchCalendarScreen> {
  DateTime get _now => widget.now ?? DateTime.now();
  late DateTime _month;
  late DateTime _selected;
  late int _tab = widget.initialTab;

  DateTime get _today => DateTime(_now.year, _now.month, _now.day);

  @override
  void initState() {
    super.initState();
    final DateTime t = _clamp(_today);
    _month = DateTime(t.year, t.month);
    _selected = t;
  }

  static DateTime _clamp(DateTime d) {
    if (d.year < ChurchCalendarScreen.firstYear) return DateTime(ChurchCalendarScreen.firstYear);
    if (d.year > ChurchCalendarScreen.lastYear) return DateTime(ChurchCalendarScreen.lastYear, 12, 31);
    return d;
  }

  bool get _canBack => !(_month.year == ChurchCalendarScreen.firstYear && _month.month == 1);
  bool get _canForward => !(_month.year == ChurchCalendarScreen.lastYear && _month.month == 12);

  void _shift(int by) => setState(() {
    _month = DateTime(_month.year, _month.month + by);
    final int last = DateTime(_month.year, _month.month + 1, 0).day;
    _selected = DateTime(_month.year, _month.month, _selected.day > last ? last : _selected.day);
  });

  void _goToday() => setState(() {
    final DateTime t = _clamp(_today);
    _month = DateTime(t.year, t.month);
    _selected = t;
  });

  Future<void> _changeRegion() async {
    final String? r = await pickCalendarRegion(context);
    if (r == null) return;
    ChurchCalendar.setRegion(r);
    if (mounted) setState(() {});
  }

  Future<void> _pickMonth() async {
    final DateTime? picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: AppColors.paper,
      isScrollControlled: true,
      builder: (BuildContext context) => SafeArea(
        child: SizedBox(
          height: 420,
          child: ListView(
            key: const Key('calendar-month-picker'),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                child: Text(S125.t('calPickMonth'), style: AppTextStyles.heading),
              ),
              for (int y = ChurchCalendarScreen.firstYear; y <= ChurchCalendarScreen.lastYear; y++) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
                  child: EyebrowLabel('$y'),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.gap8),
                  child: Wrap(
                    spacing: AppSpacing.gap4,
                    runSpacing: AppSpacing.gap4,
                    children: <Widget>[
                      for (int m = 1; m <= 12; m++)
                        ChoiceChip(
                          key: Key('pick-$y-$m'),
                          label: Text(_monthName(m).substring(0, 3)),
                          selected: _month.year == y && _month.month == m,
                          onSelected: (_) => Navigator.of(context).pop(DateTime(y, m)),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _month = picked;
      _selected = (picked.year == _today.year && picked.month == _today.month) ? _today : picked;
    });
  }

  static String _monthName(int m) =>
      UiCopy.month(m, AppStrings.monthNames[m - 1]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(S12.t('calendarTitle'), style: AppTextStyles.heading),
      ),
      body: ListView(
        key: const Key('calendar-scroll'),
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: <Widget>[
          Center(
            child: SegmentedButton<int>(
              key: const Key('calendar-tabs'),
              showSelectedIcon: false,
              segments: <ButtonSegment<int>>[
                ButtonSegment<int>(value: 0, label: Text(S125.t('calTabCalendar'), key: const Key('tab-calendar'))),
                ButtonSegment<int>(value: 1, label: Text(S125.t('calTabHolyDays'), key: const Key('tab-holy-days'))),
              ],
              selected: <int>{_tab},
              // 1.2.3: parchment and gilt, not the default Material tint.
              style: calendarTabStyle(),
              onSelectionChanged: (Set<int> s) => setState(() => _tab = s.first),
            ),
          ),
          const SizedBox(height: AppSpacing.gap16),
          InkWell(
            key: const Key('calendar-region'),
            onTap: _changeRegion,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap8),
              child: Row(
                children: <Widget>[
                  Flexible(child: Text(S12.t('calendarRegion'), style: AppTextStyles.settingsLabel)),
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
          const SizedBox(height: AppSpacing.gap12),
          if (_tab == 0) ..._calendar() else ..._holyDays(),
          const SizedBox(height: AppSpacing.gap16),
          Text(S12.t('calendarSource'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
        ],
      ),
    );
  }

  // ---- Calendar tab -------------------------------------------------------

  List<Widget> _calendar() {
    final bool showToday = !(_month.year == _today.year && _month.month == _today.month) ||
        _selected != _today;
    return <Widget>[
      Row(
        children: <Widget>[
          Expanded(
            child: InkWell(
              key: const Key('calendar-month-title'),
              onTap: _pickMonth,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap8),
                child: Text(
                  '${_monthName(_month.month)} ${_month.year}',
                  style: AppTextStyles.title,
                ),
              ),
            ),
          ),
          if (showToday && _today.year >= ChurchCalendarScreen.firstYear && _today.year <= ChurchCalendarScreen.lastYear)
            TextButton(
              key: const Key('calendar-today'),
              onPressed: _goToday,
              child: Text(S125.t('calToday'), style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt)),
            ),
          IconButton(
            key: const Key('calendar-prev'),
            tooltip: S125.t('calPrevMonth'),
            onPressed: _canBack ? () => _shift(-1) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            key: const Key('calendar-next'),
            tooltip: S125.t('calNextMonth'),
            onPressed: _canForward ? () => _shift(1) : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.gap8),
      _grid(),
      const SizedBox(height: AppSpacing.gap16),
      _detail(_selected),
      const SizedBox(height: AppSpacing.gap24),
      ..._upcoming(),
    ];
  }

  Widget _grid() {
    final List<String> initials = S125.t('calWeekdays').split(',');
    final int lead = DateTime(_month.year, _month.month).weekday - 1;
    final int days = DateTime(_month.year, _month.month + 1, 0).day;
    final int cells = ((lead + days + 6) ~/ 7) * 7;
    return Column(
      key: Key('calendar-grid-${_month.year}-${_month.month}'),
      children: <Widget>[
        Row(
          children: <Widget>[
            for (final String w in initials)
              Expanded(
                child: Center(
                  child: Text(w, style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.gap4),
        for (int row = 0; row < cells ~/ 7; row++)
          Row(
            children: <Widget>[
              for (int col = 0; col < 7; col++)
                Expanded(child: _cell(row * 7 + col - lead + 1, days)),
            ],
          ),
      ],
    );
  }

  Widget _cell(int day, int days) {
    if (day < 1 || day > days) return const SizedBox(height: 46);
    final DateTime date = DateTime(_month.year, _month.month, day);
    final Celebration? c = ChurchCalendar.principal(date);
    final bool isToday = date == _today;
    final bool isSelected = date == _selected;
    return InkWell(
      key: Key('day-${date.year}-${date.month}-$day'),
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() => _selected = date),
      child: SizedBox(
        height: 46,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.gilt.withValues(alpha: 0.18) : null,
                border: isToday ? Border.all(color: AppColors.gilt, width: 1.2) : null,
              ),
              child: Text(
                '$day',
                style: (isSelected ? AppTextStyles.labelStrong : AppTextStyles.label)
                    .copyWith(color: AppColors.ink),
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c == null ? Colors.transparent : liturgicalColour(c.colour),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(DateTime date) {
    final Celebration? c = ChurchCalendar.principal(date);
    if (c == null) {
      return Text(S125.t('calNoData'), style: AppTextStyles.secondary);
    }
    final List<Celebration> optional = ChurchCalendar.optionalOn(date);
    final bool holy = c.isUniversalHolyDay && date.weekday != DateTime.sunday;
    final String? why = ChurchCalendarScreen.explanation(date, c);
    return Container(
      key: const Key('calendar-detail'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: AppColors.hairline, width: AppSpacing.hairlineWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          EyebrowLabel(date == _today ? S12.t('churchToday') : AppStrings.dayLabel(date)),
          const SizedBox(height: AppSpacing.gap4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 7, right: AppSpacing.gap8),
                decoration: BoxDecoration(color: liturgicalColour(c.colour), shape: BoxShape.circle),
              ),
              Expanded(child: Text(c.name, key: const Key('calendar-detail-name'), style: AppTextStyles.heading)),
            ],
          ),
          Text(c.rankLabel, style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
          if (optional.isNotEmpty && c.rank == CelebrationRank.weekday) ...<Widget>[
            const SizedBox(height: AppSpacing.gap6),
            Text(
              '${S125.t('calAlso')}: ${optional.map((Celebration o) => o.name).join('; ')}',
              style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
            ),
          ],
          if (holy)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.gap6),
              child: Text(
                S12.t('holyDayNote'),
                key: Key('holy-day-${date.month}-${date.day}'),
                style: AppTextStyles.label.copyWith(color: AppColors.gilt),
              ),
            ),
          if (why != null) ...<Widget>[
            const SizedBox(height: AppSpacing.gap8),
            Text(why, key: const Key('calendar-detail-why'), style: AppTextStyles.secondary),
          ],
        ],
      ),
    );
  }

  List<Widget> _upcoming() {
    final DateTime from = _selected.isBefore(_today) ? _today : _selected;
    final List<({DateTime date, Celebration celebration})> next =
        ChurchCalendar.upcoming(from, days: 45).take(5).toList();
    if (next.isEmpty) return const <Widget>[];
    return <Widget>[
      EyebrowLabel(S125.t('calUpcoming')),
      const SizedBox(height: AppSpacing.gap8),
      for (final ({DateTime date, Celebration celebration}) e in next)
        InkWell(
          key: Key('upcoming-${e.celebration.id}'),
          onTap: () => setState(() {
            _month = DateTime(e.date.year, e.date.month);
            _selected = e.date;
          }),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(top: 7, right: AppSpacing.gap8),
                  decoration: BoxDecoration(color: liturgicalColour(e.celebration.colour), shape: BoxShape.circle),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(e.celebration.name, style: AppTextStyles.body),
                      Text(
                        '${AppStrings.dayLabel(e.date)} · ${e.celebration.rankLabel}',
                        style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ];
  }

  // ---- Holy Days tab ------------------------------------------------------

  List<Widget> _holyDays() {
    final int year = _month.year;
    final List<({DateTime date, Celebration celebration})> days =
        ChurchCalendarScreen.holyDaysIn(year);
    final TextStyle meta = AppTextStyles.label.copyWith(color: AppColors.greyWarm);
    return <Widget>[
      Row(
        children: <Widget>[
          IconButton(
            key: const Key('holy-prev-year'),
            onPressed: year > ChurchCalendarScreen.firstYear
                ? () => setState(() => _month = DateTime(year - 1, _month.month))
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(child: Center(child: Text('$year', key: const Key('holy-year'), style: AppTextStyles.title))),
          IconButton(
            key: const Key('holy-next-year'),
            onPressed: year < ChurchCalendarScreen.lastYear
                ? () => setState(() => _month = DateTime(year + 1, _month.month))
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.gap8),
      Text(S125.t('hdIntro', <Object>[year]), style: AppTextStyles.secondary),
      const SizedBox(height: AppSpacing.gap8),
      Text(S125.t('hdLocalNote'), key: const Key('holy-local-note'), style: meta),
      const SizedBox(height: AppSpacing.gap16),
      for (final ({DateTime date, Celebration celebration}) e in days)
        Padding(
          key: Key('holy-${e.celebration.id}'),
          padding: const EdgeInsets.only(bottom: AppSpacing.gap24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              EyebrowLabel(AppStrings.dayLabel(e.date)),
              const SizedBox(height: AppSpacing.gap4),
              Text(e.celebration.name, style: AppTextStyles.heading),
              if (e.date.weekday == DateTime.sunday)
                Text(S125.t('hdSundayNote'), style: meta),
              const SizedBox(height: AppSpacing.gap8),
              Text(S125.t('hdHistory'), style: AppTextStyles.labelStrong),
              Text(S125.t('hdH_${e.celebration.id}'), style: AppTextStyles.secondary),
              const SizedBox(height: AppSpacing.gap6),
              Text(S125.t('hdScripture'), style: AppTextStyles.labelStrong),
              Text(S125.t('hdS_${e.celebration.id}'), style: AppTextStyles.secondary),
              const SizedBox(height: AppSpacing.gap6),
              Text(S125.t('hdMeaning'), style: AppTextStyles.labelStrong),
              Text(S125.t('hdM_${e.celebration.id}'), style: AppTextStyles.secondary),
            ],
          ),
        ),
    ];
  }
}

/// The Calendar / Holy Days switch in the app's palette: the selected tab
/// is a soft gilt wash with ink text and a gilt edge; the other is plain
/// parchment. Light and dark both come from [AppColors].
ButtonStyle calendarTabStyle() => ButtonStyle(
  backgroundColor: WidgetStateProperty.resolveWith<Color>(
    (Set<WidgetState> s) => s.contains(WidgetState.selected)
        ? AppColors.gilt.withValues(alpha: 0.16)
        : AppColors.paper,
  ),
  foregroundColor: WidgetStateProperty.resolveWith<Color>(
    (Set<WidgetState> s) =>
        s.contains(WidgetState.selected) ? AppColors.ink : AppColors.inkSoft,
  ),
  overlayColor: WidgetStatePropertyAll<Color>(
    AppColors.gilt.withValues(alpha: 0.08),
  ),
  side: WidgetStateProperty.resolveWith<BorderSide>(
    (Set<WidgetState> s) => BorderSide(
      color: s.contains(WidgetState.selected)
          ? AppColors.gilt
          : AppColors.hairlineDeep,
    ),
  ),
);
