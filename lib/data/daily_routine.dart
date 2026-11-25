import '../core/entitlement.dart';
import '../core/s12.dart';
import '../core/ui_copy.dart';
import '../models/prayer.dart';
import 'free_tier.dart';
import 'prayer_l10n.dart';
import 'prayer_repository.dart';
import 'rosary.dart';

enum RoutineKind { prayer, intentions, decade, silence }

class RoutineStep {
  const RoutineStep({
    required this.kind,
    required this.title,
    this.text = '',
    this.inEnglish = false,
    this.bookId,
    this.seconds = 0,
  });

  final RoutineKind kind;
  final String title;
  final String text;
  final bool inEnglish;
  final String? bookId;

  /// Reading or quiet time this step is expected to take.
  final int seconds;
}

/// A daily prayer routine of about 2, 5, 10 or 15 minutes, made only of the
/// book's prayers, the user's own intentions and a time of silence. No
/// streaks and nothing recorded: missing a day costs nothing.
class DailyRoutine {
  const DailyRoutine._();

  static const List<int> lengths = <int>[2, 5, 10, 15];

  static const int _wordsPerMinute = 110;
  static const int silenceSeconds = 180;

  static const String _sign = 'cpl-0001';
  static const String _ourFather = 'cpl-0007';
  static const String _hailMary = 'cpl-0004';
  static const String _glory = 'cpl-0011';
  static const String _fatima = 'cpl-0013';
  static const String _memorare = 'cpl-0005';
  static const String _contrition = 'cpl-0016';
  static const String _morning = 'cpl-0077';
  static const String _evening = 'cpl-0132'; // cpl-0297 is ICEL wording (see liturgical-copyright-audit.md)

  static Prayer? _book(String id) {
    for (final Prayer p in PrayerRepository.allPrayers) {
      if (p.bookId == id) return p;
    }
    return null;
  }

  static int _secondsFor(String text, {int times = 1}) {
    final int words = text.split(RegExp(r'\s+')).where((String w) => w.isNotEmpty).length;
    return (words * times * 60 / _wordsPerMinute).round() + 5;
  }

  /// Steps for a routine of about [minutes] on [now], with the user's
  /// open [intentions]. [complete] decides whether prayers outside the free
  /// tier are included; [skipped] reports whether any were left out.
  static ({List<RoutineStep> steps, bool skipped}) build(
    int minutes, {
    required DateTime now,
    List<String> intentions = const <String>[],
    bool? complete,
  }) {
    final bool owner = complete ?? Entitlement.instance.isComplete;
    final List<RoutineStep> out = <RoutineStep>[];
    bool skipped = false;

    void prayer(String id, {String? title}) {
      final Prayer? p = _book(id);
      if (p == null) return;
      if (!owner && !FreeTier.isFree(p, now: now)) {
        skipped = true;
        return;
      }
      final Prayer shown = PrayerL10n.shown(p);
      String text = shown.paragraphs.join('\n\n');
      if (id == _ourFather) {
        text = shown.paragraphs
            .where((String s) => s.trim() != p.title.trim() && s.trim() != 'The Our Father')
            .join('\n');
      }
      out.add(RoutineStep(
        kind: RoutineKind.prayer,
        title: title ?? PrayerL10n.title(p),
        text: text,
        inEnglish: UiCopy.code != 'en' && !PrayerL10n.isTranslated(p),
        bookId: id,
        seconds: _secondsFor(text),
      ));
    }

    final bool morning = now.hour < 14;
    final Prayer? ofDay = PrayerRepository.prayerForDay(now);

    prayer(_sign);
    prayer(morning ? _morning : _evening);
    if (minutes >= 5 && ofDay?.bookId != null) prayer(ofDay!.bookId!);
    if (minutes >= 5) {
      out.add(RoutineStep(
        kind: RoutineKind.intentions,
        title: S12.t('stepIntentions'),
        text: intentions.isEmpty
            ? S12.t('intentionsNone')
            : '${S12.t('intentionsBody')}\n\n${intentions.map((String n) => '• $n').join('\n')}',
        seconds: 60,
      ));
      prayer(_ourFather);
    }
    if (minutes >= 10) {
      final MysterySet set = Rosary.forDay(now);
      final Mystery m = Rosary.mysteries[set]!.first;
      final Prayer? hail = _book(_hailMary);
      if (hail != null) {
        final Prayer shown = PrayerL10n.shown(hail);
        final String text = shown.paragraphs.join('\n\n');
        out.add(RoutineStep(
          kind: RoutineKind.decade,
          title: S12.t('stepDecade', <Object>[m.name]),
          text: '${m.scriptureShown == null ? '' : '${m.scriptureShown}\n\n'}${S12.t('hailTen')}\n\n$text',
          inEnglish: UiCopy.code != 'en' && !PrayerL10n.isTranslated(hail),
          bookId: _hailMary,
          seconds: _secondsFor(text, times: 10),
        ));
      }
      prayer(_glory);
      prayer(_fatima);
      prayer(_memorare);
    }
    if (minutes >= 15) {
      out.add(RoutineStep(
        kind: RoutineKind.silence,
        title: S12.t('stepSilence'),
        text: S12.t('silenceBody'),
        seconds: silenceSeconds,
      ));
      if (morning) {
        final ({String text, bool inEnglish})? s = Rosary.salve();
        if (s != null) {
          out.add(RoutineStep(
            kind: RoutineKind.prayer,
            title: S12.t('stepSalve'),
            text: s.text,
            inEnglish: s.inEnglish,
            bookId: 'cpl-0019',
            seconds: _secondsFor(s.text),
          ));
        }
      } else {
        prayer(_contrition);
      }
    }
    if (minutes < 10) prayer(_glory);
    prayer(_sign);
    return (steps: out, skipped: skipped);
  }

  /// Whole minutes the steps are expected to take (at least 1).
  static int estimateMinutes(List<RoutineStep> steps) {
    final int s = steps.fold<int>(0, (int a, RoutineStep b) => a + b.seconds);
    return (s / 60).round().clamp(1, 999);
  }
}
