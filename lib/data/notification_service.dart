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
import '../v12/extras.dart' show NovenaProgress;
import 'app_storage.dart';
import 'app_analytics.dart';
import 'deep_links.dart';
import 'devotions.dart';
import 'prayer_l10n.dart';
import '../models/prayer.dart';
import 'prayer_repository.dart';
import 'reminder_plan.dart';

/// Local reminders only: everything is scheduled on the device, nothing is
/// sent to a server and there is no push service.
///
/// 1.2.3: every reminder type goes through one rolling plan
/// ([ReminderPlanner]) so the pending count always stays under the iOS
/// limit of 64. The plan is rebuilt on launch, on a new day, after a time
/// zone change and whenever a reminder setting changes.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const TimeOfDay defaultReminderTime = TimeOfDay(hour: 7, minute: 0);

  /// Days ahead each repeating reminder is scheduled (rolling window).
  static const int scheduledDays = ReminderPlanner.windowDays;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;
  bool get isReady => _ready;

  String? _zoneId;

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
      _zoneId = zone.identifier;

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

  /// True when the device's time zone changed since the last check (the
  /// schedule must then be rebuilt so reminders keep their wall-clock time).
  Future<bool> refreshTimeZone() async {
    if (!_ready) return false;
    try {
      final TimezoneInfo zone = await FlutterTimezone.getLocalTimezone();
      if (zone.identifier == _zoneId) return false;
      tz.setLocalLocation(tz.getLocation(zone.identifier));
      _zoneId = zone.identifier;
      return true;
    } catch (_) {
      return false;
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

  /// What a fake platform currently holds as pending, by id.
  @visibleForTesting
  final Map<int, PlannedReminder> debugPending = <int, PlannedReminder>{};

  /// The clock the fake platform plans from (tests).
  @visibleForTesting
  DateTime? debugNow;

  @visibleForTesting
  void debugFakePlatform({required bool granted, bool blocked = false}) {
    _fakeGranted = granted;
    _fakeBlocked = blocked;
    _clearDebug();
  }

  @visibleForTesting
  void debugReset() {
    _fakeGranted = null;
    _fakeBlocked = null;
    _clearDebug();
  }

  void _clearDebug() {
    debugScheduled.clear();
    debugOneOffs.clear();
    debugEvening.clear();
    debugFeasts.clear();
    debugNovena.clear();
    debugPending.clear();
    debugNow = null;
    debugCancelCount = 0;
    debugOpenedSettings = 0;
    _declinedThisSession = false;
    // Each widget test runs in its own zone; a chain left over from an earlier
    // test would never resume, so start a fresh one.
    _chain = Future<void>.value();
  }

  bool get _fake => _fakeGranted != null;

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

  /// The same wall-clock time [days] calendar days after [t]. Adding a
  /// [Duration] of n days would drift an hour after a clock change.
  @visibleForTesting
  static tz.TZDateTime nextDay(tz.TZDateTime t, int days) => tz.TZDateTime(
    t.location,
    t.year,
    t.month,
    t.day + days,
    t.hour,
    t.minute,
  );

  // ---- The one schedule --------------------------------------------------

  /// Every reminder choice, read from the device.
  static ReminderSettings currentSettings({DateTime? now}) {
    ReminderSettings load() {
      final TimeOfDay morning = AppStorage.reminderTime ?? defaultReminderTime;
      final TimeOfDay evening = eveningTime;
      return ReminderStore.load(
        morningOn: AppStorage.dailyOn ?? true,
        morningMinute: morning.hour * 60 + morning.minute,
        eveningOn: eveningOn,
        eveningMinute: evening.hour * 60 + evening.minute,
        feastsOn: feastsOn,
        now: now,
      );
    }

    final ReminderSettings s = load();
    if (s.novena != null) return s;
    // 1.2.2 kept only the novena's id; rebuild its reminder from that.
    final NovenaReminder? legacy = _legacyNovena();
    if (legacy == null) return s;
    ReminderStore.setNovena(legacy);
    return load();
  }

  /// The key NovenaCompanion keeps the reminding novena's id under.
  static const String novenaCompanionKey = 'novena_remind';

  static NovenaReminder? _legacyNovena() {
    final String? id = AppStorage.getStr(novenaCompanionKey);
    if (id == null) return null;
    final DateTime? started = NovenaProgress.started(id);
    if (started == null) return null;
    String title = id;
    try {
      title = Devotions.byId(id)?.title ?? id;
    } catch (_) {}
    return NovenaReminder(title: title, started: started, id: id);
  }

  Future<void> _chain = Future<void>.value();

  /// Rebuilds the whole schedule from the current choices and returns how
  /// many reminders are now pending. Calls are queued, never interleaved.
  Future<int> reschedule({DateTime? now}) {
    final Completer<int> done = Completer<int>();
    _chain = _chain.then((_) async {
      try {
        done.complete(await _reschedule(now ?? debugNow ?? DateTime.now()));
      } catch (_) {
        done.complete(0);
      }
    });
    return done.future;
  }

  Future<int> _reschedule(DateTime now) async {
    if (_fake) {
      final List<PlannedReminder> plan = ReminderPlanner.build(
        currentSettings(now: now),
        now,
      );
      debugPending.clear();
      if (_fakeGranted!) {
        for (final PlannedReminder r in plan) {
          debugPending[r.id] = r;
        }
      }
      return debugPending.length;
    }
    if (!_ready) return 0;
    if (!await isPermissionGranted()) return 0;

    List<PendingNotificationRequest> pending = <PendingNotificationRequest>[];
    try {
      pending = await _plugin.pendingNotificationRequests();
    } on PlatformException {
      pending = <PendingNotificationRequest>[];
    }
    // One-offs set by an older version keep their own time; leave them to
    // fire, and leave room for them in the budget.
    final int legacy = pending
        .where(
          (PendingNotificationRequest p) => ReminderIds.isLegacyOneOff(p.id),
        )
        .length;
    final List<PlannedReminder> plan = ReminderPlanner.build(
      currentSettings(now: now),
      now,
      budget: ReminderPlanner.maxPending - legacy,
    );
    final Set<int> keep = <int>{for (final PlannedReminder r in plan) r.id};
    for (final PendingNotificationRequest p in pending) {
      if (keep.contains(p.id) ||
          p.id == ReminderIds.test ||
          ReminderIds.isLegacyOneOff(p.id)) {
        continue;
      }
      await _plugin.cancel(id: p.id);
    }
    for (final PlannedReminder r in plan) {
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        // Wall-clock time in the device zone, so a clock change never
        // moves a reminder by an hour.
        scheduledDate: tz.TZDateTime(
          tz.local,
          r.when.year,
          r.when.month,
          r.when.day,
          r.when.hour,
          r.when.minute,
        ),
        notificationDetails: _details(),
        payload: r.payload,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
    AppAnalytics.track(
      'notification_scheduled',
      AnalyticsCategory.notifications,
      properties: <String, Object>{'count': plan.length},
      now: now,
    );
    return plan.length;
  }

  // ---- Morning prayer (the daily reminder) -------------------------------

  Future<void> scheduleDaily(TimeOfDay time) async {
    AppStorage.setReminderTime(time);
    debugCancelCount++;
    if (_fake && _fakeGranted!) debugScheduled.add(time);
    await reschedule();
  }

  Future<void> cancelDaily() async {
    debugCancelCount++;
    await reschedule();
  }

  Future<bool> scheduleOneOff(Prayer prayer, DateTime when) async {
    if (_fake) {
      if (!_fakeGranted!) return false;
    } else {
      if (!_ready) return false;
      if (!await isPermissionGranted()) return false;
    }
    final DateTime now = debugNow ?? DateTime.now();
    if (!when.isAfter(now)) return false;
    final List<OneOffReminder> kept = <OneOffReminder>[
      for (final OneOffReminder o in ReminderStore.oneOffs)
        if (o.when.isAfter(now)) o,
    ];
    if (kept.length >= ReminderPlanner.maxOneOffs) return false;
    kept.add(
      OneOffReminder(
        payload: PrayerRepository.payloadFor(prayer),
        title: PrayerL10n.title(prayer),
        when: when,
      ),
    );
    ReminderStore.setOneOffs(kept);
    if (_fake) debugOneOffs.add((prayer: prayer, when: when));
    await reschedule();
    return true;
  }

  // ---- 1.2.0: evening prayer and great-feast reminders -------------------

  /// Payload that opens the Today tab.
  static const String todayPayload = ReminderPayloads.today;

  static const int feastCapacity = ReminderPlanner.feastCapacity;
  static const TimeOfDay defaultEveningTime = TimeOfDay(hour: 21, minute: 0);

  static const String _eveningOnKey = 'evening_on';
  static const String _eveningTimeKey = 'evening_time';
  static const String _feastOnKey = 'feast_reminders_on';

  static bool get eveningOn => AppStorage.getFlag(_eveningOnKey);
  static bool get feastsOn => AppStorage.getFlag(_feastOnKey);

  static TimeOfDay get eveningTime {
    final int? m = ReminderStore.parseMinute(
      AppStorage.getStr(_eveningTimeKey),
    );
    if (m == null) return defaultEveningTime;
    return TimeOfDay(hour: m ~/ 60, minute: m % 60);
  }

  static void saveEvening({required bool on, TimeOfDay? time}) {
    AppStorage.setFlag(_eveningOnKey, on);
    if (time != null) {
      AppStorage.setStr(
        _eveningTimeKey,
        ReminderStore.formatMinute(time.hour * 60 + time.minute),
      );
    }
  }

  static void saveFeasts(bool on) => AppStorage.setFlag(_feastOnKey, on);

  @visibleForTesting
  final List<TimeOfDay> debugEvening = <TimeOfDay>[];

  @visibleForTesting
  final List<({DateTime when, String body})> debugFeasts =
      <({DateTime when, String body})>[];

  Future<void> scheduleEvening(TimeOfDay time) async {
    debugEvening.clear();
    if (_fake && _fakeGranted!) debugEvening.add(time);
    await reschedule();
  }

  Future<void> cancelEvening() async {
    debugEvening.clear();
    await reschedule();
  }

  /// Reminders for the universal holy days (canon 1246) that fall on a
  /// weekday in the next 120 days of the chosen calendar: two days before,
  /// at 6pm, and only when that moment is still ahead.
  static List<({DateTime when, String body})> feastPlan(DateTime now) =>
      ReminderPlanner.feastPlan(now);

  Future<void> scheduleFeasts({DateTime? now}) async {
    debugFeasts.clear();
    if (_fake && _fakeGranted!) {
      debugFeasts.addAll(feastPlan(now ?? DateTime.now()));
    }
    await reschedule(now: now);
  }

  Future<void> cancelFeasts() async {
    debugFeasts.clear();
    await reschedule();
  }

  // ---- 1.2.0: novena companion ---------------------------------------

  static const int novenaDays = ReminderPlanner.novenaDays;

  @visibleForTesting
  final List<({DateTime when, String body})> debugNovena =
      <({DateTime when, String body})>[];

  /// One gentle reminder a day, at 7pm, for the days of the novena still to
  /// come. One novena at a time; starting another replaces it.
  static List<({DateTime when, String body})> novenaPlan(
    String title,
    DateTime started,
    DateTime now,
  ) => ReminderPlanner.novenaPlan(title, started, now);

  Future<void> scheduleNovena(
    String title,
    DateTime started, {
    DateTime? now,
    String? id,
  }) async {
    ReminderStore.setNovena(
      NovenaReminder(title: title, started: started, id: id),
    );
    debugNovena.clear();
    if (_fake && _fakeGranted!) {
      debugNovena.addAll(novenaPlan(title, started, now ?? DateTime.now()));
    }
    await reschedule(now: now);
  }

  Future<void> cancelNovena() async {
    ReminderStore.setNovena(null);
    debugNovena.clear();
    await reschedule();
  }

  // ---- 1.2.3: one place to stop everything -----------------------------

  /// "Turn all reminders off": every switch off and nothing left pending.
  Future<void> turnAllOff() async {
    ReminderStore.allOff();
    AppStorage.setDailyOn(false);
    saveEvening(on: false);
    saveFeasts(false);
    AppStorage.setStr(novenaCompanionKey, null);
    debugScheduled.clear();
    debugEvening.clear();
    debugFeasts.clear();
    debugNovena.clear();
    await cancelAll();
  }

  Timer debugFireTest(
    Prayer prayer, {
    Duration delay = const Duration(seconds: 10),
  }) {
    return Timer(delay, () async {
      if (!_ready) return;
      await _plugin.show(
        id: ReminderIds.test,
        title: AppStrings.notifOneOffTitle,
        body: prayer.title,
        notificationDetails: _details(),
        payload: PrayerRepository.payloadFor(prayer),
      );
    });
  }

  Future<void> cancelAll() async {
    if (_fake) {
      debugCancelCount++;
      debugPending.clear();
      return;
    }
    if (!_ready) return;
    await _plugin.cancelAll();
  }

  /// Where a tapped reminder should open. Unknown "open:" payloads fall
  /// back to Today; prayer payloads (cpl:book:...) return null and are
  /// opened as a prayer, which shows the locked page when it is locked.
  static DeepLink? linkForPayload(String payload) {
    if (!payload.startsWith('open:')) return null;
    final String rest = payload.substring('open:'.length);
    return DeepLinks.parseRoute('/$rest') ?? const DeepLink(LinkKind.today);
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
}
