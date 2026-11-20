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
import 'candle_screen.dart';
import 'main_shell.dart';
import 'prayer_detail_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, this.now});

  /// Injected in tests and screenshots so the seasonal card can be shown
  /// on a fixed calendar day.
  final DateTime? now;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  bool _checkingNote = false;

  @override
  void initState() {
    super.initState();
    Entitlement.instance.addListener(_maybeShowLegacyNote);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowLegacyNote());
  }

  @override
  void dispose() {
    Entitlement.instance.removeListener(_maybeShowLegacyNote);
    super.dispose();
  }

  /// The one-time thank-you for people who bought the app while it was paid.
  Future<void> _maybeShowLegacyNote() async {
    if (_checkingNote || !mounted) return;
    _checkingNote = true;
    try {
      final Entitlement entitlement = Entitlement.instance;
      if (!await entitlement.shouldShowLegacyNote() || !mounted) return;
      await entitlement.markLegacyNoteShown();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: const Text(AppStrings.completeTitle),
          content: const Text(AppStrings.legacyNote),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Thank you'),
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
                        const SizedBox(height: AppSpacing.gap24),
                        if (_prayerOfDay case final Prayer prayer) ...<Widget>[
                          const EyebrowLabel(AppStrings.secPotd),
                          const SizedBox(height: AppSpacing.gap8),
                          _prayerOfTheDay(prayer),
                          const SizedBox(height: AppSpacing.gap16),
                        ],
                        if (AdventChristmas.isInSeason(_now)) ...<Widget>[
                          const EyebrowLabel(AppStrings.eyebrowSeason),
                          const SizedBox(height: AppSpacing.gap8),
                          _adventCard(),
                          const SizedBox(height: AppSpacing.gap16),
                        ],
                        if (LentEaster.isInSeason(_now) &&
                            LentEaster.section() != null) ...<Widget>[
                          const EyebrowLabel(AppStrings.eyebrowSeason),
                          const SizedBox(height: AppSpacing.gap8),
                          _lentCard(),
                          const SizedBox(height: AppSpacing.gap16),
                        ],
                        SizedBox(
                          height: AppSpacing.hitTarget,
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context, rootNavigator: true)
                                .push(CandleScreen.route()),
                            child: Text(UiCopy.t('lightCandle')),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gap32),
                        const EyebrowLabel(AppStrings.secNeeds),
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
          Text(prayer.title, style: AppTextStyles.heading),
          const SizedBox(height: AppSpacing.gap6),
          Text(
            prayer.openingFragment,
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
      children: AppStrings.needs
          .map((String need) => NeedChip(need, onTap: () => _openSearch(need)))
          .toList(),
    );
  }
}
