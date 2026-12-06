import 'package:catholic_prayer/screens/contact_screen.dart';
import 'package:catholic_prayer/screens/privacy_screen.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_colors.dart';
import '../core/entitlement.dart';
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
import '../data/cloud_sync.dart';
import '../data/app_storage.dart';
import '../data/prayer_repository.dart';
import '../data/notification_service.dart';
import '../core/s12.dart';
import '../data/church_calendar.dart';
import 'church_calendar_screen.dart' show pickCalendarRegion;
import 'info_screen.dart';
import 'plans_screen.dart';
import '../widgets/app_switch.dart';
import '../widgets/back_button_row.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/home_indicator.dart';
import '../widgets/settings_row.dart';
import '../widgets/soft_prompt_dialog.dart';
import '../widgets/text_size_stepper.dart';
import '../v12/extras.dart';
import '../v12/strings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final NotificationService _notifications = NotificationService.instance;

  bool _dailyPrayerOn = false;
  bool _eveningOn = NotificationService.eveningOn;
  TimeOfDay _eveningTime = NotificationService.eveningTime;
  bool _feastsOn = NotificationService.feastsOn;
  TimeOfDay _reminderTime =
      AppStorage.reminderTime ?? NotificationService.defaultReminderTime;

  @override
  void initState() {
    super.initState();
    _readPermission();
    Entitlement.instance.addListener(_onEntitlement);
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
      if (entitlement.isComplete)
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
        AppStrings.restorePurchases,
        key: const Key('settings-restore'),
        enabled: !_restoring,
        onTap: _restore,
      ),
      const SizedBox(height: AppSpacing.gap32),
    ];
  }

  Future<void> _readPermission() async {
    final bool granted = await _notifications.isPermissionGranted();
    final bool on = granted && (AppStorage.dailyOn ?? true);
    if (mounted) setState(() => _dailyPrayerOn = on);
  }

  Future<void> _setDailyPrayer(bool on) async {
    if (!on) {
      setState(() => _dailyPrayerOn = false);
      AppStorage.setDailyOn(false);
      await _notifications.cancelDaily();
      return;
    }

    final bool granted = await SoftPromptDialog.ensurePermission(context);
    if (!mounted) return;

    setState(() => _dailyPrayerOn = granted);
    AppStorage.setDailyOn(granted);
    if (granted) await _notifications.scheduleDaily(_reminderTime);
  }

  Future<void> _pickReminderTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked == null || !mounted) return;

    setState(() => _reminderTime = picked);
    AppStorage.setReminderTime(picked);
    if (_dailyPrayerOn) await _notifications.scheduleDaily(picked);
  }

  Future<void> _setEvening(bool on) async {
    if (!on) {
      setState(() => _eveningOn = false);
      NotificationService.saveEvening(on: false);
      await _notifications.cancelEvening();
      return;
    }
    final bool granted = await SoftPromptDialog.ensurePermission(context);
    if (!mounted) return;
    setState(() => _eveningOn = granted);
    NotificationService.saveEvening(on: granted);
    if (granted) await _notifications.scheduleEvening(_eveningTime);
  }

  Future<void> _pickEveningTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _eveningTime,
    );
    if (picked == null || !mounted) return;
    setState(() => _eveningTime = picked);
    NotificationService.saveEvening(on: _eveningOn, time: picked);
    if (_eveningOn) await _notifications.scheduleEvening(picked);
  }

  Future<void> _setFeasts(bool on) async {
    if (!on) {
      setState(() => _feastsOn = false);
      NotificationService.saveFeasts(false);
      await _notifications.cancelFeasts();
      return;
    }
    final bool granted = await SoftPromptDialog.ensurePermission(context);
    if (!mounted) return;
    setState(() => _feastsOn = granted);
    NotificationService.saveFeasts(granted);
    if (granted) await _notifications.scheduleFeasts();
  }

  Future<void> _pickCalendar() async {
    final String? r = await pickCalendarRegion(context);
    if (r == null || !mounted) return;
    setState(() => ChurchCalendar.setRegion(r));
    if (_feastsOn) await _notifications.scheduleFeasts();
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
                      AppStrings.rowDailyPrayer,
                      onTap: () => _setDailyPrayer(!_dailyPrayerOn),
                      trailing: AppSwitch(
                        value: _dailyPrayerOn,
                        onChanged: _setDailyPrayer,
                      ),
                    ),
                    SettingsRow(
                      AppStrings.rowReminder,
                      enabled: _dailyPrayerOn,
                      onTap: _pickReminderTime,
                      trailing: SettingsValue(
                        AppStrings.timeLabel(
                          _reminderTime.hour,
                          _reminderTime.minute,
                        ),
                        chevron: true,
                      ),
                    ),
                    SettingsRow(
                      S12.t('rowEvening'),
                      key: const Key('evening-row'),
                      onTap: () => _setEvening(!_eveningOn),
                      trailing: AppSwitch(
                        value: _eveningOn,
                        onChanged: _setEvening,
                      ),
                    ),
                    SettingsRow(
                      AppStrings.rowReminder,
                      key: const Key('evening-time-row'),
                      enabled: _eveningOn,
                      onTap: _pickEveningTime,
                      trailing: SettingsValue(
                        AppStrings.timeLabel(
                          _eveningTime.hour,
                          _eveningTime.minute,
                        ),
                        chevron: true,
                      ),
                    ),
                    SettingsRow(
                      S12.t('rowFeast'),
                      key: const Key('feast-row'),
                      onTap: () => _setFeasts(!_feastsOn),
                      trailing: AppSwitch(
                        value: _feastsOn,
                        onChanged: _setFeasts,
                      ),
                    ),
                    Text(S12.t('rowFeastMeta'), style: AppTextStyles.secondary),
                    if (ChurchCalendar.isLoaded)
                      SettingsRow(
                        S12.t('calendarRegion'),
                        key: const Key('calendar-row'),
                        onTap: _pickCalendar,
                        trailing: SettingsValue(
                          ChurchCalendar.regionLabel(ChurchCalendar.region),
                          chevron: true,
                        ),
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
                    SettingsRow(
                      AppStrings.rateRow,
                      key: const Key('rate-row'),
                      onTap: () => launchUrl(
                        Uri.parse(AppStrings.writeReviewUrl),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                    SettingsRow(
                      S12.t('rowShareApp'),
                      key: const Key('share-app-row'),
                      onTap: () => SharePlus.instance.share(
                        ShareParams(
                          text: S12.t('shareAppText', <Object>[
                            'https://apps.apple.com/app/id6820480958',
                          ]),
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
                      onTap: () =>
                          MoreFromModernLife.open(MoreFromModernLife.bookUri),
                    ),
                    SettingsRow(
                      V12.t('studioLink'),
                      key: const Key('settings-studio-link'),
                      subtitle: V12.t('studioLinkSub'),
                      trailing: const SettingsChevron(),
                      onTap: () =>
                          MoreFromModernLife.open(MoreFromModernLife.studioUri),
                    ),
                    if (MoreFromModernLife.showCatholicFamily)
                      SettingsRow(
                        V12.t('familyLink'),
                        key: const Key('settings-family-link'),
                        subtitle: V12.t('familyLinkSub'),
                        trailing: const SettingsChevron(),
                        onTap: () => MoreFromModernLife.open(
                          MoreFromModernLife.catholicFamilyUri,
                        ),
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
    AppStorage.setUiLanguage(choice.isEmpty ? null : choice);
    AppRefresh.bump();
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
    return showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final MapEntry<String, String> option in options.entries)
              ListTile(
                title: Text(option.value),
                onTap: () => Navigator.pop(context, option.key),
              ),
          ],
        ),
      ),
    );
  }
}
