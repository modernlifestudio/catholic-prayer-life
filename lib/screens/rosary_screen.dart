import '../data/review_prompt.dart';
import '../data/prayer_year.dart';
import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/s12.dart';
import '../core/ui_copy.dart';
import '../data/rosary.dart';
import '../widgets/eyebrow_label.dart';

/// A guided Rosary: one prayer at a time, with the decade and bead shown
/// quietly. Built only from the book's own Essential prayers.
class RosaryScreen extends StatefulWidget {
  const RosaryScreen({super.key, this.now});

  final DateTime? now;

  static Route<void> route({DateTime? now}) => MaterialPageRoute<void>(
    builder: (_) => RosaryScreen(now: now),
  );

  @override
  State<RosaryScreen> createState() => _RosaryScreenState();
}

class _RosaryScreenState extends State<RosaryScreen> {
  late MysterySet _set = Rosary.forDay(widget.now ?? DateTime.now());
  late List<RosaryStep> _steps = Rosary.steps(_set);
  int _i = 0;
  bool _done = false;
  bool _recorded = false;

  void _choose(MysterySet set) => setState(() {
    _set = set;
    _steps = Rosary.steps(set);
    _i = 0;
    _done = false;
    _recorded = false;
  });

  void _next() => setState(() {
    if (_i < _steps.length - 1) {
      _i++;
    } else {
      _done = true;
      if (!_recorded) {
        _recorded = true;
        final DateTime now = widget.now ?? DateTime.now();
        PrayerYear.record(YearActivity.rosary, now);
        recordCompletion(now, speaking: false);
      }
    }
  });

  void _back() => setState(() {
    if (_done) {
      _done = false;
    } else if (_i > 0) {
      _i--;
    }
  });

  @override
  Widget build(BuildContext context) {
    final RosaryStep? step = _steps.isEmpty ? null : _steps[_i];
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(S12.t('rosaryTitle'), style: AppTextStyles.heading),
        actions: <Widget>[
          PopupMenuButton<MysterySet>(
            key: const Key('rosary-sets'),
            tooltip: S12.t('mysteriesTitle'),
            icon: const Icon(Icons.tune),
            onSelected: _choose,
            itemBuilder: (_) => <PopupMenuEntry<MysterySet>>[
              for (final MysterySet s in MysterySet.values)
                PopupMenuItem<MysterySet>(
                  value: s,
                  child: Text(Rosary.setName(s)),
                ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              EyebrowLabel(Rosary.setName(_set)),
              const SizedBox(height: AppSpacing.gap8),
              if (step == null)
                const SizedBox.shrink()
              else if (_done)
                Expanded(
                  child: Center(
                    child: Text(
                      S12.t('rosaryDone'),
                      key: const Key('rosary-done'),
                      style: AppTextStyles.prayLine,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                Expanded(child: _stepView(step)),
              _controls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepView(RosaryStep step) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (_i == 0) ...<Widget>[
            Text(S12.t('rosaryIntro'), style: AppTextStyles.secondary),
            const SizedBox(height: AppSpacing.gap8),
            Text(S12.t('rosaryMysteriesNote'), style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.gap16),
          ],
          if (step.mystery case final Mystery m) ...<Widget>[
            Text(
              S12.t('stepMystery', <Object>[S12.t('ord${step.decade}'), m.name]),
              key: const Key('rosary-mystery'),
              style: AppTextStyles.heading,
            ),
            if (m.scripture != null)
              Text(
                S12.t('readMore', <Object>[m.scriptureShown!]),
                style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
              ),
            const SizedBox(height: AppSpacing.gap12),
            _beads(step),
            const SizedBox(height: AppSpacing.gap16),
          ],
          Text(step.label, key: const Key('rosary-step'), style: AppTextStyles.labelStrong),
          if (step.inEnglish)
            Text(
              S12.t('shownInEnglishShort'),
              style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
            ),
          const SizedBox(height: AppSpacing.gap8),
          Text(step.text, style: AppTextStyles.prayerBody),
        ],
      ),
    );
  }

  /// Ten small beads for the current decade; the current one is gilded.
  Widget _beads(RosaryStep step) {
    final int bead = step.bead ?? 0;
    return Semantics(
      label: step.bead == null
          ? null
          : S12.t('beadOf', <Object>[step.decade!, step.bead!]),
      child: Row(
        key: const Key('rosary-beads'),
        children: <Widget>[
          for (int b = 1; b <= 10; b++)
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(right: 6),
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

  Widget _controls() {
    // Flexible, so long labels at large text sizes wrap instead of
    // overflowing.
    return Row(
      children: <Widget>[
        Flexible(
          child: TextButton(
          key: const Key('rosary-back'),
          onPressed: (_i == 0 && !_done) ? null : _back,
          child: Text(S12.t('back')),
        )),
        const SizedBox(width: AppSpacing.gap8),
        const Spacer(),
        if (_done)
          Flexible(flex: 2, child: FilledButton(
            key: const Key('rosary-close'),
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(UiCopy.t('close')),
          ))
        else
          Flexible(flex: 2, child: FilledButton(
            key: const Key('rosary-next'),
            onPressed: _next,
            child: Text(S12.t('next')),
          )),
      ],
    );
  }
}
