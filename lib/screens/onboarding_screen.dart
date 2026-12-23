import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/app_refresh.dart';
import '../core/strings_123.dart';
import '../core/strings_124.dart';
import '../core/strings_128.dart';
import '../core/ui_copy.dart';
import '../data/app_storage.dart';
import '../data/app_analytics.dart';
import '../data/notification_prompts.dart';
import '../data/notification_service.dart';
import '../data/spiritual_days.dart';
import '../widgets/primary_button.dart';
import '../widgets/settings_row.dart';
import '../widgets/soft_prompt_dialog.dart';

/// How the first-run welcome ended.
enum OnboardingResult { startPraying, seeComplete, skipped }

/// The first-run welcome (1.2.3): three short screens, each skippable.
///
/// 1. A prayer for every moment, with exactly what is free. The main
///    button is "Start praying"; nothing here asks for money.
/// 2. A prayer for every need. "See Prayer Life Complete" is a quiet link.
/// 3. Everyday prayer: a gentle morning reminder, explained before iOS asks
///    for permission, at a time the person can change. "Not now" leaves
///    every reminder off.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key, required this.count});

  /// Every prayer in the book (for the free-tier line).
  final int count;

  static const int pageCount = 3;

  /// Shown as a full-screen page; system back counts as Skip.
  static Future<OnboardingResult> show(
    BuildContext context, {
    required int count,
  }) async {
    final OnboardingResult? r = await Navigator.of(context).push(
      MaterialPageRoute<OnboardingResult>(
        fullscreenDialog: true,
        settings: const RouteSettings(name: '/onboarding'),
        builder: (_) => OnboardingFlow(count: count),
      ),
    );
    return r ?? OnboardingResult.skipped;
  }

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _pages = PageController();
  int _page = 0;
  TimeOfDay _time =
      AppStorage.reminderTime ?? NotificationService.defaultReminderTime;
  bool _busy = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _finish(OnboardingResult r) {
    // Nothing is switched on by default: only "Remind me" turns on the
    // morning reminder.
    if (AppStorage.dailyOn == null) AppStorage.setDailyOn(false);
    AppAnalytics.trackOnce(
      'onboarding_completed',
      AnalyticsCategory.acquisition,
      properties: <String, Object>{'result': r.name},
    );
    Navigator.of(context).pop(r);
  }

  void _next() {
    if (MediaQuery.of(context).disableAnimations) {
      _pages.jumpToPage(_page + 1);
      return;
    }
    _pages.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  Future<void> _pickTime() async {
    final TimeOfDay? t = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (t != null && mounted) setState(() => _time = t);
  }

  Future<void> _remind() async {
    if (_busy) return;
    setState(() => _busy = true);
    // The screen itself is the explanation, so iOS is asked straight away.
    NotificationPrompts.recordRequestShown(
      NotificationPromptPlacement.firstLaunch,
    );
    final bool granted = await SoftPromptDialog.ensurePermission(
      context,
      explained: true,
    );
    NotificationPrompts.recordOutcome(
      placement: NotificationPromptPlacement.firstLaunch,
      accepted: granted,
      state: granted
          ? NotificationPermissionState.authorized
          : NotificationPermissionState.denied,
    );
    if (!mounted) return;
    if (granted) {
      AppStorage.setReminderTime(_time);
      AppStorage.setDailyOn(true);
      await NotificationService.instance.reschedule();
    } else {
      AppStorage.setDailyOn(false);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _finish(OnboardingResult.startPraying);
  }

  void _notNow() {
    NotificationService.instance.declineForSession();
    NotificationPrompts.recordOutcome(
      placement: NotificationPromptPlacement.firstLaunch,
      accepted: false,
      state: NotificationPermissionState.notDetermined,
    );
    AppStorage.setDailyOn(false);
    _finish(OnboardingResult.startPraying);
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

  /// 1.2.4: the app language, chosen on the first screen. Saved the same
  /// way as Settings > Language, and the whole app switches at once.
  void _chooseLanguage(String code) {
    if (UiCopy.code == code && AppStorage.uiLanguage == code) return;
    AppStorage.setUiLanguage(code);
    AppRefresh.bump();
    setState(() {});
  }

  /// 1.2.3: the first screen is a short prayer and the first candle in
  /// the Candle sanctuary, before Prayer Life Complete is ever mentioned.
  bool _lit = false;

  void _lightFirstCandle() {
    if (_lit) return;
    SpiritualDays.record(DateTime.now());
    setState(() => _lit = true);
  }

  Widget _firstPrayer() => Column(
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
      if (_lit) ...<Widget>[
        const SizedBox(height: AppSpacing.gap16),
        Row(
          key: const Key('onboarding-lit'),
          children: <Widget>[
            const _FirstCandle(),
            const SizedBox(width: AppSpacing.gap12),
            Expanded(
              child: Text(S128.t('obLit'), style: AppTextStyles.body),
            ),
          ],
        ),
      ],
    ],
  );

  Widget _page1() => _Page(
    key: const Key('onboarding-page-1'),
    icon: Icons.wb_sunny_outlined,
    title: S128.t('obFirstTitle'),
    body: S128.t('obFirstBody'),
    extra: _firstPrayer(),
    actions: <Widget>[
      if (!_lit)
        PrimaryButton(
          key: const Key('onboarding-light'),
          expand: true,
          label: S128.t('obLight'),
          onPressed: _lightFirstCandle,
        )
      else
        PrimaryButton(
          key: const Key('onboarding-continue'),
          expand: true,
          label: S128.t('obContinue'),
          onPressed: _next,
        ),
      _quiet(S123.t('obNext'), _next, key: const Key('onboarding-next-1')),
    ],
  );

  Widget _page2() => _Page(
    key: const Key('onboarding-page-2'),
    icon: Icons.menu_book_outlined,
    title: S123.t('ob2Title'),
    body: S123.t('ob2Body'),
    extra: Text(
      AppStrings.onboardBody(widget.count),
      key: const Key('onboarding-free'),
      style: AppTextStyles.secondary,
    ),
    actions: <Widget>[
      PrimaryButton(
        key: const Key('onboarding-next-2'),
        expand: true,
        label: S123.t('obNext'),
        onPressed: _next,
      ),
      _quiet(
        AppStrings.onboardStart,
        () => _finish(OnboardingResult.startPraying),
        key: const Key('onboarding-start'),
      ),
      _quiet(
        AppStrings.onboardSee,
        () => _finish(OnboardingResult.seeComplete),
        key: const Key('onboarding-see'),
      ),
    ],
  );

  Widget _page3() => _Page(
    key: const Key('onboarding-page-3'),
    icon: Icons.notifications_none,
    title: S123.t('ob3Title'),
    body: S123.t('ob3Body'),
    bodyKey: const Key('onboarding-reminder-explainer'),
    extra: SettingsRow(
      AppStrings.rowReminder,
      key: const Key('onboarding-time'),
      onTap: _pickTime,
      trailing: SettingsValue(
        AppStrings.timeLabel(_time.hour, _time.minute),
        chevron: true,
      ),
    ),
    actions: <Widget>[
      PrimaryButton(
        key: const Key('onboarding-remind'),
        expand: true,
        label: S123.t('obRemindYes'),
        onPressed: _busy ? null : _remind,
      ),
      _quiet(
        AppStrings.prePromptNo,
        _notNow,
        key: const Key('onboarding-not-now'),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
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
                  onPressed: () => _finish(OnboardingResult.skipped),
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
              child: PageView(
                controller: _pages,
                onPageChanged: (int p) => setState(() => _page = p),
                children: <Widget>[_page1(), _page2(), _page3()],
              ),
            ),
            _Dots(index: _page, count: OnboardingFlow.pageCount),
            const SizedBox(height: AppSpacing.gap16),
          ],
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
    required this.body,
    required this.actions,
    this.bodyKey,
    this.extra,
  });

  final IconData icon;
  final String title;
  final String body;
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
                      Text(title, style: AppTextStyles.title),
                      const SizedBox(height: AppSpacing.gap12),
                      Text(body, key: bodyKey, style: AppTextStyles.body),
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
                      actions.first,
                      const SizedBox(height: AppSpacing.gap8),
                      ...actions.skip(1),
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
