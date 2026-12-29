import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/day_math.dart';
import '../core/intentions_controller.dart';
import '../core/strings_125.dart';
import '../data/spiritual_days.dart';
import '../models/intention.dart';
import '../screens/candle_sanctuary_screen.dart';
import '../screens/main_shell.dart';
import 'eyebrow_label.dart';

/// The name of the intention a candle was most recently lit for on [now]'s
/// calendar day, or null when no intention candle was lit today.
///
/// Intention candles have no burn timer: a lit candle is kept for the day it
/// was lit, the same way the Candle sanctuary keeps one quiet light per day.
String? intentionLitToday(Iterable<Intention> items, DateTime now) {
  Intention? latest;
  for (final Intention i in items) {
    final DateTime? at = i.lastLitAt;
    if (at == null || !DayMath.sameDay(at, now)) continue;
    if (latest == null || at.isAfter(latest.lastLitAt!)) latest = i;
  }
  return latest?.name;
}

/// A reverent hero card at the top of Today that leads into the Candle
/// sanctuary, so lighting or returning to today's candle is the first thing
/// to do.
///
/// - Not yet lit today: a warm invitation to light a candle for today's
///   intention, with one clear action.
/// - Lit today: the burning candle, the intention it was lit for (when one
///   was named today), and a quiet way back into the sanctuary.
///
/// No numbers, no runs of days, nothing about days missed.
class CandleSanctuaryHero extends StatelessWidget {
  const CandleSanctuaryHero({super.key, required this.now});

  final DateTime now;

  Future<void> _open(BuildContext context) async {
    await Navigator.of(
      context,
      rootNavigator: true,
    ).push(CandleSanctuaryScreen.route(now: now));
    // Show the candle just lit, on every tab that displays it.
    MainShell.tabRefresh.value++;
  }

  @override
  Widget build(BuildContext context) {
    final bool lit = SpiritualDays.prayedOn(now);
    final String? intention = lit
        ? intentionLitToday(IntentionsScope.of(context).items, now)
        : null;
    final String title = S125.t('sanctuaryTitle');
    final String line = lit
        ? S125.t('sanctuaryLit')
        : S125.t('sanctuaryHeroInvite');
    final String action = lit
        ? S125.t('sanctuaryHeroOpen')
        : S125.t('sanctuaryLight');
    final String? litFor = intention == null
        ? null
        : AppStrings.candleLitFor(intention);

    final BorderRadius radius = BorderRadius.circular(AppSpacing.radiusCard + 4);
    final Color flame = AppColors.dark ? AppColors.flameCore : AppColors.flameEdge;

    return Semantics(
      button: true,
      label: <String>[title, line, ?litFor, action].join('. '),
      excludeSemantics: true,
      child: Material(
        key: const Key('today-sanctuary'),
        color: AppColors.washWarm.withValues(alpha: AppColors.dark ? 0.18 : 0.14),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: AppColors.flameEdge.withValues(alpha: lit ? 0.75 : 0.55),
            width: 1,
          ),
        ),
        child: InkWell(
          key: const Key('today-sanctuary-hero'),
          borderRadius: radius,
          onTap: () => _open(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gap16,
              AppSpacing.gap16,
              AppSpacing.gap16,
              AppSpacing.gap12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                _HeroCandle(lit: lit, color: flame),
                const SizedBox(width: AppSpacing.gap16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      EyebrowLabel(title, color: AppColors.gilt),
                      const SizedBox(height: AppSpacing.gap4),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              line,
                              key: Key(lit ? 'today-sanctuary-lit' : 'today-sanctuary-unlit'),
                              style: AppTextStyles.heading.copyWith(fontSize: 18),
                            ),
                          ),
                          if (!lit)
                            Icon(
                              Icons.chevron_right,
                              key: const Key('today-sanctuary-action'),
                              size: 20,
                              color: AppColors.gilt,
                            ),
                        ],
                      ),
                      if (litFor != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.gap2),
                        Text(
                          litFor,
                          key: const Key('today-sanctuary-intention'),
                          style: AppTextStyles.secondary.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      // Lit: a quiet way back in. Unlit: the invitation line
                      // above is itself the one call to action.
                      if (lit) ...<Widget>[
                        const SizedBox(height: AppSpacing.gap8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                action,
                                key: const Key('today-sanctuary-action'),
                                style: AppTextStyles.labelStrong.copyWith(
                                  color: AppColors.gilt,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Icon(Icons.chevron_right, size: 16, color: AppColors.gilt),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small candle: a warm flame and glow when lit today, a quiet unlit
/// wick and outline when not.
class _HeroCandle extends StatelessWidget {
  const _HeroCandle({required this.lit, required this.color});

  final bool lit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: Key(lit ? 'today-sanctuary-flame-lit' : 'today-sanctuary-flame-unlit'),
      width: 44,
      height: 64,
      child: CustomPaint(
        painter: _HeroCandlePainter(
          lit: lit,
          flame: color,
          wax: AppColors.dark ? const Color(0xFFE9DCC0) : const Color(0xFFF4E9D2),
          outline: AppColors.gilt.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

class _HeroCandlePainter extends CustomPainter {
  _HeroCandlePainter({
    required this.lit,
    required this.flame,
    required this.wax,
    required this.outline,
  });

  final bool lit;
  final Color flame;
  final Color wax;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double top = size.height * 0.42;
    final Rect body = Rect.fromLTRB(cx - 9, top, cx + 9, size.height - 2);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        body,
        topLeft: const Radius.circular(3),
        topRight: const Radius.circular(3),
        bottomLeft: const Radius.circular(2),
        bottomRight: const Radius.circular(2),
      ),
      Paint()..color = lit ? wax : wax.withValues(alpha: 0.45),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, const Radius.circular(3)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = outline,
    );
    // Wick.
    canvas.drawLine(
      Offset(cx, top),
      Offset(cx, top - 4),
      Paint()
        ..strokeWidth = 1.2
        ..color = outline,
    );
    if (!lit) return;
    final Offset centre = Offset(cx, top - 12);
    canvas.drawCircle(
      centre,
      18,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            flame.withValues(alpha: 0.38),
            flame.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: centre, radius: 18)),
    );
    final Path f = Path()
      ..moveTo(cx, top - 21)
      ..quadraticBezierTo(cx + 5.5, top - 12, cx, top - 4.5)
      ..quadraticBezierTo(cx - 5.5, top - 12, cx, top - 21);
    canvas.drawPath(f, Paint()..color = const Color(0xFFFFC65A));
    final Path core = Path()
      ..moveTo(cx, top - 15)
      ..quadraticBezierTo(cx + 2.4, top - 10, cx, top - 6)
      ..quadraticBezierTo(cx - 2.4, top - 10, cx, top - 15);
    canvas.drawPath(core, Paint()..color = const Color(0xFFFFF1C9));
  }

  @override
  bool shouldRepaint(_HeroCandlePainter old) =>
      old.lit != lit || old.flame != flame || old.wax != wax;
}
