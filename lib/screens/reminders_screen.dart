import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/s12.dart';
import '../core/strings_123.dart';
import '../data/app_storage.dart';
import '../data/church_calendar.dart';
import '../data/app_analytics.dart';
import '../data/notification_service.dart';
import '../data/reminder_plan.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/app_switch.dart';
import '../widgets/back_button_row.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/home_indicator.dart';
import '../widgets/settings_row.dart';
import '../widgets/soft_prompt_dialog.dart';
import 'church_calendar_screen.dart' show pickCalendarRegion;
import 'my_dates_screen.dart';
import '../core/strings_125.dart';
import '../data/daily_use_l10n.dart';

/// Every reminder in one place (1.2.3). One row per reminder, switch on the
/// right; a reminder's options appear only while it is on. Local
/// notifications only, nothing on unless the person turns it on, and one
/// row stops them all.
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const RemindersScreen());

  /// "2 on" or "Off", for the row in Settings.
  static Future<String> summary() async {
    if (!await NotificationService.instance.isPermissionGranted()) {
      return S123.t('remSummaryOff');
    }
    final int n = NotificationService.currentSettings().activeCount;
    return n == 0
        ? S123.t('remSummaryOff')
        : S123.t('remSummaryOn', <Object>[n]);
  }

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final NotificationService _n = NotificationService.instance;
  bool _granted = false;

  @override
  void initState() {
    super.initState();
    _readPermission();
  }

  Future<void> _readPermission() async {
    final bool granted = await _n.isPermissionGranted();
    if (mounted) setState(() => _granted = granted);
  }

  // ---- current choices (shown on only when notifications are allowed) --

  bool get _morningOn => _granted && (AppStorage.dailyOn ?? true);
  bool get _middayOn => _granted && ReminderStore.middayOn;
  bool get _mealOn =>
      _granted && (ReminderStore.mealLunch || ReminderStore.mealDinner);
  bool get _eveningOn => _granted && NotificationService.eveningOn;
  bool get _intentionOn => _granted && ReminderStore.intentionOn;
  bool get _feastsOn => _granted && NotificationService.feastsOn;
  bool get _gentleOn => _granted && ReminderStore.gentleOn;
  bool get _masterOn => ReminderStore.masterOn;
  bool get _dailyPrayerOn => _granted && ReminderStore.dailyPrayerOn;
  bool get _scriptureOn => _granted && ReminderStore.scriptureOn;
  bool get _saintOn => _granted && ReminderStore.saintOn;
  bool get _programmeOn => _granted && ReminderStore.programmeOn;
  bool get _sundayOn => _granted && ReminderStore.sundayOn;
  bool get _adventOn => _granted && ReminderStore.adventOn;
  bool get _lentOn => _granted && ReminderStore.lentOn;
  bool get _easterOn => _granted && ReminderStore.easterOn;
  bool get _devotionalOn => _granted && ReminderStore.devotionalOn;
  bool get _reengageOn => _granted && ReminderStore.reengageOn;
  NovenaReminder? get _novena => _granted ? ReminderStore.novena : null;

  TimeOfDay get _morningTime =>
      AppStorage.reminderTime ?? NotificationService.defaultReminderTime;

  TimeOfDay _time(int minute) =>
      TimeOfDay(hour: minute ~/ 60, minute: minute % 60);

  String _label(TimeOfDay t) => AppStrings.timeLabel(t.hour, t.minute);

  /// Turning a reminder on asks for permission first (with the gentle
  /// explanation); it stays off if the person says no.
  Future<bool> _allow() async {
    if (_granted) return true;
    final bool granted = await SoftPromptDialog.ensurePermission(context);
    if (mounted) setState(() => _granted = granted);
    return granted;
  }

  Future<void> _apply() async {
    AppAnalytics.track(
      'notification_settings_changed',
      AnalyticsCategory.notifications,
    );
    await _n.reschedule();
    if (mounted) setState(() {});
  }

  Future<void> _pickStoredTime(String key, int currentMinute) async {
    final TimeOfDay? t = await _pick(_time(currentMinute));
    if (t == null || !mounted) return;
    ReminderStore.setMinute(key, t.hour * 60 + t.minute);
    await _apply();
  }

  Future<void> _pickPause() async {
    final DateTime? current = ReminderStore.pausedUntil;
    final bool isPaused = current != null && current.isAfter(DateTime.now());
    final String? choice = await _sheet(<String, String>{
      'off': isPaused ? DailyUseL10n.t('Resume notifications now') : DailyUseL10n.t('Active (not paused)'),
      '1d': DailyUseL10n.t('Pause for 1 day'),
      '3d': DailyUseL10n.t('Pause for 3 days'),
      '7d': DailyUseL10n.t('Pause for 7 days'),
    }, selected: isPaused ? '1d' : 'off');
    if (choice == null || !mounted) return;
    final DateTime now = DateTime.now();
    final DateTime? until = switch (choice) {
      '1d' => now.add(const Duration(days: 1)),
      '3d' => now.add(const Duration(days: 3)),
      '7d' => now.add(const Duration(days: 7)),
      _ => null,
    };
    ReminderStore.setPausedUntil(until);
    await _apply();
  }

  Future<void> _toggle(
    bool on,
    void Function(bool on) save, {
    Future<void> Function(bool on)? schedule,
  }) async {
    if (on && !await _allow()) return;
    if (!mounted) return;
    save(on);
    if (schedule != null) {
      await schedule(on);
      if (mounted) setState(() {});
    } else {
      await _apply();
    }
  }

  Future<TimeOfDay?> _pick(TimeOfDay initial) =>
      showTimePicker(context: context, initialTime: initial);

  Future<void> _pickMorning() async {
    final TimeOfDay? t = await _pick(_morningTime);
    if (t == null || !mounted) return;
    AppStorage.setReminderTime(t);
    await _apply();
  }

  Future<void> _pickMidday() async {
    final TimeOfDay? t = await _pick(_time(ReminderStore.middayMinute));
    if (t == null || !mounted) return;
    ReminderStore.setMinute(
      ReminderStore.middayTimeKey,
      t.hour * 60 + t.minute,
    );
    await _apply();
  }

  Future<void> _pickEvening() async {
    final TimeOfDay? t = await _pick(NotificationService.eveningTime);
    if (t == null || !mounted) return;
    NotificationService.saveEvening(on: NotificationService.eveningOn, time: t);
    await _apply();
  }

  Future<void> _pickQuiet({required bool start}) async {
    final int current = start
        ? ReminderStore.quietStart
        : ReminderStore.quietEnd;
    final TimeOfDay? t = await _pick(_time(current));
    if (t == null || !mounted) return;
    ReminderStore.setMinute(
      start ? ReminderStore.quietStartKey : ReminderStore.quietEndKey,
      t.hour * 60 + t.minute,
    );
    await _apply();
  }

  String get _mealLabel {
    final bool l = ReminderStore.mealLunch;
    final bool d = ReminderStore.mealDinner;
    if (l && d) return S123.t('remMealBoth');
    return d ? S123.t('remMealDinner') : S123.t('remMealLunch');
  }

  Future<void> _pickMeals() async {
    final String? c = await _sheet(
      <String, String>{
        'lunch': S123.t('remMealLunch'),
        'dinner': S123.t('remMealDinner'),
        'both': S123.t('remMealBoth'),
      },
      selected: ReminderStore.mealLunch && ReminderStore.mealDinner
          ? 'both'
          : (ReminderStore.mealDinner ? 'dinner' : 'lunch'),
    );
    if (c == null || !mounted) return;
    AppStorage.setFlag(ReminderStore.mealLunchKey, c != 'dinner');
    AppStorage.setFlag(ReminderStore.mealDinnerKey, c != 'lunch');
    await _apply();
  }

  static String _frequencyLabel(ReminderFrequency f) => switch (f) {
    ReminderFrequency.daily => S123.t('remFreqDaily'),
    ReminderFrequency.weekdays => S123.t('remFreqWeekdays'),
    ReminderFrequency.sundays => S123.t('remFreqSundays'),
  };

  Future<void> _pickFrequency() async {
    final String? c = await _sheet(<String, String>{
      for (final ReminderFrequency f in ReminderFrequency.values)
        f.name: _frequencyLabel(f),
    }, selected: ReminderStore.frequency.name);
    if (c == null || !mounted) return;
    ReminderStore.setFrequency(
      ReminderFrequency.values.firstWhere((ReminderFrequency f) => f.name == c),
    );
    await _apply();
  }

  Future<void> _pickQuietMode() async {
    final String? c = await _sheet(<String, String>{
      QuietMode.skip.name: S123.t('remQuietSkip'),
      QuietMode.move.name: S123.t('remQuietMove'),
    }, selected: ReminderStore.quietMode.name);
    if (c == null || !mounted) return;
    AppStorage.setFlag(ReminderStore.quietMoveKey, c == QuietMode.move.name);
    await _apply();
  }

  Future<void> _pickCalendar() async {
    final String? r = await pickCalendarRegion(context);
    if (r == null || !mounted) return;
    ChurchCalendar.setRegion(r);
    await _apply();
  }

  Future<void> _stopNovena() async {
    AppStorage.setStr(NotificationService.novenaCompanionKey, null);
    await _n.cancelNovena();
    if (mounted) setState(() {});
  }

  Future<void> _allOff() async {
    await _n.turnAllOff();
    if (!mounted) return;
    setState(() {});
    showAppSnackBar(context, S123.t('remAllOffDone'));
  }

  Future<String?> _sheet(Map<String, String> options, {String? selected}) {
    return showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final MapEntry<String, String> o in options.entries)
              ListTile(
                key: Key('choice-${o.key}'),
                title: Text(o.value),
                trailing: o.key == selected
                    ? Icon(Icons.check, color: AppColors.gilt, size: 20)
                    : null,
                onTap: () => Navigator.pop(context, o.key),
              ),
          ],
        ),
      ),
    );
  }

  Widget _switchRow(
    String label, {
    required Key key,
    required bool value,
    required ValueChanged<bool> onChanged,
    String? subtitle,
  }) {
    return SettingsRow(
      label,
      key: key,
      subtitle: subtitle,
      onTap: () => onChanged(!value),
      trailing: AppSwitch(value: value, onChanged: onChanged),
    );
  }

  Widget _valueRow(
    String label,
    String value,
    VoidCallback onTap, {
    required Key key,
  }) {
    return SettingsRow(
      label,
      key: key,
      onTap: onTap,
      trailing: SettingsValue(value, chevron: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final NovenaReminder? novena = _novena;
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            BackButtonRow(
              AppStrings.settingsTitle,
              onTap: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: const Key('reminders-scroll'),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding,
                  AppSpacing.pagePadding,
                  AppSpacing.pagePadding,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(S123.t('remindersTitle'), style: AppTextStyles.title),
                    const SizedBox(height: AppSpacing.gap8),
                    Text(
                      S123.t('remindersIntro'),
                      style: AppTextStyles.secondary,
                    ),
                    const SizedBox(height: AppSpacing.gap24),
                    _switchRow(
                      DailyUseL10n.t('All prayer notifications'),
                      key: const Key('master-switch-row'),
                      subtitle: _masterOn
                          ? DailyUseL10n.t('Master switch on')
                          : DailyUseL10n.t('All notifications are disabled'),
                      value: _masterOn,
                      onChanged: (bool on) async {
                        ReminderStore.setMasterOn(on);
                        if (!on) {
                          AppAnalytics.track(
                            'notification_opted_out',
                            AnalyticsCategory.notifications,
                          );
                        }
                        await _apply();
                      },
                    ),
                    _valueRow(
                      DailyUseL10n.t('Pause notifications'),
                      (ReminderStore.pausedUntil != null &&
                              ReminderStore.pausedUntil!.isAfter(DateTime.now()))
                          ? DailyUseL10n.t('Paused')
                          : DailyUseL10n.t('Active'),
                      _pickPause,
                      key: const Key('pause-reminders-row'),
                    ),
                    const SizedBox(height: AppSpacing.gap16),
                    EyebrowLabel(S123.t('remGroupDay')),
                    const SizedBox(height: AppSpacing.gap4),
                    _switchRow(
                      DailyUseL10n.t('Daily Prayer'),
                      key: const Key('daily-prayer-row'),
                      subtitle: DailyUseL10n.t('Daily prayer, Scripture and reflection'),
                      value: _dailyPrayerOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) => AppStorage.setFlag(
                          ReminderStore.dailyPrayerOnKey,
                          v,
                        ),
                      ),
                    ),
                    if (_dailyPrayerOn)
                      _valueRow(
                        AppStrings.rowReminder,
                        _label(_time(ReminderStore.dailyPrayerMinute)),
                        () => _pickStoredTime(
                          ReminderStore.dailyPrayerTimeKey,
                          ReminderStore.dailyPrayerMinute,
                        ),
                        key: const Key('daily-prayer-time-row'),
                      ),
                    const SizedBox(height: AppSpacing.gap4),
                    _switchRow(
                      S123.t('remMorning'),
                      key: const Key('morning-row'),
                      value: _morningOn,
                      onChanged: (bool on) =>
                          _toggle(on, (bool v) => AppStorage.setDailyOn(v)),
                    ),
                    if (_morningOn)
                      _valueRow(
                        AppStrings.rowReminder,
                        _label(_morningTime),
                        _pickMorning,
                        key: const Key('morning-time-row'),
                      ),
                    _switchRow(
                      S123.t('remMidday'),
                      key: const Key('midday-row'),
                      value: _middayOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) =>
                            AppStorage.setFlag(ReminderStore.middayOnKey, v),
                      ),
                    ),
                    if (_middayOn)
                      _valueRow(
                        AppStrings.rowReminder,
                        _label(_time(ReminderStore.middayMinute)),
                        _pickMidday,
                        key: const Key('midday-time-row'),
                      ),
                    _switchRow(
                      S123.t('remMeal'),
                      key: const Key('meal-row'),
                      value: _mealOn,
                      onChanged: (bool on) => _toggle(on, (bool v) {
                        // On starts with lunch; the Meals row offers more.
                        AppStorage.setFlag(ReminderStore.mealLunchKey, v);
                        if (!v) {
                          AppStorage.setFlag(
                            ReminderStore.mealDinnerKey,
                            false,
                          );
                        }
                      }),
                    ),
                    if (_mealOn)
                      _valueRow(
                        S123.t('remMealWhich'),
                        _mealLabel,
                        _pickMeals,
                        key: const Key('meal-which-row'),
                      ),
                    _switchRow(
                      S123.t('remEvening'),
                      key: const Key('evening-row'),
                      value: _eveningOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) => NotificationService.saveEvening(on: v),
                        schedule: (bool v) => v
                            ? _n.scheduleEvening(NotificationService.eveningTime)
                            : _n.cancelEvening(),
                      ),
                    ),
                    if (_eveningOn)
                      _valueRow(
                        AppStrings.rowReminder,
                        _label(NotificationService.eveningTime),
                        _pickEvening,
                        key: const Key('evening-time-row'),
                      ),
                    _switchRow(
                      S123.t('remIntention'),
                      key: const Key('intention-row'),
                      subtitle: S123.t('remIntentionSub'),
                      value: _intentionOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) =>
                            AppStorage.setFlag(ReminderStore.intentionOnKey, v),
                      ),
                    ),
                    if (_intentionOn)
                      _switchRow(
                        S123.t('remIntentionShow'),
                        key: const Key('intention-show-row'),
                        subtitle: S123.t('remIntentionShowSub'),
                        value: ReminderStore.intentionShow,
                        onChanged: (bool on) => _toggle(
                          on,
                          (bool v) => AppStorage.setFlag(
                            ReminderStore.intentionShowKey,
                            v,
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.gap32),
                    EyebrowLabel(S123.t('remGroupChurch')),
                    const SizedBox(height: AppSpacing.gap4),
                    _switchRow(
                      S12.t('rowFeast'),
                      key: const Key('feast-row'),
                      subtitle: S12.t('rowFeastMeta'),
                      value: _feastsOn,
                      onChanged: (bool on) =>
                          _toggle(
                            on,
                            NotificationService.saveFeasts,
                            schedule: (bool v) =>
                                v ? _n.scheduleFeasts() : _n.cancelFeasts(),
                          ),
                    ),
                    if (ChurchCalendar.isLoaded)
                      _valueRow(
                        S12.t('calendarRegion'),
                        ChurchCalendar.regionLabel(ChurchCalendar.region),
                        _pickCalendar,
                        key: const Key('calendar-row'),
                      ),
                    if (novena == null)
                      SettingsRow(
                        S123.t('remNovena'),
                        key: const Key('novena-row'),
                        subtitle: S123.t('remNovenaOff'),
                      )
                    else
                      _switchRow(
                        S123.t('remNovena'),
                        key: const Key('novena-row'),
                        subtitle: S123.t('remNovenaOn', <Object>[novena.title]),
                        value: true,
                        onChanged: (bool on) {
                          if (!on) _stopNovena();
                        },
                      ),
                    SettingsRow(
                      S125.t('myDates'),
                      key: const Key('reminders-my-dates-row'),
                      subtitle: S125.t('myDatesSub'),
                      onTap: () async {
                        await Navigator.of(context).push(MyDatesScreen.route());
                        if (mounted) setState(() {});
                      },
                      trailing: const SettingsValue('', chevron: true),
                    ),
                    _switchRow(
                      DailyUseL10n.t('Scripture of the Day'),
                      key: const Key('scripture-row'),
                      value: _scriptureOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) =>
                            AppStorage.setFlag(ReminderStore.scriptureOnKey, v),
                      ),
                    ),
                    if (_scriptureOn)
                      _valueRow(
                        AppStrings.rowReminder,
                        _label(_time(ReminderStore.scriptureMinute)),
                        () => _pickStoredTime(
                          ReminderStore.scriptureTimeKey,
                          ReminderStore.scriptureMinute,
                        ),
                        key: const Key('scripture-time-row'),
                      ),
                    _switchRow(
                      DailyUseL10n.t('Saint of the Day'),
                      key: const Key('saint-row'),
                      value: _saintOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) =>
                            AppStorage.setFlag(ReminderStore.saintOnKey, v),
                      ),
                    ),
                    if (_saintOn)
                      _valueRow(
                        AppStrings.rowReminder,
                        _label(_time(ReminderStore.saintMinute)),
                        () => _pickStoredTime(
                          ReminderStore.saintTimeKey,
                          ReminderStore.saintMinute,
                        ),
                        key: const Key('saint-time-row'),
                      ),
                    _switchRow(
                      DailyUseL10n.t('Guided prayer programmes'),
                      key: const Key('programme-row'),
                      value: _programmeOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) =>
                            AppStorage.setFlag(ReminderStore.programmeOnKey, v),
                      ),
                    ),
                    if (_programmeOn)
                      _valueRow(
                        AppStrings.rowReminder,
                        _label(_time(ReminderStore.programmeMinute)),
                        () => _pickStoredTime(
                          ReminderStore.programmeTimeKey,
                          ReminderStore.programmeMinute,
                        ),
                        key: const Key('programme-time-row'),
                      ),
                    _switchRow(
                      DailyUseL10n.t('Sunday prayer reminders'),
                      key: const Key('sunday-row'),
                      value: _sundayOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) =>
                            AppStorage.setFlag(ReminderStore.sundayOnKey, v),
                      ),
                    ),
                    _switchRow(
                      DailyUseL10n.t('Advent reminders'),
                      key: const Key('advent-row'),
                      value: _adventOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) =>
                            AppStorage.setFlag(ReminderStore.adventOnKey, v),
                      ),
                    ),
                    _switchRow(
                      DailyUseL10n.t('Lent reminders'),
                      key: const Key('lent-row'),
                      value: _lentOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) =>
                            AppStorage.setFlag(ReminderStore.lentOnKey, v),
                      ),
                    ),
                    _switchRow(
                      DailyUseL10n.t('Easter reminders'),
                      key: const Key('easter-row'),
                      value: _easterOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) =>
                            AppStorage.setFlag(ReminderStore.easterOnKey, v),
                      ),
                    ),
                    _switchRow(
                      DailyUseL10n.t('General devotional reminders'),
                      key: const Key('devotional-row'),
                      value: _devotionalOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) => AppStorage.setFlag(
                          ReminderStore.devotionalOnKey,
                          v,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gap32),
                    EyebrowLabel(S123.t('remGroupOptions')),
                    const SizedBox(height: AppSpacing.gap4),
                    SettingsRow(
                      S123.t('remFrequency'),
                      key: const Key('frequency-row'),
                      subtitle: S123.t('remFrequencySub'),
                      onTap: _pickFrequency,
                      trailing: SettingsValue(
                        _frequencyLabel(ReminderStore.frequency),
                        chevron: true,
                      ),
                    ),
                    _switchRow(
                      S123.t('remQuiet'),
                      key: const Key('quiet-row'),
                      subtitle: S123.t('remQuietSub'),
                      value: ReminderStore.quietOn,
                      onChanged: (bool on) async {
                        AppStorage.setFlag(ReminderStore.quietOnKey, on);
                        await _apply();
                      },
                    ),
                    if (ReminderStore.quietOn) ...<Widget>[
                      _valueRow(
                        S123.t('remQuietFrom'),
                        _label(_time(ReminderStore.quietStart)),
                        () => _pickQuiet(start: true),
                        key: const Key('quiet-from-row'),
                      ),
                      _valueRow(
                        S123.t('remQuietTo'),
                        _label(_time(ReminderStore.quietEnd)),
                        () => _pickQuiet(start: false),
                        key: const Key('quiet-to-row'),
                      ),
                      _valueRow(
                        S123.t('remQuietMode'),
                        ReminderStore.quietMode == QuietMode.move
                            ? S123.t('remQuietMove')
                            : S123.t('remQuietSkip'),
                        _pickQuietMode,
                        key: const Key('quiet-mode-row'),
                      ),
                    ],
                    _switchRow(
                      S123.t('remGentle'),
                      key: const Key('gentle-row'),
                      subtitle: S123.t('remGentleSub'),
                      value: _gentleOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) =>
                            AppStorage.setFlag(ReminderStore.gentleOnKey, v),
                      ),
                    ),
                    _switchRow(
                      DailyUseL10n.t('Inactivity re-engagement (3/7/14/30 days)'),
                      key: const Key('reengage-row'),
                      subtitle: DailyUseL10n.t('Gentle welcome-back reminders if away'),
                      value: _reengageOn,
                      onChanged: (bool on) => _toggle(
                        on,
                        (bool v) =>
                            AppStorage.setFlag(ReminderStore.reengageOnKey, v),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gap16),
                    SettingsRow(
                      S123.t('remAllOff'),
                      key: const Key('all-off-row'),
                      onTap: _allOff,
                    ),
                    const SizedBox(height: AppSpacing.gap24),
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
}
