import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/day_clock.dart';
import '../core/ui_copy.dart';
import '../widgets/app_card.dart';
import 'saintle_controller.dart';
import 'saintle_entries.dart';
import 'saintle_game.dart';
import 'saintle_leaderboard.dart';
import 'saintle_play.dart';
import 'saintle_reminders.dart';
import 'saintle_text.dart';

part 'saintle_picker.dart';

String _saintleName(SaintleSaint s) => s.localizedName(UiCopy.code);

class SaintleScreen extends StatefulWidget {
  const SaintleScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context, rootNavigator: true).push<void>(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/saintle'),
          builder: (_) => const SaintleScreen(),
        ),
      );

  @override
  State<SaintleScreen> createState() => _SaintleScreenState();
}

class _SaintleScreenState extends State<SaintleScreen>
    with WidgetsBindingObserver {
  final SaintleController _c = SaintleController.instance;
  Timer? _timer;
  bool _loaded = false;
  bool _failed = false;
  SaintleSaint? _selected;
  String? _selectedDay;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _c.addListener(_changed);
    DayClock.instance.tick.addListener(_changed);
    _load();
  }

  Future<void> _load() async {
    try {
      await _c.load();
      if (!mounted) return;
      setState(() {
        _loaded = true;
        _failed = false;
      });
      _schedule();
      unawaited(SaintleLeaderboard.sync());
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _schedule() {
    _timer?.cancel();
    final DateTime now = _c.now;
    _timer = Timer(
      SaintleDaily.nextReset(now).difference(now) +
          const Duration(milliseconds: 500),
      _changed,
    );
  }

  void _changed() {
    if (!mounted) return;
    _schedule();
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _changed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _c.removeListener(_changed);
    DayClock.instance.tick.removeListener(_changed);
    super.dispose();
  }

  Future<void> _choose(SaintleGame game) async {
    final SaintleSaint? picked = await showModalBottomSheet<SaintleSaint>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.paper,
      builder: (_) => _SaintPicker(daily: _c.daily!, game: game),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _selected = picked;
      _selectedDay = game.day;
    });
  }

  Future<void> _share(BuildContext buttonContext, SaintleGame game) async {
    final RenderObject? box = buttonContext.findRenderObject();
    final Rect? origin = box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    final String text = game.shareText();
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, sharePositionOrigin: origin),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(SaintleText.t('shareFailed'))));
    }
  }

  Future<void> _source(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final SaintleGame? game = _loaded ? _c.game : null;
    return Scaffold(
      key: const Key('saintle-screen'),
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        title: Text(
          game == null
              ? 'Saintle'
              : saintleTitle(SaintleDaily.parseDay(game.day)),
          maxLines: 2,
          textAlign: TextAlign.center,
          style: AppTextStyles.heading,
        ),
      ),
      body: SafeArea(
        child: game != null
            ? _body(game)
            : Center(
                child: _failed
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(SaintleText.t('loadError')),
                          TextButton(
                            onPressed: _load,
                            child: Text(SaintleText.t('retry')),
                          ),
                        ],
                      )
                    : const CircularProgressIndicator(),
              ),
      ),
    );
  }

  Widget _body(SaintleGame game) {
    final DateTime now = _c.now;
    final SaintleStreak streak = _c.streak;
    final int current = streak.current(now);
    final SaintleSaint? selected = _selectedDay == game.day ? _selected : null;
    final String streakMessage = game.finished
        ? SaintleText.t('streakDone')
        : current > 0
        ? SaintleText.t('streakWaiting')
        : streak.returning(now)
        ? SaintleText.t('streakReturn')
        : SaintleText.t('streakStart');
    final List<String> wrong = <String>[
      for (final SaintleTurn t in game.turns)
        if (t.guessId != null && t.guessId != game.answer.id)
          if (_c.daily!.byId[t.guessId] case final SaintleSaint s)
            _saintleName(s),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            if (!game.finished) ...<Widget>[
              Text(SaintleText.t('summary'), style: AppTextStyles.secondary),
              const SizedBox(height: 16),
            ],
            for (final SaintleClueKind kind in game.revealed)
              if (SaintleText.clue(game.answer, kind).isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: AppCard(
                      key: Key('saintle-clue-${kind.name}'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            SaintleText.t(kind.name),
                            style: AppTextStyles.meta.copyWith(
                              color: AppColors.inkSoft,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            SaintleText.clue(game.answer, kind),
                            style: AppTextStyles.body,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            if (wrong.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                '${SaintleText.t('previous')}: ${wrong.join(', ')}',
                style: AppTextStyles.secondary,
              ),
            ],
            const SizedBox(height: 12),
            if (!game.finished) ...<Widget>[
              if (!game.canReveal)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    SaintleText.t('last'),
                    style: AppTextStyles.label,
                  ),
                ),
              if (selected == null)
                FilledButton.icon(
                  key: const Key('saintle-choose'),
                  onPressed: () => _choose(game),
                  icon: const Icon(Icons.search),
                  label: Text(SaintleText.t('choose')),
                )
              else ...<Widget>[
                FilledButton(
                  key: const Key('saintle-confirm'),
                  onPressed: () {
                    _selected = null;
                    _c.guess(game.day, selected.id);
                  },
                  child: Text(
                    SaintleText.t('confirm', <Object>[_saintleName(selected)]),
                  ),
                ),
                TextButton(
                  onPressed: () => _choose(game),
                  child: Text(SaintleText.t('choose')),
                ),
              ],
              if (game.canReveal)
                TextButton(
                  key: const Key('saintle-next'),
                  onPressed: () {
                    _selected = null;
                    _c.reveal(game.day);
                  },
                  child: Text(SaintleText.t('next')),
                ),
            ] else ...<Widget>[
              Text(
                game.status == SaintleStatus.won
                    ? SaintleText.t('won', <Object>[game.score])
                    : SaintleText.t('lost'),
                key: const Key('saintle-result'),
                style: AppTextStyles.secondary,
              ),
              const SizedBox(height: 6),
              Text(_saintleName(game.answer), style: AppTextStyles.title),
              if (!game.revealed.contains(SaintleClueKind.fact)) ...<Widget>[
                const SizedBox(height: 8),
                Text(game.answer.fact, style: AppTextStyles.body),
              ],
              if (game.answer.source case final String url)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => _source(url),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    child: Text(
                      SaintleText.t('source', <Object>[
                        game.answer.sourceName ?? '',
                      ]),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                game.grid,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 12),
              const SaintleLeaderboardButton(),
              const SizedBox(height: 8),
              Builder(
                builder: (BuildContext buttonContext) => FilledButton.icon(
                  key: const Key('saintle-share'),
                  onPressed: () => _share(buttonContext, game),
                  icon: const Icon(Icons.ios_share),
                  label: Text(SaintleText.t('share')),
                ),
              ),
            ],
            const SizedBox(height: 24),
            if (current > 0)
              Text(
                SaintleText.t('streak', <Object>[current]),
                key: const Key('saintle-streak'),
                style: AppTextStyles.labelStrong,
              ),
            const SizedBox(height: 4),
            Text(streakMessage, style: AppTextStyles.secondary),
            const SizedBox(height: 8),
            Text(SaintleText.t('reset'), style: AppTextStyles.meta),
            const SizedBox(height: 20),
            const SaintleReminderPanel(),
          ],
        ),
      ),
    );
  }
}
