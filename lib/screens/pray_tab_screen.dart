import '../saintle/saintle_entries.dart';
import '../widgets/journeys_section.dart';
import '../widgets/app_search_field.dart';
import '../core/strings_128.dart';
import '../core/strings_130.dart';
import 'complete_compare_screen.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/day_clock.dart';
import '../core/entitlement.dart';
import '../data/advent_christmas.dart';
import '../data/lent_easter.dart';
import '../data/liturgical_calendar.dart';
import '../models/section.dart';
import '../widgets/app_card.dart';
import '../widgets/daily_companion_section.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/need_chip.dart';
import '../widgets/season_ribbon.dart';
import 'advent_christmas_screen.dart';
import 'main_shell.dart';
import 'search_screen.dart';
import 'find_screen.dart';
import '../core/strings_124.dart';
import '../core/s12.dart';
import '../data/church_calendar.dart';
import 'church_calendar_screen.dart';
import '../v12/extras.dart';
import '../v12/hubs.dart';
import '../v12/strings.dart';
import '../v12/church_today_screen.dart';

class PrayScreen extends StatefulWidget {
  const PrayScreen({super.key, this.now});

  final DateTime? now;

  @override
  State<PrayScreen> createState() => _PrayScreenState();
}

class _PrayScreenState extends State<PrayScreen> {
  final GlobalKey _libraryKey = GlobalKey();

  DateTime? get _injectedNow => widget.now;

  @override
  void initState() {
    super.initState();
    Entitlement.instance.addListener(_redraw);
    DayClock.instance.tick.addListener(_redraw);
    MainShell.tabRefresh.addListener(_redraw);
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    Entitlement.instance.removeListener(_redraw);
    DayClock.instance.tick.removeListener(_redraw);
    MainShell.tabRefresh.removeListener(_redraw);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('pray-tab-screen'),
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            SeasonRibbon(color: _seasonColor),
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                AppSpacing.scrollTopPadding,
                AppSpacing.pagePadding,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(S130.t('tabPray'), style: AppTextStyles.title),
                  const SizedBox(height: AppSpacing.gap16),
                  AppSearchField(
                    AppStrings.searchHint,
                    key: const Key('pray-search'),
                    onTap: () => _openSearch(''),
                  ),
                  const SizedBox(height: AppSpacing.gap24),
                  JourneysSection(now: _injectedNow),
                  const SizedBox(height: AppSpacing.gap24),
                  const SaintleEntry(),
                  EyebrowLabel(AppStrings.secNeeds),
                  const SizedBox(height: AppSpacing.gap8),
                  _needs(),
                  const SizedBox(height: AppSpacing.gap24),
                  DailyCompanionSection(now: _now),
                  const SizedBox(height: AppSpacing.gap24),
                  if (ChurchCalendar.principal(_now)
                      case final Celebration c) ...<Widget>[
                    _churchRow(c),
                    const SizedBox(height: AppSpacing.gap16),
                  ],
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
                  const SizedBox(height: AppSpacing.gap8),
                  for (final Hub h in Hub.values)
                    HubRow(
                      key: Key('today-hub-${h.name}'),
                      title: hubTitle(h),
                      subtitle: hubLine(h),
                      onTap: () => Navigator.of(
                        context,
                        rootNavigator: true,
                      ).push(HubScreen.route(h, now: _injectedNow)),
                    ),
                  const SizedBox(height: AppSpacing.gap32),
                  PrayerLibrarySection(key: _libraryKey),
                  const SizedBox(height: AppSpacing.gap16),
                  if (!Entitlement.instance.isComplete) ...<Widget>[
                    const SizedBox(height: AppSpacing.gap16),
                    _compareEntry(),
                  ],
                  const SizedBox(height: AppSpacing.gap24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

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
