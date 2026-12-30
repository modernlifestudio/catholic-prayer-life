import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/liturgical_theme.dart';
import '../data/prayer_chain.dart';

/// 1.7.1: shared pieces of the Liturgical look.
class LookText {
  const LookText._();

  static const String serif = 'Lora';
  static const String sans = 'Manrope';

  static TextStyle style(
    double size, {
    required Color color,
    int weight = 400,
    bool serifFace = false,
    double height = 1.2,
    bool italic = false,
  }) {
    final String family = serifFace ? serif : sans;
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      color: color,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      fontVariations: <FontVariation>[FontVariation('wght', weight.toDouble())],
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      height: height,
    );
  }
}

class LookEyebrow extends StatelessWidget {
  const LookEyebrow(this.text, {super.key, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: LookText.style(13, color: color, weight: 600));
}

/// A white (or dark) card with a fine season-tinted border.
class LookCard extends StatelessWidget {
  const LookCard({
    super.key,
    required this.palette,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
    this.radius = 16,
    this.semanticsLabel,
    this.semanticsHint,
  });

  final LiturgicalPalette palette;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double radius;
  final String? semanticsLabel;
  final String? semanticsHint;

  @override
  Widget build(BuildContext context) {
    final BorderRadius r = BorderRadius.circular(radius);
    final Widget body = Padding(padding: padding, child: child);
    final Widget card = Material(
      color: palette.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: r,
        side: BorderSide(color: palette.line),
      ),
      child: onTap == null
          ? body
          : InkWell(
              onTap: onTap,
              splashFactory: InkRipple.splashFactory,
              child: body,
            ),
    );
    if (semanticsLabel == null) return card;
    return Semantics(
      button: onTap != null,
      label: semanticsLabel,
      hint: semanticsHint,
      excludeSemantics: true,
      onTap: onTap,
      child: card,
    );
  }
}

/// The rounded season-coloured button.
class LookButton extends StatelessWidget {
  const LookButton({
    super.key,
    required this.palette,
    required this.label,
    required this.onPressed,
    this.icon,
    this.quiet = false,
    this.height = 44,
  });

  final LiturgicalPalette palette;
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool quiet;
  final double height;

  @override
  Widget build(BuildContext context) {
    final Color fg = quiet ? palette.accent : palette.onAccent;
    final BorderRadius r = BorderRadius.circular(height / 2);
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: quiet ? Colors.transparent : palette.accent,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: quiet
              ? BorderSide(color: palette.accent.withValues(alpha: 0.7))
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          enabled: onPressed != null,
          child: InkWell(
            onTap: onPressed,
            child: Container(
              constraints: BoxConstraints(minHeight: height),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 18, color: fg),
                    const SizedBox(width: 7),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: LookText.style(15, color: fg, weight: 600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One bead of the prayer chain.
class ChainBead extends StatelessWidget {
  const ChainBead({
    super.key,
    required this.palette,
    required this.kind,
    required this.isToday,
    this.size = 23,
    this.day,
  });

  final LiturgicalPalette palette;
  final ChainDayKind kind;
  final bool isToday;
  final double size;

  /// Day number shown inside the bead (detail view).
  final int? day;

  @override
  Widget build(BuildContext context) {
    final LiturgicalPalette p = palette;
    final bool prayed = kind == ChainDayKind.prayed;
    final bool mercy = kind == ChainDayKind.mercy;
    final bool future = kind == ChainDayKind.future;
    final Color text = prayed
        ? p.onAccent
        : mercy
        ? p.ink
        : isToday
        ? p.accent
        : p.muted;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: prayed
            ? p.accent
            : mercy
            ? Color.lerp(p.soft, p.accent, 0.20)
            : p.card,
        gradient: prayed
            ? RadialGradient(
                center: const Alignment(-0.35, -0.4),
                colors: <Color>[p.beadLight, p.accent, p.beadDark],
              )
            : null,
        border: prayed
            ? null
            : Border.all(
                color: mercy || isToday
                    ? p.accent
                    : future
                    ? p.line
                    : p.idleLine,
                width: isToday ? 2 : 1.3,
              ),
      ),
      child: day != null
          ? Text(
              '$day',
              style: LookText.style(
                size * 0.42,
                color: text,
                weight: prayed || isToday ? 600 : 400,
              ),
            )
          : mercy
          ? Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.accent,
              ),
            )
          : null,
    );
  }
}

/// A row of beads joined by a fine line.
class ChainBeadRow extends StatelessWidget {
  const ChainBeadRow({
    super.key,
    required this.palette,
    required this.history,
    required this.days,
    this.size = 23,
    this.showDay = false,
    this.onDayTap,
  });

  final LiturgicalPalette palette;
  final PrayerChainHistory history;
  final List<DateTime> days;
  final double size;
  final bool showDay;
  final void Function(DateTime day)? onDayTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: size / 2,
            right: size / 2,
            top: size / 2,
            child: Container(
              height: 1.2,
              color: palette.accent.withValues(alpha: 0.5),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              for (final DateTime d in days)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onDayTap == null ? null : () => onDayTap!(d),
                  child: ChainBead(
                    palette: palette,
                    kind: history.kindOf(d),
                    isToday: d == history.today,
                    size: size,
                    day: showDay ? d.day : null,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Legend: prayed, mercy day, today.
class ChainLegend extends StatelessWidget {
  const ChainLegend({
    super.key,
    required this.palette,
    required this.labels,
    this.trailing,
  });

  final LiturgicalPalette palette;
  final List<String> labels;
  final Widget? trailing;

  Widget _dot(int type) {
    final LiturgicalPalette p = palette;
    return Container(
      width: 9,
      height: 9,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: type == 0 ? p.accent : Colors.transparent,
        border: type == 0
            ? null
            : Border.all(color: p.accent, width: type == 2 ? 1.5 : 1),
      ),
      child: type == 1
          ? Container(
              width: 3,
              height: 3,
              decoration: BoxDecoration(
                color: p.accent,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle style = LookText.style(11.5, color: palette.muted);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final TextScaler scaler = MediaQuery.textScalerOf(context);
        double measure(String text) {
          final TextPainter painter = TextPainter(
            text: TextSpan(
              text: text,
              style: DefaultTextStyle.of(context).style.merge(style),
            ),
            textDirection: Directionality.of(context),
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final double width = painter.width;
          painter.dispose();
          return width;
        }

        double needed = 0;
        for (int i = 0; i < labels.length; i++) {
          needed += 14 + measure(labels[i]) + (i > 0 ? 14 : 0);
        }
        final Widget? trail = trailing;
        if (trail is Text) needed += 8 + measure(trail.data ?? '');
        if (needed <= c.maxWidth) {
          return Row(
            children: <Widget>[
              for (int i = 0; i < labels.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 14),
                _dot(i),
                const SizedBox(width: 5),
                Text(labels[i], style: style),
              ],
              if (trail != null) ...<Widget>[const Spacer(), trail],
            ],
          );
        }
        return Wrap(
          spacing: 14,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            for (int i = 0; i < labels.length; i++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _dot(i),
                  const SizedBox(width: 5),
                  Flexible(child: Text(labels[i], style: style)),
                ],
              ),
            ?trail,
          ],
        );
      },
    );
  }
}

/// The small star in rings on the prayer of the day card.
class LookStarArt extends CustomPainter {
  LookStarArt(this.palette);
  final LiturgicalPalette palette;

  Path _star(Offset c, double outer, double inner, int points) {
    final Path path = Path();
    for (int i = 0; i < points * 2; i++) {
      final double a = -math.pi / 2 + i * math.pi / points;
      final double r = i.isEven ? outer : inner;
      final Offset q = c + Offset(math.cos(a) * r, math.sin(a) * r);
      if (i == 0) {
        path.moveTo(q.dx, q.dy);
      } else {
        path.lineTo(q.dx, q.dy);
      }
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final Color ringColour = palette.dark
        ? palette.accent.withValues(alpha: 0.45)
        : Color.lerp(
            palette.accent,
            Colors.white,
            0.35,
          )!.withValues(alpha: 0.6);
    final Paint ring = Paint()
      ..color = ringColour
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(c, size.width * 0.48, ring);
    canvas.drawCircle(c, size.width * 0.38, ring);
    canvas.drawCircle(
      c,
      size.width * 0.29,
      Paint()
        ..color = palette.dark
            ? palette.card
            : Colors.white.withValues(alpha: 0.8),
    );
    canvas.drawPath(
      _star(c, size.width * 0.35, size.width * 0.11, 8),
      Paint()
        ..color = palette.dark
            ? palette.accent.withValues(alpha: 0.85)
            : Color.lerp(palette.accent, Colors.white, 0.18)!,
    );
    canvas.drawPath(
      _star(c, size.width * 0.22, size.width * 0.07, 4),
      Paint()..color = palette.dark ? palette.soft : const Color(0xFFFFF9E8),
    );
  }

  @override
  bool shouldRepaint(covariant LookStarArt oldDelegate) =>
      oldDelegate.palette != palette;
}
