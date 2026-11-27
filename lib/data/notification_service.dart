import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show MissingPluginException, PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/app_strings.dart';
import '../core/s12.dart';
import 'app_storage.dart';
import 'church_calendar.dart';
import 'prayer_l10n.dart';
import '../models/prayer.dart';
import 'prayer_repository.dart';
import '../v12/strings.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const TimeOfDay defaultReminderTime = TimeOfDay(hour: 7, minute: 0);

  static const int scheduledDays = 30;

  static const int _baseId = 1000;

  static const int _oneOffBaseId = 2000;
  static const int _oneOffCapacity = 100;
  int _oneOffCount = 0;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;
  bool get isReady => _ready;

  bool _declinedThisSession = false;

  String? _pendingPayload;
  String? takePendingPayload() {
    final String? p = _pendingPayload;
    _pendingPayload = null;
    return p;
  }

  /// The payload a notification already delivered to the device would carry
  /// on the next cold start.
  @visibleForTesting
  void debugSetPendingPayload(String? payload) {
    _pendingPayload = payload;
  }

  void Function(String payload)? onSelect;

  Future<void> init() async {
    if (_ready) return;
    try {
      tzdata.initializeTimeZones();
      final TimezoneInfo zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));

      const InitializationSettings settings = InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );

      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (NotificationResponse r) {
          final String? payload = r.payload;
          if (payload == null) return;
          final void Function(String)? handler = onSelect;
          if (handler == null) {
            _pendingPayload = payload;
          } else {
            handler(payload);
          }
        },
      );

      await _createAndroidChannel();

      final NotificationAppLaunchDetails? launch = await _plugin
          .getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _pendingPayload = launch?.notificationResponse?.payload;
      }

      _ready = true;
    } on MissingPluginException {
      _ready = false;
    } catch (_) {
      // Reminders are optional; never let their setup stop the app starting.
      _ready = false;
    }
  }

  Future<void> _createAndroidChannel() async {
    final AndroidFlutterLocalNotificationsPlugin? android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(
      AndroidNotificationChannel(
        AppStrings.notifChannelId,
        AppStrings.notifChannelName,
        description: AppStrings.notifChannelDescription,
      ),
    );
  }

  bool? _fakeGranted;

  bool? _fakeBlocked;

  @visibleForTesting
  int debugOpenedSettings = 0;

  @visibleForTesting
  final List<TimeOfDay> debugScheduled = <TimeOfDay>[];

  @visibleForTesting
  int debugCancelCount = 0;

  @visibleForTesting
  final List<({Prayer prayer, DateTime when})> debugOneOffs =
      <({Prayer prayer, DateTime when})>[];

  @visibleForTesting
  void debugFakePlatform({required bool granted, bool blocked = false}) {
    _fakeGranted = granted;
    _fakeBlocked = blocked;
    debugScheduled.clear();
    debugOneOffs.clear();
    debugEvening.clear();
    debugFeasts.clear();
    debugNovena.clear();
    debugCancelCount = 0;
    debugOpenedSettings = 0;
    _declinedThisSession = false;
  }

  @visibleForTesting
  void debugReset() {
    _fakeGranted = null;
    _fakeBlocked = null;
    debugScheduled.clear();
    debugOneOffs.clear();
    debugEvening.clear();
    debugFeasts.clear();
    debugCancelCount = 0;
    debugOpenedSettings = 0;
    _declinedThisSession = false;
  }

  Future<bool> isPermissionGranted() async {
    if (_fakeGranted != null) return _fakeGranted!;
    if (!_ready) return false;
    try {
      if (Platform.isIOS) {
        final IOSFlutterLocalNotificationsPlugin? ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final NotificationsEnabledOptions? options = await ios
            ?.checkPermissions();
        return options?.isAlertEnabled ?? false;
      }
      final AndroidFlutterLocalNotificationsPlugin? android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.areNotificationsEnabled() ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> requestPermission() async {
    if (_fakeGranted != null) return _fakeGranted!;
    if (!_ready) return false;
    try {
      if (Platform.isIOS) {
        final IOSFlutterLocalNotificationsPlugin? ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        return await ios?.requestPermissions(alert: true, sound: true) ?? false;
      }
      final AndroidFlutterLocalNotificationsPlugin? android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> shouldAsk() async {
    if (_declinedThisSession) return false;
    if (_fakeGranted == null && !_ready) return false;
    return !await isPermissionGranted();
  }

  void declineForSession() => _declinedThisSession = true;

  Future<bool> isPermanentlyBlocked() async {
    if (_fakeBlocked != null) return _fakeBlocked!;
    if (!_ready) return false;
    try {
      return await ph.Permission.notification.isPermanentlyDenied;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<void> openSystemSettings() async {
    if (_fakeGranted != null) {
      debugOpenedSettings++;
      return;
    }
    try {
      await ph.openAppSettings();
    } on MissingPluginException {}
  }

  /// The same wall-clock time [days] calendar days after [t]. Adding
  /// `Duration(days: n)` would drift an hour after a clock change.
  @visibleForTesting
  static tz.TZDateTime nextDay(tz.TZDateTime t, int days) => tz.TZDateTime(
    t.location,
    t.year,
    t.month,
    t.day + days,
    t.hour,
    t.minute,
  );

  Future<void> scheduleDaily(TimeOfDay time) async {
    await cancelDaily();
    if (_fakeGranted != null) {
      if (_fakeGranted!) debugScheduled.add(time);
      return;
    }
    if (!_ready) return;
    if (!await isPermissionGranted()) return;

    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime first = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (!first.isAfter(now)) first = nextDay(first, 1);

    for (int day = 0; day < scheduledDays; day++) {
      final tz.TZDateTime when = nextDay(first, day);
      final Prayer? prayer = PrayerRepository.prayerForDay(when);
      if (prayer == null) return;

      await _plugin.zonedSchedule(
        id: _baseId + day,
        title: AppStrings.notifTitle,
        // Grace, not guilt: the same gentle line every day, missed or not.
        body: AppStrings.dailyReminderBody,
        scheduledDate: when,
        notificationDetails: _details(),
        payload: PrayerRepository.payloadFor(prayer),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<bool> scheduleOneOff(Prayer prayer, DateTime when) async {
    if (_fakeGranted != null) {
      if (!_fakeGranted!) return false;
      if (!when.isAfter(DateTime.now())) return false;
      debugOneOffs.add((prayer: prayer, when: when));
      return true;
    }
    if (!_ready) return false;
    if (!await isPermissionGranted()) return false;

    final tz.TZDateTime at = tz.TZDateTime.from(when, tz.local);
    if (!at.isAfter(tz.TZDateTime.now(tz.local))) return false;

    final int id = _oneOffBaseId + (_oneOffCount++ % _oneOffCapacity);

    await _plugin.zonedSchedule(
      id: id,
      title: AppStrings.notifOneOffTitle,
      body: PrayerL10n.title(prayer),
      scheduledDate: at,
      notificationDetails: _details(),
      payload: PrayerRepository.payloadFor(prayer),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    return true;
  }

  // ---- 1.2.0: evening prayer and great-feast reminders -------------------

  /// Payload that opens the Today tab.
  static const String todayPayload = 'open:today';

  static const int _eveningBaseId = 3000;
  static const int _feastBaseId = 4000;
  static const int feastCapacity = 20;
  static const TimeOfDay defaultEveningTime = TimeOfDay(hour: 21, minute: 0);

  static const String _eveningOnKey = 'evening_on';
  static const String _eveningTimeKey = 'evening_time';
  static const String _feastOnKey = 'feast_reminders_on';

  static bool get eveningOn => AppStorage.getFlag(_eveningOnKey);
  static bool get feastsOn => AppStorage.getFlag(_feastOnKey);

  static TimeOfDay get eveningTime {
    final String? raw = AppStorage.getStr(_eveningTimeKey);
    final List<String> parts = (raw ?? '').split(':');
    if (parts.length == 2) {
      final int? h = int.tryParse(parts[0]);
      final int? m = int.tryParse(parts[1]);
      if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
        return TimeOfDay(hour: h, minute: m);
      }
    }
    return defaultEveningTime;
  }

  static void saveEvening({required bool on, TimeOfDay? time}) {
    AppStorage.setFlag(_eveningOnKey, on);
    if (time != null) {
      AppStorage.setStr(_eveningTimeKey, '${time.hour}:${time.minute}');
    }
  }

  static void saveFeasts(bool on) => AppStorage.setFlag(_feastOnKey, on);

  @visibleForTesting
  final List<TimeOfDay> debugEvening = <TimeOfDay>[];

  @visibleForTesting
  final List<({DateTime when, String body})> debugFeasts =
      <({DateTime when, String body})>[];

  Future<void> scheduleEvening(TimeOfDay time) async {
    await cancelEvening();
    if (_fakeGranted != null) {
      if (_fakeGranted!) debugEvening.add(time);
      return;
    }
    if (!_ready) return;
    if (!await isPermissionGranted()) return;
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime first = tz.TZDateTime(
      tz.local, now.year, now.month, now.day, time.hour, time.minute,
    );
    if (!first.isAfter(now)) first = nextDay(first, 1);
    for (int day = 0; day < scheduledDays; day++) {
      await _plugin.zonedSchedule(
        id: _eveningBaseId + day,
        title: S12.t('eveningTitle'),
        body: S12.t('eveningBody'),
        scheduledDate: nextDay(first, day),
        notificationDetails: _details(),
        payload: todayPayload,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> cancelEvening() async {
    if (_fakeGranted != null) {
      debugEvening.clear();
      return;
    }
    if (!_ready) return;
    for (int day = 0; day < scheduledDays; day++) {
      await _plugin.cancel(id: _eveningBaseId + day);
    }
  }

  /// Reminders for the universal holy days (canon 1246) that fall on a
  /// weekday in the next 120 days of the chosen calendar: two days before,
  /// at 6pm, and only when that moment is still ahead.
  static List<({DateTime when, String body})> feastPlan(DateTime now) {
    return <({DateTime when, String body})>[
      for (final ({DateTime date, Celebration celebration}) e
          in ChurchCalendar.weekdayHolyDays(now, days: 120))
        if (DateTime(e.date.year, e.date.month, e.date.day - 2, 18)
            case final DateTime at
            when at.isAfter(now))
          (
            when: at,
            body: S12.t('feastNotifBody', <Object>[
              AppStrings.dayLabel(e.date),
              e.celebration.name,
            ]),
          ),
    ].take(feastCapacity).toList();
  }

  Future<void> scheduleFeasts({DateTime? now}) async {
    await cancelFeasts();
    final List<({DateTime when, String body})> plan =
        feastPlan(now ?? DateTime.now());
    if (_fakeGranted != null) {
      if (_fakeGranted!) debugFeasts.addAll(plan);
      return;
    }
    if (!_ready) return;
    if (!await isPermissionGranted()) return;
    for (int i = 0; i < plan.length; i++) {
      await _plugin.zonedSchedule(
        id: _feastBaseId + i,
        title: S12.t('feastNotifTitle'),
        body: plan[i].body,
        scheduledDate: tz.TZDateTime.from(plan[i].when, tz.local),
        notificationDetails: _details(),
        payload: todayPayload,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> cancelFeasts() async {
    if (_fakeGranted != null) {
      debugFeasts.clear();
      return;
    }
    if (!_ready) return;
    for (int i = 0; i < feastCapacity; i++) {
      await _plugin.cancel(id: _feastBaseId + i);
    }
  }

  // ---- 1.2.0: novena companion ---------------------------------------

  static const int _novenaBaseId = 5000;
  static const int novenaDays = 9;

  @visibleForTesting
  final List<({DateTime when, String body})> debugNovena =
      <({DateTime when, String body})>[];

  /// One gentle reminder a day, at 7pm, for the days of the novena still to
  /// come. One novena at a time; starting another replaces it.
  static List<({DateTime when, String body})> novenaPlan(
    String title,
    DateTime started,
    DateTime now,
  ) {
    return <({DateTime when, String body})>[
      for (int d = 0; d < novenaDays; d++)
        if (DateTime(started.year, started.month, started.day + d, 19)
            case final DateTime at
            when at.isAfter(now))
          (when: at, body: V12.t('novenaNotifBody', <Object>[d + 1, title])),
    ];
  }

  Future<void> scheduleNovena(String title, DateTime started, {DateTime? now}) async {
    await cancelNovena();
    final List<({DateTime when, String body})> plan =
        novenaPlan(title, started, now ?? DateTime.now());
    if (_fakeGranted != null) {
      if (_fakeGranted!) debugNovena.addAll(plan);
      return;
    }
    if (!_ready) return;
    if (!await isPermissionGranted()) return;
    for (int i = 0; i < plan.length; i++) {
      await _plugin.zonedSchedule(
        id: _novenaBaseId + i,
        title: V12.t('novenaNotifTitle'),
        body: plan[i].body,
        scheduledDate: tz.TZDateTime.from(plan[i].when, tz.local),
        notificationDetails: _details(),
        payload: todayPayload,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> cancelNovena() async {
    if (_fakeGranted != null) {
      debugNovena.clear();
      return;
    }
    if (!_ready) return;
    for (int i = 0; i < novenaDays; i++) {
      await _plugin.cancel(id: _novenaBaseId + i);
    }
  }

  Future<void> cancelDaily() async {
    if (_fakeGranted != null) {
      debugCancelCount++;
      return;
    }
    if (!_ready) return;
    for (int day = 0; day < scheduledDays; day++) {
      await _plugin.cancel(id: _baseId + day);
    }
  }

  Timer debugFireTest(
    Prayer prayer, {
    Duration delay = const Duration(seconds: 10),
  }) {
    return Timer(delay, () async {
      if (!_ready) return;
      await _plugin.show(
        id: _testId,
        title: AppStrings.notifOneOffTitle,
        body: prayer.title,
        notificationDetails: _details(),
        payload: PrayerRepository.payloadFor(prayer),
      );
    });
  }

  static const int _testId = 9999;

  Future<void> cancelAll() async {
    if (_fakeGranted != null) {
      debugCancelCount++;
      return;
    }
    if (!_ready) return;
    await _plugin.cancelAll();
  }

  NotificationDetails _details() => NotificationDetails(
    android: AndroidNotificationDetails(
      AppStrings.notifChannelId,
      AppStrings.notifChannelName,
      channelDescription: AppStrings.notifChannelDescription,
      icon: 'ic_notification',
    ),
    iOS: DarwinNotificationDetails(),
  );

  // Kept for one-off reminders and tests; the daily line no longer names the prayer.
  // ignore: unused_element
  String _fragment(Prayer prayer) {
    if (prayer.paragraphs.isEmpty) return '';
    final String opening = prayer.paragraphs.first.trim();
    for (final String stop in <String>[';', ',', '.']) {
      final int at = opening.indexOf(stop);
      if (at > 0 && at < 80) return opening.substring(0, at);
    }
    return opening;
  }
}
