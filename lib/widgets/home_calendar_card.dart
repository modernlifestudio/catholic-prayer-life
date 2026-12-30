import 'package:flutter/material.dart';

import '../core/day_math.dart';
import '../core/liturgical_theme.dart';
import '../core/strings_124.dart';
import '../core/strings_171.dart';
import '../core/ui_copy.dart';
import '../data/church_calendar.dart';
import '../data/liturgical_calendar.dart';
import 'liturgical_look.dart';

/// 1.7.1: the Catholic calendar on Today. The whole card opens the calendar.
class HomeCalendarCard extends StatefulWidget {
  const HomeCalendarCard({super.key, required this.now, required this.onTap});

  final DateTime now;
  final VoidCallback onTap;

  static String shortWeekday(int weekday) {
    const Map<String, List<String>> names = <String, List<String>>{
      'en': <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      'es': <String>['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'],
      'fr': <String>['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'],
      'pt': <String>['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'],
      'it': <String>['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'],
    };
    return (names[UiCopy.code] ?? names['en']!)[weekday - 1];
  }

  @override
  State<HomeCalendarCard> createState() => _HomeCalendarCardState();
}

class _HomeCalendarCardState extends State<HomeCalendarCard> {
  @override
  void initState() {
    super.initState();
    if (!ChurchCalendar.isLoaded) {
      ChurchCalendar.load().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = DayMath.dateOnly(widget.now);
    final LiturgicalPalette p = LiturgicalTheme.paletteFor(today);
    Celebration? celebration;
    try {
      celebration = ChurchCalendar.principal(today);
    } catch (_) {
      celebration = null;
    }
    final String name =
        celebration?.name ?? LiturgicalCalendar.seasonFor(today).label;
    final DateTime monday = DayMath.addDays(today, 1 - today.weekday);

    return Semantics(
      container: true,
      button: true,
      label: [S171.t('calendar'), name, S171.t('openCalendar')].join('. '),
      hint: S124.t('todayDateHint'),
      excludeSemantics: true,
      onTap: widget.onTap,
      child: SizedBox(
        width: double.infinity,
        child: LookCard(
          key: const Key('today-calendar-card'),
          palette: p,
          onTap: widget.onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 18,
                    color: p.accent,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: <Widget>[
                        LookEyebrow(S171.t('calendar'), color: p.accent),
                        Text(
                          S171.t('openCalendar'),
                          style: LookText.style(
                            12.5,
                            color: p.accent,
                            weight: 600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 19, color: p.accent),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                name,
                key: const Key('today-calendar-celebration'),
                style: LookText.style(
                  15.5,
                  color: p.ink,
                  serifFace: true,
                  weight: 500,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: <Widget>[
                  for (int i = 0; i < 7; i++)
                    Expanded(child: _day(p, DayMath.addDays(monday, i), today)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _day(LiturgicalPalette p, DateTime d, DateTime today) {
    final bool isToday = DayMath.sameDay(d, today);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        color: isToday ? p.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: <Widget>[
            Text(
              HomeCalendarCard.shortWeekday(d.weekday),
              style: LookText.style(
                11,
                color: isToday ? p.onAccent : p.muted,
                weight: isToday ? 600 : 400,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              d.day.toString(),
              style: LookText.style(
                17,
                serifFace: true,
                color: isToday ? p.onAccent : p.ink,
                weight: isToday ? 700 : 500,
                height: 1.05,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
