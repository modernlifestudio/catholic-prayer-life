import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/intentions_controller.dart';
import '../core/s12.dart';
import '../core/strings_170.dart';
import '../data/divine_mercy.dart';
import '../data/holy_hour.dart';
import '../data/prayer_l10n.dart';
import '../data/prayer_year.dart';
import '../data/review_prompt.dart';
import '../models/intention.dart';
import '../models/prayer.dart';
import '../widgets/practice_170.dart';
import '../widgets/practice_common.dart';

class HolyHourScreen extends StatelessWidget {
  const HolyHourScreen({super.key, this.clock});

  final DateTime Function()? clock;

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const HolyHourScreen());

  @override
  Widget build(BuildContext context) => Gate170(
    title: S170.t('holyHour'),
    lockedBody: S170.t('holyLock'),
    builder: (_) => _HolyHourBody(clock: clock),
  );
}

class _HolyHourBody extends StatefulWidget {
  const _HolyHourBody({this.clock});
  final DateTime Function()? clock;

  @override
  State<_HolyHourBody> createState() => _HolyHourBodyState();
}

class _HolyHourBodyState extends State<_HolyHourBody>
    with WidgetsBindingObserver {
  HolyHour? _hour;
  HolyHour? _saved;
  Timer? _timer;
  bool _recorded = false;
  bool _awakeOn = false;
  final ScrollController _scroll = ScrollController();

  DateTime get _now => widget.clock?.call() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final HolyHour? saved = HolyHour.load();
    if (saved != null) {
      saved.pause(_now);
      if (saved.finished) {
        _hour = saved;
        _complete();
      } else {
        saved.save();
        _saved = saved;
      }
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _tick();
    } else {
      final HolyHour? h = _hour;
      if (h != null && !h.finished) {
        h.tick(_now);
        h.save();
      }
    }
  }

  void _complete() {
    if (_recorded) return;
    _recorded = true;
    HolyHour.clear();
    final DateTime now = _now;
    PrayerYear.record(
      YearActivity.holyHour,
      now,
      seconds: (_hour?.prayedMs ?? 0) ~/ 1000,
    );
    recordCompletion(now, speaking: false);
    _awake(false);
  }

  void _awake(bool on) {
    if (_awakeOn == on) return;
    _awakeOn = on;
    try {
      final Future<void> f = on
          ? WakelockPlus.enable()
          : WakelockPlus.disable();
      f.catchError((Object _) {});
    } catch (_) {}
  }

  void _tick() {
    final HolyHour? h = _hour;
    if (h == null || h.finished || !mounted) return;
    final bool changed = h.tick(_now);
    if (h.finished) {
      _complete();
    } else if (changed) {
      h.save();
      _top();
    }
    if (!h.paused || changed) setState(() {});
  }

  void _top() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _begin([HolyHour? resume]) {
    final HolyHour h = resume ?? HolyHour();
    h.start(_now);
    h.save();
    setState(() {
      _hour = h;
      _saved = null;
      _recorded = false;
    });
    _awake(true);
  }

  void _move(bool forward) {
    final HolyHour? h = _hour;
    if (h == null || h.finished) return;
    if (forward) {
      h.next(_now);
    } else {
      h.back(_now);
    }
    if (h.finished) {
      _complete();
    } else {
      h.save();
    }
    setState(() {});
    _top();
  }

  void _pause() {
    final HolyHour h = _hour!;
    h.tick(_now);
    if (h.finished) {
      _complete();
    } else {
      if (h.paused) {
        h.start(_now);
      } else {
        h.pause(_now);
      }
      h.save();
    }
    setState(() {});
  }

  Future<void> _end() async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        scrollable: true,
        title: Text(S170.t('endHoly')),
        content: Text(S170.t('endHolyBody')),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S12.t('cancel')),
          ),
          TextButton(
            key: const Key('holy-end-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(S170.t('end')),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    HolyHour.clear();
    _awake(false);
    setState(() {
      _hour = null;
      _saved = null;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    final HolyHour? h = _hour;
    if (h != null && !h.finished) {
      h.pause(_now);
      if (h.finished) {
        _complete();
      } else {
        h.save();
      }
    }
    _awake(false);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HolyHour? h = _hour;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: PracticeCommon.bar(
        S170.t('holyHour'),
        actions: <Widget>[
          if (h != null && !h.finished)
            PopupMenuButton<String>(
              key: const Key('holy-menu'),
              tooltip: S170.t('options'),
              onSelected: (_) => _end(),
              itemBuilder: (_) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  key: const Key('holy-end'),
                  value: 'end',
                  child: Text(S170.t('endHoly')),
                ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: h == null
              ? _intro()
              : h.finished
              ? Done170(
                  prefix: 'holy',
                  text: S170.t('holyDone'),
                  again: () => setState(() => _hour = null),
                )
              : _session(h),
        ),
      ),
    );
  }

  String _name(HolyStage s) => S170.t('holy_${s.name}');

  Widget _intro() {
    final HolyHour? saved = _saved;
    return ListView(
      children: <Widget>[
        Text(S170.t('holyIntro'), style: AppTextStyles.body),
        const SizedBox(height: AppSpacing.gap16),
        for (final HolyStage s in HolyStage.values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(child: Text(_name(s), style: AppTextStyles.heading)),
                const SizedBox(width: 8),
                Text(
                  S170.t('minutes', <Object>[s.minutes]),
                  style: AppTextStyles.label,
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.gap24),
        if (saved != null) ...<Widget>[
          FilledButton(
            key: const Key('holy-resume'),
            onPressed: () => _begin(saved),
            child: Text(
              S170.t('resumeHoly', <Object>[_name(saved.current)]),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.gap8),
          TextButton(
            key: const Key('holy-start'),
            onPressed: () => _begin(),
            child: Text(S170.t('startAgain')),
          ),
        ] else
          FilledButton(
            key: const Key('holy-start'),
            onPressed: () => _begin(),
            child: Text(S170.t('beginHoly')),
          ),
      ],
    );
  }

  Widget _session(HolyHour h) {
    final HolyStage s = h.current;
    final int total = HolyHour.totalMinutes * 60000;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        LinearProgressIndicator(
          value: (total - h.remainingStageAndLaterMs) / total,
          color: AppColors.gilt,
          backgroundColor: AppColors.hairline,
        ),
        const SizedBox(height: AppSpacing.gap12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: <Widget>[
            Text(
              HolyHour.clock(h.remainingMs),
              key: const Key('holy-time'),
              style: AppTextStyles.title,
            ),
            TextButton.icon(
              key: const Key('holy-pause'),
              onPressed: _pause,
              icon: Icon(h.paused ? Icons.play_arrow : Icons.pause),
              label: Text(S170.t(h.paused ? 'resume' : 'pause')),
            ),
          ],
        ),
        Text(
          S170.t('holyTotal', <Object>[
            HolyHour.clock(h.remainingStageAndLaterMs),
          ]),
          style: AppTextStyles.meta,
        ),
        const SizedBox(height: AppSpacing.gap16),
        Expanded(
          child: SingleChildScrollView(
            controller: _scroll,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _name(s),
                  key: const Key('holy-stage'),
                  style: AppTextStyles.heading,
                ),
                const SizedBox(height: AppSpacing.gap8),
                Text(S170.t('holy_${s.name}Body'), style: AppTextStyles.body),
                Source170(
                  label: S170.t('catechism', <Object>[s.ccc]),
                  url: Source170.ccc(s.page),
                ),
                const SizedBox(height: AppSpacing.gap8),
                ..._content(s),
                const SizedBox(height: AppSpacing.gap16),
              ],
            ),
          ),
        ),
        Controls170(
          prefix: 'holy',
          onBack: h.stage == 0 ? null : () => _move(false),
          onNext: () => _move(true),
          nextLabel: s == HolyStage.closing
              ? S170.t('finish')
              : S170.t('nextStage'),
        ),
      ],
    );
  }

  List<Widget> _content(HolyStage s) {
    switch (s) {
      case HolyStage.adoration:
        return <Widget>[_prayer('cpl-0001'), _prayer('cpl-0009')];
      case HolyStage.scripture:
        return <Widget>[
          _prayer('cpl-0081', heading: S170.t('holyScriptureRef')),
          Text(S170.t('holyScriptureAsk'), style: AppTextStyles.body),
        ];
      case HolyStage.silence:
        return <Widget>[];
      case HolyStage.intercession:
        final List<Intention> open = IntentionsScope.of(context).open;
        return <Widget>[
          for (final String k in <String>[
            'inter1',
            'inter2',
            'inter3',
            'inter4',
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.gap12),
              child: Text(S170.t(k), style: AppTextStyles.prayerBody),
            ),
          if (open.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.gap8),
            Text(S170.t('myIntentions'), style: AppTextStyles.labelStrong),
            for (final Intention i in open)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.gap8),
                child: Text(i.name, style: AppTextStyles.body),
              ),
          ],
        ];
      case HolyStage.closing:
        return <Widget>[
          _prayer('cpl-0007'),
          _prayer('cpl-0004'),
          _prayer('cpl-0011'),
          _prayer('cpl-0001'),
        ];
    }
  }

  Widget _prayer(String id, {String? heading}) {
    final Prayer? p = DivineMercy.book(id);
    final ({String text, bool inEnglish})? w = DivineMercy.bookWords(id);
    if (p == null || w == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.gap16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            heading ?? PrayerL10n.title(p),
            style: AppTextStyles.labelStrong,
          ),
          if (w.inEnglish)
            Text(
              S12.t('shownInEnglishShort'),
              style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
            ),
          const SizedBox(height: AppSpacing.gap6),
          Text(w.text, style: AppTextStyles.prayerBody),
        ],
      ),
    );
  }
}
