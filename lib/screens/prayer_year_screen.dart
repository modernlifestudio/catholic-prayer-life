import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/intentions_controller.dart';
import '../core/strings_170.dart';
import '../core/ui_copy.dart';
import '../data/divine_mercy.dart';
import '../data/journal.dart';
import '../data/prayer_l10n.dart';
import '../data/prayer_year.dart';
import '../models/intention.dart';
import '../models/prayer.dart';
import '../widgets/practice_common.dart';
import '../widgets/share_card.dart';

class PrayerYearScreen extends StatefulWidget {
  const PrayerYearScreen({super.key, this.now});
  final DateTime? now;

  static Route<void> route({DateTime? now}) =>
      MaterialPageRoute<void>(builder: (_) => PrayerYearScreen(now: now));

  @visibleForTesting
  static Future<void> Function(ShareParams params)? debugShareSink;

  @override
  State<PrayerYearScreen> createState() => _PrayerYearScreenState();
}

class _YearLine {
  const _YearLine(this.id, this.label, this.value);
  final String id;
  final String label;
  final String value;
}

class _PrayerYearScreenState extends State<PrayerYearScreen> {
  late final DateTime _now = widget.now ?? DateTime.now();
  late int _year = _now.year;

  static const List<String> _months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  bool _inYear(DateTime? d) => d != null && d.year == _year && !d.isAfter(_now);

  @override
  Widget build(BuildContext context) {
    final YearSummary y = PrayerYear.summary(_year, _now);
    final List<int> years = PrayerYear.years(_now);
    final List<Intention> intentions = IntentionsScope.of(context).items;
    final int answered = intentions
        .where((Intention i) => _inYear(i.answeredAt))
        .length;
    final int journal = Journal.instance.entries
        .where((JournalEntry e) => _inYear(e.at))
        .length;

    final List<_YearLine> lines = <_YearLine>[
      _YearLine('days', S170.t('yearDays'), '${y.days}'),
      _YearLine('longest', S170.t('yearLongest'), '${y.longestRun}'),
    ];
    void add(String id, String label, int n) {
      if (n > 0) lines.add(_YearLine(id, label, '$n'));
    }

    add('prayers', S170.t('yearPrayers'), y.count(YearActivity.prayer));
    add('daily', S170.t('yearDaily'), y.count(YearActivity.daily));
    add('rosary', S170.t('yearRosaries'), y.count(YearActivity.rosary));
    add('chaplet', S170.t('yearChaplets'), y.count(YearActivity.chaplet));
    add('holy', S170.t('yearHoly'), y.count(YearActivity.holyHour));
    add('holyMinutes', S170.t('yearHolyMinutes'), y.holySeconds ~/ 60);
    add('candle', S170.t('yearCandles'), y.count(YearActivity.candle));
    add('novena', S170.t('yearNovenas'), y.count(YearActivity.novena));

    String? favourite;
    final String? most = y.mostPrayed;
    if (most != null) {
      if (most.startsWith('cpl-')) {
        final Prayer? p = DivineMercy.book(most);
        favourite = p == null ? null : PrayerL10n.title(p);
      } else if (most.startsWith('title:')) {
        favourite = most.substring(6);
      }
    }

    final bool empty = y.isEmpty && answered == 0 && journal == 0;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: PracticeCommon.bar(S170.t('yearTitle')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.gap8,
            AppSpacing.pagePadding,
            AppSpacing.gap40,
          ),
          children: <Widget>[
            Row(
              children: <Widget>[
                IconButton(
                  key: const Key('year-previous'),
                  tooltip: S170.t('yearPrevious'),
                  onPressed: years.any((int v) => v < _year)
                      ? () => setState(
                          () => _year = years.firstWhere((int v) => v < _year),
                        )
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    '$_year',
                    key: const Key('year-value'),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.title,
                  ),
                ),
                IconButton(
                  key: const Key('year-next'),
                  tooltip: S170.t('yearNext'),
                  onPressed: years.any((int v) => v > _year)
                      ? () => setState(
                          () => _year = years.reversed.firstWhere(
                            (int v) => v > _year,
                          ),
                        )
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.gap8),
            Text(
              S170.t('yearPrivate'),
              key: const Key('year-private'),
              style: AppTextStyles.secondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.gap24),
            if (empty)
              Text(
                S170.t('yearEmpty'),
                key: const Key('year-empty'),
                style: AppTextStyles.prayerBody,
                textAlign: TextAlign.center,
              )
            else ...<Widget>[
              for (final _YearLine l in lines) _row(l),
              if (favourite != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        S170.t('yearFavourite'),
                        style: AppTextStyles.secondary,
                      ),
                      Text(
                        favourite,
                        key: const Key('year-favourite'),
                        style: AppTextStyles.heading,
                      ),
                    ],
                  ),
                ),
              if (answered > 0)
                _row(
                  _YearLine('answered', S170.t('yearAnswered'), '$answered'),
                ),
              if (journal > 0)
                _row(_YearLine('journal', S170.t('yearJournal'), '$journal')),
              if (y.days > 0) ...<Widget>[
                const SizedBox(height: AppSpacing.gap24),
                Text(S170.t('yearMonths'), style: AppTextStyles.heading),
                const SizedBox(height: AppSpacing.gap8),
                for (int m = 0; m < 12; m++)
                  if (_year < _now.year || m < _now.month) _month(y, m),
              ],
              const SizedBox(height: AppSpacing.gap24),
              FilledButton.icon(
                key: const Key('year-share'),
                onPressed: () => _chooseShare(lines),
                icon: const Icon(Icons.ios_share),
                label: Text(S170.t('yearShare')),
              ),
            ],
            const SizedBox(height: AppSpacing.gap16),
            Text(S170.t('yearNote'), style: AppTextStyles.meta),
          ],
        ),
      ),
    );
  }

  Widget _row(_YearLine l) => Container(
    key: Key('year-${l.id}'),
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.hairline)),
    ),
    child: Row(
      children: <Widget>[
        Expanded(child: Text(l.label, style: AppTextStyles.body)),
        const SizedBox(width: 12),
        Text(l.value, style: AppTextStyles.heading),
      ],
    ),
  );

  Widget _month(YearSummary y, int m) {
    final int n = y.months[m];
    final int daysInMonth = DateTime(_year, m + 2, 0).day;
    final String name = UiCopy.month(m + 1, _months[m]);
    return Semantics(
      label: '$name: $n',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: <Widget>[
            Expanded(flex: 2, child: Text(name, style: AppTextStyles.label)),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: LinearProgressIndicator(
                value: n / daysInMonth,
                color: AppColors.gilt,
                backgroundColor: AppColors.hairline,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 28,
              child: Text(
                '$n',
                textAlign: TextAlign.right,
                style: AppTextStyles.label,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseShare(List<_YearLine> lines) async {
    final int year = _year;
    final Set<String> chosen = <String>{'days'};
    bool busy = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (BuildContext sheet) => StatefulBuilder(
        builder: (BuildContext sheet, StateSetter setSheet) {
          final List<_YearLine> selected = <_YearLine>[
            for (final _YearLine l in lines)
              if (chosen.contains(l.id)) l,
          ];
          final String title = S170.t('yearCard', <Object>[year]);
          final String body = selected
              .map((_YearLine l) => '${l.label}: ${l.value}')
              .join('\n\n');
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheet).height * .85,
              ),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                children: <Widget>[
                  Text(S170.t('yearChoose'), style: AppTextStyles.heading),
                  const SizedBox(height: AppSpacing.gap8),
                  for (final _YearLine l in lines)
                    CheckboxListTile(
                      key: Key('year-choose-${l.id}'),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text('${l.label}: ${l.value}'),
                      value: chosen.contains(l.id),
                      onChanged: busy
                          ? null
                          : (bool? v) {
                              if (v == true) {
                                // The card holds only a few lines.
                                final List<String> trial = <String>[
                                  for (final _YearLine x in lines)
                                    if (chosen.contains(x.id) || x.id == l.id)
                                      '${x.label}: ${x.value}',
                                ];
                                if (ShareCard.fit(trial.join('\n\n')).excerpt) {
                                  ScaffoldMessenger.maybeOf(
                                    sheet,
                                  )?.showSnackBar(
                                    SnackBar(content: Text(S170.t('yearFull'))),
                                  );
                                  return;
                                }
                                chosen.add(l.id);
                              } else {
                                chosen.remove(l.id);
                              }
                              setSheet(() {});
                            },
                    ),
                  if (selected.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.gap12),
                    Text(
                      S170.t('yearPreview'),
                      style: AppTextStyles.labelStrong,
                    ),
                    const SizedBox(height: AppSpacing.gap8),
                    Container(
                      key: const Key('year-preview'),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.hairline),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: <Widget>[
                          Text(
                            title,
                            style: AppTextStyles.heading,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            body,
                            style: AppTextStyles.body,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.gap16),
                  Builder(
                    builder: (BuildContext button) => FilledButton(
                      key: const Key('year-share-confirm'),
                      onPressed: selected.isEmpty || busy
                          ? null
                          : () async {
                              setSheet(() => busy = true);
                              final RenderObject? box = button
                                  .findRenderObject();
                              final Rect? origin =
                                  box is RenderBox && box.hasSize
                                  ? box.localToGlobal(Offset.zero) & box.size
                                  : null;
                              final bool ok = await _share(title, body, origin);
                              if (!sheet.mounted) return;
                              if (ok) {
                                Navigator.of(sheet).pop();
                              } else {
                                setSheet(() => busy = false);
                                ScaffoldMessenger.maybeOf(sheet)?.showSnackBar(
                                  SnackBar(
                                    content: Text(S170.t('yearShareFailed')),
                                  ),
                                );
                              }
                            },
                      child: Text(S170.t('yearShareConfirm')),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<bool> _share(String title, String body, Rect? origin) async {
    final String text = '$title\n\n$body';
    Uint8List? png;
    try {
      png = await ShareCard(
        label: ShareCard.brand,
        title: title,
        body: body,
        moreLine: '',
        style: ShareCardStyle.paper,
        mark: await ShareCard.loadMark(),
      ).toPng();
    } catch (_) {}
    final Future<void> Function(ShareParams) send =
        PrayerYearScreen.debugShareSink ??
        (ShareParams p) async {
          await SharePlus.instance.share(p);
        };
    try {
      await send(
        png == null
            ? ShareParams(text: text, sharePositionOrigin: origin)
            : ShareParams(
                text: text,
                files: <XFile>[
                  XFile.fromData(
                    png,
                    mimeType: 'image/png',
                    name: 'catholic-prayer-life.png',
                  ),
                ],
                fileNameOverrides: const <String>['catholic-prayer-life.png'],
                sharePositionOrigin: origin,
              ),
      );
      return true;
    } catch (_) {
      if (png != null) {
        try {
          await send(ShareParams(text: text, sharePositionOrigin: origin));
          return true;
        } catch (_) {}
      }
      return false;
    }
  }
}
