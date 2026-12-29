import 'app_storage.dart';
import 'spiritual_days.dart';

class ExamenSource {
  const ExamenSource(this.paragraph, this.page);
  final int paragraph;
  final String page;
  String get url => 'https://www.vatican.va/archive/ENG0015/__$page.HTM';
}

class Examen {
  const Examen._();

  /// "1" or "0", followed by "|", then the minute of the day.
  static const String reminderKey = 'examen_bedtime_v1';
  static const String completedKey = 'examen_completed_v1';
  static const int defaultMinute = 21 * 60 + 30;

  static const List<ExamenSource> sources = <ExamenSource>[
    ExamenSource(2638, 'P99'),
    ExamenSource(2652, 'P9D'),
    ExamenSource(1454, 'P4D'),
    ExamenSource(1431, 'P4A'),
    ExamenSource(2842, 'PAB'),
    ExamenSource(2698, 'P9J'),
  ];

  static List<String> get _parts =>
      (AppStorage.getStr(reminderKey) ?? '').split('|');

  static bool get reminderOn => _parts.first == '1';

  static int get minute {
    final List<String> p = _parts;
    final int? m = p.length == 2 ? int.tryParse(p[1]) : null;
    return m != null && m >= 0 && m < 1440 ? m : defaultMinute;
  }

  static void setReminder(bool on, {int? minuteOfDay}) {
    final int m = minuteOfDay ?? minute;
    if (m < 0 || m >= 1440) return;
    AppStorage.setStr(reminderKey, (on ? '1|' : '0|') + m.toString());
  }

  static String? get completedDay => AppStorage.getStr(completedKey);

  static void complete(DateTime now) {
    AppStorage.setStr(completedKey, SpiritualDays.dayKey(now));
    SpiritualDays.record(now);
  }
}
