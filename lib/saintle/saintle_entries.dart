import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_colors.dart';
import '../core/app_refresh.dart';
import '../core/app_text_styles.dart';
import '../core/day_clock.dart';
import '../core/liturgical_theme.dart';
import '../core/strings_171.dart';
import '../core/ui_copy.dart';
import '../widgets/app_card.dart';
import '../widgets/liturgical_look.dart';
import 'saintle_controller.dart';
import 'saintle_game.dart';
import 'saintle_play.dart';
import 'saintle_screen.dart';
import 'saintle_text.dart';

/// "Today’s Saintle · 30 Dec". The daily puzzle changes at 00:00 UTC.
String saintleTitle(DateTime day) =>
    S171.t('saintleToday', <Object>[S171.shortDate(SaintleDaily.utcDay(day))]);

class SaintleEntry extends StatefulWidget {
  const SaintleEntry({super.key}) : compact = false, now = null;
  const SaintleEntry.today({super.key, this.now}) : compact = true;

  final bool compact;

  /// The date whose liturgical colours the card uses.
  final DateTime? now;

  @override
  State<SaintleEntry> createState() => _SaintleEntryState();
}

class _SaintleEntryState extends State<SaintleEntry> {
  @override
  void initState() {
    super.initState();
    final SaintleController c = SaintleController.instance;
    if (widget.compact && c.daily == null) {
      c.load().then<void>(
        (_) {
          if (mounted) setState(() {});
        },
        onError: (Object _) {
          // The card still opens the puzzle, which tries to load it again.
        },
      );
    }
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
      if (!buttonContext.mounted) return;
      ScaffoldMessenger.maybeOf(
        buttonContext,
      )?.showSnackBar(SnackBar(content: Text(SaintleText.t('shareFailed'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final SaintleController c = SaintleController.instance;
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        c,
        DayClock.instance.tick,
        AppRefresh.tick,
      ]),
      builder: (BuildContext context, _) {
        final bool played = c.streak.played(c.now);
        void open() => SaintleScreen.open(context);
        if (widget.compact) return _today(context, c, played, open);
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Semantics(
            button: true,
            child: AppCard(
              key: const Key('pray-saintle'),
              onTap: open,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          saintleTitle(c.now),
                          style: AppTextStyles.rowTitle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          SaintleText.t('summary'),
                          style: AppTextStyles.secondary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          SaintleText.t(played ? 'done' : 'play'),
                          style: AppTextStyles.meta.copyWith(
                            color: AppColors.gilt,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right, color: AppColors.inkSoft),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _today(
    BuildContext context,
    SaintleController c,
    bool played,
    VoidCallback open,
  ) {
    final LiturgicalPalette p = LiturgicalTheme.paletteFor(
      widget.now ?? DayClock.instance.now(),
    );
    final SaintleGame? g = c.game;
    final bool finished = g?.finished ?? false;
    final bool won = g?.status == SaintleStatus.won;
    final int clues = g?.revealedCount ?? 0;
    final bool started = g != null && !finished && g.turns.isNotEmpty;

    final String title = finished
        ? g!.answer.localizedName(UiCopy.code)
        : S171.t('whichSaint');
    final String subtitle = finished
        ? won
              ? clues == 1
                    ? S171.t('solvedInOne')
                    : S171.t('solvedIn', <Object>[clues])
              : S171.t('revealed')
        : S171.t('guessSaint');

    return SizedBox(
      width: double.infinity,
      child: LookCard(
        key: const Key('today-saintle'),
        palette: p,
        onTap: open,
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              button: true,
              child: Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.soft,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      won ? Icons.check_rounded : Icons.extension_outlined,
                      size: 23,
                      color: p.accent,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        LookEyebrow(saintleTitle(c.now), color: p.accent),
                        const SizedBox(height: 4),
                        Text(
                          title,
                          key: const Key('today-saintle-title'),
                          style: LookText.style(
                            23,
                            color: p.ink,
                            serifFace: true,
                            weight: 600,
                            height: 1.08,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: LookText.style(
                            12.5,
                            color: p.muted,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: p.muted, size: 20),
                ],
              ),
            ),
            if (finished) ...<Widget>[
              const SizedBox(height: 12),
              ExcludeSemantics(
                child: Row(
                  key: const Key('today-saintle-progress'),
                  children: <Widget>[
                    for (int i = 0; i < SaintleGame.maxClues; i++)
                      Expanded(
                        child: Container(
                          height: 5,
                          margin: EdgeInsets.only(
                            right: i == SaintleGame.maxClues - 1 ? 0 : 5,
                          ),
                          decoration: BoxDecoration(
                            color: i < clues ? p.accent : p.line,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            if (!finished && !played)
              LookButton(
                key: const Key('today-saintle-play'),
                palette: p,
                height: 42,
                icon: Icons.play_arrow_rounded,
                label: S171.t(started ? 'continueSaintle' : 'playSaintle'),
                onPressed: open,
              )
            else ...<Widget>[
              Builder(
                builder: (BuildContext context) {
                  final Widget result = LookButton(
                    key: const Key('today-saintle-result'),
                    palette: p,
                    quiet: true,
                    height: 44,
                    label: S171.t('seeResult'),
                    onPressed: open,
                  );
                  if (!finished) return result;
                  final Widget share = Builder(
                    builder: (BuildContext buttonContext) => LookButton(
                      key: const Key('today-saintle-share'),
                      palette: p,
                      height: 44,
                      icon: Icons.ios_share,
                      label: S171.t('shareResult'),
                      onPressed: () => _share(buttonContext, g!),
                    ),
                  );
                  final double scaled = MediaQuery.textScalerOf(
                    context,
                  ).scale(15);
                  final bool stacked =
                      scaled > 20 ||
                      MediaQuery.sizeOf(context).width < 360 ||
                      (scaled > 17 && UiCopy.code != 'en');
                  if (stacked) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        result,
                        const SizedBox(height: 8),
                        share,
                      ],
                    );
                  }
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(child: result),
                        const SizedBox(width: 10),
                        Expanded(child: share),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Text(
                S171.t('newTomorrow'),
                textAlign: TextAlign.center,
                style: LookText.style(12.5, color: p.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
