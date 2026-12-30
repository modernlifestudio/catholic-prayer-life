import '../core/liturgical_theme.dart';
import '../core/strings_171.dart';
import '../data/prayer_chain.dart';
import '../widgets/home_calendar_card.dart';
import '../widgets/liturgical_look.dart';
import '../widgets/lent_offer_card.dart';
import '../saintle/saintle_entries.dart';
import '../widgets/continue_journey_card.dart';
import 'dart:async';
import '../core/strings_130.dart';
import '../data/daily_prayer.dart';
import '../data/spiritual_days.dart';
import '../widgets/prayer_chain_slot.dart';

import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/day_clock.dart';
import '../core/day_math.dart';
import '../core/entitlement.dart';
import '../data/liturgical_calendar.dart';
import '../data/prayer_repository.dart';
import '../models/need.dart';
import '../models/prayer.dart';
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

  Prayer? get _prayerOfDay => PrayerRepository.prayerForDay(_now);

  LiturgicalPalette get _palette => LiturgicalTheme.paletteFor(_now);

  @override
  Widget build(BuildContext context) {
    final LiturgicalPalette p = _palette;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            18,
            AppSpacing.scrollTopPadding,
            18,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _header(),
              const SizedBox(height: 20),
              if (_prayerOfDay case final Prayer prayer)
                _todayFocusCard(prayer)
              else
                SizedBox(
                  width: double.infinity,
                  child: _prayerOfTheDayFallback(),
                ),
              ContinueJourneyCard(now: widget.now),
              LentOfferCard(now: widget.now),
              if (!_welcomeBack && FirstSteps.showOn(_now)) ...<Widget>[
                const SizedBox(height: 12),
                _firstStepsHint(),
              ],
              if (_welcomeBack) ...<Widget>[
                const SizedBox(height: 12),
                InkWell(
                  key: const Key('welcome-back'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    setState(() => _welcomeBack = false);
                    _openPrayerOfTheDay();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: p.soft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      AppStrings.welcomeBack,
                      style: LookText.style(14, color: p.accent, weight: 600),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              HomeCalendarCard(now: _now, onTap: _openCalendar),
              const SizedBox(height: 20),
              PrayerChainSlot(now: _now),
              if (PrayerChain.shown) const SizedBox(height: 20),
              SaintleEntry.today(now: _now),
              if (_tomorrow case final Prayer tomorrow) ...<Widget>[
                const SizedBox(height: 16),
                Text(
                  S130.t('tomorrow', <Object>[PrayerL10n.title(tomorrow)]),
                  key: const Key('today-tomorrow'),
                  style: LookText.style(13, color: p.muted, height: 1.35),
                ),
              ],
              const SizedBox(height: AppSpacing.gap24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final LiturgicalPalette p = _palette;
    final Widget greeting = Semantics(
      header: true,
      child: Text(
        AppStrings.greetingFor(_now.hour),
        style: LookText.style(25, color: p.ink, serifFace: true, weight: 500),
      ),
    );
    final Widget pill = Semantics(
      button: true,
      label:
          '${AppStrings.dateEyebrow(_now, _season.label)}. ${S124.t('todayDateHint')}',
      onTap: _openCalendar,
      excludeSemantics: true,
      child: InkWell(
        key: const Key('today-date'),
        onTap: _openCalendar,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: p.soft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.heroLine),
            ),
            child: Text(
              _season.label,
              style: LookText.style(12, color: p.accent, weight: 600),
            ),
          ),
        ),
      ),
    );
    final Widget settings = Transform.translate(
      offset: const Offset(8, 0),
      child: SizedBox(
        width: AppSpacing.hitTarget,
        height: AppSpacing.hitTarget,
        child: IconButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
          ),
          tooltip: AppStrings.settingsTooltip,
          padding: EdgeInsets.zero,
          icon: Icon(Icons.settings_outlined, size: 23, color: p.muted),
        ),
      ),
    );
    final bool large = MediaQuery.textScalerOf(context).scale(14) > 20;
    if (large) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Align(alignment: Alignment.centerLeft, child: pill),
              ),
              settings,
            ],
          ),
          greeting,
        ],
      );
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) => Row(
        children: <Widget>[
          Expanded(child: greeting),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.45),
            child: pill,
          ),
          settings,
        ],
      ),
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

  /// Today's prayer, in the colours of the liturgical season.
  Widget _todayFocusCard(Prayer prayer) {
    final bool done = _prayedToday;
    final LiturgicalPalette p = _palette;
    final String fragment = PrayerL10n.shown(prayer).openingFragment;
    final bool large = MediaQuery.textScalerOf(context).scale(14) > 20;
    return Material(
      key: const Key('today-focus-card'),
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: p.heroLine),
      ),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[p.heroStart, p.heroEnd],
          ),
        ),
        child: InkWell(
          onTap: _openPrayerOfTheDay,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          LookEyebrow(
                            S171.t('todaysPrayerMin', <Object>[
                              prayer.readingMinutes,
                            ]),
                            color: p.accent,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            PrayerL10n.title(prayer),
                            style: LookText.style(
                              21,
                              color: p.ink,
                              serifFace: true,
                              weight: 500,
                              height: 1.15,
                            ),
                          ),
                          if (fragment.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 5),
                            Text(
                              '$fragment…',
                              style: LookText.style(
                                13,
                                color: p.muted,
                                height: 1.35,
                              ),
                              maxLines: large ? 4 : 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (!large &&
                        MediaQuery.sizeOf(context).width >= 340) ...<Widget>[
                      const SizedBox(width: 10),
                      ExcludeSemantics(
                        child: SizedBox(
                          width: 80,
                          height: 92,
                          child: CustomPaint(painter: LookStarArt(p)),
                        ),
                      ),
                    ],
                  ],
                ),
                if (done) ...<Widget>[
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.check_circle_outline,
                        size: 18,
                        color: p.accent,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          S130.t('prayedToday'),
                          key: const Key('today-focus-done'),
                          style: LookText.style(13, color: p.ink, weight: 600),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                LookButton(
                  key: const Key('today-focus-pray'),
                  palette: p,
                  height: 40,
                  quiet: done,
                  label: done ? S130.t('prayAgain') : S130.t('pray'),
                  onPressed: _openPrayerOfTheDay,
                ),
              ],
            ),
          ),
        ),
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
                style: LookText.style(
                  14,
                  color: _palette.accent,
                  weight: 600,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ),
        IconButton(
          key: const Key('first-steps-dismiss'),
          tooltip: S123.t('firstStepsDismiss'),
          icon: Icon(Icons.close, size: 18, color: _palette.muted),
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
