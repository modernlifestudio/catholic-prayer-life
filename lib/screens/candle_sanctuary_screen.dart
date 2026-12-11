import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/strings_125.dart';
import '../data/spiritual_days.dart';

/// A quiet chapel where a candle stays lit for each day the person prayed.
/// Visual only: no numbers, no runs of days, nothing about days missed.
class CandleSanctuaryScreen extends StatefulWidget {
  const CandleSanctuaryScreen({super.key, this.now});

  final DateTime? now;

  /// The most candles drawn, so the scene always stays calm and balanced.
  static const int maxCandles = 42;

  static Route<void> route({DateTime? now}) => MaterialPageRoute<void>(
    builder: (_) => CandleSanctuaryScreen(now: now),
  );

  @override
  State<CandleSanctuaryScreen> createState() => _CandleSanctuaryScreenState();
}

class _CandleSanctuaryScreenState extends State<CandleSanctuaryScreen> {
  DateTime get _now => widget.now ?? DateTime.now();

  void _light() {
    SpiritualDays.record(_now);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final int lights = math.min(SpiritualDays.load().length, CandleSanctuaryScreen.maxCandles);
    final bool litToday = SpiritualDays.prayedOn(_now);
    return Scaffold(
      backgroundColor: const Color(0xFF221B17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF221B17),
        foregroundColor: const Color(0xFFF3E6CC),
        elevation: 0,
        title: Text(
          S125.t('sanctuaryTitle'),
          style: AppTextStyles.heading.copyWith(color: const Color(0xFFF3E6CC)),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: Semantics(
                label: S125.t('sanctuaryLine'),
                child: CustomPaint(
                  key: const Key('sanctuary-scene'),
                  painter: SanctuaryPainter(lights),
                  size: Size.infinite,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 16, 32, 8),
              child: Text(
                S125.t('sanctuaryLine'),
                key: const Key('sanctuary-line'),
                textAlign: TextAlign.center,
                style: AppTextStyles.prayerBody.copyWith(
                  color: const Color(0xFFF3E6CC),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: litToday
                  ? Text(
                      S125.t('sanctuaryLit'),
                      key: const Key('sanctuary-lit'),
                      style: AppTextStyles.label.copyWith(color: const Color(0xFFBFAE8E)),
                    )
                  : TextButton(
                      key: const Key('sanctuary-light'),
                      onPressed: _light,
                      child: Text(
                        S125.t('sanctuaryLight'),
                        style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A warm chapel arch with tiers of candles; [lights] of them are lit.
/// Candle places are fixed, so the scene grows gently and never reshuffles.
class SanctuaryPainter extends CustomPainter {
  SanctuaryPainter(this.lights);

  final int lights;

  /// The candle places, front tier first, each as (x 0..1, tier, height).
  static final List<({double x, int tier, double h})> places = () {
    final math.Random r = math.Random(7);
    final List<({double x, int tier, double h})> out = <({double x, int tier, double h})>[];
    const List<int> perTier = <int>[9, 9, 8, 8, 8];
    for (int t = 0; t < perTier.length; t++) {
      final int n = perTier[t];
      for (int i = 0; i < n; i++) {
        final double x = (i + 0.5) / n + (r.nextDouble() - 0.5) * 0.04;
        out.add((x: x, tier: t, h: 0.75 + r.nextDouble() * 0.5));
      }
    }
    // Light from the middle of the front tier outward, tier by tier.
    out.sort((a, b) {
      final int t = a.tier.compareTo(b.tier);
      return t != 0 ? t : (a.x - 0.5).abs().compareTo((b.x - 0.5).abs());
    });
    return out;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final Rect all = Offset.zero & size;
    canvas.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF2B2230), Color(0xFF3A2A22), Color(0xFF221B17)],
        ).createShader(all),
    );
    // The arch.
    final double w = size.width * 0.78;
    final double left = (size.width - w) / 2;
    final double top = size.height * 0.08;
    final double bottom = size.height * 0.96;
    final Path arch = Path()
      ..moveTo(left, bottom)
      ..lineTo(left, top + w / 2)
      ..arcToPoint(Offset(left + w, top + w / 2), radius: Radius.circular(w / 2))
      ..lineTo(left + w, bottom)
      ..close();
    final double warmth = 0.10 + 0.25 * (lights / CandleSanctuaryScreen.maxCandles);
    canvas.drawPath(
      arch,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0.6),
          radius: 0.9,
          colors: <Color>[
            const Color(0xFFE8B866).withValues(alpha: warmth),
            const Color(0xFF4A372B).withValues(alpha: 0.6),
          ],
        ).createShader(arch.getBounds()),
    );
    canvas.drawPath(
      arch,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFBFA77A).withValues(alpha: 0.5),
    );
    // Tiers (back first so the front overlaps).
    final double unit = math.min(size.width / 14, size.height / 16);
    for (int t = 4; t >= 0; t--) {
      final double y = bottom - unit * 0.4 - t * unit * 1.55;
      canvas.drawRect(
        Rect.fromLTWH(left + 8, y, w - 16, 3),
        Paint()..color = const Color(0xFF6B5544).withValues(alpha: 0.7),
      );
      for (int i = 0; i < places.length; i++) {
        final ({double x, int tier, double h}) p = places[i];
        if (p.tier != t) continue;
        final bool lit = i < lights;
        final double cx = left + 16 + p.x * (w - 32);
        final double ch = unit * 0.9 * p.h;
        final double cw = unit * 0.28;
        final Rect body = Rect.fromLTWH(cx - cw / 2, y - ch, cw, ch);
        canvas.drawRRect(
          RRect.fromRectAndRadius(body, const Radius.circular(2)),
          Paint()..color = (lit ? const Color(0xFFF1E4C8) : const Color(0xFF8C7B68)).withValues(alpha: lit ? 1 : 0.35),
        );
        if (!lit) continue;
        final Offset flame = Offset(cx, y - ch - unit * 0.22);
        canvas.drawCircle(
          flame,
          unit * 0.9,
          Paint()
            ..shader = RadialGradient(colors: <Color>[
              const Color(0xFFFFD27A).withValues(alpha: 0.35),
              const Color(0xFFFFD27A).withValues(alpha: 0),
            ]).createShader(Rect.fromCircle(center: flame, radius: unit * 0.9)),
        );
        final Path f = Path()
          ..moveTo(flame.dx, flame.dy - unit * 0.22)
          ..quadraticBezierTo(flame.dx + unit * 0.12, flame.dy, flame.dx, flame.dy + unit * 0.14)
          ..quadraticBezierTo(flame.dx - unit * 0.12, flame.dy, flame.dx, flame.dy - unit * 0.22);
        canvas.drawPath(f, Paint()..color = const Color(0xFFFFC65A));
      }
    }
  }

  @override
  bool shouldRepaint(SanctuaryPainter old) => old.lights != lights;
}
