part of 'today_screen.dart';

class PrayScreen extends StatefulWidget {
  const PrayScreen({super.key, this.now});

  final DateTime? now;

  @override
  State<PrayScreen> createState() => _PrayScreenState();
}

class _PrayScreenState extends State<PrayScreen>
    with _PraySections<PrayScreen> {
  @override
  final GlobalKey _libraryKey = GlobalKey();

  @override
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
}
