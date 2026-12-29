import '../data/prayer_year.dart';
import 'package:flutter/material.dart';
import '../data/unlock_moments.dart';
import '../widgets/complete_gate.dart';

import '../core/s12.dart';
import '../core/app_assets.dart';
import '../core/app_colors.dart';
import '../core/entitlement.dart';
import '../data/free_tier.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/primary_button.dart';
import '../core/app_strings.dart';
import '../core/unlock_copy.dart';
import '../data/prayer_l10n.dart';
import '../data/prayer_share.dart';
import '../data/review_prompt.dart';
import '../data/upgrade_prompt.dart';
import '../data/prayer_repository.dart';
import '../widgets/praying_for_line.dart';
import '../core/ui_copy.dart';
import '../core/app_text_styles.dart';
import '../core/saved_prayers_controller.dart';
import '../core/text_scale_controller.dart';
import '../models/need.dart';
import '../data/notification_service.dart';
import '../data/speech_service.dart';
import '../models/prayer.dart';
import '../widgets/about_card.dart';
import '../widgets/prayer_tools.dart';
import '../widgets/app_action_bar.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/back_button_row.dart';
import '../widgets/drop_cap_text.dart';
import '../widgets/empty_state_block.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/reminder_sheet.dart';
import '../widgets/save_heart_button.dart';
import '../widgets/season_ribbon.dart';
import '../widgets/soft_prompt_dialog.dart';
import '../data/content_l10n.dart';
import 'pray_mode_screen.dart';

class PrayerDetailScreen extends StatefulWidget {
  const PrayerDetailScreen({
    super.key,
    required this.need,
    this.initialIndex = 0,
    this.originLabel,
  });

  final Need need;
  final int initialIndex;

  final String? originLabel;

  @override
  State<PrayerDetailScreen> createState() => _PrayerDetailScreenState();
}

class _PrayerDetailScreenState extends State<PrayerDetailScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late final PageController _controller;
  late final AnimationController _fade;

  late int _index = _startIndex;

  int get _startIndex {
    if (widget.need.prayers.isEmpty) return 0;
    if (widget.initialIndex < 0 ||
        widget.initialIndex >= widget.need.prayers.length) {
      return 0;
    }
    return widget.initialIndex;
  }

  bool get _isEmpty => widget.need.prayers.isEmpty;

  final SpeechService _speech = SpeechService.instance;
  final NotificationService _notifications = NotificationService.instance;

  final GlobalKey _shareAnchor = GlobalKey();

  bool _speaking = false;

  int _spokenParagraph = -1;

  void _onSpokenOffsetChanged() {
    if (!mounted) return;
    final int offset = _speech.spokenOffset.value;
    final int paragraph = offset < 0
        ? -1
        : PrayerL10n.shown(_current).paragraphAt(offset);
    if (paragraph == _spokenParagraph) return;
    setState(() => _spokenParagraph = paragraph);
  }

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: _startIndex);
    _fade = AnimationController(
      vsync: this,
      duration: AppSpacing.pageFade,
      value: 1,
    );
    WidgetsBinding.instance.addObserver(this);
    Entitlement.instance.addListener(_onEntitlementChanged);
    _speech.speaking.addListener(_onSpeakingChanged);
    _speech.spokenOffset.addListener(_onSpokenOffsetChanged);
    _speech.init();
    WidgetsBinding.instance.addPostFrameCallback((_) => _countLockedIfNeeded());
  }

  void _onSpeakingChanged() {
    final bool speaking = _speech.isSpeaking;
    if (speaking == _speaking || !mounted) return;
    setState(() => _speaking = speaking);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _speech.stop();
  }

  Future<void> _toggleListen() async {
    if (_speaking) {
      await _speech.stop();
      return;
    }
    if (await _speech.speakPrayer(PrayerL10n.shown(_current))) return;

    if (mounted) showAppSnackBar(context, AppStrings.speechUnavailable);
  }

  void _onEntitlementChanged() {
    if (mounted) setState(() {});
  }

  bool _isLocked(Prayer prayer) =>
      !Entitlement.instance.isComplete && !FreeTier.isFree(prayer);

  bool get _currentLocked => !_isEmpty && _isLocked(_current);

  /// 1.2.1: "The other N prayers in “need” are in Prayer Life Complete"
  /// when opened from one of the book's needs (N counts only the locked
  /// prayers there); the general line for lists the app put together.
  String get _lockTitle {
    final Need? need = FreeTier.bookNeed(widget.need);
    if (need == null) return UnlockCopy.lockFallback;
    return UnlockCopy.lockTitle(
      needName: ContentL10n.needName(need.name)
          .replaceFirst(RegExp(r'^\d+\.\s+'), ''),
      locked: FreeTier.lockedCount(need),
    );
  }

  Future<void> _unlock() async {
    _speech.stop();
    await PaywallSheet.show(
      context,
      leadTitle: ContentL10n.needName(widget.need.name),
      leadBody: AppStrings.needPaywallBody(FreeTier.lockedCount(widget.need)),
      reason: UnlockReason.prayer,
    );
  }

  @override
  void dispose() {
    Entitlement.instance.removeListener(_onEntitlementChanged);
    _listeningToSaved?.removeListener(_onSavedChanged);
    _speech.speaking.removeListener(_onSpeakingChanged);
    _speech.spokenOffset.removeListener(_onSpokenOffsetChanged);
    _speech.stop();
    WidgetsBinding.instance.removeObserver(this);
    _fade.dispose();
    _controller.dispose();
    super.dispose();
  }

  List<Prayer> get _prayers => widget.need.prayers;

  Prayer get _current => _prayers[_index];

  bool get _isSaved => _savedStore.isSavedPrayer(_current);

  Future<void> _toggleSaved() async {
    if (!_isSaved &&
        !FreeTier.canAddFavourite(
          current: _savedStore.saved.length,
          complete: Entitlement.instance.isComplete,
        )) {
      await PaywallSheet.show(
        context,
        leadBody: AppStrings.moreFavouritesPrompt,
        reason: UnlockReason.favourites,
      );
      if (!mounted || !Entitlement.instance.isComplete) return;
    }
    final bool adding = !_isSaved;
    _savedStore.toggle(_current);
    if (adding && mounted) {
      await maybeOfferSavedMoment(
        context,
        UnlockReason.favourites,
        _savedStore.saved.length,
      );
    }
  }

  SavedPrayersController get _savedStore => SavedPrayersScope.of(context);

  SavedPrayersController? _listeningToSaved;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final SavedPrayersController store = _savedStore;
    if (identical(store, _listeningToSaved)) return;
    _listeningToSaved?.removeListener(_onSavedChanged);
    _listeningToSaved = store..addListener(_onSavedChanged);
  }

  void _onSavedChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _share() async {
    await PrayerShare.share(
      PrayerL10n.shown(_current),
      origin: _anchorRect(_shareAnchor),
    );
  }

  Rect? _anchorRect(GlobalKey key) {
    final RenderObject? object = key.currentContext?.findRenderObject();
    if (object is! RenderBox || !object.hasSize) return null;
    return object.localToGlobal(Offset.zero) & object.size;
  }

  Future<void> _remind() async {
    final ReminderChoice? choice = await ReminderSheet.show(context);
    if (choice == null || !mounted) return;

    final DateTime? when = choice == ReminderChoice.pick
        ? await _pickDateTime()
        : _fixedTime(choice);
    if (when == null || !mounted) return;

    if (!when.isAfter(DateTime.now())) {
      showAppSnackBar(context, AppStrings.reminderTimePassed);
      return;
    }

    final bool granted = await SoftPromptDialog.ensurePermission(context);
    if (!mounted) return;
    if (!granted) {
      if (!await _notifications.isPermanentlyBlocked() && mounted) {
        showAppSnackBar(context, AppStrings.reminderNeedsPermission);
      }
      return;
    }

    final bool set = await _notifications.scheduleOneOff(_current, when);
    if (!mounted) return;
    showAppSnackBar(
      context,
      set
          ? AppStrings.reminderSetFor(
              AppStrings.timeLabel(when.hour, when.minute),
            )
          : AppStrings.reminderFailed,
    );
  }

  DateTime _fixedTime(ReminderChoice choice) {
    final DateTime now = DateTime.now();
    switch (choice) {
      case ReminderChoice.inAnHour:
        return now.add(const Duration(hours: 1));
      case ReminderChoice.thisEvening:
        final DateTime evening = DateTime(
          now.year,
          now.month,
          now.day,
          _eveningHour,
        );
        return evening.isAfter(now)
            ? evening
            : DateTime(now.year, now.month, now.day + 1, _eveningHour);
      case ReminderChoice.tomorrowMorning:
        // Calendar day + 1 (adding 24 hours is a day off on a clock change).
        return DateTime(now.year, now.month, now.day + 1, _morningHour);
      case ReminderChoice.pick:
        return now;
    }
  }

  static const int _eveningHour = 19;
  static const int _morningHour = 8;

  Future<DateTime?> _pickDateTime() async {
    final DateTime now = DateTime.now();
    final DateTime? day = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: _pickHorizonDays)),
    );
    if (day == null || !mounted) return null;

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (time == null) return null;

    return DateTime(day.year, day.month, day.day, time.hour, time.minute);
  }

  static const int _pickHorizonDays = 365;

  void _onPageChanged(int i) {
    _speech.stop();
    setState(() => _index = i);
    _countLockedIfNeeded();
  }

  final Set<String> _lockedCounted = <String>{};

  void _countLockedIfNeeded() {
    if (_isEmpty) return;
    final Prayer prayer = _current;
    if (!_isLocked(prayer)) return;
    final String key = prayer.bookId ?? prayer.title;
    if (!_lockedCounted.add(key)) return;
    UpgradePrompt.recordLockedTap(DateTime.now());
  }

  void _openPrayMode() {
    _speech.stop();
    Navigator.of(context).push(PrayModeScreen.route(_current));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            const SeasonRibbon(),
            Column(
              children: <Widget>[
                _navRow(),
                Expanded(
                  child: _isEmpty
                      ? _emptyState()
                      : FadeTransition(
                          opacity: _fade,
                          child: PageView.builder(
                            controller: _controller,
                            itemCount: _prayers.length,
                            onPageChanged: _onPageChanged,
                            itemBuilder: (BuildContext context, int i) =>
                                _page(_prayers[i], i),
                          ),
                        ),
                ),
                if (!_isEmpty && !_currentLocked)
                  AppActionBar(<AppAction>[
                    AppAction(
                      glyph: AppAssets.speakerGlyph,
                      label: _speaking
                          ? AppStrings.actStop
                          : AppStrings.actListen,
                      emphasised: _speaking,
                      onTap: _toggleListen,
                    ),
                    AppAction(
                      glyph: AppAssets.exportGlyph,
                      label: AppStrings.actShare,
                      anchorKey: _shareAnchor,
                      onTap: _share,
                    ),
                    AppAction(
                      glyph: AppAssets.notificationGlyph,
                      label: AppStrings.actRemind,
                      onTap: _remind,
                    ),
                    AppAction(
                      glyph: AppAssets.candleGlyph,
                      label: AppStrings.actPray,
                      emphasised: true,
                      onTap: _openPrayMode,
                    ),
                  ]),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return EmptyStateBlock(
      line: AppStrings.emptyNeedLine,
      prompt: AppStrings.emptyNeedPrompt,
      linkLabel: AppStrings.emptyNeedLink,
      inlineLink: true,
      onLinkTap: () => Navigator.of(context).pop(),
    );
  }

  void _cycleTextSize() {
    final TextScaleController scale = TextScaleScope.of(context);
    scale.step = (scale.step + 1) % TextScaleController.stepCount;
  }

  Widget _navRow() {
    // A navigation bar: grows only a little with Dynamic Type, like iOS
    // (1.2.0 UX audit).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: SizedBox(
        height: AppSpacing.backRowHeight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(
              child: BackButtonRow(
                widget.originLabel ?? AppStrings.actionBack,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            if (!_isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    InkResponse(
                      onTap: _cycleTextSize,
                      radius: AppSpacing.hitTarget / 2,
                      child: SizedBox(
                        width: AppSpacing.hitTarget,
                        height: AppSpacing.hitTarget,
                        child: Center(
                          child: Text(
                            AppStrings.textSize,
                            style: AppTextStyles.textSizeControl,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gap8),
                    if (!_currentLocked)
                      SaveHeartButton(
                        isSaved: _isSaved,
                        onTap: _toggleSaved,
                        locked: !_isSaved &&
                            !FreeTier.canAddFavourite(
                              current: _savedStore.saved.length,
                              complete: Entitlement.instance.isComplete,
                            ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _counterRow(int index) {
    final bool hasSiblings = _prayers.length > 1;
    return Row(
      children: <Widget>[
        Expanded(
          child: EyebrowLabel(
            AppStrings.prayerCounter(
              ContentL10n.needName(widget.need.name),
              index + 1,
              _prayers.length,
            ),
          ),
        ),
        if (hasSiblings) ...<Widget>[
          _stepButton(
            glyph: AppStrings.backGlyph,
            label: AppStrings.prevPrayer,
            onTap: index > 0 ? () => _goToPage(index - 1) : null,
          ),
          _stepButton(
            glyph: AppStrings.chevronGlyph,
            label: AppStrings.nextPrayer,
            onTap: index < _prayers.length - 1
                ? () => _goToPage(index + 1)
                : null,
          ),
        ],
      ],
    );
  }

  Widget _stepButton({
    required String glyph,
    required String label,
    VoidCallback? onTap,
  }) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: AppSpacing.hitTarget / 2,
        child: SizedBox(
          width: AppSpacing.hitTarget,
          height: AppSpacing.hitTarget,
          child: Center(
            child: Text(
              glyph,
              style: onTap == null
                  ? AppTextStyles.stepArrowDisabled
                  : AppTextStyles.stepArrow,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _goToPage(int index) async {
    if (_fade.isAnimating) return;
    _speech.stop();

    if (MediaQuery.of(context).disableAnimations) {
      _controller.jumpToPage(index);
      return;
    }

    await _fade.reverse();
    if (!mounted) return;
    _controller.jumpToPage(index);
    await _fade.forward();
  }

  Widget _lockedPage(Prayer prayer, int index) {
    final TextScaleController scale = TextScaleScope.of(context);
    final String? price = Entitlement.instance.displayPrice;
    return SingleChildScrollView(
      key: ValueKey<String>('locked-${prayer.bookId ?? prayer.title}'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.pagePadding,
        AppSpacing.pagePadding,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _counterRow(index),
          const SizedBox(height: AppSpacing.gap8),
          Text(
            PrayerL10n.title(prayer),
            style: scale.scaled(AppTextStyles.title),
          ),
          const SizedBox(height: AppSpacing.gap6),
          Text(
            prayer.attribution,
            style: scale.scaled(AppTextStyles.attribution),
          ),
          if (_preview(prayer).isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.gap16),
            ShaderMask(
              key: const Key('locked-preview'),
              shaderCallback: (Rect r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Colors.black, Colors.transparent],
                stops: <double>[0.35, 1.0],
              ).createShader(r),
              blendMode: BlendMode.dstIn,
              child: Text(
                _preview(prayer),
                maxLines: 2,
                overflow: TextOverflow.clip,
                style: scale.scaled(AppTextStyles.prayerBodyLarge),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.gap24),
          // QA TC-05: the lock sits on the right, as on every list row.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  _lockTitle,
                  key: const Key('locked-title'),
                  style: AppTextStyles.heading,
                ),
              ),
              const SizedBox(width: AppSpacing.gap8),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.lock_outline,
                  key: const Key('locked-lock'),
                  size: 16,
                  color: AppColors.greyWarm,
                  semanticLabel: AppStrings.lockedLabel,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gap8),
          Text(AppStrings.lockedSheetBody, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.gap24),
          PrimaryButton(
            key: const Key('locked-unlock'),
            expand: true,
            label: price == null
                ? AppStrings.unlockAll(PrayerRepository.uniquePrayerCount)
                : AppStrings.unlockAllOnce(
                    PrayerRepository.uniquePrayerCount,
                    AppStrings.displayPriceOrFallback(price),
                  ),
            onPressed: _unlock,
          ),
          const SizedBox(height: AppSpacing.gap24),
        ],
      ),
    );
  }

  /// The opening of the book text, for the locked preview (first 2 lines).
  String _preview(Prayer prayer) {
    final Prayer shown = PrayerL10n.shown(prayer);
    if (shown.paragraphs.isEmpty) return '';
    return shown.paragraphs.first.trim();
  }

  final Set<String> _completedHere = <String>{};

  bool _onScroll(ScrollNotification n, Prayer prayer) {
    if (n is ScrollEndNotification &&
        n.metrics.maxScrollExtent > 0 &&
        n.metrics.extentAfter < 48) {
      final String key = prayer.bookId ?? prayer.title;
      if (_completedHere.add(key)) {
        PrayerYear.record(
          YearActivity.prayer,
          DateTime.now(),
          prayerId: PrayerYear.prayerId(prayer),
        );
        recordCompletion(DateTime.now(), speaking: _speaking);
        UpgradePrompt.recordPrayerRead(DateTime.now());
      }
    }
    return false;
  }

  late final int _ribbonSlot = PrayingForLine.nextSlot();

  Widget _page(Prayer original, int index) {
    if (_isLocked(original)) return _lockedPage(original, index);
    final Prayer prayer = PrayerL10n.shown(original);
    final String? sourceLine = PrayerL10n.sourceLine(original);
    final bool translated = PrayerL10n.isTranslated(original);
    final TextScaleController scale = TextScaleScope.of(context);
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification n) => _onScroll(n, original),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.pagePadding,
          AppSpacing.pagePadding,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _counterRow(index),
            const SizedBox(height: AppSpacing.gap8),
            Text(prayer.title, style: scale.scaled(AppTextStyles.title)),
            const SizedBox(height: AppSpacing.gap8),
            if (sourceLine != null)
              Text(
                sourceLine,
                key: const Key('prayer-language-line'),
                style: AppTextStyles.secondary,
              )
            else if (!translated)
              Text(
                UiCopy.originalLanguageLine(prayer.contentLanguage),
                key: const Key('prayer-language-line'),
                style: AppTextStyles.secondary,
              ),
            if (!translated && UiCopy.code != 'en') ...<Widget>[
              const SizedBox(height: AppSpacing.gap8),
              Text(UiCopy.t('shownInEnglish'), style: AppTextStyles.secondary),
            ],
            if (prayer.excerpt) ...<Widget>[
              const SizedBox(height: AppSpacing.gap8),
              Text(UiCopy.t('excerpt'), style: AppTextStyles.secondary),
            ],
            const SizedBox(height: AppSpacing.gap6),
            Text(
              prayer.attribution,
              style: scale.scaled(AppTextStyles.attribution),
            ),
            if (original.replacedSource != null) ...<Widget>[
              const SizedBox(height: AppSpacing.gap6),
              Text(
                S12.t('replacedLine'),
                key: const Key('prayer-replaced-line'),
                style: AppTextStyles.secondary,
              ),
            ],
            const SizedBox(height: AppSpacing.gap24),
            ..._body(prayer),
            const SizedBox(height: AppSpacing.gap16),
            PrayingForLine(slot: _ribbonSlot + index),
            const SizedBox(height: AppSpacing.gap16),
            AboutCard(
              eyebrow: UiCopy.code == 'en' || prayer.aboutText.isEmpty
                  ? AppStrings.aboutHead
                  : '${AppStrings.aboutHead} · ${UiCopy.t('aboutInEnglish')}',
              body: prayer.aboutText,
            ),
            const SizedBox(height: AppSpacing.gap16),
            PrayerTools(
              original: original,
              shown: prayer,
              onOpenRelated: _openRelated,
            ),
            const SizedBox(height: AppSpacing.gap24),
          ],
        ),
      ),
    );
  }

  void _openRelated(Need need, int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PrayerDetailScreen(
          need: need,
          initialIndex: index,
          originLabel: ContentL10n.needName(widget.need.name),
        ),
      ),
    );
  }

  bool _isBeingSpoken(Prayer prayer, int paragraph) =>
      _speaking &&
      (identical(prayer, _current) ||
          (prayer.bookId != null && prayer.bookId == _current.bookId)) &&
      paragraph == _spokenParagraph;

  List<Widget> _body(Prayer prayer) {
    final TextScaleController scale = TextScaleScope.of(context);
    final List<Widget> out = <Widget>[];
    for (int i = 0; i < prayer.paragraphs.length; i++) {
      if (i > 0) out.add(const SizedBox(height: AppSpacing.gap16));
      final TextStyle body = scale.scaled(
        _isBeingSpoken(prayer, i)
            ? AppTextStyles.prayerBodySpoken
            : AppTextStyles.prayerBodyLarge,
      );
      out.add(
        i == 0
            ? _dropCapParagraph(prayer.paragraphs[i], body)
            : AnimatedDefaultTextStyle(
                duration: AppSpacing.spokenFade,
                style: body,
                child: Text(prayer.paragraphs[i]),
              ),
      );
    }
    return out;
  }

  Widget _dropCapParagraph(String paragraph, TextStyle body) {
    final TextScaleController scale = TextScaleScope.of(context);
    return DropCapText(
      paragraph,
      bodyStyle: body,
      capStyle: scale.scaled(AppTextStyles.dropCap),
    );
  }
}
