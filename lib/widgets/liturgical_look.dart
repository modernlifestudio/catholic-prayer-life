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
    final bool disabled = onPressed == null;
    final Color fg = disabled
        ? palette.muted
        : quiet
        ? palette.accent
        : palette.onAccent;
    final BorderRadius r = BorderRadius.circular(height / 2);
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: disabled
            ? (quiet ? Colors.transparent : palette.soft)
            : quiet
            ? Colors.transparent
            : palette.accent,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: quiet
              ? BorderSide(
                  color: disabled
                      ? palette.line
                      : palette.accent.withValues(alpha: 0.7),
                )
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

/// The home type scale, shared by screens that use the Liturgical look.
class LookStyles {
  const LookStyles(this.p);
  final LiturgicalPalette p;

  TextStyle get title => LookText.style(
    25,
    color: p.ink,
    serifFace: true,
    weight: 500,
    height: 1.25,
  );
  TextStyle get heading => LookText.style(
    17,
    color: p.ink,
    serifFace: true,
    weight: 500,
    height: 1.3,
  );
  TextStyle get rowTitle => heading;
  TextStyle get body => LookText.style(14, color: p.ink, height: 1.5);
  TextStyle get prayerBody => LookText.style(15, color: p.ink, height: 1.5);
  TextStyle get secondary => LookText.style(13, color: p.muted, height: 1.4);
  TextStyle get meta => LookText.style(12, color: p.muted, height: 1.4);
  TextStyle get label => LookText.style(13, color: p.ink, weight: 500);
  TextStyle get labelStrong => LookText.style(13, color: p.accent, weight: 600);
}

class _LookScopeData extends InheritedWidget {
  const _LookScopeData({required this.palette, required super.child});
  final LiturgicalPalette palette;

  @override
  bool updateShouldNotify(_LookScopeData oldWidget) =>
      oldWidget.palette.look != palette.look ||
      oldWidget.palette.dark != palette.dark;
}

/// Applies the Liturgical look to the shared cards, buttons and switches
/// inside a screen.
class LookScope extends StatelessWidget {
  const LookScope({super.key, required this.palette, required this.child});

  final LiturgicalPalette palette;
  final Widget child;

  static LiturgicalPalette? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LookScopeData>()?.palette;

  @override
  Widget build(BuildContext context) {
    final LiturgicalPalette p = palette;
    final LookStyles s = LookStyles(p);
    final ThemeData base = Theme.of(context);
    final ColorScheme scheme = base.colorScheme.copyWith(
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: p.accent,
      onSecondary: p.onAccent,
      error: p.destructive,
      surface: p.card,
      onSurface: p.ink,
    );
    return _LookScopeData(
      palette: p,
      child: Theme(
        data: base.copyWith(
          colorScheme: scheme,
          dividerColor: p.line,
          dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
          textTheme: base.textTheme.copyWith(
            bodyLarge: s.prayerBody,
            bodyMedium: s.body,
            bodySmall: s.secondary,
            titleMedium: s.heading,
            labelLarge: s.label,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: p.accent,
              textStyle: LookText.style(13, color: p.accent, weight: 600),
            ),
          ),
          inputDecorationTheme: base.inputDecorationTheme.copyWith(
            hintStyle: s.body.copyWith(color: p.muted),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: p.line),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: p.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: p.accent, width: 1.5),
            ),
          ),
        ),
        child: DefaultTextStyle.merge(style: s.body, child: child),
      ),
    );
  }
}

/// A grouped card of settings-style rows, separated by fine dividers.
class LookGroup extends StatelessWidget {
  const LookGroup({super.key, required this.palette, required this.children});

  final LiturgicalPalette palette;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LookCard(
    palette: palette,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < children.length; i++) ...<Widget>[
          if (i > 0) Divider(height: 1, thickness: 1, color: palette.line),
          children[i],
        ],
      ],
    ),
  );
}

class LookRow extends StatelessWidget {
  const LookRow({
    super.key,
    required this.palette,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.external = false,
  });

  final LiturgicalPalette palette;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool external;

  @override
  Widget build(BuildContext context) {
    final LookStyles s = LookStyles(palette);
    return Semantics(
      button: onTap != null,
      link: external ? true : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: s.body.copyWith(height: 1.3)),
                      if (subtitle != null) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: s.secondary),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                trailing ??
                    Icon(
                      external ? Icons.open_in_new : Icons.chevron_right,
                      size: external ? 16 : 20,
                      color: palette.muted,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LookExpandRow extends StatefulWidget {
  const LookExpandRow({
    super.key,
    required this.palette,
    required this.title,
    required this.children,
  });

  final LiturgicalPalette palette;
  final String title;
  final List<Widget> children;

  @override
  State<LookExpandRow> createState() => _LookExpandRowState();
}

class _LookExpandRowState extends State<LookExpandRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    childrenPadding: EdgeInsets.zero,
    shape: const Border(),
    collapsedShape: const Border(),
    expandedCrossAxisAlignment: CrossAxisAlignment.start,
    onExpansionChanged: (bool open) => setState(() => _open = open),
    trailing: AnimatedRotation(
      turns: _open ? .25 : 0,
      duration: const Duration(milliseconds: 150),
      child: Icon(Icons.chevron_right, size: 20, color: widget.palette.muted),
    ),
    title: Text(
      widget.title,
      style: LookStyles(widget.palette).body.copyWith(height: 1.3),
    ),
    children: widget.children,
  );
}
