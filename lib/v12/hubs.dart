import '../core/strings_guided_audio.dart';
import '../screens/guided_audio_screen.dart';
import '../screens/holy_hour_screen.dart';
import '../core/strings_170.dart';
import '../screens/divine_mercy_screen.dart';
import 'dart:async';
import '../data/unlock_moments.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/strings_125.dart';
import '../core/strings_127.dart';
import '../screens/pray_with_me_screen.dart';
import '../data/devotions.dart';
import '../core/intentions_controller.dart';
import '../data/app_storage.dart';
import '../data/free_tier.dart';
import '../data/intention_extras.dart';
import '../data/learn_pages.dart';
import '../data/notification_service.dart';
import '../data/prayer_repository.dart';
import '../data/review_prompt.dart';
import '../models/intention.dart';
import '../models/need.dart';
import '../models/prayer.dart';
import '../screens/candle_screen.dart';
import '../screens/devotions_screen.dart';
import '../screens/learn_screen.dart';
import '../screens/prayer_detail_screen.dart';
import '../screens/rosary_screen.dart';
import '../screens/routine_screen.dart';
import '../widgets/add_intention_dialog.dart';
import '../widgets/candle_flame.dart';
import '../widgets/complete_gate.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/paywall_sheet.dart';
import 'extras.dart';
import 'strings.dart';
import '../core/strings_150.dart';
import '../screens/examen_screen.dart';
import '../screens/learn_prayers_screen.dart';
import '../core/strings_160.dart';
import '../screens/custom_routines_screen.dart';

/// The four 1.2.0 hubs on Today. Each is one calm list: a few rows, grouped
/// under sentence-case labels, nothing else.
enum Hub { pray, prepare, family, remember }

String hubTitle(Hub h) => V12.t('hub_${h.name}');
String hubLine(Hub h) => V12.t('hubLine_${h.name}');

/// Book prayers by id, in the given order (ids not in the library are
/// skipped).
List<Prayer> bookPrayers(List<String> ids) {
  final Map<String, Prayer> byId = <String, Prayer>{
    for (final Prayer p in PrayerRepository.allPrayers)
      if (p.bookId != null) p.bookId!: p,
  };
  return <Prayer>[for (final String id in ids) ?byId[id]];
}

void openPrayers(BuildContext context, String title, List<Prayer> prayers,
    [int index = 0]) {
  if (prayers.isEmpty) return;
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      builder: (_) => PrayerDetailScreen(
        need: Need(name: title, description: '', prayers: prayers),
        initialIndex: index,
        originLabel: title,
      ),
    ),
  );
}

Future<void> openLink(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// Consistent page frame for 1.2.0 screens.
class V12Page extends StatelessWidget {
  const V12Page({super.key, required this.title, required this.children, this.listKey});
  final String title;
  final List<Widget> children;
  final Key? listKey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(title, style: AppTextStyles.title),
      ),
      body: SafeArea(
        child: ListView(
          key: listKey,
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding, AppSpacing.gap8, AppSpacing.pagePadding, AppSpacing.gap40),
          children: children,
        ),
      ),
    );
  }
}

class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.gap24, bottom: AppSpacing.gap6),
    child: EyebrowLabel(text, color: AppColors.gilt),
  );
}

class HubRow extends StatelessWidget {
  const HubRow({super.key, required this.title, this.subtitle, required this.onTap, this.locked = false});
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.hairline, width: AppSpacing.hairlineWidth)),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppTextStyles.heading),
                  if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
                  ],
                ],
              ),
            ),
            Icon(locked ? Icons.lock_outline : Icons.chevron_right,
                size: 18, color: locked ? AppColors.gilt : AppColors.greyWarm),
          ],
        ),
      ),
    );
  }
}

bool get _complete => Entitlement.instance.isComplete;

/// Scripture passages for a chapter or hub (Douay-Rheims). A Complete
/// feature; the free Scripture is the passage of the day on Today.
class ScriptureBlock extends StatelessWidget {
  const ScriptureBlock({super.key, required this.chapter, this.max = 3});
  final String chapter;
  final int max;

  @override
  Widget build(BuildContext context) {
    final List<Passage> ps = Scripture.forChapter(chapter).take(max).toList();
    if (ps.isEmpty) return const SizedBox.shrink();
    return Column(
      key: Key('scripture-${Scripture.chapterKey(chapter)}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GroupLabel(V12.t('scriptureLabel')),
        if (!_complete)
          HubRow(
            key: const Key('scripture-locked'),
            title: V12.t('scriptureForThis'),
            subtitle: V12.t('scriptureDra'),
            locked: true,
            onTap: () => PaywallSheet.show(context,
                leadBody: V12.t('scriptureLocked'), reason: UnlockReason.scripture),
          )
        else
          for (final Passage p in ps) ...<Widget>[
            const SizedBox(height: AppSpacing.gap8),
            Text(p.text, style: AppTextStyles.prayerBody),
            const SizedBox(height: 2),
            Text(p.ref, style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
            const SizedBox(height: AppSpacing.gap8),
          ],
      ],
    );
  }
}

class HubScreen extends StatelessWidget {
  const HubScreen({super.key, required this.hub, this.now});
  final Hub hub;
  final DateTime? now;

  static Route<void> route(Hub hub, {DateTime? now}) =>
      MaterialPageRoute<void>(builder: (_) => HubScreen(hub: hub, now: now));

  @override
  Widget build(BuildContext context) {
    return V12Page(
      title: hubTitle(hub),
      listKey: Key('hub-${hub.name}'),
      children: switch (hub) {
        Hub.pray => _pray(context),
        Hub.prepare => _prepare(context),
        Hub.family => _family(context),
        Hub.remember => _remember(context),
      },
    );
  }

  void _push(BuildContext context, Route<void> r) =>
      Navigator.of(context, rootNavigator: true).push(r);

  Widget _page(BuildContext context, String id, {String? title}) {
    final LearnPage? p = LearnPages.byId(id);
    if (p == null) return const SizedBox.shrink();
    return HubRow(
      key: Key('hub-page-$id'),
      title: title ?? p.title,
      onTap: () => _push(context, LearnPageScreen.route(p)),
    );
  }

  Widget _prayers(BuildContext context, String key, List<String> ids, {String? title}) {
    final List<Prayer> ps = bookPrayers(ids);
    return HubRow(
      key: Key('hub-prayers-$key'),
      title: title ?? V12.t('prayersFor_$key'),
      subtitle: V12.t('nPrayers', <Object>[ps.length]),
      onTap: () => openPrayers(context, title ?? V12.t('prayersFor_$key'), ps),
    );
  }

  List<Widget> _pray(BuildContext context) => <Widget>[
    HubRow(
      key: const Key('pray-with-me-row'),
      title: S127.t('pwmTitle'),
      subtitle: S127.t('pwmRowSub'),
      onTap: () => _push(context, PrayWithMeScreen.route(now: now)),
    ),
    HubRow(
      key: const Key('routine-card'),
      title: V12.t('rowRoutine'),
      subtitle: V12.t('rowRoutineSub'),
      onTap: () => _push(context, RoutineScreen.route(now: now)),
    ),
    HubRow(
      key: const Key('custom-routines-card'),
      title: S160.t('routines'),
      subtitle: S160.t('routinesSub'),
      locked: !Entitlement.instance.isComplete,
      onTap: () => _push(context, CustomRoutinesScreen.route(now: now)),
    ),
    HubRow(
      key: const Key('examen-card'),
      title: S150.t('examen'),
      subtitle: S150.t('examenSub'),
      onTap: () => _push(context, ExamenScreen.route(now: now)),
    ),
    HubRow(
      key: const Key('learn-by-heart-card'),
      title: S160.t('learn'),
      subtitle: S160.t('learnSub'),
      onTap: () => _push(context, LearnPrayersScreen.route(now: now)),
    ),
    HubRow(
      key: const Key('rosary-card'),
      title: V12.t('rowRosary'),
      subtitle: V12.t('rowRosarySub'),
      onTap: () => _push(context, RosaryScreen.route(now: now)),
    ),
    HubRow(
      key: const Key('divine-mercy-card'),
      title: S170.t('chaplet'),
      subtitle: S170.t('chapletSub'),
      locked: !Entitlement.instance.isComplete,
      onTap: () => _push(context, DivineMercyScreen.route(now: now)),
    ),
    HubRow(
      key: const Key('holy-hour-card'),
      title: S170.t('holyHour'),
      subtitle: S170.t('holySub'),
      locked: !Entitlement.instance.isComplete,
      onTap: () => _push(context, HolyHourScreen.route()),
    ),
    HubRow(
      key: const Key('guided-audio-card'),
      title: SGA.t('title'),
      subtitle: SGA.t('sub'),
      locked: !Entitlement.instance.isComplete,
      onTap: () => _push(context, GuidedAudioScreen.route(now: now)),
    ),
    HubRow(
      key: const Key('moment-row'),
      title: V12.t('momentTitle'),
      subtitle: V12.t('momentSub'),
      onTap: () => _push(context, MomentScreen.route()),
    ),
    HubRow(
      key: const Key('breath-row'),
      title: V12.t('breathTitle'),
      subtitle: V12.t('breathSub'),
      onTap: () => _push(context, BreathScreen.route()),
    ),
    HubRow(
      key: const Key('devotions-card'),
      title: V12.t('rowDevotions'),
      subtitle: V12.t('rowDevotionsSub'),
      locked: DevotionsScreen.locked,
      onTap: () => _push(context, DevotionsScreen.route()),
    ),
    HubRow(
      key: const Key('saints-row'),
      title: S125.t('rowSaints'),
      subtitle: S125.t('rowSaintsSub'),
      locked: DevotionsScreen.locked,
      onTap: () => _push(context, DevotionsScreen.route(kind: DevotionKind.saint)),
    ),
    HubRow(
      key: const Key('novenas-row'),
      title: S125.t('rowNovenas'),
      subtitle: S125.t('rowNovenasSub'),
      locked: DevotionsScreen.locked,
      onTap: () => _push(context, DevotionsScreen.route(kind: DevotionKind.novena)),
    ),
    GroupLabel(V12.t('aboutPrayer')),
    for (final LearnPage p in LearnPages.inHub('pray'))
      HubRow(
        key: Key('hub-page-${p.id}'),
        title: p.title,
        onTap: () => _push(context, LearnPageScreen.route(p)),
      ),
  ];

  List<Widget> _prepare(BuildContext context) => <Widget>[
    GroupLabel(V12.t('groupConfession')),
    _page(context, 'examination', title: V12.t('rowExamination')),
    _page(context, 'prepare-confession'),
    _page(context, 'prepare-return'),
    _prayers(context, 'confession', HubPrayers.confession),
    GroupLabel(V12.t('groupMass')),
    _page(context, 'prepare-mass'),
    _page(context, 'after-mass'),
    _prayers(context, 'mass', HubPrayers.mass),
  ];

  List<Widget> _family(BuildContext context) => <Widget>[
    HubRow(
      key: const Key('wheel-row'),
      title: V12.t('wheelTitle'),
      subtitle: V12.t('wheelSub'),
      locked: !_complete,
      onTap: () => openIfComplete(context,
          lockedBody: V12.t('wheelLocked'), open: () => _push(context, FamilyWheelScreen.route())),
    ),
    HubRow(
      key: const Key('breath-row'),
      title: V12.t('breathTitle'),
      subtitle: V12.t('breathParents'),
      onTap: () => _push(context, BreathScreen.route()),
    ),
    HubRow(
      key: const Key('hub-prayers-family'),
      title: V12.t('prayersFor_family'),
      subtitle: V12.t('nPrayers', <Object>[bookPrayers(HubPrayers.family).length]),
      locked: !_complete,
      onTap: () => openIfComplete(context,
          lockedBody: V12.t('familyLocked'),
          reason: UnlockReason.prayer,
          open: () => openPrayers(context, V12.t('prayersFor_family'), bookPrayers(HubPrayers.family))),
    ),
    _page(context, 'family-prayer'),
    const ScriptureBlock(chapter: 'Family'),
  ];

  List<Widget> _remember(BuildContext context) => <Widget>[
    const LovedOnes(),
    GroupLabel(V12.t('groupGuidance')),
    _page(context, 'remember-teaching'),
    _page(context, 'remember-what-to-say'),
    _prayers(context, 'remember', HubPrayers.remember),
    const ScriptureBlock(chapter: 'Remember'),
  ];
}

/// Loved ones who have died: intentions in the "Departed" category, so they
/// share the intention list, its one-free limit and its candle. On the
/// device only.
class LovedOnes extends StatelessWidget {
  const LovedOnes({super.key});

  Future<void> _add(BuildContext context, IntentionsController store) async {
    if (!FreeTier.canAddIntention(current: store.items.length, complete: _complete)) {
      await PaywallSheet.show(context,
          leadBody: AppStrings.secondIntentionPrompt, reason: UnlockReason.intentions);
      if (!context.mounted || !_complete) return;
    }
    final String? typed = await AddIntentionDialog.show(context);
    if (typed == null) return;
    final String? name = store.add(typed);
    if (name != null) IntentionExtras.setCategory(name, 'catDeparted');
  }

  @override
  Widget build(BuildContext context) {
    final IntentionsController store = IntentionsScope.of(context);
    final List<Intention> mine = store.items
        .where((Intention i) => IntentionExtras.category(i.name) == 'catDeparted')
        .toList();
    return Column(
      key: const Key('loved-ones'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GroupLabel(V12.t('lovedOnes')),
        if (mine.isEmpty)
          Text(V12.t('lovedOnesEmpty'), style: AppTextStyles.excerpt),
        for (final Intention i in mine)
          HubRow(
            key: Key('loved-${i.name}'),
            title: i.name,
            subtitle: V12.t('lightCandle'),
            onTap: () {
              store.light(i.name);
              Navigator.of(context, rootNavigator: true).push(CandleScreen.route(i.name));
            },
          ),
        const SizedBox(height: AppSpacing.gap8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('loved-add'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48), padding: EdgeInsets.zero),
            onPressed: () => _add(context, store),
            icon: const Icon(Icons.add, size: 18),
            label: Text(V12.t('lovedOnesAdd')),
          ),
        ),
      ],
    );
  }
}

/// One bundled, looped track for "A moment with Jesus". Every recording is
/// public domain or CC0 (see assets/audio/MUSIC-LICENSE.txt).
class MusicTrack {
  const MusicTrack(this.id, this.asset, this.nameKey);
  final String id;
  final String asset;
  final String nameKey;
  String get name => V12.t(nameKey);
}

/// Plays a bundled track on a loop through the native AudioBridge (iOS).
class GentleMusic {
  const GentleMusic._();
  static const MethodChannel _ch = MethodChannel('prayerlife/audio');
  static const List<MusicTrack> tracks = <MusicTrack>[
    MusicTrack('satie', 'assets/audio/gymnopedie1.m4a', 'trackSatie'),
    MusicTrack('bach', 'assets/audio/bach_prelude_c.m4a', 'trackBach'),
    MusicTrack('goldberg', 'assets/audio/goldberg_aria.m4a', 'trackGoldberg'),
    MusicTrack('veni', 'assets/audio/veni_sancte_spiritus.m4a', 'trackVeni'),
  ];
  static const String _trackKey = 'moment_track';

  /// The Satie recording, the only track before 1.2.0.
  static String get asset => tracks.first.asset;

  static MusicTrack get current {
    final String? id = AppStorage.getStr(_trackKey);
    return tracks.firstWhere((MusicTrack t) => t.id == id, orElse: () => tracks.first);
  }

  static void choose(MusicTrack track) => AppStorage.setStr(_trackKey, track.id);

  @visibleForTesting
  static final List<String> debugPlayed = <String>[];

  static Future<void> play([MusicTrack? track]) async {
    final String chosen = (track ?? current).asset;
    debugPlayed.add(chosen);
    try {
      await _ch.invokeMethod<bool>('play', <String, Object>{'asset': chosen});
    } catch (_) {}
  }

  static Future<void> stop() async {
    try {
      await _ch.invokeMethod<void>('stop');
    } catch (_) {}
  }
}

/// A moment with Jesus: a lit candle, a quiet timer, optional music.
/// Five minutes is free; longer and music are Complete.
class MomentScreen extends StatefulWidget {
  const MomentScreen({super.key, this.autostart = false});

  /// Starts at once (used by the debug screenshot hook to check the music).
  final bool autostart;
  static const List<int> minutes = <int>[5, 10, 15, 30, 60, infinite];

  /// No end time: the clock counts up until the user taps End.
  static const int infinite = 0;
  static const String _musicKey = 'moment_music';

  static Route<void> route() => MaterialPageRoute<void>(builder: (_) => const MomentScreen());

  @override
  State<MomentScreen> createState() => _MomentScreenState();
}

class _MomentScreenState extends State<MomentScreen> with SingleTickerProviderStateMixin {
  int _minutes = 5;
  bool _music = AppStorage.getFlag(MomentScreen._musicKey);
  Timer? _timer;
  Duration _left = Duration.zero;
  bool _done = false;
  AnimationController? _flame;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) return;
    _flame ??= AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))..repeat();
  }

  @override
  void initState() {
    super.initState();
    if (widget.autostart) WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flame?.dispose();
    GentleMusic.stop();
    super.dispose();
  }

  bool get _running => _timer != null;

  Future<void> _pick(int m) async {
    if (m != 5 && !_complete) {
      await openIfComplete(context,
          lockedBody: V12.t('momentLocked'), reason: UnlockReason.music, open: () {});
      if (!mounted || !_complete) return;
    }
    setState(() => _minutes = m);
  }

  Future<void> _toggleMusic(bool on) async {
    if (on && !_complete) {
      await openIfComplete(context,
          lockedBody: V12.t('momentLocked'), reason: UnlockReason.music, open: () {});
      if (!mounted || !_complete) return;
    }
    AppStorage.setFlag(MomentScreen._musicKey, on);
    setState(() => _music = on);
  }

  bool get _endless => _minutes == MomentScreen.infinite;

  Future<void> _pickTrack() async {
    final MusicTrack? chosen = await showModalBottomSheet<MusicTrack>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final MusicTrack t in GentleMusic.tracks)
              ListTile(
                key: Key('moment-track-${t.id}'),
                title: Text(t.name),
                trailing: t.id == GentleMusic.current.id ? const Icon(Icons.check, size: 18) : null,
                onTap: () => Navigator.pop(context, t),
              ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    GentleMusic.choose(chosen);
    setState(() {});
  }

  void _start() {
    setState(() {
      _done = false;
      _left = _endless ? Duration.zero : Duration(minutes: _minutes);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    });
    if (_music && _complete) GentleMusic.play();
  }

  void _tick() {
    if (!mounted) return;
    setState(() {
      if (_endless) {
        _left += const Duration(seconds: 1);
        return;
      }
      _left -= const Duration(seconds: 1);
      if (_left <= Duration.zero) _finish(done: true);
    });
  }

  void _finish({bool done = false}) {
    _timer?.cancel();
    _timer = null;
    _done = done;
    GentleMusic.stop();
    if (done) HapticFeedback.lightImpact();
  }

  String get _clock {
    final int s = _left.inSeconds;
    final String ss = (s % 60).toString().padLeft(2, '0');
    if (s >= 3600) return '${s ~/ 3600}:${(s % 3600 ~/ 60).toString().padLeft(2, '0')}:$ss';
    return '${s ~/ 60}:$ss';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(backgroundColor: AppColors.paper, foregroundColor: AppColors.ink, elevation: 0,
          title: Text(V12.t('momentTitle'), style: AppTextStyles.title)),
      body: SafeArea(
        child: LayoutBuilder(builder: (BuildContext context, BoxConstraints box) {
          const double scale = 4;
          const double block = (AppSpacing.flameHeight + AppSpacing.wickHeight) * scale;
          final double top = box.maxHeight * 0.28 - block / 2;
          return Stack(
            children: <Widget>[
              WarmWash(scale: 2.5, centreY: top + AppSpacing.flameHeight * scale / 2),
              FlameMark(controller: _flame, glowRest: 0.18, scale: scale, top: top),
              Positioned(
                left: AppSpacing.pagePadding,
                right: AppSpacing.pagePadding,
                top: top + block + AppSpacing.gap24,
                child: Column(
                  children: <Widget>[
                    if (_running)
                      Text(_clock, key: const Key('moment-clock'), style: AppTextStyles.title)
                    else if (_done)
                      Text(V12.t('momentDone'), key: const Key('moment-done'),
                          style: AppTextStyles.prayLine, textAlign: TextAlign.center)
                    else
                      Text(V12.t('momentInvite'), style: AppTextStyles.excerpt, textAlign: TextAlign.center),
                  ],
                ),
              ),
              Positioned(
                left: AppSpacing.pagePadding,
                right: AppSpacing.pagePadding,
                bottom: AppSpacing.gap24,
                child: _running ? _stopButton() : _controls(),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _stopButton() => Center(
    child: TextButton(
      key: const Key('moment-stop'),
      style: TextButton.styleFrom(minimumSize: const Size(120, 48)),
      onPressed: () => setState(_finish),
      child: Text(V12.t('momentEnd')),
    ),
  );

  Widget _controls() => Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.gap8,
        runSpacing: AppSpacing.gap8,
        children: <Widget>[
          for (final int m in MomentScreen.minutes)
            ChoiceChip(
              key: Key('moment-$m'),
              label: Text(m == MomentScreen.infinite ? V12.t('momentInfinite') : V12.t('minutes', <Object>[m])),
              selected: _minutes == m,
              showCheckmark: false,
              backgroundColor: AppColors.paper,
              selectedColor: AppColors.gilt.withValues(alpha: 0.18),
              side: BorderSide(color: _minutes == m ? AppColors.gilt : AppColors.hairline),
              labelStyle: AppTextStyles.body,
              avatar: m != 5 && !_complete ? const Icon(Icons.lock_outline, size: 14) : null,
              onSelected: (_) => _pick(m),
            ),
        ],
      ),
      SwitchListTile(
        key: const Key('moment-music'),
        contentPadding: EdgeInsets.zero,
        title: Text(V12.t('momentMusic'), style: AppTextStyles.body),
        subtitle: _music && _complete
            ? null
            : Text(V12.t('momentMusicCredit'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
        value: _music && _complete,
        onChanged: _toggleMusic,
      ),
      if (_music && _complete)
        InkWell(
          key: const Key('moment-track'),
          onTap: _pickTrack,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              children: <Widget>[
                Icon(Icons.music_note_outlined, size: 18, color: AppColors.greyWarm),
                const SizedBox(width: AppSpacing.gap8),
                Expanded(child: Text(GentleMusic.current.name, style: AppTextStyles.label.copyWith(color: AppColors.ink))),
                Icon(Icons.expand_more, size: 20, color: AppColors.greyWarm),
              ],
            ),
          ),
        ),
      const SizedBox(height: AppSpacing.gap8),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          key: const Key('moment-start'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.ink, minimumSize: const Size(0, 48)),
          onPressed: _start,
          child: Text(V12.t('momentStart')),
        ),
      ),
    ],
  );
}

/// A breath prayer: say the first half breathing in, the second breathing
/// out. Traditional words only.
class BreathScreen extends StatefulWidget {
  const BreathScreen({super.key});
  static Route<void> route() => MaterialPageRoute<void>(builder: (_) => const BreathScreen());
  @override
  State<BreathScreen> createState() => _BreathScreenState();
}

class _BreathScreenState extends State<BreathScreen> with SingleTickerProviderStateMixin {
  int _i = 0;
  late final AnimationController _pace =
      AnimationController(vsync: this, duration: const Duration(seconds: 10));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.of(context).disableAnimations && !_pace.isAnimating) _pace.repeat();
  }

  @override
  void dispose() {
    _pace.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final BreathPrayer b = BreathPrayer.all[_i];
    return V12Page(
      title: V12.t('breathTitle'),
      listKey: const Key('breath'),
      children: <Widget>[
        Text(V12.t('breathHow'), style: AppTextStyles.excerpt),
        const SizedBox(height: AppSpacing.gap40),
        AnimatedBuilder(
          animation: _pace,
          builder: (BuildContext context, _) {
            final double t = _pace.value;
            final bool inhale = t < 0.5;
            final double size = 70 + 50 * math.sin(t * math.pi);
            return Column(
              children: <Widget>[
                SizedBox(
                  height: 130,
                  child: Center(
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, color: AppColors.gilt.withValues(alpha: 0.15)),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.gap24),
                Text(b.inhale,
                    style: AppTextStyles.prayLine.copyWith(color: inhale ? AppColors.ink : AppColors.greyWarm),
                    textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.gap8),
                Text(b.exhale,
                    style: AppTextStyles.prayLine.copyWith(color: inhale ? AppColors.greyWarm : AppColors.ink),
                    textAlign: TextAlign.center),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.gap16),
        Text(b.source, style: AppTextStyles.label.copyWith(color: AppColors.greyWarm), textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.gap24),
        Center(
          child: TextButton(
            key: const Key('breath-next'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => setState(() => _i = (_i + 1) % BreathPrayer.all.length),
            child: Text(V12.t('breathAnother')),
          ),
        ),
      ],
    );
  }
}

/// Who leads tonight? Names are kept on this device only.
class FamilyWheelScreen extends StatefulWidget {
  const FamilyWheelScreen({super.key, this.random});
  final math.Random? random;
  static const String namesKey = 'family_names';
  static Route<void> route() => MaterialPageRoute<void>(builder: (_) => const FamilyWheelScreen());
  @override
  State<FamilyWheelScreen> createState() => _FamilyWheelScreenState();
}

class _FamilyWheelScreenState extends State<FamilyWheelScreen> with SingleTickerProviderStateMixin {
  late List<String> _names = (AppStorage.getStr(FamilyWheelScreen.namesKey) ?? '')
      .split('\n')
      .where((String s) => s.trim().isNotEmpty)
      .toList();
  late final math.Random _rng = widget.random ?? math.Random();
  late final AnimationController _spin =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  double _from = 0;
  double _to = 0;
  String? _leader;
  List<String> _prompts = <String>[];

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  void _save() => AppStorage.setStr(FamilyWheelScreen.namesKey, _names.join('\n'));

  Future<void> _addName() async {
    final String? typed = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        final TextEditingController c = TextEditingController();
        return AlertDialog(
          title: Text(V12.t('wheelAdd')),
          content: TextField(
            key: const Key('wheel-name'),
            controller: c,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            onSubmitted: (String v) => Navigator.pop(context, v),
          ),
          actions: <Widget>[
            TextButton(onPressed: () => Navigator.pop(context), child: Text(V12.t('cancel'))),
            TextButton(key: const Key('wheel-name-ok'), onPressed: () => Navigator.pop(context, c.text), child: Text(V12.t('add'))),
          ],
        );
      },
    );
    final String t = (typed ?? '').trim();
    if (t.isEmpty || _names.contains(t)) return;
    setState(() => _names = <String>[..._names, t]);
    _save();
  }

  void _remove(String n) {
    setState(() => _names = _names.where((String x) => x != n).toList());
    _save();
  }

  Future<void> _go() async {
    if (_names.length < 2 || _spin.isAnimating) return;
    final int pick = _rng.nextInt(_names.length);
    final double seg = 2 * math.pi / _names.length;
    _from = _to % (2 * math.pi);
    // Land the chosen segment under the pointer at the top.
    _to = _from + 4 * 2 * math.pi + ((2 * math.pi - (pick + 0.5) * seg) - _from % (2 * math.pi)) % (2 * math.pi);
    setState(() {
      _leader = null;
      _prompts = <String>[];
    });
    final bool reduce = MediaQuery.of(context).disableAnimations;
    if (!reduce) await _spin.forward(from: 0);
    if (!mounted) return;
    final List<String> all = List<String>.of(V12.prompts())..shuffle(_rng);
    setState(() {
      _leader = _names[pick];
      _prompts = all.take(3).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return V12Page(
      title: V12.t('wheelTitle'),
      listKey: const Key('wheel'),
      children: <Widget>[
        Text(V12.t('wheelHow'), style: AppTextStyles.excerpt),
        const SizedBox(height: AppSpacing.gap16),
        if (_names.length >= 2)
          GestureDetector(
            key: const Key('wheel-spin'),
            onTap: _go,
            child: SizedBox(
              height: 240,
              child: Stack(
                alignment: Alignment.topCenter,
                children: <Widget>[
                  AnimatedBuilder(
                    animation: _spin,
                    builder: (_, _) {
                      final double t = Curves.easeOutCubic.transform(_spin.value);
                      return Center(
                        child: Transform.rotate(
                          angle: _from + (_to - _from) * t,
                          child: CustomPaint(size: const Size(220, 220), painter: _WheelPainter(_names)),
                        ),
                      );
                    },
                  ),
                  Icon(Icons.arrow_drop_down, size: 36, color: AppColors.ink),
                ],
              ),
            ),
          ),
        if (_names.length >= 2)
          Center(
            child: TextButton(
              key: const Key('wheel-go'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: _go,
              child: Text(V12.t('wheelSpin')),
            ),
          ),
        if (_leader != null) ...<Widget>[
          const SizedBox(height: AppSpacing.gap8),
          Text(V12.t('wheelLeads', <Object>[_leader!]),
              key: const Key('wheel-leader'), style: AppTextStyles.title, textAlign: TextAlign.center),
          GroupLabel(V12.t('wheelPrompts')),
          for (final String p in _prompts)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.gap8),
              child: Text('· $p', style: AppTextStyles.body),
            ),
        ],
        GroupLabel(V12.t('wheelWho')),
        for (final String n in _names)
          Row(
            children: <Widget>[
              Expanded(child: Text(n, style: AppTextStyles.body)),
              IconButton(
                tooltip: V12.t('remove'),
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => _remove(n),
              ),
            ],
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('wheel-add'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48), padding: EdgeInsets.zero),
            onPressed: _addName,
            icon: const Icon(Icons.add, size: 18),
            label: Text(V12.t('wheelAdd')),
          ),
        ),
        Text(V12.t('onDeviceOnly'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
      ],
    );
  }
}

class _WheelPainter extends CustomPainter {
  _WheelPainter(this.names);
  final List<String> names;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.width / 2;
    final double seg = 2 * math.pi / names.length;
    for (int i = 0; i < names.length; i++) {
      final double start = -math.pi / 2 + i * seg;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), start, seg, true,
          Paint()..color = i.isEven ? AppColors.gilt.withValues(alpha: 0.22) : AppColors.gilt.withValues(alpha: 0.08));
      final TextPainter tp = TextPainter(
        text: TextSpan(text: names[i], style: AppTextStyles.label),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: r * 0.6);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(start + seg / 2);
      tp.paint(canvas, Offset(r * 0.3, -tp.height / 2));
      canvas.restore();
    }
    canvas.drawCircle(c, r, Paint()..style = PaintingStyle.stroke..color = AppColors.hairline);
  }

  @override
  bool shouldRepaint(_WheelPainter old) => old.names.join() != names.join();
}

/// Nine-day novena companion, shown at the top of a novena: start it, see
/// which day you are on, and choose a gentle evening reminder.
class NovenaCompanion extends StatefulWidget {
  const NovenaCompanion({super.key, required this.id, required this.title, this.now});
  final String id;
  final String title;
  final DateTime? now;
  static const String remindKey = NotificationService.novenaCompanionKey;

  @override
  State<NovenaCompanion> createState() => _NovenaCompanionState();
}

class _NovenaCompanionState extends State<NovenaCompanion> {
  DateTime get _now => widget.now ?? DateTime.now();

  Future<void> _start() async {
    NovenaProgress.start(widget.id, _now);
    setState(() {});
    if (AppStorage.getStr(NovenaCompanion.remindKey) == widget.id) await _schedule();
  }

  Future<void> _schedule() async {
    final DateTime? s = NovenaProgress.started(widget.id);
    if (s == null) return;
    await NotificationService.instance.scheduleNovena(
      widget.title,
      s,
      now: _now,
      id: widget.id,
    );
  }

  Future<void> _remind(bool on) async {
    if (on) {
      final bool granted = await NotificationService.instance.requestPermission();
      if (!granted) return;
      AppStorage.setStr(NovenaCompanion.remindKey, widget.id);
      await _schedule();
    } else {
      AppStorage.setStr(NovenaCompanion.remindKey, null);
      await NotificationService.instance.cancelNovena();
    }
    if (mounted) setState(() {});
  }

  /// "I prayed today's novena": one tap per day, kept on this device. It only
  /// counts a completion; the review prompt itself waits for the home screen.
  void _prayed(int day) {
    if (!NovenaProgress.markPrayed(widget.id, day)) return;
    recordNovenaDayPrayed(_now, day: day);
    setState(() {});
  }

  Future<void> _stop() async {
    NovenaProgress.stop(widget.id);
    if (AppStorage.getStr(NovenaCompanion.remindKey) == widget.id) {
      AppStorage.setStr(NovenaCompanion.remindKey, null);
      await NotificationService.instance.cancelNovena();
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final int? day = NovenaProgress.day(widget.id, _now);
    final bool reminding = AppStorage.getStr(NovenaCompanion.remindKey) == widget.id;
    final TextStyle link = AppTextStyles.labelStrong.copyWith(color: AppColors.gilt);
    return Container(
      key: const Key('novena-companion'),
      margin: const EdgeInsets.only(top: AppSpacing.gap12),
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: AppColors.hairline, width: AppSpacing.hairlineWidth),
      ),
      child: day == null
          ? InkWell(
              key: const Key('novena-start'),
              onTap: _start,
              child: Text(V12.t('novenaStart'), style: link),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        day > 9 ? V12.t('novenaDone') : V12.t('novenaDay', <Object>[day]),
                        key: const Key('novena-day'),
                        style: AppTextStyles.heading,
                      ),
                    ),
                    InkWell(key: const Key('novena-stop'), onTap: _stop, child: Text(V12.t('novenaStop'), style: link)),
                  ],
                ),
                if (day <= 9) ...<Widget>[
                  const SizedBox(height: AppSpacing.gap8),
                  LinearProgressIndicator(
                    value: day / 9,
                    minHeight: 3,
                    color: AppColors.gilt,
                    backgroundColor: AppColors.hairline,
                  ),
                  const SizedBox(height: AppSpacing.gap12),
                  if (NovenaProgress.prayedDays(widget.id).contains(day))
                    Text(
                      V12.t('novenaPrayedDone'),
                      key: const Key('novena-prayed-done'),
                      style: AppTextStyles.secondary,
                    )
                  else
                    InkWell(
                      key: const Key('novena-prayed'),
                      onTap: () => _prayed(day),
                      child: Text(V12.t('novenaPrayed'), style: link),
                    ),
                  SwitchListTile(
                    key: const Key('novena-remind'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(V12.t('novenaRemind'), style: AppTextStyles.body),
                    value: reminding,
                    onChanged: _remind,
                  ),
                ],
              ],
            ),
    );
  }
}
