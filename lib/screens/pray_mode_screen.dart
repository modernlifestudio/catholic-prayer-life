import '../data/prayer_year.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/text_scale_controller.dart';
import '../models/prayer.dart';
import '../widgets/candle_flame.dart';
import 'candle_screen.dart';
import '../data/review_prompt.dart';
import '../data/upgrade_prompt.dart';
import '../data/speech_service.dart';
import '../data/prayer_l10n.dart';
import '../widgets/light_candle_sheet.dart';
import '../core/app_refresh.dart';
import '../data/app_storage.dart';
import '../data/screen_brightness.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/praying_for_line.dart';

class PrayModeScreen extends StatefulWidget {
  const PrayModeScreen({super.key, required this.prayer});

  final Prayer prayer;

  static const Duration _fade = Duration(milliseconds: 250);

  static Route<void> route(Prayer prayer) {
    return PageRouteBuilder<void>(
      transitionDuration: _fade,
      reverseTransitionDuration: _fade,
      pageBuilder: (_, _, _) => PrayModeScreen(prayer: prayer),
      transitionsBuilder: (_, Animation<double> animation, _, Widget child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }

  @override
  State<PrayModeScreen> createState() => _PrayModeScreenState();
}

class _PrayModeScreenState extends State<PrayModeScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const Duration _flicker = Duration(milliseconds: 2800);
  static const double _glowRest = 0.18;
  static const double _awakeOffOpacity = 0.4;

  AnimationController? _flame;
  Timer? _tick;
  Duration _elapsed = Duration.zero;
  bool _awake = true;

  /// Sanctuary: dark candlelit palette, one step larger text, ~40% brightness.
  bool _sanctuary = false;
  double? _savedBrightness;
  static const double sanctuaryBrightness = 0.4;
  late final int _ribbonSlot = PrayingForLine.nextSlot();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (AppStorage.sanctuaryOn) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _setSanctuary(true, tip: false),
      );
    }
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    WakelockPlus.enable();
    _tick = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => _elapsed += const Duration(seconds: 1)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) return;
    _flame ??= AnimationController(vsync: this, duration: _flicker)..repeat();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_sanctuary) return;
    if (state == AppLifecycleState.resumed) {
      _dim();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _restoreBrightness();
    }
  }

  Future<void> _dim() async {
    _savedBrightness ??= await ScreenBrightness.get();
    await ScreenBrightness.set(sanctuaryBrightness);
  }

  Future<void> _restoreBrightness() async {
    final double? previous = _savedBrightness;
    _savedBrightness = null;
    if (previous != null) await ScreenBrightness.set(previous);
  }

  Future<void> _setSanctuary(bool on, {bool tip = true}) async {
    if (!mounted) return;
    setState(() {
      _sanctuary = on;
      AppColors.sanctuary = on;
      AppColors.dark = on || _baseDark;
    });
    AppStorage.setSanctuaryOn(on);
    if (on) {
      await _dim();
      if (tip && !AppStorage.sanctuaryTipSeen && mounted) {
        AppStorage.setSanctuaryTipSeen();
        showAppSnackBar(context, AppStrings.sanctuaryTip);
      }
    } else {
      await _restoreBrightness();
    }
  }

  late final bool _baseDark = AppColors.dark;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_sanctuary) {
      AppColors.sanctuary = false;
      final double? previous = _savedBrightness;
      if (previous != null) ScreenBrightness.set(previous);
      WidgetsBinding.instance.addPostFrameCallback((_) => AppRefresh.bump());
    }
    _tick?.cancel();
    _flame?.dispose();
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _toggleAwake() {
    setState(() => _awake = !_awake);
    if (_awake) {
      WakelockPlus.enable();
    } else {
      WakelockPlus.disable();
    }
  }

  Future<void> _lightForSomeone() async {
    final String? name = await LightCandleSheet.show(context);
    if (name == null || !mounted) return;
    Navigator.of(context).push(CandleScreen.route(name));
  }

  void _exit() {
    _tick?.cancel();
    _tick = null;
    Navigator.of(context).pop();
  }

  Future<void> _amen() async {
    _tick?.cancel();
    _tick = null;
    // Counts towards the native review prompt, which is only ever shown on
    // the return to the home screen, never here.
    PrayerYear.record(
      YearActivity.prayer,
      DateTime.now(),
      prayerId: PrayerYear.prayerId(widget.prayer),
    );
    recordCompletion(
      DateTime.now(),
      speaking: SpeechService.instance.isSpeaking,
    );
    UpgradePrompt.recordPrayerRead(DateTime.now());
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  String get _timer {
    final int m = _elapsed.inMinutes;
    final int s = _elapsed.inSeconds % 60;
    final String mm = m.toString().padLeft(2, '0');
    final String ss = s.toString().padLeft(2, '0');
    return '${AppStrings.timerPrefix}$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragEnd: (DragEndDetails d) {
          if ((d.primaryVelocity ?? 0) > 0) _exit();
        },
        child: Stack(
          children: <Widget>[
            const WarmWash(),
            FlameMark(controller: _flame, glowRest: _glowRest),
            _content(),
            _sanctuaryButton(),
            _actions(),
          ],
        ),
      ),
    );
  }

  Widget _content() {
    final TextScaleController scale = TextScaleScope.of(context);
    return Positioned(
      top: AppSpacing.prayBlockTop,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.prayBlockPaddingH,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.prayBlockMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                for (final String line in PrayerL10n.shown(
                  widget.prayer,
                ).paragraphs)
                  Text(
                    line,
                    style: _sanctuary
                        ? scale.scaledUp(AppTextStyles.prayLine)
                        : scale.scaled(AppTextStyles.prayLine),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: AppSpacing.gap16),
                Text(
                  widget.prayer.attribution,
                  style: scale.scaled(AppTextStyles.attribution),
                  textAlign: TextAlign.center,
                ),
                PrayingForLine(slot: _ribbonSlot, center: true),
                const SizedBox(height: AppSpacing.gap24),
                Text(
                  _timer,
                  style: AppTextStyles.prayTimer,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sanctuaryButton() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + AppSpacing.gap8,
      right: AppSpacing.pagePadding,
      child: Semantics(
        button: true,
        toggled: _sanctuary,
        label: _sanctuary
            ? AppStrings.sanctuaryOnLabel
            : AppStrings.sanctuaryOffLabel,
        child: GestureDetector(
          key: const Key('sanctuary'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _setSanctuary(!_sanctuary),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppSpacing.hitTarget,
              minHeight: AppSpacing.hitTarget,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  _sanctuary
                      ? Icons.local_fire_department
                      : Icons.local_fire_department_outlined,
                  size: 20,
                  color: AppColors.gilt,
                ),
                const SizedBox(width: AppSpacing.gap6),
                Text(
                  AppStrings.sanctuary,
                  style: AppTextStyles.prayAction.copyWith(
                    color: _sanctuary ? AppColors.gilt : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _actions() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: AppSpacing.prayActionsBottom,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: <Widget>[
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: _tappable(
                  onTap: _toggleAwake,
                  child: Opacity(
                    opacity: _awake ? 1 : _awakeOffOpacity,
                    child: Text(
                      _awake ? AppStrings.actAwake : AppStrings.actMaySleep,
                      style: AppTextStyles.prayAction,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
            _tappable(
              onTap: _amen,
              child: Text(AppStrings.actAmen, style: AppTextStyles.prayAmen),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: _tappable(
                  onTap: _lightForSomeone,
                  child: Text(
                    AppStrings.actLight,
                    style: AppTextStyles.prayAction,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tappable({required Widget child, required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppSpacing.hitTarget,
          minHeight: AppSpacing.hitTarget,
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: child),
      ),
    );
  }
}
