import '../core/ui_copy.dart';
import 'saintle_game.dart';
import 'saintle_regions.dart';
import 'saintle_translations.dart';

class SaintleText {
  const SaintleText._();

  static String t(String key, [List<Object> args = const <Object>[]]) {
    String s = values[UiCopy.code]?[key] ?? values['en']?[key] ?? key;
    if (key == 'centuryValue' &&
        UiCopy.code == 'fr' &&
        args.isNotEmpty &&
        args.first == 1) {
      return '1er siècle';
    }
    for (int i = 0; i < args.length; i++) {
      s = s.replaceAll('{$i}', args[i].toString());
    }
    return s;
  }

  static const List<String> _enMonths = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static String month(int m) => UiCopy.month(m, _enMonths[m - 1]);

  static String ordinal(int n) {
    String suffix = 'th';
    if (n % 100 < 11 || n % 100 > 13) {
      suffix = switch (n % 10) {
        1 => 'st',
        2 => 'nd',
        3 => 'rd',
        _ => 'th',
      };
    }
    return '$n$suffix';
  }

  static String clue(SaintleSaint s, SaintleClueKind k) => switch (k) {
    SaintleClueKind.century => t('centuryValue', <Object>[
      UiCopy.code == 'en' ? ordinal(s.century) : s.century,
    ]),
    SaintleClueKind.region => content(s.region),
    SaintleClueKind.patronage => content(s.patronage),
    SaintleClueKind.symbol => content(s.symbol),
    SaintleClueKind.feastMonth => month(s.feastMonth),
    SaintleClueKind.fact => s.fact,
  };

  static String content(String english) =>
      saintleRegions[UiCopy.code]?[english] ?? english;

  static const Map<String, Map<String, String>> values =
      <String, Map<String, String>>{'en': english, ...saintleTranslations};

  static const Map<String, String> english = <String, String>{
    'title': 'Saintle',
    'summary': 'Guess the daily saint in up to six clues. Free for everyone.',
    'today': 'Saintle · Daily saint puzzle',
    'todayDone': 'Saintle · Played today',
    'play': 'Play today’s puzzle',
    'done': 'Played today · See the result',
    'century': 'Century',
    'centuryValue': 'The {0} century',
    'region': 'Region',
    'patronage': 'Patron of',
    'symbol': 'Symbol',
    'feastMonth': 'Feast month',
    'fact': 'Life of the saint',
    'choose': 'Choose a saint',
    'search': 'Search for a saint',
    'noResults': 'No saints found.',
    'confirm': 'Choose {0}',
    'next': 'Show another clue',
    'last': 'This is your last clue.',
    'previous': 'Your guesses',
    'won': 'Well done! You scored {0} points.',
    'lost': 'A difficult saint today. Here is who it was.',
    'reset': 'A new saint arrives every day at midnight UTC.',
    'share': 'Share result',
    'shareFailed': 'Could not open sharing. The result has been copied.',
    'source': 'Read more: {0}',
    'loadError': 'The puzzle could not be loaded.',
    'retry': 'Try again',
    'streak': 'Days in a row: {0}',
    'streakStart': 'Finish today’s puzzle to begin a gentle streak.',
    'streakDone': 'Thank you for spending time with the saints today.',
    'streakWaiting': 'Welcome back whenever you are ready today.',
    'streakReturn': 'Welcome back. Every day is a fresh start.',
    'leaderboard': 'Daily leaderboard',
    'leaderboardUnavailable':
        'The Game Center leaderboard is unavailable right now. You can still play every day.',
    'reminder': 'Daily reminder',
    'reminderTime': 'Reminder time',
    'reminderBody':
        'Today’s saint is waiting. Take a moment to guess who it is.',
    'reminderDenied':
        'Notifications are not allowed. You can allow them in your device settings.',
    'reminderPaused':
        'All reminders are currently turned off or paused in your reminder settings.',
  };
}
