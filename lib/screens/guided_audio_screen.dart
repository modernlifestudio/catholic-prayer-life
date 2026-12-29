import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/s12.dart';
import '../core/strings_guided_audio.dart';
import '../data/guided_audio.dart';
import '../data/guided_audio_player.dart';
import '../data/review_prompt.dart';
import '../data/rosary.dart';
import '../widgets/practice_170.dart';
import '../widgets/practice_common.dart';

String guidedAudioTitle(GuidedAudioKind kind) => SGA.t(switch (kind) {
  GuidedAudioKind.rosary => 'rosary',
  GuidedAudioKind.nightPrayer => 'night',
  GuidedAudioKind.sleep => 'sleep',
});

/// Guided audio: choose the Rosary, Night Prayer or prayers for sleep.
class GuidedAudioScreen extends StatelessWidget {
  const GuidedAudioScreen({super.key, this.now});

  final DateTime? now;

  static Route<void> route({DateTime? now}) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/audio'),
    builder: (_) => GuidedAudioScreen(now: now),
  );

  @override
  Widget build(BuildContext context) => Gate170(
    title: SGA.t('title'),
    lockedBody: SGA.t('lock'),
    builder: (_) => Scaffold(
      backgroundColor: AppColors.paper,
      appBar: PracticeCommon.bar(SGA.t('title')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: <Widget>[
            Text(SGA.t('intro'), style: AppTextStyles.body),
            const SizedBox(height: AppSpacing.gap16),
            for (final GuidedAudioKind k in GuidedAudioKind.values)
              Entry170(
                key: Key('guided-audio-${k.slug}'),
                title: guidedAudioTitle(k),
                subtitle: SGA.t(switch (k) {
                  GuidedAudioKind.rosary => 'rosarySub',
                  GuidedAudioKind.nightPrayer => 'nightSub',
                  GuidedAudioKind.sleep => 'sleepSub',
                }),
                onTap: () => Navigator.of(
                  context,
                ).push(GuidedAudioPlayerScreen.route(k, now: now)),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Plays one guided audio prayer.
class GuidedAudioPlayerScreen extends StatelessWidget {
  const GuidedAudioPlayerScreen({
    super.key,
    required this.kind,
    this.now,
    this.engine,
    this.lockScreen,
    this.clock,
  });

  final GuidedAudioKind kind;
  final DateTime? now;

  /// Test seams.
  final GuidedAudioEngine? engine;
  final GuidedAudioLockScreen? lockScreen;
  final DateTime Function()? clock;

  static Route<void> route(GuidedAudioKind kind, {DateTime? now}) =>
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/audio/${kind.slug}'),
        builder: (_) => GuidedAudioPlayerScreen(kind: kind, now: now),
      );

  @override
  Widget build(BuildContext context) => Gate170(
    title: guidedAudioTitle(kind),
    lockedBody: SGA.t('lock'),
    builder: (_) => _Player(
      kind: kind,
      now: now,
      engine: engine,
      lockScreen: lockScreen,
      clock: clock,
    ),
  );
}

class _Player extends StatefulWidget {
  const _Player({
    required this.kind,
    this.now,
    this.engine,
    this.lockScreen,
    this.clock,
  });

  final GuidedAudioKind kind;
  final DateTime? now;
  final GuidedAudioEngine? engine;
  final GuidedAudioLockScreen? lockScreen;
  final DateTime Function()? clock;

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  late final GuidedAudioSession _session = GuidedAudioSession(
    kind: widget.kind,
    title: guidedAudioTitle(widget.kind),
    engine: widget.engine,
    lockScreen: widget.lockScreen,
    clock: widget.clock,
  );
  late MysterySet _set = Rosary.forDay(widget.now ?? DateTime.now());
  bool _recorded = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _session.addListener(_changed);
    _load();
  }

  Future<void> _load() => _session.load(
    GuidedAudio.cues(widget.kind, mysteries: _set, now: widget.now),
  );

  void _changed() {
    if (!mounted) return;
    if (_session.playing) _started = true;
    if (_session.finished && _started && !_recorded) {
      _recorded = true;
      final DateTime now = widget.now ?? DateTime.now();
      recordCompletion(now, speaking: false);
    }
    setState(() {});
  }

  Future<void> _choose(MysterySet set) async {
    if (set == _set) return;
    await _session.pause();
    _set = set;
    _recorded = false;
    await _load();
  }

  @override
  void dispose() {
    _session.removeListener(_changed);
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GuidedCue? cue = _session.current;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: PracticeCommon.bar(
        guidedAudioTitle(widget.kind),
        actions: <Widget>[
          if (widget.kind == GuidedAudioKind.rosary)
            PopupMenuButton<MysterySet>(
              key: const Key('guided-audio-sets'),
              tooltip: SGA.t('mysteries'),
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (widget.kind == GuidedAudioKind.rosary)
                        Text(
                          Rosary.setName(_set),
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.greyWarm,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.gap8),
                      if (_session.finished)
                        Text(
                          SGA.t('done'),
                          key: const Key('guided-audio-done'),
                          style: AppTextStyles.prayerBody,
                        )
                      else if (cue != null) ...<Widget>[
                        Text(
                          cue.label,
                          key: const Key('guided-audio-label'),
                          style: AppTextStyles.heading,
                        ),
                        if (cue.bead != null)
                          Text(
                            S12.t('beadOf', <Object>[cue.decade!, cue.bead!]),
                            key: const Key('guided-audio-bead'),
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.greyWarm,
                            ),
                          ),
                        const SizedBox(height: AppSpacing.gap12),
                        Text(
                          cue.text,
                          key: const Key('guided-audio-text'),
                          style: AppTextStyles.prayerBody,
                        ),
                      ],
                      if (_session.cues.isNotEmpty && !_session.loaded)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.gap16),
                          child: Text(
                            SGA.t('unavailable'),
                            key: const Key('guided-audio-unavailable'),
                            style: AppTextStyles.label,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (_session.supportsTimer) _timer(),
              const SizedBox(height: AppSpacing.gap8),
              _controls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _timer() {
    final int? left = _session.timerLeftMs;
    final bool ended = _session.timerMinutes != null && left == 0;
    return Column(
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: <Widget>[
            Text(SGA.t('timer'), style: AppTextStyles.label),
            for (final int? m in GuidedAudio.sleepTimerChoices)
              ChoiceChip(
                key: Key('guided-audio-timer-${m ?? 'off'}'),
                label: Text(
                  m == null
                      ? SGA.t('timerOff')
                      : SGA.t('timerMinutes', <Object>[m]),
                ),
                selected: _session.timerMinutes == m,
                onSelected: (_) => _session.setTimer(m),
              ),
          ],
        ),
        if (_session.timerMinutes != null && left != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              ended
                  ? SGA.t('timerEnded')
                  : SGA.t('timerLeft', <Object>[
                      GuidedAudioSession.clock(left),
                    ]),
              key: const Key('guided-audio-timer-left'),
              style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
            ),
          ),
      ],
    );
  }

  Widget _controls() {
    final bool playing = _session.playing;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        IconButton(
          key: const Key('guided-audio-previous'),
          tooltip: SGA.t('previous'),
          iconSize: 36,
          onPressed: _session.index > 0 ? _session.previous : null,
          icon: const Icon(Icons.skip_previous),
        ),
        const SizedBox(width: AppSpacing.gap16),
        IconButton.filled(
          key: const Key('guided-audio-play'),
          tooltip: playing ? SGA.t('pause') : SGA.t('play'),
          iconSize: 44,
          onPressed: _session.loaded
              ? () {
                  if (_session.finished) _recorded = false;
                  _session.toggle();
                }
              : null,
          icon: Icon(playing ? Icons.pause : Icons.play_arrow),
        ),
        const SizedBox(width: AppSpacing.gap16),
        IconButton(
          key: const Key('guided-audio-next'),
          tooltip: SGA.t('next'),
          iconSize: 36,
          onPressed: _session.index < _session.cues.length - 1
              ? _session.next
              : null,
          icon: const Icon(Icons.skip_next),
        ),
      ],
    );
  }
}
