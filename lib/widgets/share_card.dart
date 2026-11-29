import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../data/liturgical_calendar.dart';

/// Colours for one card background. Explicit values, never the device theme,
/// so a card looks the same on every phone. Season colours are darkened from
/// AppColors so light text keeps at least 4.5:1 contrast.
@immutable
class ShareCardStyle {
  const ShareCardStyle({
    required this.top,
    required this.bottom,
    required this.ink,
    required this.soft,
    required this.accent,
    required this.hairline,
    required this.footer,
  });

  final Color top;
  final Color bottom;
  final Color ink;
  final Color soft;
  final Color accent;
  final Color hairline;
  final Color footer;

  static const ShareCardStyle paper = ShareCardStyle(
    top: Color(0xFFFDFCF9),
    bottom: Color(0xFFF7F4ED),
    ink: Color(0xFF2B2A28),
    soft: Color(0xFF3A3936),
    accent: Color(0xFF7E6516),
    hairline: Color(0xFFD9D2C3),
    footer: Color(0xFF5A5853),
  );

  static ShareCardStyle _dark(Color top, Color bottom) => ShareCardStyle(
        top: top,
        bottom: bottom,
        ink: const Color(0xFFFFFFFF),
        soft: const Color(0xFFF7F4ED),
        accent: const Color(0xFFF1DC9C),
        hairline: const Color(0x66F7F4ED),
        footer: const Color(0xFFE9E3D6),
      );

  static final ShareCardStyle advent = _dark(const Color(0xFF6A5C8C), const Color(0xFF51456E));
  static final ShareCardStyle lent = _dark(const Color(0xFF5B4F74), const Color(0xFF433A58));
  static final ShareCardStyle ordinary = _dark(const Color(0xFF52705A), const Color(0xFF3F5A47));
  static final ShareCardStyle pentecost = _dark(const Color(0xFF8A4B44), const Color(0xFF6B3631));

  /// The card follows the Church's season, as the Today screen does.
  static ShareCardStyle forSeason(LiturgicalSeason season) => switch (season) {
        LiturgicalSeason.advent || LiturgicalSeason.gaudete => advent,
        LiturgicalSeason.lent => lent,
        LiturgicalSeason.pentecost => pentecost,
        LiturgicalSeason.christmas || LiturgicalSeason.easter => paper,
        LiturgicalSeason.ordinaryTime => ordinary,
      };
}

/// How the prayer body fits the card: a size, the words drawn, and whether
/// the text was cut to an opening excerpt.
@immutable
class ShareCardFit {
  const ShareCardFit(this.fontSize, this.text, {required this.excerpt});
  final double fontSize;
  final String text;
  final bool excerpt;
}

/// A 4:5 image of one prayer with the app's name and App Store address.
/// Drawn straight onto a canvas (no widget tree) so it renders the same off
/// screen, in tests and on every device; no text scaling applies.
class ShareCard {
  ShareCard({
    required this.label,
    required this.title,
    required this.body,
    required this.moreLine,
    required this.style,
    this.mark,
  });

  /// Logical size; the PNG is [pixelRatio] times larger (1080 x 1350).
  static const Size size = Size(360, 450);
  static const double pixelRatio = 3;
  static const String brand = 'Catholic Prayer Life';
  static String get address => AppStrings.appStoreLink.replaceFirst('https://', '');

  static const double maxFont = 17;
  static const double minFont = 12.5;
  static const double excerptFont = 14;
  static const double _side = 36;
  static const double _bodyTop = 118;
  static const double _bodyBottom = 352;
  static const double _lineHeight = 1.42;

  final String label;
  final String title;
  final String body;
  final String moreLine;
  final ShareCardStyle style;
  final ui.Image? mark;

  static String _clean(String raw) =>
      raw.split(RegExp(r'\n\s*\n')).map((String p) => p.replaceAll(RegExp(r'\s+'), ' ').trim()).where((String p) => p.isNotEmpty).join('\n');

  static TextPainter _bodyPainter(String text, double fontSize, Color color) => TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: AppTextStyles.serifFamily,
            fontSize: fontSize,
            height: _lineHeight,
            color: color,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
      );

  static double get _bodyWidth => size.width - 2 * _side;

  /// Biggest size from [maxFont] down to [minFont] that fits whole; otherwise
  /// the opening words at [excerptFont] ending in an ellipsis (the card then
  /// adds "Full prayer in Catholic Prayer Life").
  static ShareCardFit fit(String body, {double? height}) {
    final String text = _clean(body);
    final double room = height ?? (_bodyBottom - _bodyTop);
    for (double s = maxFont; s >= minFont - 0.001; s -= 0.5) {
      final TextPainter p = _bodyPainter(text, s, const Color(0xFF000000))..layout(maxWidth: _bodyWidth);
      final bool fits = p.height <= room;
      p.dispose();
      if (fits) return ShareCardFit(s, text, excerpt: false);
    }
    final double excerptRoom = room - excerptFont * _lineHeight * 1.6;
    final List<String> words = text.split(' ');
    int lo = 1, hi = words.length;
    while (lo < hi) {
      final int mid = (lo + hi + 1) ~/ 2;
      final TextPainter p = _bodyPainter('${words.take(mid).join(' ')}…', excerptFont, const Color(0xFF000000))
        ..layout(maxWidth: _bodyWidth);
      final bool fits = p.height <= excerptRoom;
      p.dispose();
      if (fits) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    String cut = words.take(lo).join(' ');
    // End on a whole clause where one is close, never mid-word.
    final int stop = cut.lastIndexOf(RegExp(r'[,;:.]'));
    if (stop > cut.length * 0.7) cut = cut.substring(0, stop);
    return ShareCardFit(excerptFont, '${cut.trimRight()}…', excerpt: true);
  }

  void paint(Canvas canvas) {
    final Rect r = Offset.zero & size;
    canvas.drawRect(
      r,
      Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, <Color>[style.top, style.bottom]),
    );
    // A soft warm glow behind the title, like the app's candle wash.
    canvas.drawCircle(
      const Offset(180, 70),
      170,
      Paint()
        ..shader = ui.Gradient.radial(const Offset(180, 70), 170, <Color>[
          const Color(0x33FFF3D6),
          const Color(0x00FFF3D6),
        ]),
    );

    double y = 38;
    y += _centred(canvas, label, y, TextStyle(
      fontFamily: AppTextStyles.serifFamily,
      fontSize: 11,
      letterSpacing: 1.6,
      fontStyle: FontStyle.italic,
      color: style.accent,
    ));
    y += 9;
    canvas.drawLine(Offset(size.width / 2 - 14, y), Offset(size.width / 2 + 14, y), Paint()
      ..color = style.hairline
      ..strokeWidth = 0.8);
    y += 11;
    _centred(canvas, title, y, TextStyle(
      fontFamily: AppTextStyles.serifFamily,
      fontSize: title.length > 34 ? 17 : 20.5,
      fontWeight: FontWeight.w500,
      height: 1.15,
      color: style.ink,
    ), maxLines: 2);

    final ShareCardFit f = fit(body);
    final TextPainter p = _bodyPainter(f.text, f.fontSize, style.soft)..layout(maxWidth: _bodyWidth);
    final double room = _bodyBottom - _bodyTop;
    final double used = f.excerpt ? p.height + excerptFont * _lineHeight * 1.6 : p.height;
    double by = _bodyTop + (room - used).clamp(0, room) / 2;
    p.paint(canvas, Offset(_side, by));
    by += p.height;
    p.dispose();
    if (f.excerpt) {
      _centred(canvas, moreLine, by + 8, TextStyle(
        fontFamily: AppTextStyles.serifFamily,
        fontSize: 12.5,
        fontStyle: FontStyle.italic,
        color: style.accent,
      ));
    }

    // Footer: hairline, app mark, name and the App Store address.
    canvas.drawLine(const Offset(28, 378), Offset(size.width - 28, 378), Paint()
      ..color = style.hairline
      ..strokeWidth = 0.6);
    const double markSize = 30;
    final TextPainter name = _painter(brand, TextStyle(
      fontFamily: AppTextStyles.serifFamily, fontSize: 13, fontWeight: FontWeight.w600, color: style.ink));
    final TextPainter addr = _painter(address, TextStyle(
      fontFamily: AppTextStyles.serifFamily, fontSize: 9.5, color: style.footer));
    final double textW = name.width > addr.width ? name.width : addr.width;
    final double total = (mark == null ? 0 : markSize + 10) + textW;
    double x = (size.width - total) / 2;
    const double fy = 394;
    if (mark != null) {
      final RRect clip = RRect.fromRectAndRadius(Rect.fromLTWH(x, fy, markSize, markSize), const Radius.circular(7));
      canvas.save();
      canvas.clipRRect(clip);
      canvas.drawImageRect(
        mark!,
        Rect.fromLTWH(0, 0, mark!.width.toDouble(), mark!.height.toDouble()),
        clip.outerRect,
        Paint()..filterQuality = FilterQuality.medium,
      );
      canvas.restore();
      x += markSize + 10;
    }
    name.paint(canvas, Offset(x, fy + 1));
    addr.paint(canvas, Offset(x, fy + 1 + name.height));
    name.dispose();
    addr.dispose();
  }

  TextPainter _painter(String text, TextStyle style, {int? maxLines}) => TextPainter(
        text: TextSpan(text: text, style: style),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
        maxLines: maxLines,
        ellipsis: maxLines == null ? null : '…',
      )..layout(maxWidth: size.width - 2 * _side);

  double _centred(Canvas canvas, String text, double y, TextStyle style, {int? maxLines}) {
    final TextPainter p = _painter(text, style, maxLines: maxLines);
    p.paint(canvas, Offset((size.width - p.width) / 2, y));
    final double h = p.height;
    p.dispose();
    return h;
  }

  /// The card as PNG bytes (1080 x 1350).
  Future<Uint8List?> toPng() async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    canvas.scale(pixelRatio);
    paint(canvas);
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(
      (size.width * pixelRatio).round(),
      (size.height * pixelRatio).round(),
    );
    picture.dispose();
    final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data?.buffer.asUint8List();
  }

  static const String markAsset = 'assets/share/app_mark.png';
  static ui.Image? _mark;

  /// The app icon for the footer, decoded once. Null if it can't be read;
  /// the card is then drawn without it.
  static Future<ui.Image?> loadMark() async {
    if (_mark != null) return _mark;
    try {
      final ByteData data = await rootBundle.load(markAsset);
      final ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      _mark = (await codec.getNextFrame()).image;
    } catch (_) {
      _mark = null;
    }
    return _mark;
  }
}
