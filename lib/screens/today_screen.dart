import '../core/email_strings.dart';
import '../data/email_updates.dart';
import '../widgets/app_search_field.dart';

import 'dart:async';
import '../core/strings_128.dart';
import '../core/strings_130.dart';
import '../data/daily_prayer.dart';
import '../data/spiritual_days.dart';
import '../widgets/prayer_chain_slot.dart';
import '../widgets/primary_button.dart';
import 'complete_compare_screen.dart';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/day_clock.dart';
import '../core/day_math.dart';
import '../core/entitlement.dart';
import '../data/advent_christmas.dart';
import '../data/lent_easter.dart';
import '../data/liturgical_calendar.dart';
import '../data/prayer_repository.dart';
import '../models/need.dart';
import '../models/prayer.dart';
import '../models/section.dart';
import '../widgets/app_card.dart';
import '../widgets/candle_sanctuary_hero.dart';
import '../widgets/daily_companion_section.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/need_chip.dart';
import '../widgets/season_ribbon.dart';
import '../core/ui_copy.dart';
import 'advent_christmas_screen.dart';
import 'main_shell.dart';
import 'prayer_detail_screen.dart';
import 'saved_screen.dart';
import 'search_screen.dart';
import 'find_screen.dart';
import '../data/prayer_l10n.dart';
import 'settings_screen.dart';
import '../data/app_storage.dart';
import '../data/content_l10n.dart';
import '../data/review_prompt.dart';
import '../widgets/email_updates.dart';
import '../data/app_update.dart';
import '../data/intentions_feed.dart';
import 'onboarding_screen.dart';
import 'trial_ended_screen.dart';
import 'trial_welcome_screen.dart';
import '../core/strings_123.dart';
import '../core/strings_124.dart';
import '../widgets/upgrade_prompt_dialog.dart';
import '../core/s12.dart';
import '../data/church_calendar.dart';
import 'church_calendar_screen.dart';
import '../v12/extras.dart';
import '../v12/hubs.dart';
import '../v12/strings.dart';
import '../v12/church_today_screen.dart';
import '../core/intentions_controller.dart';
import '../models/intention.dart';

part 'pray_tab_screen.dart';
part 'candles_tab_screen.dart';

mixin _PraySections<T extends StatefulWidget> on State<T> {
  DateTime? get _injectedNow;
  GlobalKey get _libraryKey;

  DateTime get _now => _injectedNow ?? DayClock.instance.now();
  Color get _seasonColor =>
      AppColors.seasonColor(LiturgicalCalendar.seasonFor(_now).key);

  /// 1.2.3: a quiet way in to "What's in Prayer Life Complete". Hidden
  /// once Complete is unlocked; no price and no badge on Home.
  Widget _compareEntry() {
    return Semantics(
      button: true,
      child: InkWell(
        key: const Key('today-compare'),
        onTap: () => Navigator.of(
          context,
          rootNavigator: true,
        ).push(CompleteCompareScreen.route()),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.hitTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  S128.t('compareTitle'),
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.greyWarm,
                  ),
                ),
                const SizedBox(height: AppSpacing.gap2),
                Text(S128.t('compareHomeSub'), style: AppTextStyles.meta),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Today in the Church as one quiet row; the detail (prayer, Scripture,
  /// Mass readings, Pope's intention) is one tap away.
  Widget _churchRow(Celebration c) {
    final Celebration focus = ChurchDayPrayer.focus(_now) ?? c;
    return AppCard(
      key: const Key('church-today'),
      onTap: () => Navigator.of(
        context,
        rootNavigator: true,
      ).push(ChurchTodayScreen.route(now: _injectedNow)),
      child: Row(
        children: <Widget>[
          Container(
            width: AppSpacing.seasonDotSize,
            height: AppSpacing.seasonDotSize,
            decoration: BoxDecoration(
              color: liturgicalColour(c.colour),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.gap12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  S12.t('churchToday'),
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.greyWarm,
                  ),
                ),
                const SizedBox(height: 2),
                Text(focus.name, style: AppTextStyles.heading),
                Text(
                  // No published intention this month: don't promise one.
                  V12.t(
                    PopeIntention.forMonth(_now) == null
                        ? 'churchTodaySubNoPope'
                        : 'churchTodaySub',
                  ),
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.greyWarm,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, size: 18, color: AppColors.greyWarm),
        ],
      ),
    );
  }

  void _openAdventChristmas() {
    final Section? section = AdventChristmas.section();
    if (section == null) return;
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(AdventChristmasScreen.route(originLabel: AppStrings.backToday));
  }

  Widget _adventCard() {
    return AppCard(
      onTap: _openAdventChristmas,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          EyebrowLabel(AppStrings.eyebrowSeason, color: _seasonColor),
          const SizedBox(height: AppSpacing.gap6),
          Text(AppStrings.adventChristmasTitle, style: AppTextStyles.heading),
          const SizedBox(height: AppSpacing.gap6),
          Text(
            AppStrings.adventChristmasCardMeta,
            style: AppTextStyles.excerpt,
          ),
          const SizedBox(height: AppSpacing.gap12),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gap8),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.hairline,
                  width: AppSpacing.hairlineWidth,
                ),
              ),
            ),
            child: Text(
              AppStrings.adventChristmasAction,
              style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
            ),
          ),
        ],
      ),
    );
  }

  void _openLent() {
    final Section? section = LentEaster.section();
    if (section == null) return;
    Navigator.of(context, rootNavigator: true).push(
      AdventChristmasScreen.sectionRoute(
        section,
        name: LentEaster.routeName,
        originLabel: AppStrings.backToday,
      ),
    );
  }

  Widget _lentCard() {
    return AppCard(
      key: const Key('lent-card'),
      onTap: _openLent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          EyebrowLabel(AppStrings.eyebrowSeason, color: _seasonColor),
          const SizedBox(height: AppSpacing.gap6),
          Text(AppStrings.lentEasterTitle, style: AppTextStyles.heading),
          const SizedBox(height: AppSpacing.gap6),
          Text(AppStrings.lentEasterCardMeta, style: AppTextStyles.excerpt),
          const SizedBox(height: AppSpacing.gap12),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gap8),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.hairline,
                  width: AppSpacing.hairlineWidth,
                ),
              ),
            ),
            child: Text(
              AppStrings.adventChristmasAction,
              style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
            ),
          ),
        ],
      ),
    );
  }

  void _openSearch(String need) {
    final ShellScope? shell = ShellScope.maybeOf(context);
    if (shell != null) {
      shell.openSearch(need);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => SearchScreen(initialQuery: need)),
    );
  }

  Widget _needs() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.gap8,
          runSpacing: AppSpacing.gap8,
          children: <Widget>[
            for (int i = 0; i < AppStrings.needsEn.length; i++)
              NeedChip(
                AppStrings.needs[i],
                onTap: () => _openSearch(AppStrings.needsEn[i]),
              ),
          ],
        ),
        // 1.2.4: one quiet link to Find when a need isn't listed.
        Semantics(
          button: true,
          label: S124.t('todayMoreHint'),
          excludeSemantics: true,
          child: TextButton(
            key: const Key('today-needs-more'),
            onPressed: _openFind,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 44),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gap6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  S124.t('todayMore'),
                  style: AppTextStyles.label.copyWith(color: AppColors.gilt),
                ),
                Icon(Icons.chevron_right, size: 16, color: AppColors.gilt),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// "More" under the needs: the Find tab (or Find on its own outside the
  /// tab shell).
  void _openFind() {
    // The library is further down on this same tab.
    if (_libraryKey.currentContext case final BuildContext library) {
      Scrollable.ensureVisible(
        library,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
      );
      return;
    }
    final ShellScope? shell = ShellScope.maybeOf(context);
    if (shell != null) {
      shell.selectTab(MainShell.findTab);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/find'),
        builder: (_) => const Scaffold(body: SafeArea(child: FindScreen())),
      ),
    );
  }
}

mixin _CandleSections<T extends StatefulWidget> on State<T> {
  /// The heart of Today with the prayer of the day: the people you pray
  /// for, each one tap from a lit candle.
  /// One box, a little more prominent than the need chips and in the
  /// candle's warm accent, that opens the full list of intentions in Saved.
  Widget _intentionsBox() {
    final IntentionsController store = IntentionsScope.of(context);
    final int open = store.items.where((Intention i) => !i.answered).length;
    final BorderRadius radius = BorderRadius.circular(AppSpacing.radiusCard);
    void toIntentions() {
      SavedScreen.segmentRequest.value = 1;
      MainShell.tabRequest.value = MainShell.candlesTab;
    }

    return Semantics(
      button: true,
      label: open > 0
          ? '${V12.t('yourIntentions')}, $open'
          : V12.t('yourIntentions'),
      excludeSemantics: true,
      child: Material(
        key: const Key('today-intentions'),
        color: AppColors.washWarm.withValues(
          alpha: AppColors.dark ? 0.16 : 0.12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: AppColors.flameEdge.withValues(alpha: 0.55),
            width: 1,
          ),
        ),
        child: InkWell(
          key: const Key('today-intentions-open'),
          onTap: toIntentions,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gap16,
                vertical: AppSpacing.gap8,
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.local_fire_department_outlined,
                    size: 20,
                    color: AppColors.dark
                        ? AppColors.flameCore
                        : AppColors.flameEdge,
                  ),
                  const SizedBox(width: AppSpacing.gap12),
                  Expanded(
                    child: Text(
                      V12.t('yourIntentions'),
                      style: AppTextStyles.body.copyWith(color: AppColors.ink),
                    ),
                  ),
                  if (open > 0) ...<Widget>[
                    const SizedBox(width: AppSpacing.gap8),
                    Text(
                      '$open',
                      key: const Key('today-intentions-count'),
                      style: AppTextStyles.secondary.copyWith(
                        color: AppColors.greyWarm,
                      ),
                    ),
                  ],
                  const SizedBox(width: AppSpacing.gap4),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: AppColors.greyWarm,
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
                        const PrayerChainSlot(),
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

  Widget _prayerOfTheDay(Prayer prayer) {
    return AppCard(
      onTap: _openPrayerOfTheDay,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (UiCopy.code == 'en') ...<Widget>[
            EyebrowLabel(
              ContentL10n.needName(prayer.category),
              color: _seasonColor,
            ),
            const SizedBox(height: AppSpacing.gap6),
          ],
          Text(PrayerL10n.title(prayer), style: AppTextStyles.heading),
          const SizedBox(height: AppSpacing.gap6),
          Text(
            PrayerL10n.shown(prayer).openingFragment,
            style: AppTextStyles.excerpt,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.gap6),
          Text(
            prayer.attribution,
            style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
          ),
          const SizedBox(height: AppSpacing.gap12),
          _prayNowRow(prayer),
        ],
      ),
    );
  }

  Widget _prayNowRow(Prayer prayer) {
    return InkWell(
      onTap: _openPrayerOfTheDay,
      child: Container(
        padding: const EdgeInsets.only(top: AppSpacing.gap8),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppColors.hairline,
              width: AppSpacing.hairlineWidth,
            ),
          ),
        ),
        child: Wrap(
          spacing: AppSpacing.gap8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(
              AppStrings.potdAction,
              style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
            ),
            Text(
              AppStrings.potdDuration(prayer.readingMinutes),
              style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
            ),
          ],
        ),
      ),
    );
  }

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
