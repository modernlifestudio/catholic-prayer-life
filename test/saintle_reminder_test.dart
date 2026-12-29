import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/reminder_plan.dart';
import 'package:catholic_prayer/saintle/saintle_reminders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppStorage.debugClearMemory();
    await AppStorage.init();
    SaintleReminders.disable();
    NotificationService.instance.debugFakePlatform(granted: true);
  });

  tearDown(() {
    SaintleReminders.disable();
    NotificationService.instance.debugReset();
  });

  test('Saintle reminder IDs do not overlap other reminder kinds', () {
    final Set<int> others = <int>{ReminderIds.test};
    for (final ReminderKind k in ReminderKind.values) {
      if (k == ReminderKind.saintle) continue;
      final int base = ReminderIds.baseFor(k);
      for (int i = 0; i < ReminderIds.rangeSize; i++) {
        others.add(base + i);
      }
    }
    for (int i = 0; i < 100; i++) {
      final int id = ReminderIds.saintle + i;
      expect(others.contains(id), isFalse);
      expect(ReminderIds.kindOf(id), ReminderKind.saintle);
    }
  });

  test('reminders skip the completed day and respect quiet hours', () {
    final DateTime now = DateTime(2027, 1, 2, 8);
    final DateTime day = DateTime(2027, 1, 2, 12);

    List<PlannedReminder> saintle(ReminderSettings s) => ReminderPlanner.build(
      s,
      now,
    ).where((PlannedReminder r) => r.kind == ReminderKind.saintle).toList();

    expect(saintle(const ReminderSettings()), isEmpty);

    final List<PlannedReminder> s = saintle(
      const ReminderSettings(saintleMinute: 12 * 60),
    );
    expect(s.length, inInclusiveRange(14, 15));
    expect(s.first.when, day);
    expect(s.first.id, 12000);
    expect(s.first.payload, 'open:saintle');

    final String completed = day.toUtc().toIso8601String().substring(0, 10);
    final List<PlannedReminder> after = saintle(
      ReminderSettings(
        saintleMinute: 12 * 60,
        saintleCompletedDays: <String>{completed},
      ),
    );
    expect(after.length, s.length - 1);
    expect(after.any((PlannedReminder r) => r.when == day), isFalse);

    expect(
      saintle(const ReminderSettings(saintleMinute: 12 * 60, masterOn: false)),
      isEmpty,
    );
    expect(
      saintle(
        const ReminderSettings(
          saintleMinute: 23 * 60,
          quiet: QuietHours(startMinute: 22 * 60, endMinute: 7 * 60),
        ),
      ),
      isEmpty,
    );
  });

  test(
    'opting in requests permission and turning all reminders off clears it',
    () async {
      expect(SaintleReminders.enabled, isFalse);
      NotificationService.instance.debugFakePlatform(granted: false);
      expect(await SaintleReminders.setEnabled(true), isFalse);
      expect(SaintleReminders.enabled, isFalse);

      NotificationService.instance.debugFakePlatform(granted: true);
      expect(await SaintleReminders.setEnabled(true), isTrue);
      await SaintleReminders.setMinute(15 * 60);
      final List<PlannedReminder> pending = NotificationService
          .instance
          .debugPending
          .values
          .where((PlannedReminder r) => r.kind == ReminderKind.saintle)
          .toList();
      expect(pending, isNotEmpty);
      expect(pending.every((PlannedReminder r) => r.when.hour == 15), isTrue);

      ReminderStore.allOff();
      expect(SaintleReminders.enabled, isFalse);
    },
  );

  test('reminder opens Saintle', () {
    expect(
      NotificationService.linkForPayload('open:saintle'),
      const DeepLink(LinkKind.page, 'saintle'),
    );
  });
}
