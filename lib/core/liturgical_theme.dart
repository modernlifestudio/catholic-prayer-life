import 'package:flutter/material.dart';

import '../data/liturgical_calendar.dart';
import 'day_math.dart';
import 'app_colors.dart';

/// 1.7.1: the Liturgical look. The colours of Today and the prayer chain
/// follow the Church's liturgical season, worked out from the app's
/// liturgical calendar. Gaudete and Laetare Sunday are rose; Pentecost is red.
enum LiturgicalLook {
  advent('advent'),
  christmas('christmas'),
  lent('lent'),
  easter('easter'),
  ordinary('ordinary_time'),
  pentecost('pentecost'),
  rose('rose');

  const LiturgicalLook(this.key);
  final String key;
}

@immutable
class LiturgicalPalette {
  const LiturgicalPalette({
    required this.look,
    required this.dark,
    required this.background,
    required this.card,
    required this.soft,
    required this.ink,
    required this.muted,
    required this.line,
    required this.accent,
    required this.onAccent,
    required this.heroStart,
    required this.heroEnd,
    required this.heroLine,
    required this.beadLight,
    required this.beadDark,
    required this.idleLine,
  });

  final LiturgicalLook look;
  final bool dark;
  final Color background;
  final Color card;
  final Color soft;
  final Color ink;
  final Color muted;
  final Color line;

  /// Buttons, links, filled beads and the highlighted day.
  final Color accent;
  final Color onAccent;
  final Color heroStart;
  final Color heroEnd;
  final Color heroLine;

  /// The bead gradient, from the lit side to the shaded side.
  final Color beadLight;
  final Color beadDark;

  /// Outline of an unprayed bead.
  final Color idleLine;

  Color get beadMid => accent;

  /// Quiet destructive actions, such as ending a journey.
  Color get destructive =>
      dark ? const Color(0xFFE39A92) : const Color(0xFF9A4E47);
}

class LiturgicalTheme {
  const LiturgicalTheme._();

  /// The look for [date].
  static LiturgicalLook lookFor(DateTime date) {
    switch (LiturgicalCalendar.seasonFor(date)) {
      case LiturgicalSeason.gaudete:
        return LiturgicalLook.rose;
      case LiturgicalSeason.advent:
        return LiturgicalLook.advent;
      case LiturgicalSeason.lent:
        // The fourth Sunday of Lent is three weeks before Easter Sunday.
        final DateTime laetare = DayMath.addDays(
          LiturgicalCalendar.easterFor(date.year),
          -21,
        );
        return DayMath.sameDay(date, laetare)
            ? LiturgicalLook.rose
            : LiturgicalLook.lent;
      case LiturgicalSeason.christmas:
        return LiturgicalLook.christmas;
      case LiturgicalSeason.easter:
        return LiturgicalLook.easter;
      case LiturgicalSeason.pentecost:
        return LiturgicalLook.pentecost;
      case LiturgicalSeason.ordinaryTime:
        return LiturgicalLook.ordinary;
    }
  }

  static LiturgicalPalette paletteFor(DateTime date, {bool? dark}) =>
      palette(lookFor(date), dark: dark ?? AppColors.dark);

  static LiturgicalPalette palette(LiturgicalLook look, {required bool dark}) {
    final _Tones t = dark ? _dark[look]! : _light[look]!;
    if (dark) {
      return LiturgicalPalette(
        look: look,
        dark: true,
        background: const Color(0xFF1C1A17),
        card: const Color(0xFF26231E),
        soft: t.soft,
        ink: const Color(0xFFF4F0E6),
        muted: const Color(0xFFC8BBA6),
        line: t.line,
        accent: t.accent,
        onAccent: const Color(0xFF1C1A17),
        heroStart: const Color(0xFF26231E),
        heroEnd: t.soft,
        heroLine: t.line,
        beadLight: t.beadLight,
        beadDark: t.accent,
        idleLine: const Color(0xFF948A7A),
      );
    }
    return LiturgicalPalette(
      look: look,
      dark: false,
      background: const Color(0xFFFFFDF7),
      card: const Color(0xFFFFFFFF),
      soft: t.soft,
      ink: const Color(0xFF302A1C),
      muted: const Color(0xFF5F5643),
      line: t.line,
      accent: t.accent,
      onAccent: const Color(0xFFFFFFFF),
      heroStart: const Color(0xFFFFFFFF),
      heroEnd: t.heroEnd,
      heroLine: t.heroLine,
      beadLight: t.beadLight,
      beadDark: t.beadDark,
      idleLine: const Color(0xFF8A8373),
    );
  }

  static const Map<LiturgicalLook, _Tones> _light = <LiturgicalLook, _Tones>{
    // Christmas and Easter: gold, as in the chosen mock-up.
    LiturgicalLook.christmas: _Tones(
      accent: Color(0xFF7A5A12),
      soft: Color(0xFFF6EBCB),
      line: Color(0xFFEADDB9),
      heroEnd: Color(0xFFF5E6BD),
      heroLine: Color(0xFFE0C98F),
      beadLight: Color(0xFF7A5A12),
      beadDark: Color(0xFF6E5010),
    ),
    LiturgicalLook.easter: _Tones(
      accent: Color(0xFF7A5A12),
      soft: Color(0xFFF6EBCB),
      line: Color(0xFFEADDB9),
      heroEnd: Color(0xFFF5E6BD),
      heroLine: Color(0xFFE0C98F),
      beadLight: Color(0xFF7A5A12),
      beadDark: Color(0xFF6E5010),
    ),
    // Advent and Lent: violet.
    LiturgicalLook.advent: _Tones(
      accent: Color(0xFF6B5E85),
      soft: Color(0xFFECE7F3),
      line: Color(0xFFDDD6E8),
      heroEnd: Color(0xFFE6E0F0),
      heroLine: Color(0xFFCFC5E0),
      beadLight: Color(0xFF6B5E85),
      beadDark: Color(0xFF564A6E),
    ),
    LiturgicalLook.lent: _Tones(
      accent: Color(0xFF6B5E85),
      soft: Color(0xFFECE7F3),
      line: Color(0xFFDDD6E8),
      heroEnd: Color(0xFFE6E0F0),
      heroLine: Color(0xFFCFC5E0),
      beadLight: Color(0xFF6B5E85),
      beadDark: Color(0xFF564A6E),
    ),
    // Ordinary Time: green.
    LiturgicalLook.ordinary: _Tones(
      accent: Color(0xFF4F6B52),
      soft: Color(0xFFE6EFE5),
      line: Color(0xFFD6E2D4),
      heroEnd: Color(0xFFDFEADC),
      heroLine: Color(0xFFC3D6C0),
      beadLight: Color(0xFF4F6B52),
      beadDark: Color(0xFF3F5742),
    ),
    // Pentecost and red feast days: red.
    LiturgicalLook.pentecost: _Tones(
      accent: Color(0xFF9A4E47),
      soft: Color(0xFFF8ECE9),
      line: Color(0xFFECD8D4),
      heroEnd: Color(0xFFF4E1DD),
      heroLine: Color(0xFFE3C4BE),
      beadLight: Color(0xFF9A4E47),
      beadDark: Color(0xFF7E3D37),
    ),
    // Gaudete and Laetare: rose.
    LiturgicalLook.rose: _Tones(
      accent: Color(0xFF8E5262),
      soft: Color(0xFFF9EEF0),
      line: Color(0xFFEEDCDF),
      heroEnd: Color(0xFFF5E3E6),
      heroLine: Color(0xFFE5C6CC),
      beadLight: Color(0xFF8E5262),
      beadDark: Color(0xFF74404F),
    ),
  };

  static const Map<LiturgicalLook, _Tones> _dark = <LiturgicalLook, _Tones>{
    LiturgicalLook.christmas: _Tones(
      accent: Color(0xFFE0C36A),
      soft: Color(0xFF3A3220),
      line: Color(0xFF4A4030),
      heroEnd: Color(0xFF3A3220),
      heroLine: Color(0xFF5A4C2E),
      beadLight: Color(0xFFF0DA96),
      beadDark: Color(0xFFE0C36A),
    ),
    LiturgicalLook.easter: _Tones(
      accent: Color(0xFFE0C36A),
      soft: Color(0xFF3A3220),
      line: Color(0xFF4A4030),
      heroEnd: Color(0xFF3A3220),
      heroLine: Color(0xFF5A4C2E),
      beadLight: Color(0xFFF0DA96),
      beadDark: Color(0xFFE0C36A),
    ),
    LiturgicalLook.advent: _Tones(
      accent: Color(0xFFB9A9DC),
      soft: Color(0xFF312C3B),
      line: Color(0xFF443D52),
      heroEnd: Color(0xFF312C3B),
      heroLine: Color(0xFF4E4560),
      beadLight: Color(0xFFD0C4EA),
      beadDark: Color(0xFFB9A9DC),
    ),
    LiturgicalLook.lent: _Tones(
      accent: Color(0xFFB9A9DC),
      soft: Color(0xFF312C3B),
      line: Color(0xFF443D52),
      heroEnd: Color(0xFF312C3B),
      heroLine: Color(0xFF4E4560),
      beadLight: Color(0xFFD0C4EA),
      beadDark: Color(0xFFB9A9DC),
    ),
    LiturgicalLook.ordinary: _Tones(
      accent: Color(0xFF9DBF9F),
      soft: Color(0xFF28332A),
      line: Color(0xFF3A4A3C),
      heroEnd: Color(0xFF28332A),
      heroLine: Color(0xFF445845),
      beadLight: Color(0xFFB9D6BA),
      beadDark: Color(0xFF9DBF9F),
    ),
    LiturgicalLook.pentecost: _Tones(
      accent: Color(0xFFE39A92),
      soft: Color(0xFF3A2826),
      line: Color(0xFF523734),
      heroEnd: Color(0xFF3A2826),
      heroLine: Color(0xFF60403C),
      beadLight: Color(0xFFF0B6B0),
      beadDark: Color(0xFFE39A92),
    ),
    LiturgicalLook.rose: _Tones(
      accent: Color(0xFFE3A6B4),
      soft: Color(0xFF3A2A2F),
      line: Color(0xFF523A41),
      heroEnd: Color(0xFF3A2A2F),
      heroLine: Color(0xFF60444C),
      beadLight: Color(0xFFF0C2CC),
      beadDark: Color(0xFFE3A6B4),
    ),
  };
}

class _Tones {
  const _Tones({
    required this.accent,
    required this.soft,
    required this.line,
    required this.heroEnd,
    required this.heroLine,
    required this.beadLight,
    required this.beadDark,
  });
  final Color accent;
  final Color soft;
  final Color line;
  final Color heroEnd;
  final Color heroLine;
  final Color beadLight;
  final Color beadDark;
}
