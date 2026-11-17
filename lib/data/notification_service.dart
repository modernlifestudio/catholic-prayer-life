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
import '../models/prayer.dart';
import 'prayer_repository.dart';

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
      const AndroidNotificationChannel(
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
    if (!first.isAfter(now)) {
      first = first.add(const Duration(days: 1));
    }

    for (int day = 0; day < scheduledDays; day++) {
      final tz.TZDateTime when = first.add(Duration(days: day));
      final Prayer? prayer = PrayerRepository.prayerForDay(when);
      if (prayer == null) return;

      await _plugin.zonedSchedule(
        id: _baseId + day,
        title: AppStrings.notifTitle,
        body: AppStrings.notifBody(prayer.title, _fragment(prayer)),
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
      body: prayer.title,
      scheduledDate: at,
      notificationDetails: _details(),
      payload: PrayerRepository.payloadFor(prayer),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    return true;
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

  NotificationDetails _details() => const NotificationDetails(
    android: AndroidNotificationDetails(
      AppStrings.notifChannelId,
      AppStrings.notifChannelName,
      channelDescription: AppStrings.notifChannelDescription,
      icon: 'ic_notification',
    ),
    iOS: DarwinNotificationDetails(),
  );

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
