import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/strings_150.dart';
import '../core/strings_160.dart';
import '../data/learn_prayers.dart';
import '../data/notification_service.dart';
import '../widgets/practice_common.dart';
import '../widgets/primary_button.dart';

class LearnPrayerPracticeScreen extends StatefulWidget {
  const LearnPrayerPracticeScreen({super.key, required this.id, this.now});
  final String id;
  final DateTime? now;

  static Route<void> route(String id, {DateTime? now}) =>
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/learn-by-heart/practice'),
        builder: (_) => LearnPrayerPracticeScreen(id: id, now: now),
      );

  @override
  State<LearnPrayerPracticeScreen> createState() =>
      _LearnPrayerPracticeScreenState();
}

class _LearnPrayerPracticeScreenState extends State<LearnPrayerPracticeScreen> {
  bool _initials = false;
  bool _full = false;
  bool _retry = false;
  bool _finished = false;
  final Set<int> _revealed = <int>{};

  @override
  void initState() {
    super.initState();
    Entitlement.instance.addListener(_changed);
    final LearnPrayer? p = LearnPrayers.byId(widget.id);
    if (p != null &&
        LearnPrayers.allowed(p.id, complete: PracticeCommon.complete) &&
        !LearnPrayers.started(p.progressId)) {
      LearnPrayers.save(p.progressId, 0);
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    Entitlement.instance.removeListener(_changed);
    super.dispose();
  }

  void _resetView() {
    _revealed.clear();
    _full = false;
    _retry = false;
  }

  void _record() {
    final String? before = LearnPrayers.practisedDay;
    LearnPrayers.practised(widget.now ?? DateTime.now());
    if (before != LearnPrayers.practisedDay && LearnPrayers.reminderOn) {
      unawaited(NotificationService.instance.reschedule(now: widget.now));
    }
  }

  void _success(LearnPrayer p) {
    final LearnProgress pr = LearnPrayers.progress(p.progressId);
    _record();
    setState(() {
      if (pr.stage < LearnPrayers.lastStage) {
        LearnPrayers.save(p.progressId, pr.stage + 1);
      } else {
        LearnPrayers.save(p.progressId, LearnPrayers.lastStage, mastered: true);
        _finished = true;
      }
      _resetView();
    });
  }

  void _again() {
    setState(() {
      _retry = true;
      _full = true;
    });
  }

  Widget _body(LearnPrayer p, LearnProgress pr) {
    final TextStyle style = AppTextStyles.prayerBody;
    if (_full || (!_initials && pr.stage == 0)) {
      return Text(p.text, key: const Key('learn-full-text'), style: style);
    }
    final List<InlineSpan> spans = <InlineSpan>[];
    for (final LearnToken t in LearnPrayers.tokens(p.text)) {
      final bool hide =
          t.word >= 0 &&
          !_revealed.contains(t.word) &&
          (_initials || LearnPrayers.hidden(t.word, pr.stage));
      if (!hide) {
        spans.add(TextSpan(text: t.text));
        continue;
      }
      final String first = LearnPrayers.initial(t.text);
      final int length = t.text.runes.length.clamp(2, 10);
      final String cue = _initials ? first : '_' * length;
      void reveal() => setState(() => _revealed.add(t.word));
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Semantics(
            button: true,
            label: _initials
                ? S160.t('beginning', <Object>[first])
                : S160.t('hiddenWord'),
            excludeSemantics: true,
            onTap: reveal,
            child: GestureDetector(
              key: Key('learn-word-${t.word}'),
              behavior: HitTestBehavior.opaque,
              onTap: reveal,
              child: Text(cue, style: style.copyWith(color: AppColors.gilt)),
            ),
          ),
        ),
      );
    }
    return Text.rich(
      TextSpan(style: style, children: spans),
      key: const Key('learn-cue-text'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final LearnPrayer? p = LearnPrayers.byId(widget.id);
    if (p == null) {
      return Scaffold(
        backgroundColor: AppColors.paper,
        appBar: PracticeCommon.bar(S160.t('learn')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(S160.t('unavailable'), style: AppTextStyles.body),
        ),
      );
    }
    if (!LearnPrayers.allowed(p.id, complete: PracticeCommon.complete)) {
      return Scaffold(
        backgroundColor: AppColors.paper,
        appBar: PracticeCommon.bar(S160.t('learn')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(S160.t('learnLock'), style: AppTextStyles.body),
              const SizedBox(height: 20),
              PrimaryButton(
                label: S160.t('unlock'),
                expand: true,
                onPressed: () =>
                    PracticeCommon.unlock(context, S160.t('learnLock')),
              ),
            ],
          ),
        ),
      );
    }
    final LearnProgress pr = LearnPrayers.progress(p.progressId);
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: PracticeCommon.bar(
        S160.t('learn'),
        actions: <Widget>[
          PopupMenuButton<String>(
            key: const Key('learn-options'),
            tooltip: S160.t('options'),
            onSelected: (String v) => setState(() {
              if (v == 'again') {
                LearnPrayers.save(p.progressId, 0);
              } else {
                LearnPrayers.save(p.progressId, 2, mastered: false);
              }
              _finished = false;
              _resetView();
            }),
            itemBuilder: (_) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'again',
                child: Text(S160.t('startAgain')),
              ),
              if (pr.mastered)
                PopupMenuItem<String>(
                  value: 'learning',
                  child: Text(S160.t('markedLearning')),
                ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: <Widget>[
            Text(p.title, style: AppTextStyles.title),
            const SizedBox(height: 20),
            if (_finished) ...<Widget>[
              Text(
                S160.t('wellDone'),
                key: const Key('learn-mastered'),
                style: AppTextStyles.prayLine,
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                key: const Key('learn-close'),
                label: S150.t('close'),
                expand: true,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => setState(() {
                  LearnPrayers.save(p.progressId, 0);
                  _finished = false;
                  _resetView();
                }),
                child: Text(S160.t('keepPractising')),
              ),
            ] else ...<Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  for (final bool initials in <bool>[false, true])
                    ChoiceChip(
                      key: Key(
                        initials ? 'learn-mode-initials' : 'learn-mode-hide',
                      ),
                      label: Text(S160.t(initials ? 'initials' : 'hiding')),
                      selected: _initials == initials,
                      onSelected: (_) => setState(() {
                        _initials = initials;
                        _resetView();
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _initials ? S160.t('initialsHelp') : S160.t('stage${pr.stage}'),
                key: const Key('learn-stage'),
                style: AppTextStyles.labelStrong,
              ),
              if (!_initials) ...<Widget>[
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (pr.stage + 1) / (LearnPrayers.lastStage + 1),
                  color: AppColors.gilt,
                  backgroundColor: AppColors.hairline,
                  minHeight: 3,
                ),
              ],
              const SizedBox(height: 24),
              _body(p, pr),
              const SizedBox(height: 16),
              if (_retry)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(S160.t('retry'), style: AppTextStyles.secondary),
                ),
              if (!_full && (_initials || pr.stage > 0))
                Text(S160.t('tapReveal'), style: AppTextStyles.meta),
              if (p.excerpt) Text(S160.t('excerpt'), style: AppTextStyles.meta),
              if (p.inEnglish)
                Text(S160.t('inEnglish'), style: AppTextStyles.meta),
              const SizedBox(height: 24),
              if (!_retry && (_initials || pr.stage > 0))
                TextButton(
                  key: const Key('learn-show-full'),
                  onPressed: () => setState(() => _full = !_full),
                  child: Text(S160.t(_full ? 'hideFull' : 'showFull')),
                ),
              const SizedBox(height: 8),
              if (_retry)
                PrimaryButton(
                  key: const Key('learn-retry'),
                  label: S160.t('hideFull'),
                  expand: true,
                  onPressed: () => setState(_resetView),
                )
              else
                PrimaryButton(
                  key: const Key('learn-success'),
                  label: _full && (_initials || pr.stage > 0)
                      ? S160.t('hideFull')
                      : !_initials && pr.stage == 0
                      ? S150.t('next')
                      : S160.t('remembered'),
                  expand: true,
                  onPressed: _full && (_initials || pr.stage > 0)
                      ? () => setState(_resetView)
                      : () => _success(p),
                ),
              if (!_retry && (_initials || pr.stage > 0))
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: <Widget>[
                    TextButton(
                      key: const Key('learn-again'),
                      onPressed: _again,
                      child: Text(S160.t('practiseAgain')),
                    ),
                    if (!_initials && pr.stage > 0)
                      TextButton(
                        key: const Key('learn-easier'),
                        onPressed: () => setState(() {
                          LearnPrayers.save(p.progressId, pr.stage - 1);
                          _resetView();
                        }),
                        child: Text(S160.t('easier')),
                      ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
