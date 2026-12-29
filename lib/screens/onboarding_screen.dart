import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/entitlement.dart';
import '../core/trial.dart';
import '../core/app_text_styles.dart';
import '../core/app_refresh.dart';
import '../core/strings_123.dart';
import '../core/strings_124.dart';
import '../core/strings_128.dart';
import '../core/strings_130.dart';
import '../core/ui_copy.dart';
import '../data/app_storage.dart';
import '../data/app_analytics.dart';
import '../data/notification_prompts.dart';
import '../data/growth_session.dart';
import '../data/notification_service.dart';
import '../data/personalisation.dart';
import '../data/spiritual_days.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/primary_button.dart';
import 'trial_welcome_screen.dart';

/// How the first-run welcome ended.
enum OnboardingResult { startPraying, seeComplete, skipped }

/// The first open (1.3.0):
///
/// 1. A 30-second guided first prayer, before any offer or question.
/// 2. Three quick questions: what is on your heart, the preferred time of
///    day, and the favourite prayer type. Answers stay on the phone.
/// 3. "When will you pray?": the daily reminder is set at the chosen time,
///    and the notification permission is asked at that moment.
/// 4. Only then the existing trial offer (or the upgrade offer when the
///    trial is not available), which can always be closed.
///
/// Every step can be skipped. Skipping before the first prayer never leads
/// to an offer.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key, required this.count, this.offerTrial});

  /// Every prayer in the book (kept for callers; no longer shown here).
  final int count;

  /// Whether the 7-day trial can be offered (checked before the flow).
  final bool? offerTrial;

  static const int pageCount = 5;

  /// Shown as a full-screen page; system back counts as Skip.
  static Future<OnboardingResult> show(
    BuildContext context, {
    required int count,
    bool? offerTrial,
  }) async {
    GrowthSession.onboardingVisible = true;
    final OnboardingResult? r;
    try {
      r = await Navigator.of(context).push(
        MaterialPageRoute<OnboardingResult>(
          fullscreenDialog: true,
          settings: const RouteSettings(name: '/onboarding'),
          builder: (_) => OnboardingFlow(count: count, offerTrial: offerTrial),
        ),
      );
    } finally {
      GrowthSession.onboardingVisible = false;
    }
    return r ?? OnboardingResult.skipped;
  }

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

enum _Step { prayer, heart, timeOfDay, prayerType, when }

class _OnboardingFlowState extends State<OnboardingFlow> {
  _Step _step = _Step.prayer;
  bool _prayed = false;
  bool _busy = false;
  bool _finished = false;

  String? _heart;
  String? _timeOfDay;
  String? _type;
  String? _when;
  TimeOfDay _customTime =
      AppStorage.reminderTime ?? const TimeOfDay(hour: 20, minute: 0);

  void _finish(OnboardingResult r) {
    if (_finished) return;
    _finished = true;
    if (AppStorage.dailyOn == null) AppStorage.setDailyOn(false);
    AppAnalytics.trackOnce(
      'onboarding_completed',
      AnalyticsCategory.acquisition,
      properties: <String, Object>{'result': r.name},
    );
    Navigator.of(context).pop(r);
  }

  void _go(_Step s) => setState(() => _step = s);

  /// Skip: after the first prayer the gentle offer may still be shown;
  /// before it, nothing is offered.
  Future<void> _skip() async {
    if (_busy) return;
    if (_prayed) {
      await _offerThenFinish(OnboardingResult.skipped);
    } else {
      NotificationPrompts.recordOnboardingChoice(
        wantsReminder: NotificationPrompts.reminderOptedInAtOnboarding,
      );
      _finish(OnboardingResult.skipped);
    }
  }

  void _prayWithMe() {
    if (_prayed) return;
    SpiritualDays.record(DateTime.now());
    Personalisation.setFirstPrayerDone();
    setState(() => _prayed = true);
  }

  void _chooseHeart(String v) {
    Personalisation.setHeart(v);
    _heart = v;
    _go(_Step.timeOfDay);
  }

  void _chooseTimeOfDay(String v) {
    Personalisation.setTimeOfDay(v);
    _timeOfDay = v;
    _when ??= Personalisation.suggestedWhen(v);
    _go(_Step.prayerType);
  }

  void _chooseType(String v) {
    Personalisation.setPrayerType(v);
    _type = v;
    _go(_Step.when);
  }

  Future<void> _chooseCustomTime() async {
    final TimeOfDay? t = await showTimePicker(
      context: context,
      initialTime: _customTime,
    );
    if (!mounted) return;
    setState(() {
      if (t != null) _customTime = t;
      _when = 'custom';
    });
  }

  TimeOfDay get _chosenTime => _when == 'custom' || _when == null
      ? _customTime
      : Personalisation.prayWhenTimes[_when]!;

  String get _pledge {
    switch (_when) {
      case 'breakfast':
        return S130.t('pledge_breakfast');
      case 'lunch':
        return S130.t('pledge_lunch');
      case 'bed':
        return S130.t('pledge_bed');
      default:
        return S130.t('pledge_custom', <Object>[
          AppStrings.timeLabel(_customTime.hour, _customTime.minute),
        ]);
    }
  }

  /// Saves the chosen time as the daily reminder and asks for notification
  /// permission now, from this tap.
  Future<void> _saveWhen() async {
    if (_busy || _when == null) return;
    setState(() => _busy = true);
    Personalisation.setPrayWhen(_when!);
    AppStorage.setReminderTime(_chosenTime);
    NotificationPrompts.recordOnboardingChoice(wantsReminder: true);
    final NotificationService n = NotificationService.instance;
    NotificationPrompts.recordRequestShown(
      NotificationPromptPlacement.firstLaunch,
    );
    bool granted = false;
    try {
      granted = await n.requestPermission();
    } catch (_) {
      granted = false;
    }
    NotificationPrompts.recordOutcome(
      placement: NotificationPromptPlacement.firstLaunch,
      accepted: granted,
    );
    AppStorage.setDailyOn(granted);
    if (granted) {
      try {
        await n.reschedule();
      } catch (_) {
        // The schedule is rebuilt on the next launch or day change.
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await _offerThenFinish(OnboardingResult.startPraying);
  }

  Future<void> _notNow() async {
    if (_busy) return;
    if (_when != null) {
      Personalisation.setPrayWhen(_when!);
      AppStorage.setReminderTime(_chosenTime);
    }
    NotificationPrompts.recordOnboardingChoice(wantsReminder: false);
    AppStorage.setDailyOn(false);
    await _offerThenFinish(OnboardingResult.startPraying);
  }

  /// The existing trial offer, or the upgrade offer when the trial cannot
  /// be offered. Shown only after the first prayer, and skippable.
  Future<void> _offerThenFinish(OnboardingResult r) async {
    if (_prayed && mounted && !Entitlement.instance.isComplete) {
      if (widget.offerTrial ?? await TrialWelcomeScreen.shouldOffer()) {
        if (!mounted) return;
        await TrialWelcomeScreen.show(context);
      } else if (mounted && await _upgradeDue()) {
        if (!mounted) return;
        await PaywallSheet.show(context);
      }
    }
    if (!mounted) return;
    _finish(r);
  }

  Future<bool> _upgradeDue() async {
    // Only when the trial was never offered on this device, so nobody sees
    // two offers in a row.
    if (Trial.instance.offerSeen) return false;
    if (AppStorage.getFlag(_upgradeOfferedKey)) return false;
    AppStorage.setFlag(_upgradeOfferedKey, true);
    return true;
  }

  static const String _upgradeOfferedKey = 'cpl_onb_upgrade_offered_v1';

  void _chooseLanguage(String code) {
    if (UiCopy.code == code && AppStorage.uiLanguage == code) return;
    AppStorage.setUiLanguage(code);
    AppRefresh.bump();
    setState(() {});
  }

  Widget _quiet(String label, VoidCallback onTap, {required Key key}) {
    return Center(
      child: TextButton(
        key: key,
        onPressed: onTap,
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
        ),
      ),
    );
  }

  Widget _prayerStep() => _Page(
    key: const Key('onboarding-page-1'),
    icon: Icons.wb_sunny_outlined,
    eyebrow: S130.t('firstEyebrow'),
    title: S130.t('firstTitle'),
    body: S130.t('firstBody'),
    extra: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _LanguagePicker(selected: UiCopy.code, onSelected: _chooseLanguage),
        const SizedBox(height: AppSpacing.gap16),
        Container(
          key: const Key('onboarding-prayer'),
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.gap16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.hairline),
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                S128.t('obPrayerName').toUpperCase(),
                style: AppTextStyles.label.copyWith(color: AppColors.gilt),
              ),
              const SizedBox(height: AppSpacing.gap8),
              Text(S128.t('obPrayer'), style: AppTextStyles.prayerBody),
            ],
          ),
        ),
        if (_prayed) ...<Widget>[
          const SizedBox(height: AppSpacing.gap16),
          Row(
            key: const Key('onboarding-lit'),
            children: <Widget>[
              const _FirstCandle(),
              const SizedBox(width: AppSpacing.gap12),
              Expanded(
                child: Text(
                  '${S130.t('prayedThanks')} ${S128.t('obLit')}',
                  style: AppTextStyles.body,
                ),
              ),
            ],
          ),
        ],
      ],
    ),
    actions: <Widget>[
      if (!_prayed)
        PrimaryButton(
          key: const Key('onboarding-pray'),
          expand: true,
          label: S130.t('prayWithMe'),
          onPressed: _prayWithMe,
        )
      else
        PrimaryButton(
          key: const Key('onboarding-continue'),
          expand: true,
          label: S130.t('continueLabel'),
          onPressed: () => _go(_Step.heart),
        ),
    ],
  );

  Widget _question({
    required Key key,
    required IconData icon,
    required String title,
    String? body,
    required List<String> options,
    required String prefix,
    required String? selected,
    required ValueChanged<String> onChoose,
    required int step,
  }) => _Page(
    key: key,
    icon: icon,
    eyebrow: S130.t('stepOf', <Object>[step, 3]),
    title: title,
    body: body,
    extra: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final String o in options)
          _Choice(
            key: Key('onboarding-$prefix-$o'),
            label: S130.t('${prefix}_$o'),
            selected: selected == o,
            onTap: () => onChoose(o),
          ),
      ],
    ),
    actions: const <Widget>[],
  );

  Widget _whenStep() => _Page(
    key: const Key('onboarding-when'),
    icon: Icons.notifications_none,
    title: S130.t('whenTitle'),
    body: S130.t('whenBody'),
    bodyKey: const Key('onboarding-reminder-explainer'),
    extra: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final String o in Personalisation.prayWhens)
          _Choice(
            key: Key('onboarding-when-$o'),
            label: o == 'custom' && _when == 'custom'
                ? '${S130.t('when_custom')} · ${AppStrings.timeLabel(_customTime.hour, _customTime.minute)}'
                : S130.t('when_$o'),
            selected: _when == o,
            onTap: o == 'custom'
                ? _chooseCustomTime
                : () => setState(() => _when = o),
          ),
        if (_when != null) ...<Widget>[
          const SizedBox(height: AppSpacing.gap8),
          Text(
            _pledge,
            key: const Key('onboarding-pledge'),
            style: AppTextStyles.body.copyWith(color: AppColors.gilt),
          ),
        ],
      ],
    ),
    actions: <Widget>[
      PrimaryButton(
        key: const Key('onboarding-remind'),
        expand: true,
        label: S130.t('saveTime'),
        onPressed: _when == null || _busy ? null : _saveWhen,
      ),
      _quiet(S130.t('notNow'), _notNow, key: const Key('onboarding-not-now')),
    ],
  );

  @override
  Widget build(BuildContext context) {
    // Keep the stored answers in view if the person steps back.
    _heart ??= Personalisation.heart;
    _timeOfDay ??= Personalisation.timeOfDay;
    _type ??= Personalisation.prayerType;
    final Widget page = switch (_step) {
      _Step.prayer => _prayerStep(),
      _Step.heart => _question(
        key: const Key('onboarding-heart'),
        icon: Icons.favorite_border,
        title: S130.t('heartTitle'),
        body: S130.t('heartBody'),
        options: Personalisation.hearts,
        prefix: 'heart',
        selected: _heart,
        onChoose: _chooseHeart,
        step: 1,
      ),
      _Step.timeOfDay => _question(
        key: const Key('onboarding-time-of-day'),
        icon: Icons.schedule,
        title: S130.t('timeTitle'),
        options: Personalisation.timesOfDay,
        prefix: 'time',
        selected: _timeOfDay,
        onChoose: _chooseTimeOfDay,
        step: 2,
      ),
      _Step.prayerType => _question(
        key: const Key('onboarding-prayer-type'),
        icon: Icons.menu_book_outlined,
        title: S130.t('typeTitle'),
        options: Personalisation.prayerTypes,
        prefix: 'type',
        selected: _type,
        onChoose: _chooseType,
        step: 3,
      ),
      _Step.when => _whenStep(),
    };
    return Scaffold(
      key: const Key('onboarding'),
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gap8,
                ),
                child: TextButton(
                  key: const Key('onboarding-skip'),
                  onPressed: _skip,
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: Text(
                    S123.t('obSkip'),
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.greyWarm,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: MediaQuery.of(context).disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                child: page,
              ),
            ),
            _Dots(index: _step.index, count: _Step.values.length),
            const SizedBox(height: AppSpacing.gap16),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(AppSpacing.radiusCard);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.gap8),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? AppColors.gilt : AppColors.hairline,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gap16,
                  vertical: AppSpacing.gap12,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(label, style: AppTextStyles.body),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({
    super.key,
    required this.icon,
    required this.title,
    required this.actions,
    this.eyebrow,
    this.body,
    this.bodyKey,
    this.extra,
  });

  final IconData icon;
  final String? eyebrow;
  final String title;
  final String? body;
  final Key? bodyKey;
  final Widget? extra;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) =>
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePadding + AppSpacing.gap8,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const SizedBox(height: AppSpacing.gap24),
                      Icon(icon, size: 32, color: AppColors.gilt),
                      const SizedBox(height: AppSpacing.gap16),
                      if (eyebrow != null) ...<Widget>[
                        Text(
                          eyebrow!.toUpperCase(),
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.greyWarm,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gap8),
                      ],
                      Text(title, style: AppTextStyles.title),
                      if (body != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.gap12),
                        Text(body!, key: bodyKey, style: AppTextStyles.body),
                      ],
                      if (extra != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.gap16),
                        extra!,
                      ],
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const SizedBox(height: AppSpacing.gap24),
                      ...actions,
                      const SizedBox(height: AppSpacing.gap8),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: S123.t('obPage', <Object>[index + 1, count]),
      child: ExcludeSemantics(
        child: Row(
          key: const Key('onboarding-dots'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (int i = 0; i < count; i++)
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == index ? AppColors.gilt : AppColors.hairline,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A small lit candle, drawn quietly in the app's colours.
class _FirstCandle extends StatelessWidget {
  const _FirstCandle();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.local_fire_department, size: 22, color: AppColors.gilt),
          Container(
            width: 10,
            height: 26,
            decoration: BoxDecoration(
              color: AppColors.paper,
              border: Border.all(color: AppColors.hairline),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Five quiet text choices in each language's own name. The chosen one is
/// gilt and underlined; nothing else changes on the screen.
class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: S124.t('obLanguageHint'),
      child: Column(
        key: const Key('onboarding-language'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            S124.t('obLanguage').toUpperCase(),
            style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
          ),
          const SizedBox(height: AppSpacing.gap4),
          Wrap(
            spacing: AppSpacing.gap4,
            children: <Widget>[
              for (final MapEntry<String, String> l
                  in S124.languageNames.entries)
                Semantics(
                  button: true,
                  selected: l.key == selected,
                  child: TextButton(
                    key: Key('onboarding-lang-${l.key}'),
                    onPressed: () => onSelected(l.key),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gap8,
                      ),
                    ),
                    child: Text(
                      l.value,
                      style: AppTextStyles.label.copyWith(
                        color: l.key == selected
                            ? AppColors.gilt
                            : AppColors.inkSoft,
                        fontWeight: l.key == selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        decoration: l.key == selected
                            ? TextDecoration.underline
                            : TextDecoration.none,
                        decorationColor: AppColors.gilt,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
