import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../data/candle_links.dart';
import '../data/store_links.dart';

typedef CandleShare = Future<void> Function(String text, Rect? origin);

class _LitCandle extends StatelessWidget {
  const _LitCandle({this.size = 100});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'A lit candle',
    image: true,
    child: SizedBox(
      width: size * 0.8,
      height: size,
      child: CustomPaint(painter: _CandlePainter()),
    ),
  );
}

class _CandlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 80, size.height / 100);
    const Rect glow = Rect.fromLTWH(8, 0, 64, 64);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[Color(0x66F3C76B), Color(0x00F3C76B)],
        ).createShader(glow),
    );
    final Path flame = Path()
      ..moveTo(40, 8)
      ..cubicTo(44, 21, 52, 25, 51, 34)
      ..cubicTo(50, 46, 30, 46, 29, 34)
      ..cubicTo(28, 26, 37, 20, 40, 8)
      ..close();
    canvas.drawPath(flame, Paint()..color = const Color(0xFFE6A83C));
    canvas.drawOval(
      const Rect.fromLTWH(35, 27, 10, 15),
      Paint()..color = const Color(0xFFFFE9A8),
    );
    canvas.drawLine(
      const Offset(40, 41),
      const Offset(40, 49),
      Paint()
        ..color = const Color(0xFF5C4A35)
        ..strokeWidth = 2,
    );
    final RRect body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(28, 48, 24, 45),
      const Radius.circular(3),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFF2E6CB));
    canvas.drawRRect(
      body,
      Paint()
        ..color = const Color(0xFFB99D72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(21, 93, 38, 5),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFFA88755),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

PreferredSizeWidget _bar(String title) => AppBar(
  backgroundColor: AppColors.paper,
  foregroundColor: AppColors.ink,
  elevation: 0,
  title: Text(title, style: AppTextStyles.heading),
);

class SendCandleScreen extends StatefulWidget {
  const SendCandleScreen({super.key, this.share});

  final CandleShare? share;

  static Route<void> route() => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/send-candle'),
    builder: (_) => const SendCandleScreen(),
  );

  @override
  State<SendCandleScreen> createState() => _SendCandleScreenState();
}

class _SendCandleScreenState extends State<SendCandleScreen> {
  final TextEditingController _name = TextEditingController();
  CandlePrayer _selected = CandleLinks.prayers[3];
  bool _sharing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _send(BuildContext buttonContext) async {
    if (_sharing) return;
    final String? name = CandleLinks.normaliseName(_name.text);
    if (name == null) return;
    FocusScope.of(context).unfocus();
    final RenderObject? box = buttonContext.findRenderObject();
    final Rect? origin = box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    final String text =
        'I am sending you a candle and a short prayer.\n'
        '${CandleLinks.build(_selected, name)}';
    setState(() => _sharing = true);
    try {
      StoreLinks.recordShareTap('send_candle');
      if (widget.share != null) {
        await widget.share!(text, origin);
      } else {
        await SharePlus.instance.share(
          ShareParams(text: text, sharePositionOrigin: origin),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('The candle could not be shared. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool valid = CandleLinks.normaliseName(_name.text) != null;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: _bar('Send a Candle'),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Center(child: _LitCandle(size: 88)),
                  const SizedBox(height: 16),
                  Text('Choose a prayer', style: AppTextStyles.heading),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final CandlePrayer p in CandleLinks.prayers)
                        ChoiceChip(
                          key: Key('send-candle-prayer-${p.id}'),
                          label: Text(p.label),
                          selected: _selected.id == p.id,
                          onSelected: (_) => setState(() => _selected = p),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _selected.text,
                    key: const Key('send-candle-preview'),
                    style: AppTextStyles.prayerBody,
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    key: const Key('send-candle-name'),
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    autocorrect: false,
                    enableSuggestions: false,
                    inputFormatters: <TextInputFormatter>[
                      LengthLimitingTextInputFormatter(
                        CandleLinks.maxNameLength,
                        maxLengthEnforcement: MaxLengthEnforcement.enforced,
                      ),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Your first name (optional)',
                      border: const OutlineInputBorder(),
                      errorMaxLines: 3,
                      errorText: valid
                          ? null
                          : 'Use a single first name of up to 20 letters.',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Anyone with the link can see your first name if you add it.',
                    style: AppTextStyles.secondary,
                  ),
                  const SizedBox(height: 24),
                  Builder(
                    builder: (BuildContext buttonContext) => FilledButton.icon(
                      key: const Key('send-candle-share'),
                      onPressed: valid && !_sharing
                          ? () => _send(buttonContext)
                          : null,
                      icon: const Icon(Icons.ios_share),
                      label: const Text('Share candle'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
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

class ReceivedCandleScreen extends StatelessWidget {
  const ReceivedCandleScreen({super.key, this.gift});

  final CandleGift? gift;

  static Route<void> route(String? code) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/candle'),
    builder: (_) => ReceivedCandleScreen(
      gift: code == null
          ? null
          : CandleLinks.decode(Uri.parse('/candle/?c=$code')),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final CandleGift? g = gift;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: _bar('A candle for you'),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Center(child: _LitCandle(size: 150)),
                  const SizedBox(height: 28),
                  Text(
                    g?.heading ?? 'This candle link could not be read',
                    key: const Key('received-candle-heading'),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.title,
                  ),
                  const SizedBox(height: 24),
                  if (g != null) ...<Widget>[
                    Text(
                      g.prayer.label,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.heading,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      g.prayer.text,
                      key: const Key('received-candle-prayer'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.prayerBody,
                    ),
                  ] else
                    Text(
                      'You can still send someone a candle of your own.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body,
                    ),
                  const SizedBox(height: 36),
                  OutlinedButton(
                    key: const Key('received-candle-send'),
                    onPressed: () =>
                        Navigator.of(context).push(SendCandleScreen.route()),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('Send a Candle'),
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
