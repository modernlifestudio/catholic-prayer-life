import 'package:flutter/material.dart';
import '../data/unlock_moments.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/s12.dart';
import '../core/ui_copy.dart';
import '../data/church_calendar.dart';
import '../screens/church_calendar_screen.dart';
import '../widgets/complete_gate.dart';
import 'extras.dart';
import 'hubs.dart';
import 'strings.dart';

/// Today in the Church, one tap from Today: the celebration and its prayer,
/// Scripture for today, the Mass readings link and the Pope's intention.
/// (1.2.0 UX audit: these were four separate cards on Today.)
class ChurchTodayScreen extends StatelessWidget {
  const ChurchTodayScreen({super.key, this.now});
  final DateTime? now;

  static Route<void> route({DateTime? now}) =>
      MaterialPageRoute<void>(builder: (_) => ChurchTodayScreen(now: now));

  @override
  Widget build(BuildContext context) {
    final DateTime day = now ?? DateTime.now();
    final Celebration? c = ChurchCalendar.principal(day);
    final Celebration? focus = ChurchDayPrayer.focus(day);
    final List<Celebration> optional = ChurchCalendar.optionalOn(day);
    final Passage? pass = Scripture.forDay(day);
    final ({String title, String summary})? pope = PopeIntention.forMonth(day);
    final TextStyle meta = AppTextStyles.label.copyWith(color: AppColors.greyWarm);
    final TextStyle link = AppTextStyles.labelStrong.copyWith(color: AppColors.gilt);
    Widget linkRow(Key key, String text, VoidCallback onTap) => InkWell(
          key: key,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Align(alignment: Alignment.centerLeft, child: Text(text, style: link)),
          ),
        );
    return V12Page(
      title: S12.t('churchToday'),
      listKey: const Key('church-today-screen'),
      children: <Widget>[
        if (c != null) ...<Widget>[
          Row(
            children: <Widget>[
              Container(
                width: AppSpacing.seasonDotSize,
                height: AppSpacing.seasonDotSize,
                decoration: BoxDecoration(color: liturgicalColour(c.colour), shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpacing.gap6),
              Flexible(
                child: Text(
                  c.isUniversalHolyDay && day.weekday != DateTime.sunday
                      ? '${c.rankLabel} · ${S12.t('holyDayShort')}'
                      : c.rankLabel,
                  style: meta,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gap6),
          Text(c.name, style: AppTextStyles.title),
          if (optional.isNotEmpty && c.rank == CelebrationRank.weekday) ...<Widget>[
            const SizedBox(height: AppSpacing.gap6),
            Text(S12.t('alsoToday', <Object>[optional.map((Celebration o) => o.name).join('; ')]),
                style: AppTextStyles.excerpt),
          ],
          if (focus != null && ChurchDayPrayer.invocation(focus) != null) ...<Widget>[
            const SizedBox(height: AppSpacing.gap12),
            Text(ChurchDayPrayer.invocation(focus)!, key: const Key('church-invocation'),
                style: AppTextStyles.prayerBody),
          ],
          const SizedBox(height: AppSpacing.gap8),
          linkRow(const Key('church-pray'), V12.t('churchPrayer'), () {
            final Celebration f = focus ?? c;
            openPrayers(context, f.name, bookPrayers(<String>[ChurchDayPrayer.prayerIdFor(f)]));
          }),
          linkRow(const Key('church-calendar'), S12.t('calendarOpen'), () => openIfComplete(
                context,
                lockedBody: S12.t('calendarLocked'),
                reason: UnlockReason.calendar,
                open: () => Navigator.of(context, rootNavigator: true)
                    .push(ChurchCalendarScreen.route(now: now)),
              )),
        ],
        if (pass != null) ...<Widget>[
          GroupLabel(V12.t('scriptureToday')),
          Text(pass.text, key: const Key('scripture-today'), style: AppTextStyles.prayerBody),
          const SizedBox(height: AppSpacing.gap6),
          Text(UiCopy.code == 'en' ? '${pass.ref} · Douay-Rheims' : '${pass.ref} · ${V12.t('scriptureDra')}',
              style: meta),
          const SizedBox(height: AppSpacing.gap4),
          linkRow(const Key('mass-readings'), V12.t('massReadings'), () => openLink(Scripture.massReadingsUrl)),
        ],
        // Only an officially published intention is shown; a month without
        // one shows nothing here (never a stale or invented intention).
        if (pope != null) ...<Widget>[
          GroupLabel(V12.t('popeIntention')),
          Text(pope.title, key: const Key('pope-intention'), style: AppTextStyles.heading),
          const SizedBox(height: 2),
          Text(pope.summary, style: AppTextStyles.excerpt),
          linkRow(const Key('pope-link'), V12.t('popeIntentionLink'), () => openLink(PopeIntention.url)),
        ],
      ],
    );
  }
}
