import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/intentions_controller.dart';
import '../core/s12.dart';
import '../core/ui_copy.dart';
import '../data/app_storage.dart';
import '../data/daily_routine.dart';
import '../models/intention.dart';

/// The daily prayer routine: pick 2, 5, 10 or 15 minutes, then one step at
/// a time. Nothing is counted or recorded.
class RoutineScreen extends StatefulWidget {
  const RoutineScreen({super.key, this.now});

  final DateTime? now;

  static const String _lengthKey = 'routine_minutes';

  static Route<void> route({DateTime? now}) =>
      MaterialPageRoute<void>(builder: (_) => RoutineScreen(now: now));

  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
  late int _minutes = int.tryParse(AppStorage.getStr(RoutineScreen._lengthKey) ?? '') ?? 5;
  List<RoutineStep> _steps = const <RoutineStep>[];
  bool _skipped = false;
  int _i = -1; // -1: choosing the length
  bool _done = false;
  Timer? _quiet;
  int _quietLeft = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rebuild();
  }

  @override
  void dispose() {
    _quiet?.cancel();
    super.dispose();
  }

  void _rebuild() {
    if (!DailyRoutine.lengths.contains(_minutes)) _minutes = 5;
    final IntentionsController c = IntentionsScope.of(context);
    final List<String> names = <String>[
      for (final Intention n in c.items)
        if (!n.answered) n.name,
    ];
    final ({List<RoutineStep> steps, bool skipped}) r = DailyRoutine.build(
      _minutes,
      now: widget.now ?? DateTime.now(),
      intentions: names,
    );
    _steps = r.steps;
    _skipped = r.skipped;
  }

  void _choose(int m) => setState(() {
    _minutes = m;
    AppStorage.setStr(RoutineScreen._lengthKey, '$m');
    _rebuild();
  });

  void _stopQuiet() {
    _quiet?.cancel();
    _quiet = null;
    _quietLeft = 0;
  }

  void _next() => setState(() {
    _stopQuiet();
    if (_i < _steps.length - 1) {
      _i++;
    } else {
      _done = true;
    }
  });

  void _back() => setState(() {
    _stopQuiet();
    if (_done) {
      _done = false;
    } else if (_i >= 0) {
      _i--;
    }
  });

  void _startQuiet() {
    _stopQuiet();
    setState(() => _quietLeft = DailyRoutine.silenceSeconds);
    _quiet = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return t.cancel();
      setState(() {
        _quietLeft--;
        if (_quietLeft <= 0) _stopQuiet();
      });
    });
  }

  String _mmss(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(S12.t('routineTitle'), style: AppTextStyles.heading),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _done
                    ? Center(
                        child: Text(
                          S12.t('routineDone'),
                          key: const Key('routine-done'),
                          style: AppTextStyles.prayLine,
                          textAlign: TextAlign.center,
                        ),
                      )
                    : _i < 0
                        ? _chooser()
                        : _stepView(_steps[_i]),
              ),
              _controls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chooser() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(S12.t('routineIntro'), style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.gap16),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final int m in DailyRoutine.lengths)
                ChoiceChip(
                  key: Key('routine-len-$m'),
                  label: Text(S12.t('routineLen', <Object>[m])),
                  selected: _minutes == m,
                  onSelected: (_) => _choose(m),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.gap16),
          Text(
            S12.t('routineAbout', <Object>[
              DailyRoutine.estimateMinutes(_steps),
              _steps.length,
            ]),
            key: const Key('routine-estimate'),
            style: AppTextStyles.secondary,
          ),
          const SizedBox(height: AppSpacing.gap8),
          for (final RoutineStep s in _steps)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text('· ${s.title}', style: AppTextStyles.label),
            ),
          if (_skipped) ...<Widget>[
            const SizedBox(height: AppSpacing.gap8),
            Text(
              S12.t('routineSkipped'),
              key: const Key('routine-skipped'),
              style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stepView(RoutineStep step) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '${_i + 1} / ${_steps.length}',
            style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
          ),
          const SizedBox(height: AppSpacing.gap8),
          Text(step.title, key: const Key('routine-step'), style: AppTextStyles.heading),
          if (step.inEnglish)
            Text(
              S12.t('shownInEnglishShort'),
              style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
            ),
          const SizedBox(height: AppSpacing.gap16),
          Text(
            step.text,
            style: step.kind == RoutineKind.prayer || step.kind == RoutineKind.decade
                ? AppTextStyles.prayerBody
                : AppTextStyles.body,
          ),
          if (step.kind == RoutineKind.silence) ...<Widget>[
            const SizedBox(height: AppSpacing.gap24),
            if (_quietLeft > 0)
              Text(
                S12.t('silenceLeft', <Object>[_mmss(_quietLeft)]),
                key: const Key('silence-left'),
                style: AppTextStyles.prayTimer,
              )
            else
              TextButton(
                key: const Key('silence-start'),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: _startQuiet,
                child: Text(S12.t('silenceStart')),
              ),
          ],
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
          key: const Key('routine-back'),
          onPressed: (_i < 0 && !_done) ? null : _back,
          child: Text(S12.t('back')),
        )),
        const SizedBox(width: AppSpacing.gap8),
        const Spacer(),
        if (_done)
          Flexible(flex: 2, child: FilledButton(
            key: const Key('routine-close'),
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(UiCopy.t('close')),
          ))
        else
          Flexible(flex: 2, child: FilledButton(
            key: const Key('routine-next'),
            onPressed: _steps.isEmpty ? null : _next,
            child: Text(S12.t(_i < 0 ? 'routineStart' : 'next')),
          )),
      ],
    );
  }
}
