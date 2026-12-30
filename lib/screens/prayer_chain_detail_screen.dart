import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/day_clock.dart';
import '../core/liturgical_theme.dart';
import '../core/strings_130b.dart';
import '../core/strings_171.dart';
import '../core/ui_copy.dart';
import '../data/cloud_sync.dart';
import '../data/prayer_chain.dart';
import '../widgets/liturgical_look.dart';

/// 1.7.1: the prayer chain detail, opened from "Your prayer chain" on
/// Today. Current, best and total days, the last 30 days as beads, a month
/// calendar and milestones. It uses the same rules as the home chain.
class PrayerChainDetailScreen extends StatefulWidget {
  const PrayerChainDetailScreen({super.key, this.now});

  final DateTime? now;

  static Route<void> route({DateTime? now}) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/prayer-chain'),
    builder: (_) => PrayerChainDetailScreen(now: now),
  );

  @override
  State<PrayerChainDetailScreen> createState() =>
      _PrayerChainDetailScreenState();
}

class _PrayerChainDetailScreenState extends State<PrayerChainDetailScreen> {
  late DateTime _month;

  DateTime get _now => widget.now ?? DayClock.instance.now();

  @override
  void initState() {
    super.initState();
    final DateTime n = _now;
    _month = DateTime(n.year, n.month);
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

  String _dayLabel(DateTime d, ChainDayKind k) {
    final String date =
        '${d.day} ${UiCopy.month(d.month, AppStrings.monthNames[d.month - 1])}'
            .trim();
    final String key = switch (k) {
      ChainDayKind.prayed => 'dayPrayed',
      ChainDayKind.mercy => 'dayMercy',
      ChainDayKind.open => 'dayOpen',
      ChainDayKind.future => 'dayFuture',
      ChainDayKind.missed => 'dayMissed',
    };
    return S171.t(key, <Object>[date]);
  }

  void _showDay(DateTime d, PrayerChainHistory h) {
    final String text = _dayLabel(d, h.kindOf(d));
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: const Key('chain-day-note'),
          content: Text(text),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = _now;
    final LiturgicalPalette p = LiturgicalTheme.paletteFor(now);
    final PrayerChainHistory h = PrayerChain.history(now);
    final int best = PrayerChain.bestChain(h);
    final PrayerChainState s = h.state;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: ListView(
          key: const Key('chain-detail'),
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          children: <Widget>[
            SizedBox(
              height: 44,
              child: Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  key: const Key('chain-detail-back'),
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.chevron_left, size: 25, color: p.ink),
                        Text(
                          AppStrings.tabToday,
                          style: LookText.style(15, color: p.ink),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              S130b.t('chainTitle'),
              style: LookText.style(
                32,
                color: p.ink,
                serifFace: true,
                weight: 500,
                height: 1.05,
              ),
            ),
            if (s.welcomeBack) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                S130b.t('chainWelcome'),
                key: const Key('chain-detail-welcome'),
                style: LookText.style(13.5, color: p.muted),
              ),
            ],
            const SizedBox(height: 12),
            LookCard(
              palette: p,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
              child: IntrinsicHeight(
                child: Row(
                  children: <Widget>[
                    _stat(
                      p,
                      '${s.days}',
                      S171.t('currentChain'),
                      'chain-current',
                    ),
                    VerticalDivider(width: 1, color: p.line),
                    _stat(p, '$best', S171.t('bestChain'), 'chain-best'),
                    VerticalDivider(width: 1, color: p.line),
                    _stat(p, '${h.total}', S171.t('totalDays'), 'chain-total'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            LookCard(
              palette: p,
              padding: const EdgeInsets.fromLTRB(15, 11, 15, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          S171.t('last30'),
                          style: LookText.style(
                            22,
                            color: p.ink,
                            serifFace: true,
                            weight: 500,
                          ),
                        ),
                      ),
                      Text(
                        _range(h),
                        style: LookText.style(12, color: p.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (int r = 0; r < 3; r++) ...<Widget>[
                    ChainBeadRow(
                      palette: p,
                      history: h,
                      days: h.lastDays(30).sublist(r * 10, r * 10 + 10),
                      size: 29,
                      showDay: true,
                      onDayTap: (DateTime d) => _showDay(d, h),
                    ),
                    if (r < 2) const SizedBox(height: 6),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            LookCard(
              palette: p,
              padding: const EdgeInsets.fromLTRB(15, 8, 15, 13),
              child: _calendar(p, h),
            ),
            const SizedBox(height: 14),
            Text(
              S171.t('mercyExplain'),
              style: LookText.style(12.5, color: p.muted, height: 1.35),
            ),
            const SizedBox(height: 14),
            LookCard(
              palette: p,
              padding: const EdgeInsets.fromLTRB(15, 11, 15, 13),
              child: _milestones(p, h),
            ),
          ],
        ),
      ),
    );
  }

  String _range(PrayerChainHistory h) {
    final List<DateTime> days = h.lastDays(30);
    final DateTime a = days.first;
    final DateTime b = days.last;
    if (a.month == b.month) {
      return '${a.day}–${b.day} ${UiCopy.month(b.month, AppStrings.monthNames[b.month - 1])}'
          .trim();
    }
    return '${S171.shortDate(a)} – ${S171.shortDate(b)}';
  }

  Widget _stat(LiturgicalPalette p, String value, String label, String key) =>
      Expanded(
        child: Column(
          children: <Widget>[
            Text(
              value,
              key: Key(key),
              style: LookText.style(
                34,
                color: p.ink,
                serifFace: true,
                weight: 600,
                height: 1,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              style: LookText.style(12.5, color: p.muted),
            ),
          ],
        ),
      );

  Widget _calendar(LiturgicalPalette p, PrayerChainHistory h) {
    final DateTime today = h.today;
    final DateTime thisMonth = DateTime(today.year, today.month);
    final bool canNext = _month.isBefore(thisMonth);
    final DateTime? first = h.prayed.isEmpty
        ? null
        : (h.prayed.toList()..sort()).first;
    final bool canPrev =
        first != null && _month.isAfter(DateTime(first.year, first.month));
    final int daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final List<DateTime?> cells = <DateTime?>[
      for (int i = 1; i < DateTime(_month.year, _month.month, 1).weekday; i++)
        null,
      for (int d = 1; d <= daysInMonth; d++)
        DateTime(_month.year, _month.month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    final List<String> wd = <String>[
      for (int i = 1; i <= 7; i++)
        UiCopy.weekday(i, '').isEmpty
            ? const <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'][i - 1]
            : UiCopy.weekday(i, '').substring(0, 1).toUpperCase(),
    ];
    return Column(
      key: const Key('chain-month'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '${UiCopy.month(_month.month, AppStrings.monthNames[_month.month - 1])} ${_month.year}'
                    .trim(),
                style: LookText.style(
                  22,
                  color: p.ink,
                  serifFace: true,
                  weight: 500,
                ),
              ),
            ),
            IconButton(
              key: const Key('chain-prev-month'),
              tooltip: S171.t('prevMonth'),
              onPressed: canPrev
                  ? () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    )
                  : null,
              icon: Icon(
                Icons.chevron_left,
                size: 23,
                color: canPrev ? p.ink : p.line,
              ),
            ),
            IconButton(
              key: const Key('chain-next-month'),
              tooltip: S171.t('nextMonth'),
              onPressed: canNext
                  ? () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1),
                    )
                  : null,
              icon: Icon(
                Icons.chevron_right,
                size: 23,
                color: canNext ? p.ink : p.line,
              ),
            ),
          ],
        ),
        Row(
          children: <Widget>[
            for (final String d in wd)
              Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: LookText.style(11, color: p.muted, weight: 500),
                  ),
                ),
              ),
          ],
        ),
        for (int r = 0; r < cells.length; r += 7)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Row(
              children: <Widget>[
                for (final DateTime? d in cells.sublist(r, r + 7))
                  Expanded(
                    child: d == null
                        ? const SizedBox(height: 32)
                        : _monthDay(p, h, d),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        ChainLegend(
          palette: p,
          labels: <String>[
            S171.t('prayed'),
            S171.t('mercyDay'),
            S171.t('today'),
          ],
        ),
      ],
    );
  }

  Widget _monthDay(LiturgicalPalette p, PrayerChainHistory h, DateTime d) {
    final ChainDayKind k = h.kindOf(d);
    final bool today = d == h.today;
    final bool prayed = k == ChainDayKind.prayed;
    final bool mercy = k == ChainDayKind.mercy;
    final bool future = k == ChainDayKind.future;
    return Semantics(
      button: true,
      label: _dayLabel(d, k),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => _showDay(d, h),
        child: Container(
          height: 32,
          margin: const EdgeInsets.symmetric(horizontal: 2.5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: prayed
                ? p.accent
                : mercy
                ? p.soft
                : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: today
                ? Border.all(color: p.accent, width: 1.8)
                : mercy
                ? Border.all(color: p.accent.withValues(alpha: 0.7))
                : (prayed || future)
                ? null
                : Border.all(color: p.line),
          ),
          child: Text(
            '${d.day}',
            style: LookText.style(
              12.5,
              color: prayed
                  ? p.onAccent
                  : future
                  ? p.muted
                  : today || mercy
                  ? p.accent
                  : p.muted,
              weight: prayed || today ? 600 : 400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _milestones(LiturgicalPalette p, PrayerChainHistory h) {
    final int? next = h.nextMilestone;
    return Column(
      key: const Key('chain-milestones'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                S171.t('milestones'),
                style: LookText.style(
                  22,
                  color: p.ink,
                  serifFace: true,
                  weight: 500,
                ),
              ),
            ),
            Text(
              S171.t('totalDays'),
              style: LookText.style(12, color: p.muted),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final int m in PrayerChainHistory.milestones)
              Expanded(
                child: Column(
                  children: <Widget>[
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: h.total >= m ? p.accent : p.background,
                        border: Border.all(
                          color: h.total >= m || m == next
                              ? p.accent
                              : p.idleLine,
                          width: m == next ? 1.8 : 1,
                        ),
                      ),
                      child: Icon(
                        h.total >= m
                            ? Icons.check_rounded
                            : Icons.workspace_premium_outlined,
                        size: 19,
                        color: h.total >= m
                            ? p.onAccent
                            : m == next
                            ? p.accent
                            : p.muted,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      m == 1 ? S171.t('dayOne') : S171.t('days', <Object>[m]),
                      textAlign: TextAlign.center,
                      style: LookText.style(
                        13,
                        color: h.total >= m || m == next ? p.ink : p.muted,
                        weight: 600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      h.total >= m
                          ? S171.t('reached')
                          : m == next
                          ? (m - h.total == 1
                                ? S171.t('toGoOne')
                                : S171.t('toGo', <Object>[m - h.total]))
                          : S171.t('ahead'),
                      textAlign: TextAlign.center,
                      style: LookText.style(11, color: p.muted),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
