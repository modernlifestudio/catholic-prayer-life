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
                Text(welcome.title, style: AppTextStyles.heading),
                const SizedBox(height: 4),
                Text(welcome.body, style: AppTextStyles.secondary),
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
                        welcome.actionLabel,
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
                      child: Text('Dismiss', style: AppTextStyles.meta),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.gap16),
        ],

        // 1. Today's Daily Prayer (2–5 min complete devotion, free)
        const EyebrowLabel('TODAY’S DAILY PRAYER'),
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
                        ? '${daily.theme} · Prayed today'
                        : '${daily.theme} · 2–5 min',
                    style: AppTextStyles.meta.copyWith(color: AppColors.gilt),
                  ),
                  const SizedBox(height: 4),
                  Text(daily.title, style: AppTextStyles.heading),
                  const SizedBox(height: 4),
                  Text(
                    daily.dailyIntention,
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
        const EyebrowLabel('PRAY THROUGH THE DAY'),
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
        const EyebrowLabel('SCRIPTURE OF THE DAY'),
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
                    scripture.ref,
                    style: AppTextStyles.meta.copyWith(color: AppColors.gilt),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '“${scripture.text}”',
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
        const EyebrowLabel('GUIDED PRAYER JOURNEY'),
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
                        ? 'Day ${activeProg.progress.nextDay(activeProg.programme.totalDays)} of ${activeProg.programme.totalDays}'
                        : '15 guided Catholic journeys',
                    style: AppTextStyles.meta.copyWith(color: AppColors.gilt),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activeProg != null
                        ? activeProg.programme.title
                        : 'Start a Guided Prayer Programme',
                    style: AppTextStyles.heading,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activeProg != null
                        ? activeProg.programme.subtitle
                        : 'Seven Days with Jesus, Seven Days with Mary, Nine Days of Hope and more.',
                    style: AppTextStyles.secondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.gap16),

        // 5. Saint of the Day
        const EyebrowLabel('SAINT OF THE DAY'),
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
                    'Feast: ${saint.feastLabel}',
                    style: AppTextStyles.meta.copyWith(color: AppColors.gilt),
                  ),
                  const SizedBox(height: 4),
                  Text(saint.name, style: AppTextStyles.heading),
                  const SizedBox(height: 4),
                  Text(
                    saint.patronage,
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
                  Text('Personal Prayer Journey', style: AppTextStyles.heading),
                  const SizedBox(height: 2),
                  Text(
                    'Ongoing intentions, answered prayers and prayer history',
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
    PrayerTimeSlot.morning => completed ? 'Morning ✓' : 'Morning',
    PrayerTimeSlot.midday => completed ? 'Midday ✓' : 'Midday',
    PrayerTimeSlot.evening => completed ? 'Evening ✓' : 'Evening',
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
