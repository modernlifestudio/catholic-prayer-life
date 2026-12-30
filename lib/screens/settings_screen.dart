import 'package:catholic_prayer/screens/contact_screen.dart';
import '../core/strings_128.dart';
import '../core/strings_trial.dart';
import '../core/trial.dart';
import 'complete_compare_screen.dart';
import 'package:catholic_prayer/screens/privacy_screen.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_colors.dart';
import '../core/entitlement.dart';
import '../core/subscription_strings.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/primary_button.dart';
import '../core/app_refresh.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/text_scale_controller.dart';
import '../core/ui_copy.dart';
import '../core/icloud_copy.dart';
import '../core/strings_124.dart';
import '../data/cloud_sync.dart';
import '../data/app_storage.dart';
import '../data/prayer_repository.dart';
import '../core/s12.dart';
import '../core/strings_123.dart';
import 'reminders_screen.dart';
import 'my_dates_screen.dart';
import '../core/strings_125.dart';
import '../core/strings_130b.dart';
import '../data/prayer_chain.dart';
import '../core/strings_126.dart';
import '../core/strings_127.dart';
import 'invite_screen.dart';
import '../data/widget_sync.dart';
import '../widgets/lent_daily.dart';
import 'info_screen.dart';
import 'plans_screen.dart';
import '../widgets/app_switch.dart';
import '../widgets/back_button_row.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/home_indicator.dart';
import '../widgets/settings_row.dart';
import '../widgets/email_updates.dart';
import '../core/email_strings.dart';
import '../data/email_updates.dart';
import '../data/newsletter.dart';
import '../widgets/text_size_stepper.dart';
import '../v12/extras.dart';
import '../v12/strings.dart';
import '../data/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// "2 on" or "Off" beside the Reminders row.
  String? _remindersSummary;

  @override
  void initState() {
    super.initState();
    _readReminders();
    Entitlement.instance.addListener(_onEntitlement);
  }

  Future<void> _readReminders() async {
    final String summary = await RemindersScreen.summary();
    if (mounted) setState(() => _remindersSummary = summary);
  }

  Future<void> _openReminders() async {
    await Navigator.of(context).push(RemindersScreen.route());
    await _readReminders();
  }

  @override
  void dispose() {
    Entitlement.instance.removeListener(_onEntitlement);
    super.dispose();
  }

  void _onEntitlement() {
    if (mounted) setState(() {});
  }

  bool _restoring = false;

  Future<void> _restore() async {
    if (_restoring) return;
    setState(() => _restoring = true);
    final bool ok = await Entitlement.instance.restore();
    if (!mounted) return;
    setState(() => _restoring = false);
    if (ok) {
      showAppSnackBar(context, AppStrings.restoreSuccess);
    } else {
      await showDialog<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          content: Text(AppStrings.restoreNothing),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
            ),
          ],
        ),
      );
    }
  }

  List<Widget> _completeGroup() {
    final Entitlement entitlement = Entitlement.instance;
    final String? price = entitlement.displayPrice;
    return <Widget>[
      EyebrowLabel(AppStrings.groupComplete),
      const SizedBox(height: AppSpacing.gap8),
      if (entitlement.hasActiveSubscription && !entitlement.ownsForGood)
        SettingsRow(
          AppStrings.completeTitle,
          key: const Key('settings-subscription'),
          subtitle: SubscriptionStrings.t('active'),
          onTap: () => PaywallSheet.show(context),
        )
      else if (entitlement.isComplete && !entitlement.ownsForGood)
        // 1.2.5: inside the 7-day free trial; unlocking is still offered.
        AppCard(
          key: const Key('settings-trial-card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(AppStrings.completeTitle, style: AppTextStyles.heading),
              const SizedBox(height: AppSpacing.gap6),
              Text(
                Trial.instance.daysLeft == 1
                    ? STrial.t('left1')
                    : STrial.t('left', <Object>[Trial.instance.daysLeft]),
                key: const Key('settings-trial-left'),
                style: AppTextStyles.labelStrong.copyWith(
                  color: AppColors.gilt,
                ),
              ),
              const SizedBox(height: AppSpacing.gap12),
              PrimaryButton(
                key: const Key('settings-unlock'),
                expand: true,
                label: AppStrings.unlockAllOnce(
                  PrayerRepository.uniquePrayerCount,
                  AppStrings.displayPriceOrFallback(price),
                ),
                onPressed: () => PaywallSheet.show(context),
              ),
            ],
          ),
        )
      else if (entitlement.isComplete)
        SettingsRow(
          AppStrings.completeTitle,
          trailing: Text(
            AppStrings.completeUnlocked,
            style: AppTextStyles.settingsValue,
          ),
        )
      else
        AppCard(
          key: const Key('settings-complete-card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(AppStrings.completeTitle, style: AppTextStyles.heading),
              const SizedBox(height: AppSpacing.gap12),
              PrimaryButton(
                key: const Key('settings-unlock'),
                expand: true,
                label: AppStrings.unlockAllOnce(
                  PrayerRepository.uniquePrayerCount,
                  AppStrings.displayPriceOrFallback(price),
                ),
                onPressed: () => PaywallSheet.show(context),
              ),
            ],
          ),
        ),
      SettingsRow(
        S128.t('compareTitle'),
        key: const Key('settings-compare'),
        onTap: () => Navigator.of(
          context,
          rootNavigator: true,
        ).push(CompleteCompareScreen.route()),
      ),
      SettingsRow(
        AppStrings.restorePurchases,
        key: const Key('settings-restore'),
        enabled: !_restoring,
        onTap: _restore,
      ),
      const SizedBox(height: AppSpacing.gap32),
    ];
  }

  void _openInfo(String title, List<String> paragraphs) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InfoScreen(title: title, paragraphs: paragraphs),
      ),
    );
  }

  void _openPrivacyPolicy() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => PrivacyScreen()));
  }

  void _openContact() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => ContactScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final TextScaleController textScale = TextScaleScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            BackButtonRow(
              AppStrings.backToday,
              onTap: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding,
                  AppSpacing.pagePadding,
                  AppSpacing.pagePadding,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(AppStrings.settingsTitle, style: AppTextStyles.title),
                    const SizedBox(height: AppSpacing.gap24),
                    ..._completeGroup(),
                    EyebrowLabel(AppStrings.groupReading),
                    const SizedBox(height: AppSpacing.gap4),
                    SettingsRow(
                      AppStrings.rowTextSize,
                      tall: true,
                      trailing: TextSizeStepper(
                        step: textScale.step,
                        steps: TextScaleController.stepCount,
                        onChanged: (int s) => textScale.step = s,
                      ),
                    ),
                    SettingsRow(
                      S123.t('remindersTitle'),
                      key: const Key('reminders-row'),
                      onTap: _openReminders,
                      trailing: SettingsValue(
                        _remindersSummary ?? '',
                        chevron: true,
                      ),
                    ),
                    LentFridayReminderSetting(onChanged: _readReminders),
                    // 1.3.0: hide the gentle prayer chain on Today.
                    SettingsRow(
                      S130b.t('chainShow'),
                      key: const Key('prayer-chain-row'),
                      subtitle: S130b.t('chainShowSub'),
                      onTap: () => _setChainShown(!PrayerChain.shown),
                      trailing: AppSwitch(
                        key: const Key('prayer-chain-switch'),
                        value: PrayerChain.shown,
                        onChanged: _setChainShown,
                      ),
                    ),
                    SettingsRow(
                      S125.t('myDates'),
                      key: const Key('my-dates-row'),
                      subtitle: S125.t('myDatesSub'),
                      onTap: () =>
                          Navigator.of(context).push(MyDatesScreen.route()),
                      trailing: const SettingsValue('', chevron: true),
                    ),
                    const SizedBox(height: AppSpacing.gap32),
                    EyebrowLabel(UiCopy.t('groupPlans')),
                    const SizedBox(height: AppSpacing.gap4),
                    SettingsRow(
                      UiCopy.t('appearance'),
                      trailing: SettingsValue(_appearanceLabel()),
                      onTap: _pickAppearance,
                    ),
                    SettingsRow(
                      UiCopy.t('language'),
                      trailing: SettingsValue(_languageLabel()),
                      onTap: _pickLanguage,
                    ),
                    SettingsRow(
                      S126.t('widgetRow'),
                      key: const Key('widget-prayer-row'),
                      trailing: SettingsValue(
                        WidgetSync.choiceLabel(WidgetSync.choice),
                      ),
                      onTap: _pickWidgetPrayer,
                    ),
                    SettingsRow(
                      UiCopy.t('voice'),
                      trailing: SettingsValue(_paceLabel()),
                      onTap: _pickPace,
                    ),
                    SettingsRow(
                      V12.t('voiceNatural'),
                      key: const Key('natural-voice-row'),
                      subtitle: V12.t('voiceNaturalSub'),
                      onTap: () => _setNaturalVoice(!AppStorage.naturalVoice),
                      trailing: AppSwitch(
                        value: AppStorage.naturalVoice,
                        onChanged: _setNaturalVoice,
                      ),
                    ),
                    ListenableBuilder(
                      listenable: CloudSync.instance,
                      builder: (BuildContext context, _) => SettingsRow(
                        ICloudCopy.row,
                        key: const Key('icloud-row'),
                        subtitle: CloudSync.instance.tooLarge.isEmpty
                            ? ICloudCopy.sub
                            : '${ICloudCopy.sub}\n${ICloudCopy.tooLarge}',
                        onTap: () =>
                            CloudSync.instance.setEnabled(!CloudSync.enabled),
                        trailing: AppSwitch(
                          key: const Key('icloud-switch'),
                          value: CloudSync.enabled,
                          onChanged: CloudSync.instance.setEnabled,
                        ),
                      ),
                    ),
                    // 1.2.4: what happens on delete or a new iPhone.
                    Padding(
                      key: const Key('icloud-backup-note'),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.gap16,
                        AppSpacing.gap4,
                        AppSpacing.gap16,
                        AppSpacing.gap12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            S124.t('icloudBackupTitle'),
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.inkSoft,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gap4),
                          Text(
                            S124.t('icloudBackupNote'),
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.greyWarm,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ValueListenableBuilder<int>(
                      valueListenable: EmailUpdates.changes,
                      builder:
                          (BuildContext context, int value, Widget? child) =>
                              SettingsRow(
                                EmailStrings.t('title'),
                                key: const Key('email-updates-row'),
                                subtitle: EmailUpdates.subscribed
                                    ? EmailStrings.t(switch (EmailUpdates
                                          .newsletter
                                          .result) {
                                        NewsletterResult.pending => 'success',
                                        NewsletterResult.alreadySubscribed =>
                                          'alreadySubscribed',
                                        _ => 'subscribed',
                                      })
                                    : null,
                                trailing: const SettingsChevron(),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const EmailUpdatesScreen(),
                                  ),
                                ),
                              ),
                    ),
                    SettingsRow(
                      AppStrings.rateRow,
                      key: const Key('rate-row'),
                      onTap: () => launchUrl(
                        Uri.parse(AppStrings.writeReviewUrl),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                    SettingsRow(
                      S127.t('inviteRow'),
                      key: const Key('share-app-row'),
                      subtitle: S127.t('inviteSub'),
                      trailing: const SettingsChevron(),
                      onTap: () =>
                          Navigator.of(context).push(InviteScreen.route()),
                    ),
                    SettingsRow(
                      UiCopy.t('news'),
                      trailing: const SettingsChevron(),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const NewsScreen(),
                        ),
                      ),
                    ),
                    SettingsRow(
                      UiCopy.t('suggest'),
                      trailing: const SettingsChevron(),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SuggestionScreen(),
                        ),
                      ),
                    ),
                    // No Community prayers row: the feature is off in 1.2.0
                    // and a row that only says "not available" is a
                    // placeholder (CommunityScreen is kept, unreachable).
                    const SizedBox(height: AppSpacing.gap32),
                    EyebrowLabel(AppStrings.groupAbout),
                    const SizedBox(height: AppSpacing.gap4),
                    SettingsRow(
                      V12.t('privacyTitle'),
                      trailing: const SettingsChevron(),
                      onTap: () => _openPrivacyPolicy(),
                    ),
                    SettingsRow(
                      AppStrings.rowAbout,
                      trailing: const SettingsChevron(),
                      onTap: () => _openInfo(
                        AppStrings.aboutPageTitle,
                        AppStrings.aboutPageBody,
                      ),
                    ),
                    SettingsRow(
                      AppStrings.rowSources,
                      trailing: const SettingsChevron(),
                      onTap: () => _openInfo(
                        AppStrings.sourcesTitle,
                        AppStrings.sourcesBody,
                      ),
                    ),
                    SettingsRow(
                      S12.t('ackTitle'),
                      key: const Key('settings-acknowledgements'),
                      trailing: const SettingsChevron(),
                      onTap: () => _openInfo(S12.t('ackTitle'), <String>[
                        ...AppStrings.acknowledgements,
                        V12.t('musicCredit'),
                        V12.t('voiceCredit'),
                      ]),
                    ),
                    SettingsRow(
                      AppStrings.rowContact,
                      trailing: const SettingsChevron(),
                      onTap: () => _openContact(),
                    ),
                    const SizedBox(height: AppSpacing.gap32),
                    EyebrowLabel(V12.t('moreFromTitle')),
                    const SizedBox(height: AppSpacing.gap4),
                    SettingsRow(
                      V12.t('bookLink'),
                      key: const Key('settings-book-link'),
                      subtitle: V12.t('bookLinkSub'),
                      trailing: const SettingsChevron(),
                      onTap: () {
                        MoreFromModernLife.recordCrossLinkTap('book');
                        MoreFromModernLife.open(MoreFromModernLife.bookUri);
                      },
                    ),
                    SettingsRow(
                      V12.t('studioLink'),
                      key: const Key('settings-studio-link'),
                      subtitle: V12.t('studioLinkSub'),
                      trailing: const SettingsChevron(),
                      onTap: () {
                        MoreFromModernLife.recordCrossLinkTap('studio');
                        MoreFromModernLife.open(MoreFromModernLife.studioUri);
                      },
                    ),
                    for (final ({String id, String name, Uri uri}) app
                        in MoreFromModernLife.appLinks)
                      SettingsRow(
                        app.name,
                        key: Key('settings-app-link-${app.id}'),
                        trailing: const SettingsChevron(),
                        onTap: () =>
                            MoreFromModernLife.openApp(app.id, app.uri),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.gap12,
                        bottom: AppSpacing.gap8,
                      ),
                      child: Text(
                        V12.t('moreFromFooter'),
                        key: const Key('settings-more-from-footer'),
                        style: AppTextStyles.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.gap4),
            const HomeIndicator(),
            const SizedBox(height: AppSpacing.gap16),
          ],
        ),
      ),
    );
  }

  String _appearanceLabel() {
    return switch (AppStorage.appearance) {
      'light' => UiCopy.t('appearanceLight'),
      'dark' => UiCopy.t('appearanceDark'),
      _ => UiCopy.t('appearanceSystem'),
    };
  }

  String _paceLabel() {
    final double factor = AppStorage.speechFactor;
    if (factor < 0.95) return UiCopy.t('slower');
    if (factor > 1.05) return UiCopy.t('faster');
    return UiCopy.t('natural');
  }

  Future<void> _pickAppearance() async {
    final String? choice = await _sheet(<String, String>{
      'system': UiCopy.t('appearanceSystem'),
      'light': UiCopy.t('appearanceLight'),
      'dark': UiCopy.t('appearanceDark'),
    });
    if (choice == null) return;
    AppStorage.setAppearance(choice);
    AppRefresh.bump();
    setState(() {});
  }

  static const Map<String, String> _languageNames = <String, String>{
    'en': 'English',
    'es': 'Español',
    'fr': 'Français',
    'pt': 'Português',
    'it': 'Italiano',
  };

  /// The chosen language by its own name ("Español"), not its code.
  String _languageLabel() {
    final String? code = AppStorage.uiLanguage;
    return _languageNames[code] ?? UiCopy.t('languageSystem');
  }

  Future<void> _pickLanguage() async {
    final String? choice = await _sheet(<String, String>{
      '': UiCopy.t('languageSystem'),
      ..._languageNames,
    });
    if (choice == null) return;
    final String before = UiCopy.code;
    AppStorage.setUiLanguage(choice.isEmpty ? null : choice);
    // Daily-use notifications are written in the language current when they
    // are scheduled, so rebuild the plan when the language really changed.
    if (UiCopy.code != before) {
      await NotificationService.instance.reschedule();
      if (!mounted) return;
    }
    AppRefresh.bump();
    setState(() {});
  }

  /// 1.2.6: which prayer the iOS home-screen widget shows.
  Future<void> _pickWidgetPrayer() async {
    final String? choice = await _sheet(<String, String>{
      WidgetSync.auto: S126.t('widgetAuto'),
      for (final String key in WidgetSync.choices.keys)
        key: WidgetSync.choiceLabel(key),
    });
    if (choice == null) return;
    await WidgetSync.setChoice(
      choice,
      complete: Entitlement.instance.isComplete,
    );
    if (mounted) setState(() {});
  }

  void _setChainShown(bool shown) {
    PrayerChain.setShown(shown);
    setState(() {});
  }

  void _setNaturalVoice(bool on) {
    AppStorage.setNaturalVoice(on);
    setState(() {});
  }

  Future<void> _pickPace() async {
    final String? choice = await _sheet(<String, String>{
      '0.85': UiCopy.t('slower'),
      '1': UiCopy.t('natural'),
      '1.12': UiCopy.t('faster'),
    });
    if (choice == null) return;
    AppStorage.setSpeechFactor(double.parse(choice));
    setState(() {});
  }

  Future<String?> _sheet(Map<String, String> options) {
    // 1.2.3: scrollable, so long lists (the widget prayer choice) never
    // clip on small phones or with large text.
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      builder: (BuildContext context) => SafeArea(
        child: ListView(
          key: const Key('settings-sheet-list'),
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap8),
          children: <Widget>[
            for (final MapEntry<String, String> option in options.entries)
              ListTile(
                key: Key('settings-sheet-${option.key}'),
                title: Text(option.value),
                onTap: () => Navigator.pop(context, option.key),
              ),
          ],
        ),
      ),
    );
  }
}
