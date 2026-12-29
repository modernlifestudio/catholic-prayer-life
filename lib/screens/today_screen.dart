import '../widgets/lent_offer_card.dart';
import '../saintle/saintle_entries.dart';
import '../widgets/continue_journey_card.dart';
import 'dart:async';
import '../core/strings_130.dart';
import '../data/daily_prayer.dart';
import '../data/spiritual_days.dart';
import '../widgets/prayer_chain_slot.dart';
import '../widgets/primary_button.dart';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/day_clock.dart';
import '../core/day_math.dart';
import '../core/entitlement.dart';
import '../data/liturgical_calendar.dart';
import '../data/prayer_repository.dart';
import '../models/need.dart';
import '../models/prayer.dart';
import '../widgets/app_card.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/season_ribbon.dart';
import '../core/ui_copy.dart';
import 'main_shell.dart';
import 'prayer_detail_screen.dart';
import '../data/prayer_l10n.dart';
import 'settings_screen.dart';
import '../data/app_storage.dart';
import '../data/review_prompt.dart';
import '../data/app_update.dart';
import '../data/intentions_feed.dart';
import 'onboarding_screen.dart';
import 'trial_ended_screen.dart';
import 'trial_welcome_screen.dart';
import '../core/strings_123.dart';
import '../core/strings_124.dart';
import '../widgets/upgrade_prompt_dialog.dart';
import 'church_calendar_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, this.now});

  /// Injected in tests and screenshots so the seasonal card can be shown
  /// on a fixed calendar day.
  final DateTime? now;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

/// Lets the home screen know when a pushed screen (a prayer, Pray mode)
/// is popped, so the native review prompt can be shown there and only there.
final RouteObserver<ModalRoute<void>> homeRouteObserver =
    RouteObserver<ModalRoute<void>>();

/// Welcome-back state is decided once per app launch.
bool? _welcomeBackDecided;

@visibleForTesting
void debugResetWelcomeBack() => _welcomeBackDecided = null;

class _TodayScreenState extends State<TodayScreen> with RouteAware {
  bool _checkingNote = false;
  bool _welcomeBack = false;
  bool _onboardChecked = false;

  @override
  void initState() {
    super.initState();
    _decideWelcomeBack();
    Entitlement.instance.addListener(_maybeShowLegacyNote);
    Entitlement.instance.addListener(_onEntitlement);
    DayClock.instance.tick.addListener(_onClockTick);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowLegacyNote());
  }

  void _onEntitlement() {
    if (mounted) setState(() {});
  }

  /// Midnight or a resume: re-read the clock so the prayer of the day, the
  /// date line and the greeting are current.
  void _onClockTick() {
    if (mounted) setState(() {});
  }

  /// "Welcome back" shows once after a gap of 2 or more days. No streaks,
  /// no counters, nothing about missed days.
  void _decideWelcomeBack() {
    final DateTime now = _now;
    if (_welcomeBackDecided == null) {
      final DateTime? last = AppStorage.lastOpen;
      _welcomeBackDecided = last != null && DayMath.daysBetween(last, now) >= 2;
      AppStorage.setLastOpen(now);
    }
    _welcomeBack = _welcomeBackDecided!;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ModalRoute<dynamic>? route = ModalRoute.of(context);
    if (route is ModalRoute<void>) homeRouteObserver.subscribe(this, route);
  }

  @override
  void didPopNext() {
    MainShell.tabRefresh.value++;
    // Back on Today (for example from the Candle sanctuary): redraw so the
    // sanctuary card shows today's candle if it was just lit.
    if (mounted) setState(() {});
    unawaited(_maybeShowTrialEnded());
    final DateTime now = DateTime.now();
    if (!UpgradePromptDialog.maybeStartOnHome(context, now)) {
      maybeAskOnHome(now);
    }
    AppUpdate.maybePrompt(context);
    _refreshIntentions();
  }

  /// At most once a day, after onboarding: fetch newly published Pope's
  /// intentions. Silent on failure; the bundled and cached ones stay.
  Future<void> _refreshIntentions() async {
    final bool changed = await IntentionsFeed.maybeRefresh();
    if (changed && mounted) setState(() {});
  }

  @override
  void dispose() {
    homeRouteObserver.unsubscribe(this);
    Entitlement.instance.removeListener(_maybeShowLegacyNote);
    Entitlement.instance.removeListener(_onEntitlement);
    DayClock.instance.tick.removeListener(_onClockTick);
    super.dispose();
  }

  /// The first-run welcome (three short, skippable screens): what is free,
  /// what the app offers, and an optional gentle morning reminder. No price
  /// and no timer; "Start praying" is the main action. Complete owners
  /// never see it.
  ///
  /// Returns true when onboarding has already been seen, or has just
  /// finished (or been skipped). False if we must wait (no device store,
  /// or entitlement still loading) — the update prompt must not appear
  /// before this returns true.
  Future<bool> _maybeShowOnboarding() async {
    if (!mounted) return false;
    // Only on a real device store (never in widget tests), only once.
    if (!AppStorage.isReady) return false;
    if (AppStorage.onboardSeen) return true;
    if (_onboardChecked) return false;
    final Entitlement entitlement = Entitlement.instance;
    // Wait for StoreKit's answer; the entitlement listener calls back here.
    if (!entitlement.ready) return false;
    _onboardChecked = true;
    if (entitlement.isComplete) {
      AppStorage.setOnboardSeen();
      return true;
    }
    AppStorage.setOnboardSeen();
    // 1.3.0: the first open starts with a 30-second prayer. The trial or
    // upgrade offer is shown by the flow only after that prayer.
    final bool offerTrial = await TrialWelcomeScreen.shouldOffer();
    if (!mounted) return false;
    await OnboardingFlow.show(
      context,
      count: PrayerRepository.uniquePrayerCount,
      offerTrial: offerTrial,
    );
    FirstSteps.start(_now);
    if (!mounted) return true;
    setState(() {});
    return true;
  }

  /// 1.2.5: the unlock screen after the free trial, once, and only while
  /// Today is the page in front (never in the middle of a prayer).
  Future<void> _maybeShowTrialEnded() async {
    if (!mounted || !TrialEndedScreen.due) return;
    final ModalRoute<dynamic>? route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    await TrialEndedScreen.maybeShow(context);
  }

  /// The one-time thank-you for people who bought the app while it was paid.
  Future<void> _maybeShowLegacyNote() async {
    if (_checkingNote || !mounted) return;
    _checkingNote = true;
    try {
      final Entitlement entitlement = Entitlement.instance;
      if (!await entitlement.shouldShowLegacyNote() || !mounted) {
        final bool readyForUpdate = await _maybeShowOnboarding();
        if (readyForUpdate && mounted) {
          // 1.2.5: once, when the 7-day free trial has ended.
          await _maybeShowTrialEnded();
        }
        if (readyForUpdate && mounted) {
          unawaited(_refreshIntentions());
          await AppUpdate.maybePrompt(context);
        }
        return;
      }
      AppStorage.setOnboardSeen();
      await entitlement.markLegacyNoteShown();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: Text(AppStrings.completeTitle),
          content: Text(AppStrings.legacyNote),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(UiCopy.tr('thankYou', 'Thank you')),
            ),
          ],
        ),
      );
      if (mounted) {
        unawaited(_refreshIntentions());
        await AppUpdate.maybePrompt(context);
      }
    } finally {
      _checkingNote = false;
    }
  }

  DateTime get _now => widget.now ?? DayClock.instance.now();

  LiturgicalSeason get _season => LiturgicalCalendar.seasonFor(_now);

  Color get _seasonColor => AppColors.seasonColor(_season.key);

  Prayer? get _prayerOfDay => PrayerRepository.prayerForDay(_now);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            SeasonRibbon(color: _seasonColor),
            Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pagePadding,
                      AppSpacing.scrollTopPadding,
                      AppSpacing.pagePadding,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _header(),
                        // 1.3.0: one focus, today's prayer. Everything else
                        // lives in the Pray and Candles tabs.
                        const SizedBox(height: AppSpacing.gap24),
                        if (_prayerOfDay case final Prayer prayer)
                          _todayFocusCard(prayer)
                        else
                          SizedBox(
                            width: double.infinity,
                            child: _prayerOfTheDayFallback(),
                          ),
                        ContinueJourneyCard(now: widget.now),
                        LentOfferCard(now: widget.now),
                        const SaintleEntry.today(),
                        if (!_welcomeBack &&
                            FirstSteps.showOn(_now)) ...<Widget>[
                          const SizedBox(height: AppSpacing.gap12),
                          _firstStepsHint(),
                        ],
                        if (_welcomeBack) ...<Widget>[
                          const SizedBox(height: AppSpacing.gap12),
                          InkWell(
                            key: const Key('welcome-back'),
                            onTap: () {
                              setState(() => _welcomeBack = false);
                              _openPrayerOfTheDay();
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.gap8,
                              ),
                              child: Text(
                                AppStrings.welcomeBack,
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.gilt,
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (_tomorrow case final Prayer tomorrow) ...<Widget>[
                          const SizedBox(height: AppSpacing.gap12),
                          Text(
                            S130.t('tomorrow', <Object>[
                              PrayerL10n.title(tomorrow),
                            ]),
                            key: const Key('today-tomorrow'),
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.greyWarm,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.gap24),
                        // Reserved for the prayer chain (added next).
                        PrayerChainSlot(now: _now),
                        const SizedBox(height: AppSpacing.gap24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // 1.2.4: the date opens the Catholic calendar. A small
              // chevron is the only visual cue; the label says where it goes.
              Semantics(
                button: true,
                label:
                    '${AppStrings.dateEyebrow(_now, _season.label)}. ${S124.t('todayDateHint')}',
                excludeSemantics: true,
                child: InkWell(
                  key: const Key('today-date'),
                  onTap: _openCalendar,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 32),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: AppSpacing.seasonDotSize,
                          height: AppSpacing.seasonDotSize,
                          decoration: BoxDecoration(
                            color: _seasonColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.gap6),
                        Flexible(
                          child: EyebrowLabel(
                            AppStrings.dateEyebrow(_now, _season.label),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: 14,
                          color: AppColors.greyWarm,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.gap8),
              Text(
                AppStrings.greetingFor(_now.hour),
                style: AppTextStyles.title,
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(AppSpacing.gearOffsetX, -AppSpacing.gearOffsetY),
          child: SizedBox(
            width: AppSpacing.hitTarget,
            height: AppSpacing.hitTarget,
            child: IconButton(
              onPressed: () => Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              ),
              tooltip: AppStrings.settingsTooltip,
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.settings_outlined,
                size: AppSpacing.iconSize,
                color: AppColors.greyWarm,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _openPrayerOfTheDay() {
    final Prayer? prayer = _prayerOfDay;
    if (prayer == null) return;

    final ({Need need, int index})? target = PrayerRepository.locate(
      PrayerRepository.payloadFor(prayer),
    );
    if (target == null) return;

    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => PrayerDetailScreen(
          need: target.need,
          initialIndex: target.index,
          originLabel: AppStrings.backToday,
        ),
      ),
    );
  }

  Prayer? get _tomorrow =>
      PrayerRepository.prayerForDay(_now.add(const Duration(days: 1)));

  bool get _prayedToday =>
      DailyPrayerService.isDailyCompleted(_now) || SpiritualDays.prayedOn(_now);

  /// 1.3.0: the one focus card on Today.
  Widget _todayFocusCard(Prayer prayer) {
    final bool done = _prayedToday;
    return AppCard(
      key: const Key('today-focus-card'),
      onTap: _openPrayerOfTheDay,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          EyebrowLabel(S130.t('todaysPrayer'), color: _seasonColor),
          const SizedBox(height: AppSpacing.gap8),
          Text(PrayerL10n.title(prayer), style: AppTextStyles.heading),
          const SizedBox(height: AppSpacing.gap6),
          Text(
            PrayerL10n.shown(prayer).openingFragment,
            style: AppTextStyles.excerpt,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (done) ...<Widget>[
            const SizedBox(height: AppSpacing.gap8),
            Text(
              S130.t('prayedToday'),
              key: const Key('today-focus-done'),
              style: AppTextStyles.body.copyWith(color: AppColors.gilt),
            ),
          ],
          const SizedBox(height: AppSpacing.gap16),
          PrimaryButton(
            key: const Key('today-focus-pray'),
            expand: true,
            quiet: done,
            label: done ? S130.t('prayAgain') : S130.t('pray'),
            onPressed: _openPrayerOfTheDay,
          ),
          const SizedBox(height: AppSpacing.gap6),
          Center(
            child: Text(
              AppStrings.potdDuration(
                prayer.readingMinutes,
              ).replaceFirst('· ', ''),
              style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
            ),
          ),
        ],
      ),
    );
  }

  Widget _prayerOfTheDayFallback() => const SizedBox.shrink();

  /// One quiet line on the first day after the welcome: where to begin.
  /// No popup; it goes away when dismissed, and the next day on its own.
  Widget _firstStepsHint() {
    return Row(
      key: const Key('first-steps-hint'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: InkWell(
            onTap: _openPrayerOfTheDay,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap8),
              child: Text(
                S123.t('firstStepsHint'),
                style: AppTextStyles.body.copyWith(color: AppColors.gilt),
              ),
            ),
          ),
        ),
        IconButton(
          key: const Key('first-steps-dismiss'),
          tooltip: S123.t('firstStepsDismiss'),
          icon: Icon(Icons.close, size: 18, color: AppColors.greyWarm),
          onPressed: () {
            FirstSteps.dismiss();
            setState(() {});
          },
        ),
      ],
    );
  }

  void _openCalendar() {
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(ChurchCalendarScreen.route(now: widget.now));
  }
}

/// The quiet "where to begin" line on Today, for the first day only.
class FirstSteps {
  const FirstSteps._();

  static const String _dayKey = 'first_steps_day';

  static String _day(DateTime d) => '${d.year}-${d.month}-${d.day}';

  static void start(DateTime now) => AppStorage.setStrQuiet(_dayKey, _day(now));

  static bool showOn(DateTime now) => AppStorage.getStr(_dayKey) == _day(now);

  static void dismiss() => AppStorage.setStrQuiet(_dayKey, null);
}
