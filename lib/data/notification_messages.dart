import 'package:flutter/foundation.dart';

/// Varied Catholic notification message library (Phase 2.4).
///
/// Rotates deterministically by day-of-year + offset so users do not receive
/// identical wording repeatedly. Every message is gentle, Catholic, and free
/// of guilt or pressure.
class NotificationMessages {
  const NotificationMessages._();

  static const List<String> morning = <String>[
    'Begin today with God. Your morning prayer is waiting.',
    'Before the day begins, take a moment to pray.',
    'Whatever today brings, walk with faith.',
    'Offer this new morning to the Lord in quiet gratitude.',
    'Start your day anchored in Christ’s peace.',
    'A calm two minutes of morning prayer awaits you.',
  ];

  static const List<String> midday = <String>[
    'Pause for a moment. Reconnect with God.',
    'Take two minutes for prayer in the middle of your day.',
    'Step back from the rush and rest briefly in Christ.',
    'A quiet midday pause for gratitude and renewed strength.',
    'Let the peace of Christ steady the second half of your day.',
  ];

  static const List<String> evening = <String>[
    'End your day with gratitude and prayer.',
    'Bring today’s worries to God before you rest.',
    'Place this day into God’s hands and rest in His peace.',
    'Take a quiet moment for evening examen and night prayer.',
    'Give thanks for today’s graces and commend your night to Christ.',
    'Unwind with a brief Catholic night prayer before sleep.',
  ];

  static const List<String> dailyPrayer = <String>[
    'A new prayer is waiting for you today.',
    'Make a little time for God today.',
    'Today’s Daily Prayer, Scripture and reflection are ready.',
    'Pause for a few quiet minutes with today’s prayer.',
    'Discover today’s theme and pray with the Church.',
    'Your daily moment of prayer and reflection is ready.',
  ];

  static const List<String> scripture = <String>[
    'Today’s Scripture offers a moment of encouragement.',
    'Read today’s Gospel word and brief Catholic reflection.',
    'Let a short passage of Scripture light your path today.',
    'Pause for today’s Scripture of the Day.',
    'A word of hope from Sacred Scripture is waiting for you.',
  ];

  static const List<String> saint = <String>[
    'Discover the saint the Church celebrates today.',
    'Walk with today’s saint and pray with their example.',
    'Meet today’s Saint of the Day in Catholic Prayer Life.',
    'A short reflection from the life of today’s saint awaits.',
    'Draw encouragement from the witness of today’s saint.',
  ];

  static const List<String> intentions = <String>[
    'Take a moment to remember the intentions close to your heart.',
    'Lift up the people and prayers you are carrying today.',
    'Pause to pray for your personal intentions.',
    'Bring those you love before the Lord for a quiet moment.',
    'Return to your prayer intentions with peace and trust.',
  ];

  static const List<String> programmes = <String>[
    'Your next prayer in your journey is ready.',
    'Continue your guided prayer programme today.',
    'Take the next step in your daily prayer journey.',
    'A short session in your guided programme is waiting.',
    'Stay steady on your prayer journey—today’s session is ready.',
  ];

  static const List<String> sunday = <String>[
    'Blessed Sunday. Take a peaceful moment to pray with the Church.',
    'Rejoice on the Lord’s Day with Sunday prayer and Scripture.',
    'Prepare your heart for Sunday Mass and rest in God.',
    'A quiet Sunday prayer to bless your home and family.',
  ];

  static const List<String> advent = <String>[
    'Come, Lord Jesus. Take a quiet Advent moment to pray today.',
    'Pause in the stillness of Advent and prepare room for Christ.',
    'An Advent prayer and Scripture reflection await you today.',
    'Walk in joyful expectation with today’s Advent prayer.',
  ];

  static const List<String> lent = <String>[
    'A quiet Lenten moment of prayer, mercy and renewal awaits.',
    'Walk gently with Christ today through your Lenten prayer.',
    'Pause in Lent to return to the Father with all your heart.',
    'Today’s Lenten reflection and prayer are ready.',
  ];

  static const List<String> easter = <String>[
    'Alleluia! Rejoice in the Risen Lord with today’s Easter prayer.',
    'Let the joy of the Resurrection brighten your day in prayer.',
    'Pause to give thanks for Easter peace and new life in Christ.',
    'Today’s Easter prayer and Scripture are ready for you.',
  ];

  static const List<String> devotional = <String>[
    'Take a calm moment with a traditional Catholic devotion today.',
    'Pause for a short Rosary decade, novena, or quiet prayer.',
    'A peaceful devotional prayer is waiting whenever you are ready.',
    'Step aside for a brief moment of Catholic devotion today.',
    'Refresh your spirit with a classic prayer of the Church.',
  ];

  static const List<String> reengagement = <String>[
    'We’re here whenever you need a moment of prayer.',
    'Take a moment to reconnect with your faith.',
    'A calm, two-minute prayer is waiting whenever you are ready.',
    'Return gently to prayer today—no pressure, just peace.',
  ];

  /// Picks a varied message from [pool] for [day], optionally shifted by [salt].
  static String pick(List<String> pool, DateTime day, {int salt = 0}) {
    if (pool.isEmpty) return '';
    final DateTime d = DateTime.utc(day.year, day.month, day.day);
    final int dayIndex = d.difference(DateTime.utc(2026, 1, 1)).inDays + salt;
    return pool[((dayIndex % pool.length) + pool.length) % pool.length];
  }

  @visibleForTesting
  static int get totalMessageCount =>
      morning.length +
      midday.length +
      evening.length +
      dailyPrayer.length +
      scripture.length +
      saint.length +
      intentions.length +
      programmes.length +
      sunday.length +
      advent.length +
      lent.length +
      easter.length +
      devotional.length +
      reengagement.length;
}
