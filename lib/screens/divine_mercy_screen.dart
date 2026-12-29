import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/s12.dart';
import '../core/strings_170.dart';
import '../data/divine_mercy.dart';
import '../data/prayer_year.dart';
import '../data/review_prompt.dart';
import '../widgets/practice_170.dart';
import '../widgets/practice_common.dart';

class DivineMercyScreen extends StatelessWidget {
  const DivineMercyScreen({super.key, this.now});
  final DateTime? now;

  static Route<void> route({DateTime? now}) =>
      MaterialPageRoute<void>(builder: (_) => DivineMercyScreen(now: now));

  @override
  Widget build(BuildContext context) => Gate170(
    title: S170.t('chaplet'),
    lockedBody: S170.t('chapletLock'),
    builder: (_) => _Chaplet(now: now),
  );
}

class _Chaplet extends StatefulWidget {
  const _Chaplet({this.now});
  final DateTime? now;

  @override
  State<_Chaplet> createState() => _ChapletState();
}

class _ChapletState extends State<_Chaplet> {
  late int _i;
  bool _done = false;
  bool _resumed = false;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final int saved = DivineMercy.savedStep;
    final int n = DivineMercy.steps().length;
    _i = saved > 0 && saved < n ? saved : 0;
    _resumed = _i > 0;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(int i) {
    setState(() {
      _i = i;
      _done = false;
      if (i == 0) _resumed = false;
    });
    DivineMercy.saveStep(i);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _next(int length) {
    if (_i < length - 1) {
      _go(_i + 1);
      return;
    }
    if (_done) return;
    final DateTime now = widget.now ?? DateTime.now();
    PrayerYear.record(YearActivity.chaplet, now);
    recordCompletion(now, speaking: false);
    DivineMercy.saveStep(0);
    setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    final List<ChapletStep> steps = DivineMercy.steps();
    if (_i >= steps.length) _i = 0;
    final ChapletStep step = steps[_i];
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: PracticeCommon.bar(
        S170.t('chaplet'),
        actions: <Widget>[
          PopupMenuButton<String>(
            key: const Key('chaplet-menu'),
            tooltip: S170.t('options'),
            onSelected: (String v) {
              if (v == 'optional') {
                setState(
                  () => DivineMercy.setOptionalClosing(
                    !DivineMercy.optionalClosing,
                  ),
                );
                final int n = DivineMercy.steps().length;
                if (_i >= n) _go(n - 1);
              } else if (v == 'restart') {
                _go(0);
              }
            },
            itemBuilder: (_) => <PopupMenuEntry<String>>[
              CheckedPopupMenuItem<String>(
                key: const Key('chaplet-optional'),
                value: 'optional',
                checked: DivineMercy.optionalClosing,
                child: Text(S170.t('addOptionalClosing')),
              ),
              PopupMenuItem<String>(
                key: const Key('chaplet-restart'),
                value: 'restart',
                child: Text(S170.t('startAgain')),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: _done
              ? Done170(
                  prefix: 'chaplet',
                  text: S170.t('chapletDone'),
                  again: () => _go(0),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _scroll,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (_resumed)
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                children: <Widget>[
                                  Text(
                                    S170.t('resumed'),
                                    style: AppTextStyles.secondary,
                                  ),
                                  TextButton(
                                    key: const Key('chaplet-resume-restart'),
                                    onPressed: () => _go(0),
                                    child: Text(S170.t('startAgain')),
                                  ),
                                ],
                              ),
                            if (_i == 0) ...<Widget>[
                              Text(
                                S170.t('chapletIntro'),
                                style: AppTextStyles.secondary,
                              ),
                              Source170(
                                label: S170.t('chapletSource'),
                                url: DivineMercy.sourceUrl,
                              ),
                              const SizedBox(height: AppSpacing.gap16),
                            ],
                            if (step.decade != null) ...<Widget>[
                              Text(
                                S170.t('decadeOf', <Object>[step.decade!]),
                                key: const Key('chaplet-decade'),
                                style: AppTextStyles.heading,
                              ),
                              const SizedBox(height: AppSpacing.gap12),
                              _beads(step),
                              const SizedBox(height: AppSpacing.gap16),
                            ],
                            Text(
                              step.label,
                              key: const Key('chaplet-step'),
                              style: AppTextStyles.labelStrong,
                            ),
                            if (step.inEnglish)
                              Text(
                                S12.t('shownInEnglishShort'),
                                style: AppTextStyles.label.copyWith(
                                  color: AppColors.greyWarm,
                                ),
                              ),
                            const SizedBox(height: AppSpacing.gap8),
                            Text(
                              step.text,
                              key: const Key('chaplet-text'),
                              style: AppTextStyles.prayerBody,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Controls170(
                      prefix: 'chaplet',
                      onBack: _i == 0 ? null : () => _go(_i - 1),
                      onNext: () => _next(steps.length),
                      nextLabel: _i == steps.length - 1
                          ? S170.t('finish')
                          : null,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _beads(ChapletStep step) {
    final int bead = step.bead ?? 0;
    return ExcludeSemantics(
      child: Wrap(
        key: const Key('chaplet-beads'),
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: <Widget>[
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: bead == 0 ? AppColors.gilt : AppColors.greyWarm,
            ),
          ),
          for (int b = 1; b <= 10; b++)
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: b == bead
                    ? AppColors.gilt
                    : b < bead
                    ? AppColors.greyWarm
                    : AppColors.hairline,
              ),
            ),
        ],
      ),
    );
  }
}
