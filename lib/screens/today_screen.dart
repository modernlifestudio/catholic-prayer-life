import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../data/advent_christmas.dart';
import '../data/lent_easter.dart';
import '../data/liturgical_calendar.dart';
import '../data/prayer_repository.dart';
import '../models/need.dart';
import '../models/prayer.dart';
import '../models/section.dart';
import '../widgets/app_card.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/need_chip.dart';
import '../widgets/season_ribbon.dart';
import '../core/ui_copy.dart';
import 'advent_christmas_screen.dart';
import 'main_shell.dart';
import 'prayer_detail_screen.dart';
import 'search_screen.dart';
import '../data/prayer_l10n.dart';
import 'settings_screen.dart';
import '../data/app_storage.dart';
import '../data/review_prompt.dart';
import '../widgets/paywall_sheet.dart';
import '../core/s12.dart';
import '../data/church_calendar.dart';
import '../widgets/complete_gate.dart';
import 'church_calendar_screen.dart';
import '../v12/extras.dart';
import '../v12/hubs.dart';
import '../v12/strings.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowLegacyNote());
  }

  /// "Welcome back" shows once after a gap of 2 or more days. No streaks,
  /// no counters, nothing about missed days.
  void _decideWelcomeBack() {
    final DateTime now = _now;
    if (_welcomeBackDecided == null) {
      final DateTime? last = AppStorage.lastOpen;
      _welcomeBackDecided = last != null &&
          DateTime(now.year, now.month, now.day)
                  .difference(DateTime(last.year, last.month, last.day))
                  .inDays >=
              2;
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
    maybeAskOnHome(DateTime.now());
  }

  @override
  void dispose() {
    homeRouteObserver.unsubscribe(this);
    Entitlement.instance.removeListener(_maybeShowLegacyNote);
    super.dispose();
  }

  /// One welcome screen on first launch: what is free and what Complete
  /// unlocks. No price, no timer, skippable. Complete owners never see it.
  Future<void> _maybeShowOnboarding() async {
    if (_onboardChecked || !mounted) return;
    // Only on a real device store (never in widget tests), only once.
    if (!AppStorage.isReady || AppStorage.onboardSeen) return;
    final Entitlement entitlement = Entitlement.instance;
    // Wait for StoreKit's answer; the entitlement listener calls back here.
    if (!entitlement.ready) return;
    _onboardChecked = true;
    if (entitlement.isComplete) {
      AppStorage.setOnboardSeen();
      return;
    }
    AppStorage.setOnboardSeen();
    final bool? seeComplete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        key: const Key('onboarding'),
        title: Text(AppStrings.onboardTitle),
        content: Text(AppStrings.onboardBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppStrings.onboardSee),
          ),
          FilledButton(
            key: const Key('onboarding-start'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppStrings.onboardStart),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (seeComplete == true) {
      await PaywallSheet.show(context);
    } else if (seeComplete == false) {
      _openPrayerOfTheDay();
    }
  }

  /// The one-time thank-you for people who bought the app while it was paid.
  Future<void> _maybeShowLegacyNote() async {
    if (_checkingNote || !mounted) return;
    _checkingNote = true;
    try {
      final Entitlement entitlement = Entitlement.instance;
      if (!await entitlement.shouldShowLegacyNote() || !mounted) {
        await _maybeShowOnboarding();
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
    } finally {
      _checkingNote = false;
    }
  }
  DateTime get _now => widget.now ?? DateTime.now();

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
                        if (_welcomeBack && _prayerOfDay != null) ...<Widget>[
                          const SizedBox(height: AppSpacing.gap16),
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
                        const SizedBox(height: AppSpacing.gap24),
                        if (_prayerOfDay case final Prayer prayer) ...<Widget>[
                          EyebrowLabel(AppStrings.secPotd),
                          const SizedBox(height: AppSpacing.gap8),
                          _prayerOfTheDay(prayer),
                          const SizedBox(height: AppSpacing.gap16),
                        ],
                        if (ChurchCalendar.principal(_now) case final Celebration c) ...<Widget>[
                          EyebrowLabel(S12.t('churchToday')),
                          const SizedBox(height: AppSpacing.gap8),
                          _churchTodayCard(c),
                          const SizedBox(height: AppSpacing.gap16),
                        ],
                        if (Scripture.forDay(_now) case final Passage pass) ...<Widget>[
                          EyebrowLabel(V12.t('scriptureToday')),
                          const SizedBox(height: AppSpacing.gap8),
                          _scriptureCard(pass),
                          const SizedBox(height: AppSpacing.gap16),
                        ],
                        _popeLine(),
                        const SizedBox(height: AppSpacing.gap16),
                        if (AdventChristmas.isInSeason(_now)) ...<Widget>[
                          EyebrowLabel(AppStrings.eyebrowSeason),
                          const SizedBox(height: AppSpacing.gap8),
                          _adventCard(),
                          const SizedBox(height: AppSpacing.gap16),
                        ],
                        if (LentEaster.isInSeason(_now) &&
                            LentEaster.section() != null) ...<Widget>[
                          EyebrowLabel(AppStrings.eyebrowSeason),
                          const SizedBox(height: AppSpacing.gap8),
                          _lentCard(),
                          const SizedBox(height: AppSpacing.gap16),
                        ],
                        for (final Hub h in Hub.values)
                          HubRow(
                            key: Key('today-hub-${h.name}'),
                            title: hubTitle(h),
                            subtitle: hubLine(h),
                            onTap: () => Navigator.of(context, rootNavigator: true)
                                .push(HubScreen.route(h, now: widget.now)),
                          ),
                        const SizedBox(height: AppSpacing.gap32),
                        EyebrowLabel(AppStrings.secNeeds),
                        const SizedBox(height: AppSpacing.gap8),
                        _needs(),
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
              Row(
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
                ],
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

  Widget _prayerOfTheDay(Prayer prayer) {
    return AppCard(
      onTap: _openPrayerOfTheDay,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          EyebrowLabel(prayer.category, color: _seasonColor),
          const SizedBox(height: AppSpacing.gap6),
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
        child: Row(
          children: <Widget>[
            Text(
              AppStrings.potdAction,
              style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
            ),
            const SizedBox(width: AppSpacing.gap8),
            Text(
              AppStrings.potdDuration(prayer.readingMinutes),
              style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
            ),
          ],
        ),
      ),
    );
  }


  Widget _churchTodayCard(Celebration c) {
    final List<Celebration> optional = ChurchCalendar.optionalOn(_now);
    final bool holy = c.isUniversalHolyDay && _now.weekday != DateTime.sunday;
    return AppCard(
      key: const Key('church-today'),
      onTap: () => openIfComplete(
        context,
        lockedBody: S12.t('calendarLocked'),
        open: () => Navigator.of(context, rootNavigator: true)
            .push(ChurchCalendarScreen.route(now: widget.now)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: AppSpacing.seasonDotSize,
                height: AppSpacing.seasonDotSize,
                decoration: BoxDecoration(
                  color: liturgicalColour(c.colour),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.gap6),
              Text(
                holy ? '${c.rankLabel} · ${S12.t('holyDayShort')}' : c.rankLabel,
                style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gap6),
          Text(c.name, style: AppTextStyles.heading),
          if (optional.isNotEmpty && c.rank == CelebrationRank.weekday) ...<Widget>[
            const SizedBox(height: AppSpacing.gap6),
            Text(
              S12.t('alsoToday', <Object>[
                optional.map((Celebration o) => o.name).join('; '),
              ]),
              style: AppTextStyles.excerpt,
            ),
          ],
          if (ChurchDayPrayer.invocation(ChurchDayPrayer.focus(_now) ?? c) case final String inv) ...<Widget>[
            const SizedBox(height: AppSpacing.gap8),
            Text(inv, key: const Key('church-invocation'), style: AppTextStyles.prayerBody),
          ],
          const SizedBox(height: AppSpacing.gap12),
          Row(
            children: <Widget>[
              InkWell(
                key: const Key('church-pray'),
                onTap: () => openPrayers(
                  context,
                  c.name,
                  bookPrayers(<String>[ChurchDayPrayer.prayerIdFor(ChurchDayPrayer.focus(_now) ?? c)]),
                ),
                child: Text(
                  V12.t('churchPrayer'),
                  style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
                ),
              ),
              const SizedBox(width: AppSpacing.gap24),
              Text(
                S12.t('calendarOpen'),
                style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _scriptureCard(Passage p) {
    return AppCard(
      key: const Key('scripture-today'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(p.text, style: AppTextStyles.prayerBody),
          const SizedBox(height: AppSpacing.gap6),
          Text(
            UiCopy.code == 'en' ? p.ref : '${p.ref} · ${V12.t('scriptureDra')}',
            style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
          ),
          const SizedBox(height: AppSpacing.gap12),
          InkWell(
            key: const Key('mass-readings'),
            onTap: () => openLink(Scripture.massReadingsUrl),
            child: Text(
              V12.t('massReadings'),
              style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
            ),
          ),
        ],
      ),
    );
  }

  /// One quiet line: the Pope's intention this month, linked to the full
  /// text on popesprayer.va (not copied).
  Widget _popeLine() {
    final ({String title, String summary})? pi = PopeIntention.forMonth(_now);
    return InkWell(
      key: const Key('pope-intention'),
      onTap: () => openLink(PopeIntention.url),
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.gap16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            EyebrowLabel(V12.t('popeIntention')),
            const SizedBox(height: AppSpacing.gap6),
            if (pi != null) ...<Widget>[
              Text(pi.title, style: AppTextStyles.heading),
              const SizedBox(height: 2),
              Text(pi.summary, style: AppTextStyles.excerpt),
            ] else
              Text(V12.t('popeNoYear'), style: AppTextStyles.excerpt),
            const SizedBox(height: AppSpacing.gap6),
            Text(
              V12.t('popeIntentionLink'),
              style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
            ),
          ],
        ),
      ),
    );
  }

  void _openAdventChristmas() {
    final Section? section = AdventChristmas.section();
    if (section == null) return;
    Navigator.of(context, rootNavigator: true).push(
      AdventChristmasScreen.route(originLabel: AppStrings.backToday),
    );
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
    return Wrap(
      spacing: AppSpacing.gap8,
      runSpacing: AppSpacing.gap8,
      children: <Widget>[
        for (int i = 0; i < AppStrings.needsEn.length; i++)
          NeedChip(
            AppStrings.needs[i],
            onTap: () => _openSearch(AppStrings.needsEn[i]),
          ),
      ],
    );
  }
}
