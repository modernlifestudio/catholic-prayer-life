import 'dart:async';
import '../data/unlock_moments.dart';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/strings_127.dart';
import '../data/pray_with_me.dart';
import '../models/prayer.dart';
import '../v12/hubs.dart';
import '../widgets/complete_gate.dart';
import '../widgets/primary_button.dart';

/// Pray with Me: thirty days in five calm stages. No counts, no runs of
/// days: a prayed day simply shows "Prayed".
class PrayWithMeScreen extends StatefulWidget {
  const PrayWithMeScreen({super.key, this.now});

  final DateTime? now;

  static Route<void> route({DateTime? now}) =>
      MaterialPageRoute<void>(builder: (_) => PrayWithMeScreen(now: now));

  @override
  State<PrayWithMeScreen> createState() => _PrayWithMeScreenState();
}

class _PrayWithMeScreenState extends State<PrayWithMeScreen> {
  Future<void> _open(PwmDay d) async {
    void go() => Navigator.of(context)
        .push(PrayWithMeDayScreen.route(d, now: widget.now))
        .then((_) {
      if (mounted) setState(() {});
    });
    if (PrayWithMe.isFree(d.day)) {
      go();
      return;
    }
    await openIfComplete(
      context,
      lockedBody: S127.t('pwmLocked'),
      reason: UnlockReason.prayWithMe,
      open: go,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Set<int> done = PrayWithMe.completed();
    final bool complete = Entitlement.instance.isComplete;
    return V12Page(
      title: S127.t('pwmTitle'),
      listKey: const Key('pray-with-me-list'),
      children: <Widget>[
        Text(
          S127.t('pwmTagline'),
          key: const Key('pwm-tagline'),
          style: AppTextStyles.prayerBody.copyWith(fontStyle: FontStyle.italic, color: AppColors.inkSoft),
        ),
        if (!complete) ...<Widget>[
          const SizedBox(height: AppSpacing.gap8),
          Text(S127.t('pwmFree'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
        ],
        for (int stage = 1; stage <= PrayWithMe.stageCount; stage++) ...<Widget>[
          GroupLabel(S127.t('pwmStage$stage')),
          for (final PwmDay d in PrayWithMe.inStage(stage))
            HubRow(
              key: Key('pwm-day-${d.day}'),
              title: '${S127.t('pwmDay', <Object>[d.day])} · ${d.title}',
              subtitle: done.contains(d.day) ? S127.t('pwmDoneLabel') : null,
              locked: !PrayWithMe.isOpen(d.day),
              onTap: () => _open(d),
            ),
        ],
        const SizedBox(height: AppSpacing.gap24),
        Text(
          S127.t('pwmFooter'),
          key: const Key('pwm-footer'),
          style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
        ),
      ],
    );
  }
}

class PrayWithMeDayScreen extends StatefulWidget {
  const PrayWithMeDayScreen({super.key, required this.day, this.now});

  final PwmDay day;
  final DateTime? now;

  static Route<void> route(PwmDay day, {DateTime? now}) =>
      MaterialPageRoute<void>(builder: (_) => PrayWithMeDayScreen(day: day, now: now));

  @override
  State<PrayWithMeDayScreen> createState() => _PrayWithMeDayScreenState();
}

class _PrayWithMeDayScreenState extends State<PrayWithMeDayScreen> {
  late int _minutes = widget.day.silenceMinutes;
  Timer? _timer;
  int _left = 0;
  bool _silenceEnded = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startSilence() {
    _timer?.cancel();
    setState(() {
      _left = _minutes * 60;
      _silenceEnded = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return t.cancel();
      setState(() {
        _left--;
        if (_left <= 0) {
          t.cancel();
          _timer = null;
          _silenceEnded = true;
        }
      });
    });
  }

  void _stopSilence() {
    _timer?.cancel();
    setState(() {
      _timer = null;
      _left = 0;
    });
  }

  void _markPrayed() {
    PrayWithMe.complete(widget.day.day, widget.now ?? DateTime.now());
    setState(() {});
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.gap24, bottom: AppSpacing.gap8),
    child: Text(text.toUpperCase(),
        style: AppTextStyles.label.copyWith(color: AppColors.gilt, letterSpacing: 1.2, fontWeight: FontWeight.w600)),
  );

  @override
  Widget build(BuildContext context) {
    final PwmDay d = widget.day;
    final Prayer? prayer = d.prayer;
    final bool done = PrayWithMe.isDone(d.day);
    final bool silent = _timer != null;
    final PwmSource src = d.source;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(S127.t('pwmDay', <Object>[d.day]), style: AppTextStyles.title),
      ),
      body: SafeArea(
        child: silent
            ? _silenceView()
            : ListView(
                key: const Key('pwm-day-list'),
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pagePadding, AppSpacing.gap8, AppSpacing.pagePadding, AppSpacing.gap40),
                children: <Widget>[
                  Text(S127.t('pwmStage${d.stage}'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
                  const SizedBox(height: AppSpacing.gap4),
                  Text(d.title, key: const Key('pwm-day-title'), style: AppTextStyles.title),
                  const SizedBox(height: AppSpacing.gap12),
                  Text(d.teaching, key: const Key('pwm-teaching'), style: AppTextStyles.body),
                  _label(S127.t('pwmPractice')),
                  Text(d.practice, style: AppTextStyles.body),
                  if (src.suggestedPractice) ...<Widget>[
                    const SizedBox(height: AppSpacing.gap6),
                    Text(S127.t('pwmSuggested'),
                        key: const Key('pwm-suggested'),
                        style: AppTextStyles.label.copyWith(color: AppColors.greyWarm, fontStyle: FontStyle.italic)),
                  ],
                  _label(S127.t('pwmPray')),
                  for (int i = 1; i <= 4; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.gap8),
                      child: Text('$i.  ${S127.t('pwmStep$i')}', style: AppTextStyles.body),
                    ),
                  if (prayer != null)
                    Container(
                      key: const Key('pwm-prayer'),
                      margin: const EdgeInsets.only(top: AppSpacing.gap8),
                      padding: const EdgeInsets.all(AppSpacing.gap16),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.hairline, width: AppSpacing.hairlineWidth),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(prayer.title, style: AppTextStyles.heading),
                          const SizedBox(height: AppSpacing.gap8),
                          Text(prayer.paragraphs.join('\n\n'), style: AppTextStyles.prayerBody),
                        ],
                      ),
                    ),
                  _label(S127.t('pwmSilence')),
                  Wrap(
                    spacing: AppSpacing.gap8,
                    children: <Widget>[
                      for (final int m in const <int>[1, 3, 5])
                        ChoiceChip(
                          key: Key('pwm-silence-$m'),
                          label: Text(S127.t('pwmSilenceMin', <Object>[m])),
                          selected: _minutes == m,
                          onSelected: (_) => setState(() => _minutes = m),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gap8),
                  PrimaryButton(
                    key: const Key('pwm-silence-start'),
                    label: S127.t('pwmSilence'),
                    quiet: true,
                    onPressed: _startSilence,
                  ),
                  if (_silenceEnded)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.gap8),
                      child: Text(S127.t('pwmSilenceDone'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
                    ),
                  _label(S127.t('pwmReflect')),
                  Text(d.reflection,
                      key: const Key('pwm-reflection'),
                      style: AppTextStyles.prayerBody.copyWith(fontStyle: FontStyle.italic)),
                  const SizedBox(height: AppSpacing.gap24),
                  Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      key: const Key('pwm-sources'),
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: const EdgeInsets.only(bottom: AppSpacing.gap12),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      title: Text(S127.t('pwmSources'), style: AppTextStyles.heading),
                      children: <Widget>[
                        _source(S127.t('pwmSrcCcc'), 'CCC ${src.ccc.join(', ')}', src.cccUrl),
                        _source(S127.t('pwmSrcScripture'), src.scripture.join('; '), src.scriptureUrl),
                        if (src.document != null)
                          _source(S127.t('pwmSrcDocument'), src.document!, src.documentUrl),
                        const SizedBox(height: AppSpacing.gap8),
                        Text(S127.t('pwmSrcStatus'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
                        if (src.suggestedPractice) ...<Widget>[
                          const SizedBox(height: AppSpacing.gap6),
                          Text(S127.t('pwmSuggested'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gap16),
                  if (done)
                    Column(
                      key: const Key('pwm-done'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(S127.t('pwmDoneLabel'), style: AppTextStyles.heading.copyWith(color: AppColors.gilt)),
                        const SizedBox(height: AppSpacing.gap4),
                        Text(S127.t('pwmDoneLine'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
                      ],
                    )
                  else
                    PrimaryButton(
                      key: const Key('pwm-mark-prayed'),
                      label: S127.t('pwmDone'),
                      onPressed: _markPrayed,
                    ),
                ],
              ),
      ),
    );
  }

  Widget _source(String label, String value, String? url) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.gap8),
    child: InkWell(
      onTap: url == null ? null : () => openLink(url),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: AppTextStyles.label.copyWith(color: AppColors.inkSoft, fontWeight: FontWeight.w600)),
          Text(value, style: AppTextStyles.body),
        ],
      ),
    ),
  );

  Widget _silenceView() {
    final int m = _left ~/ 60;
    final int s = _left % 60;
    return Center(
      key: const Key('pwm-silence-view'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gap32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(S127.t('pwmSilenceLine'),
                textAlign: TextAlign.center,
                style: AppTextStyles.prayerBody.copyWith(fontStyle: FontStyle.italic)),
            const SizedBox(height: AppSpacing.gap24),
            Text('$m:${s.toString().padLeft(2, '0')}',
                style: AppTextStyles.title.copyWith(color: AppColors.greyWarm)),
            const SizedBox(height: AppSpacing.gap24),
            TextButton(
              key: const Key('pwm-silence-stop'),
              onPressed: _stopSilence,
              child: Text(S127.t('pwmSilenceStop')),
            ),
          ],
        ),
      ),
    );
  }
}
