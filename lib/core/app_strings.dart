import 'email_strings.dart';
import 's12.dart';
import '../v12/strings.dart';
import 'day_math.dart';
import 'legal_l10n.dart';
import 'ui_copy.dart';
import 'unlock_copy.dart';

class AppStrings {
  const AppStrings._();

  static const String appName = 'Catholic Prayer Life';
  static const String appTagline = 'A prayer for every moment';

  static const String greetingMorning = 'Good morning';
  static const String greetingAfternoon = 'Good afternoon';
  static const String greetingEvening = 'Good evening';

  static const int greetingAfternoonFrom = 12;
  static const int greetingEveningFrom = 17;

  static String greetingFor(int hour) {
    if (hour < greetingAfternoonFrom) {
      return UiCopy.tr('greetingMorning', greetingMorning);
    }
    if (hour < greetingEveningFrom) {
      return UiCopy.tr('greetingAfternoon', greetingAfternoon);
    }
    return UiCopy.tr('greetingEvening', greetingEvening);
  }

  static const List<String> weekdayNames = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> monthNames = <String>[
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

  static String dateEyebrow(DateTime day, String season) {
    final String weekday = UiCopy.weekday(
      day.weekday,
      weekdayNames[day.weekday - 1],
    );
    final String month = UiCopy.month(day.month, monthNames[day.month - 1]);
    if (UiCopy.code == 'en') return '$weekday ${day.day} $month · $season';
    return '$weekday ${day.day} ${UiCopy.tr('dateOf', '')}$month · $season';
  }

  static String get seasonAdvent => UiCopy.tr('seasonAdvent', 'Advent');
  static String get seasonChristmas =>
      UiCopy.tr('seasonChristmas', 'Christmas');
  static String get seasonLent => UiCopy.tr('seasonLent', 'Lent');
  static String get seasonEaster => UiCopy.tr('seasonEaster', 'Easter');
  static String get seasonPentecost =>
      UiCopy.tr('seasonPentecost', 'Pentecost');
  static String get seasonOrdinary =>
      UiCopy.tr('seasonOrdinary', 'Ordinary Time');

  static String get adventChristmasTitle =>
      UiCopy.tr('adventChristmasTitle', 'Advent & Christmas');
  static String get adventChristmasAction =>
      UiCopy.tr('adventChristmasAction', 'Open');
  static String get fromTheBook => UiCopy.tr('fromTheBook', 'From the book');
  static String get adventChristmasCardMeta => UiCopy.tr(
    'adventChristmasCardMeta',
    'Prayer for Advent · Prayer for Christmas',
  );

  static String get lentEasterTitle =>
      UiCopy.tr('lentEasterTitle', 'Lent & Easter');
  static String get lentEasterCardMeta => UiCopy.tr(
    'lentEasterCardMeta',
    'Lent · Holy Week · Easter, from the book',
  );

  // Prayer Life Complete. 1.2.1: the unlock wording lives in
  // lib/core/unlock_copy.dart so it can be swapped in one place.
  static String get completeTitle =>
      UiCopy.tr('completeTitle', 'Prayer Life Complete');
  static String paywallHeadline(int count) => UnlockCopy.headline(count);
  static List<String> paywallBullets(int count) => <String>[
    for (final String line in UnlockCopy.bullets)
      line.replaceAll('{0}', '$count'),
  ];

  static String paywallBuy(String displayPrice) => UiCopy.tr(
    'paywallBuy',
    'Unlock everything for {0}',
  ).replaceAll('{0}', displayPrice);
  static String get paywallBuyLoading =>
      UiCopy.tr('paywallBuyLoading', 'Unlock everything');
  static const String fallbackPrice = '£4.99';
  static String displayPriceOrFallback(String? price) =>
      (price == null || price.isEmpty) ? fallbackPrice : price;
  static String unlockAllOnce(int count, String price) =>
      UnlockCopy.buttonOnce(count, price);
  static String unlockAll(int count) => UnlockCopy.button(count);
  static String get needUnlock => UiCopy.tr('needUnlock', 'Unlock');

  /// Lead line on the sheet opened from a need or chapter; [locked] counts
  /// only the prayers there that are locked.
  static String needPaywallBody(int locked) => UnlockCopy.needLead(locked);
  static String get upgradePromptTitle => UiCopy.tr(
    'upgradePromptTitle',
    'The rest of the book is here when you are ready',
  );
  static String upgradePromptBody(int count) => UiCopy.tr(
    'upgradePromptBody',
    'Prayer Life Complete unlocks all {0} prayers, for every need. Choose a lifetime purchase or a monthly subscription.',
  ).replaceAll('{0}', '$count');
  static String get paywallUnavailable => UiCopy.tr(
    'paywallUnavailable',
    'The App Store is not available right now. Please try again later.',
  );
  static String get restorePurchases =>
      UiCopy.tr('restorePurchases', 'Restore purchases');
  static String get paywallDismiss => UiCopy.tr('paywallDismiss', 'Not now');
  static String get paywallFooter => UiCopy.tr(
    'paywallFooter',
    'Lifetime option: a one-time purchase charged to your Apple Account. It does not renew.',
  );
  static String get lockedSheetTitle => UnlockCopy.lockFallback;
  static String get lockedSheetBody => UnlockCopy.lockBody;
  static String get secondIntentionPrompt => UiCopy.tr(
    'secondIntentionPrompt',
    'Keep more than one intention with Prayer Life Complete.',
  );
  static String get moreFavouritesPrompt => UiCopy.tr(
    'moreFavouritesPrompt',
    'Save favourites with Prayer Life Complete.',
  );
  static String get settingsCardTitle =>
      UiCopy.tr('settingsCardTitle', 'Unlock everything, once');
  static String settingsCardBody(String displayPrice) => UiCopy.tr(
    'settingsCardBody',
    'Every prayer, unlimited intentions and candles. {0}, one time.',
  ).replaceAll('{0}', displayPrice);
  static String get settingsCardBodyNoPrice => UiCopy.tr(
    'settingsCardBodyNoPrice',
    'Every prayer, unlimited intentions and candles. One time.',
  );
  static String get completeUnlocked =>
      UiCopy.tr('completeUnlocked', 'Unlocked');
  static String get legacyNote => UiCopy.tr(
    'legacyNote',
    'Thank you for supporting Catholic Prayer Life from the start. You have Prayer Life Complete, for good.',
  );
  static String get restoreSuccess => UiCopy.tr(
    'restoreSuccess',
    'Prayer Life Complete is unlocked on this iPhone.',
  );
  static String get restoreNothing => UiCopy.tr(
    'restoreNothing',
    'No purchase found for this Apple Account. If you bought the app before it was free, email hello@modernlife.studio and we will sort it.',
  );
  static String get purchasePending => UiCopy.tr(
    'purchasePending',
    'Your purchase is waiting for approval. It will unlock as soon as it is approved.',
  );
  static String get purchaseFailed => UiCopy.tr(
    'purchaseFailed',
    'The purchase did not go through. You have not been charged.',
  );
  static String get lockedLabel =>
      UiCopy.tr('lockedLabel', 'Part of Prayer Life Complete');
  static String get groupComplete =>
      UiCopy.tr('groupComplete', 'Prayer Life Complete');

  static String get secPotd => UiCopy.tr('secPotd', 'Prayer of the day');
  static String get potdAction => UiCopy.tr('potdAction', 'Pray now');

  static String potdDuration(int minutes) => '· $minutes min';

  static String get secNeeds =>
      UiCopy.tr('secNeeds', 'What do you need today?');
  static List<String> get needs => UiCopy.trList('needs', needsEn);
  static const List<String> needsEn = <String>[
    'Anxiety',
    'Grief',
    'Healing',
    'Guidance',
    'Gratitude',
    'Protection',
  ];

  static String get findTitle => UiCopy.tr('findTitle', 'Find a prayer');
  static String findMeta(int prayers, int sections) =>
      '$prayers ${prayers == 1 ? UiCopy.tr('prayerOne', 'prayer') : UiCopy.tr('prayerMany', 'prayers')} · '
      '$sections ${sections == 1 ? UiCopy.tr('sectionOne', 'section') : UiCopy.tr('sectionMany', 'sections')}';
  static String get secByNeed => UiCopy.tr('secByNeed', 'By need');

  static const String searchQuery = "i can't sleep";
  static const String _resultsMetaSuffix = 'prayers · closest first';
  static const String searchResultsMeta = '18 $_resultsMetaSuffix';

  static String searchResultsMetaFor(int count) =>
      '$count ${UiCopy.tr('resultsMetaSuffix', _resultsMetaSuffix)}';

  static String get secPlainly => UiCopy.tr('secPlainly', 'Or tell it plainly');
  static String get chipMoney =>
      UiCopy.tr('chipMoney', "I'm worried about money");
  static String get chipIll => UiCopy.tr('chipIll', 'Someone is ill');
  static const String clearGlyph = '✕';
  static String get clearTooltip => UiCopy.tr('clearTooltip', 'Clear search');

  static String get emptyLine =>
      UiCopy.tr('emptyLine', 'No prayers found for that.');
  static String get emptyPrompt =>
      UiCopy.tr('emptyPrompt', 'Try a feeling, a saint, or a psalm number.');

  static String get backFind => UiCopy.tr('backFind', 'Find');
  static const String backGlyph = '‹';
  static const String sectionEyebrow = 'Section ';
  static const String needsMetaFormat = '{needs} needs · {prayers} prayers';

  static String sectionEyebrowFor(String numeral) =>
      V12.t('sectionN', <Object>[numeral]);

  static String needsMeta(int needs, int prayers) => UiCopy.tr(
    'needsMetaFormat',
    needsMetaFormat,
  ).replaceFirst('{needs}', '$needs').replaceFirst('{prayers}', '$prayers');

  static String get actAwake => UiCopy.tr('actAwake', 'Screen stays awake');
  static String get actMaySleep => UiCopy.tr('actMaySleep', 'Screen may sleep');
  static String get actAmen => UiCopy.tr('actAmen', 'Amen');
  static String get actLight => UiCopy.tr('actLight', 'Light for someone');
  static String get timerPrefix => UiCopy.tr('timerPrefix', 'Candle lit · ');

  static String get backSearch => UiCopy.tr('backSearch', 'Search');
  static String get backSaved => UiCopy.tr('backSaved', 'Saved');
  static const String textSize = 'Aa';
  static String get prevPrayer => UiCopy.tr('prevPrayer', 'Previous prayer');
  static String get nextPrayer => UiCopy.tr('nextPrayer', 'Next prayer');
  static String get aboutHead => UiCopy.tr('aboutHead', 'About the prayer');
  static String get actListen => UiCopy.tr('actListen', 'Listen');

  static String get actStop => UiCopy.tr('actStop', 'Stop');

  static String get actShare => UiCopy.tr('actShare', 'Share');
  static String get actRemind => UiCopy.tr('actRemind', 'Remind');
  static String get actPray => UiCopy.tr('actPray', 'Pray');
  static String get saveTooltip => UiCopy.tr('saveTooltip', 'Save this prayer');

  static String get speechUnavailable =>
      UiCopy.tr('speechUnavailable', "Audio isn't available on this device.");

  static const String appStoreLink = 'https://apps.apple.com/app/id6820480958';

  static const String shareFooter = 'From Catholic Prayer Life: $appStoreLink';

  static String shareText(String title, String attribution, String body) =>
      '$title\n$attribution\n\n$body\n\n$shareFooter';

  static String get remindInAnHour => UiCopy.tr('remindInAnHour', 'In 1 hour');
  static String get remindThisEvening =>
      UiCopy.tr('remindThisEvening', 'This evening (7pm)');
  static String get remindTomorrowMorning =>
      UiCopy.tr('remindTomorrowMorning', 'Tomorrow morning (8am)');
  static String get remindPickTime =>
      UiCopy.tr('remindPickTime', 'Pick a time');

  static String reminderSetFor(String time) => UiCopy.tr(
    'reminderSetFor',
    'Reminder set for {0}',
  ).replaceAll('{0}', time);

  static String get reminderNeedsPermission => UiCopy.tr(
    'reminderNeedsPermission',
    'Reminders need notification permission.',
  );

  static String get reminderBlocked => UiCopy.tr(
    'reminderBlocked',
    'Notifications are off for this app. Turn them on in Settings.',
  );

  static String get reminderOpenSettings =>
      UiCopy.tr('reminderOpenSettings', 'Settings');

  static String get reminderTimePassed =>
      UiCopy.tr('reminderTimePassed', 'That time has already passed.');
  static String get unmatchedReminderTitle =>
      UiCopy.tr('unmatchedReminderTitle', 'Reminder');
  static String get unmatchedReminderBody => UiCopy.tr(
    'unmatchedReminderBody',
    'This reminder could not be matched to a prayer. '
        'A different prayer was not opened.',
  );
  static String get unmatchedReminderClose =>
      UiCopy.tr('unmatchedReminderClose', 'Close');

  static String get reminderFailed =>
      UiCopy.tr('reminderFailed', 'That reminder could not be set.');

  static String prayerCounter(String need, int index, int total) {
    String label = need.trim();
    final RegExp prefix = RegExp(r'^prayer\s+for\s+', caseSensitive: false);
    if (prefix.hasMatch(label)) {
      label = label.replaceFirst(prefix, '');
    }
    if (UiCopy.code != 'en') {
      return '${need.trim()} · $index / $total';
    }
    return 'Prayer for $label · $index of $total';
  }

  static String get backToday => UiCopy.tr('backToday', 'Today');
  static String get settingsTitle => UiCopy.tr('settingsTitle', 'Settings');
  static String get groupReading => UiCopy.tr('groupReading', 'Reading');
  static String get groupAbout => UiCopy.tr('groupAbout', 'About');
  static String get rowTextSize => UiCopy.tr('rowTextSize', 'Text size');
  static String get rowDailyPrayer =>
      UiCopy.tr('rowDailyPrayer', 'Daily prayer');
  static String get rowReminder => UiCopy.tr('rowReminder', 'Reminder time');
  static String get rowAbout => UiCopy.tr('rowAbout', 'About this app');
  static String get rowSources => UiCopy.tr('rowSources', 'Sources & credits');
  static String get rowContact => UiCopy.tr('rowContact', 'Contact');
  static const String chevronGlyph = '\u203A';
  static const String stepperGlyph = 'A';
  static String get stepperSmaller =>
      UiCopy.tr('stepperSmaller', 'Smaller text');
  static String get stepperLarger => UiCopy.tr('stepperLarger', 'Larger text');
  static const String timeAm = 'AM';
  static const String timePm = 'PM';

  static String timeLabel(int hour, int minute) {
    if (UiCopy.code != 'en') {
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    }
    final int h = hour % 12 == 0 ? 12 : hour % 12;
    final String m = minute.toString().padLeft(2, '0');
    return '$h:$m ${hour < 12 ? timeAm : timePm}';
  }

  static String get savedTitle => UiCopy.tr('savedTitle', 'Saved');
  static String get segPrayers => UiCopy.tr('segPrayers', 'Prayers');
  static String get segIntentions => UiCopy.tr('segIntentions', 'Intentions');
  static String get swipeRemove => UiCopy.tr('swipeRemove', 'Remove');

  static String get savedSwipeHint =>
      UiCopy.tr('savedSwipeHint', 'Tap a row to swipe it open');

  static String get emptyPrayersLead =>
      UiCopy.tr('emptyPrayersLead', 'Nothing saved yet.');
  static String get emptyPrayersBody => UiCopy.tr(
    'emptyPrayersBody',
    'Prayers you save will be here, ready when you need them.',
  );
  static String get emptyPrayersLink =>
      UiCopy.tr('emptyPrayersLink', 'Find a prayer');

  static String get emptyIntentionsLead =>
      UiCopy.tr('emptyIntentionsLead', 'No one on your list yet.');
  static String get emptyIntentionsBody => UiCopy.tr(
    'emptyIntentionsBody',
    'Light a candle for someone and their name stays here.',
  );
  static String get emptyIntentionsLink =>
      UiCopy.tr('emptyIntentionsLink', 'Add an intention');

  static String intentionMeta(int lit, String when) => lit == 0
      ? UiCopy.tr('notLitYet', 'not lit yet')
      : '${UiCopy.tr(lit == 1 ? 'litOnce' : 'litTimes', lit == 1 ? 'lit {0} time' : 'lit {0} times').replaceAll('{0}', '$lit')} · $when';

  static const List<String> _months = <String>[
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December', //
  ];

  static String lastLitLabel(DateTime? at, DateTime now) {
    if (at == null) return '';
    final int days = DayMath.daysBetween(at, now);
    if (days <= 0) return UiCopy.tr('today', 'today');
    if (days == 1) return UiCopy.tr('yesterday', 'yesterday');
    return '${at.day} ${_months[at.month - 1]}';
  }

  static String get addIntention =>
      UiCopy.tr('addIntention', 'Add an intention');
  static String get addIntentionTitle =>
      UiCopy.tr('addIntentionTitle', 'Who are you praying for?');
  static String get addIntentionHint =>
      UiCopy.tr('addIntentionHint', 'A name or a cause');
  static String get addIntentionConfirm =>
      UiCopy.tr('addIntentionConfirm', 'Add');
  static String get addIntentionCancel =>
      UiCopy.tr('addIntentionCancel', 'Cancel');

  static String get lightSheetTitle =>
      UiCopy.tr('lightSheetTitle', 'Light a candle for…');
  static String get lightSheetNew => UiCopy.tr('lightSheetNew', 'Someone new');
  static const String lightSheetLight = 'Light';
  static String candleLitFor(String name) => UiCopy.tr(
    'candleLitFor',
    'A candle is lit for {0}.',
  ).replaceAll('{0}', name);

  /// The privacy policy and contact page in the app language (see
  /// legal_l10n.dart); English when a key has no translation.
  static String _legal(String key, String english) =>
      UiCopy.code == 'en' ? english : (legalL10n[UiCopy.code]?[key] ?? english);

  static String get privacyPageTitle =>
      _legal('privacyPageTitle', "Privacy Policy");
  static String get privacyPolicyText =>
      _legal('privacyPolicyText', "Privacy Policy – Catholic Prayer Life");
  static String get effective => _legal('effective', "Effective date:");
  static String get date => _legal('date', " December 29, 2026");
  static String get personalInformation => EmailStrings.t('publisher');

  static String get summary => _legal('summary', "Summary");
  static String get _originalSummaryText => _legal(
    'summaryText',
    "- The App does not require an account or sign-in.\n- We do not collect, store on our servers, sell, or share your personal information.\n- The App contains no advertising, analytics, or tracking.\n- Everything you create in the App stays on your device and, if Sync with iCloud is on, in your own iCloud account.",
  );

  static String get summaryText {
    final List<String> lines = _originalSummaryText.split('\n');
    if (lines.length > 1) lines[1] = '- ${EmailStrings.t('privacy')}';
    lines.add('- $circlesSummary');
    return lines.join('\n');
  }

  static String get informationCollect =>
      _legal('informationCollect', "Information we collect");
  static String get informationText =>
      '${EmailStrings.t('privacy')}\n\n${EmailStrings.t('privacyDetail')}';

  static String get informationStored =>
      _legal('informationStored', "Information stored on your device");
  static String get informationStoredText => _legal(
    'informationStoredText',
    "To work as you would expect, the App stores the following on your device and, if Sync with iCloud is on, in your own iCloud account:",
  );

  static String get savedPrayers => _legal('savedPrayers', "Saved prayers");
  static String get choose =>
      _legal('choose', "– the prayers you choose to save.");

  static String get prayerIntentions =>
      _legal('prayerIntentions', "Prayer intentions");
  static String get prayerIntentionsText => _legal(
    'prayerIntentionsText',
    "– the intentions, people, and situations you add. You decide what to write.",
  );

  static String get candle => _legal('candle', "Candles");
  static String get candleText => _legal(
    'candleText',
    "– the candles you light and any dedication you add",
  );

  static String get journalRow => _legal('journalRow', "Journal and lists");
  static String get journalRowText => _legal(
    'journalRowText',
    "– your journal notes, the names you add for those who have died and for the family wheel, and your novena progress",
  );

  static String get settingText =>
      _legal('settingText', "– such as your reminder time and preferences");

  static String get thisInformation => _legal(
    'thisInformation',
    "This information is never sent to us or to any third party. If Sync with iCloud is on (it is on unless you turn it off in Settings), your saved prayers, intentions, days prayed, prayer practice, your own prayer routines, reminders, settings, candles, notes, family names and journal are also kept in your own iCloud account using Apple's iCloud key-value storage, so they come back on a new iPhone or after you reinstall the App. We cannot see or access that copy; Apple holds it under its own terms. Turn Sync with iCloud off to stop syncing. Otherwise the information remains on your device until you delete it within the App or delete the App. Depending on your device settings, it may also be included in your own device backups (for example, iCloud or Google backup), which are controlled by you and by Apple or Google under their own terms.",
  );

  static String get pleaseRemember => _legal(
    'pleaseRemember',
    "Please remember that anything you enter, such as names or personal circumstances, is stored on your device, so you may wish to protect your device with a passcode.",
  );

  static String get notification => _legal('notification', "Notifications");
  static String get notificationText => _legal(
    'notificationText',
    "If you choose to turn on prayer reminders, the App asks for permission to send notifications. Reminders are local notifications scheduled on your device. They do not use a push notification service, and no information about them is sent to us. You can turn notifications off at any time in your device settings.",
  );

  static String get sharing => _legal('sharing', "Sharing");
  static String get sharingText => _legal(
    'sharingText',
    "If you choose to share a prayer using your device's share feature, the content you select is passed to the app or service you pick. This happens only when you start it, and what happens next is governed by that app's or service's own privacy policy.",
  );

  static String get textSpeech => _legal('textSpeech', "Text-to-speech");
  static String get textSpeechText => _legal(
    'textSpeechText',
    "If the App offers to read a prayer aloud, it uses your device's built-in speech features. We do not receive any text or audio.",
  );

  static String get purchases => _legal('purchases', "Purchases");
  static String get purchasesText => _legal(
    'purchasesText',
    "The App is sold through the Apple App Store (and, where available, other app stores). Payments are handled entirely by the store. We do not receive your name, address, or payment details. We may receive anonymous, aggregated sales and download reports from the store. The store's handling of your information is governed by its own privacy policy.",
  );

  static String get circlesSummary => _legal(
    'circlesSummary',
    "If you choose to start or join a Novena Circle, the circle keeps only the first name or initial you enter, an anonymous device ID and the days you mark as prayed, on our website, until you leave or the circle is deleted.",
  );

  /// Novena Circles (optional): what a circle stores on our website.
  static String get circlesPrivacy => _legal('circlesPrivacy', "Novena Circles");
  static String get circlesPrivacyText => _legal(
    'circlesPrivacyText',
    "Novena Circles are optional. If you start or join a circle, the App stores on our website, modernlife.studio, only the first name or initial you enter for the circle, an anonymous ID created on your device, a secret code that proves you are that member, the circle's novena and start date, and the days you mark as prayed in the circle. Other members of the circle can see your first name or initial and whether you have prayed each day. We do not ask for an account, email address or full name, and we do not use this information for advertising, analytics or tracking. Like any web request, connecting to the circle lets modernlife.studio see your device's IP address; the circle service uses it only to limit misuse and does not store it. You can leave a circle at any time, which deletes your name and prayed days from it; if the host leaves, the circle closes. Circles are deleted automatically about 30 days after their novena ends. If you never start or join a circle, none of this applies.",
  );

  static String get thirdParty => _legal('thirdParty', "Third-party services");
  static String get _originalThirdPartyText => _legal(
    'thirdPartyText',
    "The App does not include third-party advertising, analytics, or tracking services. On its own, it connects to the internet for only two small checks, each at most once a day: to tell you when a new version is available, it asks the Apple App Store for the latest version number; and to keep the Pope's monthly prayer intentions up to date, it downloads a public file (intentions.json) from our website, modernlife.studio. Like any web request, this download lets modernlife.studio see your device's IP address.",
  );

  static String get childrenPrivacy =>
      _legal('childrenPrivacy', "Children's privacy");
  static String get thirdPartyText =>
      '$_originalThirdPartyText ${EmailStrings.t('thirdParty')}';

  static String get childrenPrivacyText => EmailStrings.t('children');

  static String get yourRights => _legal('yourRights', "Your rights");
  static String get yourRightsText => EmailStrings.t('rights');

  static String get internationalUser =>
      _legal('internationalUser', "International users");
  static String get internationalUserText => EmailStrings.t('international');

  static String get changesPolicy =>
      _legal('changesPolicy', "Changes to this policy");
  static String get changesPolicyText => _legal(
    'changesPolicyText',
    "We may update this policy from time to time, for example if the App's features change. The effective date above shows when it was last updated. Material changes will be reflected in the updated policy and, where appropriate, in the App.",
  );

  static String get contact => _legal('contact', "Contact");
  static String get contactText => _legal(
    'contactText',
    "Modern Life\n45 Palmer Road, Sandbach CW11 4EZ, United Kingdom\nEmail: hello@modernlife.studio\nWebsite: https://modernlife.studio ",
  );

  static String get contactInfo => _legal('contactInfo', "Get in touch");
  static String get aboutQuestion => _legal(
    'aboutQuestion',
    "Have a question about Modern Life’s Catholic apps, church IT services, or books? We’d love to hear from you. Send an email and we’ll get back to you as soon as we can.",
  );

  static String get canHelp => _legal('canHelp', "How we can help");
  static String get catholicApps => _legal('catholicApps', "Catholic apps");
  static String get catholicAppText => _legal(
    'catholicAppText',
    "Questions about Catholic Prayer Life and our other apps, including features, support, and feedback.",
  );

  static String get churchServices =>
      _legal('churchServices', "Church IT services");
  static String get churchServicesText => _legal(
    'churchServicesText',
    "Enquiries from parishes and dioceses about websites, livestreaming, digital giving, and parish tech audits.",
  );

  static String get books => _legal('books', "Books");
  static String get booksText => _legal(
    'booksText',
    "Questions about our books, availability, bulk orders, or press and review copies.",
  );

  static String get preferWrite =>
      _legal('preferWrite', "Prefer to write directly?");
  static String get preferWriteText => _legal(
    'preferWriteText',
    "Email is the best way to reach us. We read every message and reply as promptly as we can.",
  );

  static String get aboutPageTitle =>
      UiCopy.tr('aboutPageTitle', 'About this app');
  static List<String> get aboutPageBody =>
      UiCopy.trList('aboutPageBody', const <String>[
        'A quiet place to pray, whatever the day has brought you.',
        'Browse prayers by what you need, save the ones you return to, and '
            'light a candle for the people on your heart.',
        'Everything works offline, and nothing you do here leaves your phone.',
      ]);

  static String get sourcesTitle =>
      UiCopy.tr('sourcesTitle', 'Sources & credits');
  static List<String> get sourcesBody => UiCopy.trList(
    'sourcesBody',
    const <String>[
      'Each prayer names its author or tradition beneath its title. Texts are '
          'traditional prayers of the Catholic Church and writings of the '
          'saints. Where the printed wording belongs to another publisher, the '
          'app shows a public-domain text or our own translation from the '
          'original instead; see Acknowledgements.',
      'Typeface: EB Garamond, used under the SIL Open Font License.',
    ],
  );

  /// Settings › Acknowledgements. The intro is translated; the credit lines
  /// stay in English as the rights holders word them.
  static List<String> get acknowledgements => <String>[
    S12.t('ackIntro'),
    S12.t('ackCreditsHead'),
    ...ackCredits,
  ];

  static const List<String> ackCredits = <String>[
    'English translation of the Benedictus, Magnificat and Nunc dimittis '
        '© 1988 English Language Liturgical Consultation (ELLC). Used freely '
        'with acknowledgement.',
    'Scripture quotations marked Douay-Rheims: the Douay-Rheims Bible, '
        'Challoner revision, public domain.',
    'Prayers marked “our translation”: translated for this app from the '
        'Latin, Polish, Spanish and Umbrian originals. © Modern Life Press.',
    'Prayers marked “traditional” or “public domain”: traditional English '
        'texts of the Catholic Church, such as the pre-1970 Nicene Creed and '
        'the traditional Act of Contrition.',
    'Splendor Paternae Gloriae, translated by Robert Bridges (1899); Veni '
        'Sancte Spiritus, translated by Edward Caswall (1849); Adoro Te '
        'Devote, translated by Gerard Manley Hopkins; “All creatures of our '
        'God and King”, William H. Draper (1919). Public domain.',
    'Litanies, Stations of the Cross and novenas: public-domain texts from '
        'the older prayer books named on each devotion.',
    'Church calendar: prepared with the open-source romcal project, MIT '
        'licence.',
    'Typeface: EB Garamond, used under the SIL Open Font License.',
  ];

  static const String contactTitle = 'Contact';
  static const String contactEmail = 'hello@modernlife.studio';
  static List<String> get contactBody =>
      UiCopy.trList('contactBody', const <String>[
        'Questions, corrections or a prayer you would like to see here? '
            'We would love to hear from you.',
      ]);

  static String get emptySectionLine => UiCopy.tr(
    'emptySectionLine',
    'Prayers for this section are on their way.',
  );
  static String get emptySectionPrompt =>
      UiCopy.tr('emptySectionPrompt', 'Until then, browse every need in Find.');
  static String get emptySectionLink => UiCopy.tr('emptySectionLink', 'Find');

  static String get emptyNeedLine =>
      UiCopy.tr('emptyNeedLine', 'Prayers for this need are on their way.');
  static String get emptyNeedPrompt =>
      UiCopy.tr('emptyNeedPrompt', 'Until then, browse every need in Find.');
  static String get emptyNeedLink => UiCopy.tr('emptyNeedLink', 'Find');

  static const String notifChannelId = 'prayers';
  static String get notifChannelName =>
      UiCopy.tr('notifChannelName', 'Prayers');
  static String get notifChannelDescription => UiCopy.tr(
    'notifChannelDescription',
    'Gentle prayer reminders, at the times you choose.',
  );
  static String get notifTitle => UiCopy.tr('notifTitle', 'Prayer of the day');

  static String get notifOneOffTitle =>
      UiCopy.tr('notifOneOffTitle', 'A prayer for you');

  static String notifBody(String title, String fragment) {
    const int limit = 100;
    final String joined = '$title — $fragment';
    if (joined.length <= limit) return joined;
    return '${joined.substring(0, limit - 1).trimRight()}…';
  }

  static String get prePromptTitle =>
      UiCopy.tr('prePromptTitle', 'Gentle prayer reminders?');
  static String get prePromptBody => UiCopy.tr(
    'prePromptBody',
    'Only the reminders you turn on, at the times you choose. '
        'You can change or stop them any time in Settings.',
  );
  static String get prePromptYes => UiCopy.tr('prePromptYes', 'Yes');
  static String get prePromptNo => UiCopy.tr('prePromptNo', 'Not now');

  static String get tabToday => UiCopy.tr('tabToday', 'Today');
  static String get tabFind => UiCopy.tr('tabFind', 'Find');
  static String get tabSaved => UiCopy.tr('tabSaved', 'Saved');

  static const String eyebrowSections = 'Sections';
  static const String eyebrowNeeds = 'Pray for';
  static String get eyebrowSeason => UiCopy.tr('eyebrowSeason', 'Season');
  static const String eyebrowPrayers = 'Prayers';
  static const String eyebrowSource = 'Source';

  static String get actionBack => UiCopy.tr('actionBack', 'Back');
  static const String actionSave = 'Save';
  static const String actionSaved = 'Saved';
  static const String actionShare = 'Share';
  static const String actionOpenPdf = 'Open PDF';
  static const String actionClearFilters = 'Clear filters';
  static const String actionRetry = 'Try again';
  static const String actionDone = 'Done';

  static String get searchHint =>
      UiCopy.tr('searchHint', 'Search a need, saint or psalm');
  static const String searchNoResultsTitle = 'No prayers found';
  static const String searchNoResultsBody =
      'Try a different word, or browse by need.';

  static const String emptySavedTitle = 'Nothing saved yet';
  static const String emptySavedBody =
      'Prayers you save will appear here for quick access.';
  static const String emptySectionTitle = 'No prayers in this section';
  static const String emptyNeedTitle = 'No prayers for this need';

  static const String loading = 'Loading…';
  static const String errorLoadTitle = 'Could not load prayers';
  static const String errorLoadBody =
      'Something went wrong reading the prayer library.';
  static const String errorPdfMissing = 'This prayer has no PDF.';

  static String get settingsTooltip => UiCopy.tr('settingsTooltip', 'Settings');

  static const String aboutTitle = 'About';
  static const String aboutBody =
      'A reference collection of traditional Catholic prayers, '
      'gathered for daily use.';

  // 1.1.1
  static String get onboardTitle =>
      UiCopy.tr('onboardTitle', 'Welcome to Catholic Prayer Life');
  static String onboardBody(int count) => UiCopy.tr(
    'onboardBody',
    "Always free: today's prayer, the essential Catholic prayers, the first "
        'prayer in every chapter and in each of the six topics on Today, plus one '
        'intention and candle. Prayer Life Complete unlocks all {0} prayers in the '
        'book with a lifetime purchase or an optional monthly subscription.',
  ).replaceAll('{0}', '$count');
  static String get onboardStart => UiCopy.tr('onboardStart', 'Start praying');
  static String get onboardSee =>
      UiCopy.tr('onboardSee', 'See Prayer Life Complete');
  static String get rateRow => UiCopy.tr('rateRow', 'Rate Prayer Life');
  static const String writeReviewUrl =
      'https://apps.apple.com/app/id6820480958?action=write-review';
  static String get sanctuary => UiCopy.tr('sanctuary', 'Sanctuary');
  static String get sanctuaryTip => UiCopy.tr(
    'sanctuaryTip',
    'To silence your iPhone, turn on Do Not Disturb or a Focus in Control Centre.',
  );
  static String get sanctuaryOnLabel =>
      UiCopy.tr('sanctuaryOnLabel', 'Sanctuary is on. Tap to turn it off.');
  static String get sanctuaryOffLabel => UiCopy.tr(
    'sanctuaryOffLabel',
    'Sanctuary: a dim, candlelit screen with larger text.',
  );
  static String prayingFor(String name) =>
      UiCopy.tr('prayingFor', 'Praying for {0}').replaceAll('{0}', name);
  static String get intentionDateLabel =>
      UiCopy.tr('intentionDateLabel', 'Date (optional)');
  static String get intentionDateClear =>
      UiCopy.tr('intentionDateClear', 'No date');
  static String get letThemKnow =>
      UiCopy.tr('letThemKnow', 'Let them know you prayed');
  static String get prayedForYou =>
      UiCopy.tr('prayedForYou', "I've been praying for you.");
  static String get prayedShareText =>
      '$prayedForYou\nCatholic Prayer Life: https://apps.apple.com/app/id6820480958';
  static String get markAnswered =>
      UiCopy.tr('markAnswered', 'Mark as answered');
  static String get unmarkAnswered =>
      UiCopy.tr('unmarkAnswered', 'Unmark answered');
  static String get answeredGroup =>
      UiCopy.tr('answeredGroup', 'Answered prayers');
  static String answeredMeta(String added, String answered) => UiCopy.tr(
    'answeredMeta',
    'Added {0} · Answered {1}',
  ).replaceAll('{0}', added).replaceAll('{1}', answered);
  static String get welcomeBack =>
      UiCopy.tr('welcomeBack', "Welcome back. Today's prayer is ready.");
  static String get dailyReminderBody => UiCopy.tr(
    'dailyReminderBody',
    "Today's prayer is ready, whenever you are.",
  );
  static String get intentionOptions =>
      UiCopy.tr('intentionOptions', 'Options');

  /// "Tuesday 8 December" (localised), for calendar rows.
  static String dayLabel(DateTime day) {
    final String weekday = UiCopy.weekday(
      day.weekday,
      weekdayNames[day.weekday - 1],
    );
    final String month = UiCopy.month(day.month, monthNames[day.month - 1]);
    if (UiCopy.code == 'en') return '$weekday ${day.day} $month';
    return '$weekday ${day.day} ${UiCopy.tr('dateOf', '')}$month';
  }

  static String get updateAvailableTitle =>
      UiCopy.tr('updateAvailableTitle', 'A new version is available');
  static String get updateAvailableBody => UiCopy.tr(
    'updateAvailableBody',
    'A newer version is ready on the App Store.',
  );
  static String get updateAvailableAction =>
      UiCopy.tr('updateAvailableAction', 'Update');
  static String get updateAvailableLater =>
      UiCopy.tr('updateAvailableLater', 'Not now');

  static String shortDate(DateTime d) =>
      '${d.day} ${UiCopy.month(d.month, monthNames[d.month - 1])} ${d.year}';
}
