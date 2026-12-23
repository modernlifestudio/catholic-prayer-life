import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../data/daily_prayer.dart';
import '../data/guided_programmes.dart';
import '../data/reengagement.dart';
import '../data/saints_catalog.dart';
import '../data/scripture_daily.dart';
import '../screens/daily_prayer_screen.dart';
import '../screens/prayer_journey_screen.dart';
import '../screens/programmes_screen.dart';
import '../screens/saint_screen.dart';
import '../screens/scripture_screen.dart';
import '../screens/time_of_day_prayer_screen.dart';
import 'app_card.dart';
import 'eyebrow_label.dart';
import '../data/daily_use_l10n.dart';

/// Clean, uncluttered Daily Companion section for the Home (Today) screen
/// (Phases 3, 4, 5, 6, 8, 9, 10, 12). Designed to stay overflow-free even at
/// 3.0x accessibility text scaling.
class DailyCompanionSection extends StatefulWidget {
  const DailyCompanionSection({super.key, required this.now});

  final DateTime now;

  @override
  State<DailyCompanionSection> createState() => _DailyCompanionSectionState();
}

class _DailyCompanionSectionState extends State<DailyCompanionSection> {
  Future<void> _push(Route<void> route) async {
    await Navigator.of(context, rootNavigator: true).push(route);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final DateTime day = widget.now;
    final DailyPrayerEntry daily = DailyPrayerService.forDay(day);
    final bool dailyDone = DailyPrayerService.isDailyCompleted(day);
    final PrayerTimeSlot suggestedSlot = DailyPrayerService.currentSlot(day);
    final DailyScriptureEntry scripture = ScriptureDailyService.forDay(day);
    final SaintEntry saint = SaintsCatalog.forDay(day);
    final activeProg = GuidedProgrammes.active();
    final ReengagementMessage? welcome = ReengagementService.inAppBanner(day);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (welcome != null) ...<Widget>[
          AppCard(
            key: const Key('today-reengagement-card'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(DailyUseL10n.t(welcome.title), style: AppTextStyles.heading),
                const SizedBox(height: 4),
                Text(DailyUseL10n.t(welcome.body), style: AppTextStyles.secondary),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    TextButton(
                      onPressed: () {
                        ReengagementService.dismissBanner(day);
                        if (welcome.payload == 'open:programmes') {
                          _push(ProgrammesScreen.route(now: day));
                        } else {
                          _push(DailyPrayerScreen.route(now: day));
                        }
                      },
                      child: Text(
                        DailyUseL10n.t(welcome.actionLabel),
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.gilt,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ReengagementService.dismissBanner(day);
                        setState(() {});
                      },
                      child: Text(DailyUseL10n.t('Dismiss'), style: AppTextStyles.meta),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.gap16),
        ],

        // 1. Today's Daily Prayer (2–5 min complete devotion, free)
        EyebrowLabel(DailyUseL10n.t('TODAY’S DAILY PRAYER')),
        const SizedBox(height: AppSpacing.gap8),
        InkWell(
          key: const Key('today-daily-prayer-card'),
          onTap: () => _push(DailyPrayerScreen.route(now: day)),
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          child: SizedBox(
            width: double.infinity,
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    dailyDone
                        ? DailyUseL10n.f('{0} · Prayed today', <Object>[DailyUseL10n.t(daily.theme)])
                        : DailyUseL10n.f('{0} · 2–5 min', <Object>[DailyUseL10n.t(daily.theme)]),
                    style: AppTextStyles.meta.copyWith(color: AppColors.gilt),
                  ),
                  const SizedBox(height: 4),
                  Text(DailyUseL10n.t(daily.title), style: AppTextStyles.heading),
                  const SizedBox(height: 4),
                  Text(
                    DailyUseL10n.t(daily.dailyIntention),
                    style: AppTextStyles.secondary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.gap16),

        // 2. Morning, Midday & Evening Prayer quick access
        EyebrowLabel(DailyUseL10n.t('PRAY THROUGH THE DAY')),
        const SizedBox(height: AppSpacing.gap8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final PrayerTimeSlot slot in PrayerTimeSlot.values)
              _SlotChip(
                slot: slot,
                highlighted: slot == suggestedSlot,
                completed: DailyPrayerService.isSlotCompleted(slot, day),
                onTap: () => _push(TimeOfDayPrayerScreen.route(slot, now: day)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.gap16),

        // 3. Daily Scripture
        EyebrowLabel(DailyUseL10n.t('SCRIPTURE OF THE DAY')),
        const SizedBox(height: AppSpacing.gap8),
        InkWell(
          key: const Key('today-scripture-card'),
          onTap: () => _push(ScriptureScreen.route(now: day)),
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          child: SizedBox(
            width: double.infinity,
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    DailyUseL10n.ref(scripture.ref),
                    style: AppTextStyles.meta.copyWith(color: AppColors.gilt),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '“${DailyUseL10n.t(scripture.text)}”',
                    style: AppTextStyles.excerpt,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.gap16),

        // 4. Current Guided Prayer Journey
        EyebrowLabel(DailyUseL10n.t('GUIDED PRAYER JOURNEY')),
        const SizedBox(height: AppSpacing.gap8),
        InkWell(
          key: const Key('today-programme-card'),
          onTap: () => _push(
            activeProg != null
                ? ProgrammeDetailScreen.route(activeProg.programme.id, now: day)
                : ProgrammesScreen.route(now: day),
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          child: SizedBox(
            width: double.infinity,
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    activeProg != null
                        ? DailyUseL10n.f('Day {0} of {1}', <Object>[activeProg.progress.nextDay(activeProg.programme.totalDays), activeProg.programme.totalDays])
                        : DailyUseL10n.t('15 guided Catholic journeys'),
                    style: AppTextStyles.meta.copyWith(color: AppColors.gilt),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activeProg != null
                        ? DailyUseL10n.t(activeProg.programme.title)
                        : DailyUseL10n.t('Start a Guided Prayer Programme'),
                    style: AppTextStyles.heading,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activeProg != null
                        ? DailyUseL10n.t(activeProg.programme.subtitle)
                        : DailyUseL10n.t('Seven Days with Jesus, Seven Days with Mary, Nine Days of Hope and more.'),
                    style: AppTextStyles.secondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.gap16),

        // 5. Saint of the Day
        EyebrowLabel(DailyUseL10n.t('SAINT OF THE DAY')),
        const SizedBox(height: AppSpacing.gap8),
        InkWell(
          key: const Key('today-saint-card'),
          onTap: () => _push(SaintScreen.route(now: day)),
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          child: SizedBox(
            width: double.infinity,
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    DailyUseL10n.f('Feast: {0}', <Object>[DailyUseL10n.t(saint.feastLabel)]),
                    style: AppTextStyles.meta.copyWith(color: AppColors.gilt),
                  ),
                  const SizedBox(height: 4),
                  Text(DailyUseL10n.t(saint.name), style: AppTextStyles.heading),
                  const SizedBox(height: 4),
                  Text(
                    DailyUseL10n.t(saint.patronage),
                    style: AppTextStyles.secondary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.gap12),

        // 6. Personal Prayer Journey Dashboard shortcut
        InkWell(
          key: const Key('today-journey-link'),
          onTap: () => _push(PrayerJourneyScreen.route(now: day)),
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          child: SizedBox(
            width: double.infinity,
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(DailyUseL10n.t('Personal Prayer Journey'), style: AppTextStyles.heading),
                  const SizedBox(height: 2),
                  Text(
                    DailyUseL10n.t('Ongoing intentions, answered prayers and prayer history'),
                    style: AppTextStyles.secondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.slot,
    required this.highlighted,
    required this.completed,
    required this.onTap,
  });

  final PrayerTimeSlot slot;
  final bool highlighted;
  final bool completed;
  final VoidCallback onTap;

  String get _label => switch (slot) {
    PrayerTimeSlot.morning => completed ? '${DailyUseL10n.t('Morning')} ✓' : DailyUseL10n.t('Morning'),
    PrayerTimeSlot.midday => completed ? '${DailyUseL10n.t('Midday')} ✓' : DailyUseL10n.t('Midday'),
    PrayerTimeSlot.evening => completed ? '${DailyUseL10n.t('Evening')} ✓' : DailyUseL10n.t('Evening'),
  };

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: Key('today-slot-${slot.name}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.hitTarget),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: highlighted
              ? AppColors.gilt.withValues(alpha: 0.14)
              : AppColors.ivory,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          border: Border.all(
            color: highlighted ? AppColors.gilt : AppColors.hairline,
          ),
        ),
        child: Text(
          _label,
          style: AppTextStyles.label.copyWith(
            color: completed ? AppColors.gilt : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
