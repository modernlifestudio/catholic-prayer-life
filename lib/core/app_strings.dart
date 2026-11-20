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
    if (hour < greetingAfternoonFrom) return greetingMorning;
    if (hour < greetingEveningFrom) return greetingAfternoon;
    return greetingEvening;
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
    final String weekday = weekdayNames[day.weekday - 1];
    final String month = monthNames[day.month - 1];
    return '$weekday ${day.day} $month · $season';
  }

  static const String seasonAdvent = 'Advent';
  static const String seasonChristmas = 'Christmas';
  static const String seasonLent = 'Lent';
  static const String seasonEaster = 'Easter';
  static const String seasonPentecost = 'Pentecost';
  static const String seasonOrdinary = 'Ordinary Time';

  static const String adventChristmasTitle = 'Advent & Christmas';
  static const String adventChristmasAction = 'Open';
  static const String fromTheBook = 'From the book';
  static const String adventChristmasCardMeta =
      'Prayer for Advent · Prayer for Christmas';

  static const String lentEasterTitle = 'Lent & Easter';
  static const String lentEasterCardMeta =
      'Lent · Holy Week · Easter, from the book';

  // Prayer Life Complete (paywall copy as approved, exact).
  static const String completeTitle = 'Prayer Life Complete';
  static const String paywallHeadline =
      'Free to start. One purchase unlocks everything. No subscription, ever.';
  static const List<String> paywallBullets = <String>[
    'Every prayer from the book, in every need',
    'Unlimited intentions, candles and favourites',
    'Everything we add later, at no extra cost',
    'Shared with your family through Family Sharing',
  ];
  static String paywallBuy(String displayPrice) =>
      'Unlock everything for $displayPrice';
  static const String paywallBuyLoading = 'Unlock everything';
  static const String paywallUnavailable =
      'The App Store is not available right now. Please try again later.';
  static const String restorePurchases = 'Restore Purchases';
  static const String paywallDismiss = 'Not now';
  static const String paywallFooter =
      'One-time purchase, charged to your Apple Account. No subscription and no renewal.';
  static const String lockedSheetTitle =
      'This prayer is part of Prayer Life Complete';
  static const String lockedSheetBody =
      "You can still read today's prayer and the free prayers in every need.";
  static const String secondIntentionPrompt =
      'Keep more than one intention with Prayer Life Complete.';
  static const String moreFavouritesPrompt =
      'Keep more than five favourites with Prayer Life Complete.';
  static const String settingsCardTitle = 'Unlock everything, once';
  static String settingsCardBody(String displayPrice) =>
      'Every prayer, unlimited intentions and candles. $displayPrice, one time.';
  static const String settingsCardBodyNoPrice =
      'Every prayer, unlimited intentions and candles. One time.';
  static const String completeUnlocked = 'Unlocked';
  static const String legacyNote =
      'Thank you for supporting Catholic Prayer Life from the start. You have Prayer Life Complete, for good.';
  static const String restoreSuccess =
      'Prayer Life Complete is unlocked on this iPhone.';
  static const String restoreNothing =
      'No purchase found for this Apple Account. If you bought the app before it was free, email hello@modernlife.studio and we will sort it.';
  static const String purchasePending =
      'Your purchase is waiting for approval. It will unlock as soon as it is approved.';
  static const String purchaseFailed =
      'The purchase did not go through. You have not been charged.';
  static const String lockedLabel = 'Part of Prayer Life Complete';
  static const String groupComplete = 'PRAYER LIFE COMPLETE';

  static const String secPotd = 'PRAYER OF THE DAY';
  static const String potdAction = 'Pray now';

  static String potdDuration(int minutes) => '· $minutes min';

  static const String secNeeds = 'WHAT DO YOU NEED TODAY?';
  static const List<String> needs = <String>[
    'Anxiety',
    'Grief',
    'Healing',
    'Guidance',
    'Gratitude',
    'Protection',
  ];

  static const String findTitle = 'Find a prayer';
  static String findMeta(int prayers, int sections) =>
      '$prayers ${prayers == 1 ? 'prayer' : 'prayers'} · '
      '$sections ${sections == 1 ? 'section' : 'sections'}';
  static const String secByNeed = 'BY NEED';

  static const String searchQuery = "i can't sleep";
  static const String _resultsMetaSuffix = 'PRAYERS · CLOSEST FIRST';
  static const String searchResultsMeta = '18 $_resultsMetaSuffix';

  static String searchResultsMetaFor(int count) => '$count $_resultsMetaSuffix';

  static const String secPlainly = 'OR TELL IT PLAINLY';
  static const String chipMoney = "I'm worried about money";
  static const String chipIll = 'Someone is ill';
  static const String clearGlyph = '✕';
  static const String clearTooltip = 'Clear search';

  static const String emptyLine = 'No prayers found for that.';
  static const String emptyPrompt =
      'Try a feeling, a saint, or a psalm number.';

  static const String backFind = 'Find';
  static const String backGlyph = '‹';
  static const String sectionEyebrow = 'SECTION ';
  static const String needsMetaFormat = '{needs} needs · {prayers} prayers';

  static String sectionEyebrowFor(String numeral) => '$sectionEyebrow$numeral';

  static String needsMeta(int needs, int prayers) => needsMetaFormat
      .replaceFirst('{needs}', '$needs')
      .replaceFirst('{prayers}', '$prayers');

  static const String actAwake = 'Screen stays awake';
  static const String actMaySleep = 'Screen may sleep';
  static const String actAmen = 'Amen';
  static const String actLight = 'Light for someone';
  static const String timerPrefix = 'CANDLE LIT · ';

  static const String backSearch = 'Search';
  static const String backSaved = 'Saved';
  static const String textSize = 'Aa';
  static const String prevPrayer = 'Previous prayer';
  static const String nextPrayer = 'Next prayer';
  static const String aboutHead = 'ABOUT THE PRAYER';
  static const String actListen = 'Listen';

  static const String actStop = 'Stop';

  static const String actShare = 'Share';
  static const String actRemind = 'Remind';
  static const String actPray = 'Pray';
  static const String saveTooltip = 'Save this prayer';

  static const String speechUnavailable =
      "Audio isn't available on this device.";

  static const String shareFooter = 'From Catholic Prayer Life';

  static String shareText(String title, String attribution, String body) =>
      '$title\n$attribution\n\n$body\n\n$shareFooter';

  static const String remindInAnHour = 'In 1 hour';
  static const String remindThisEvening = 'This evening (7pm)';
  static const String remindTomorrowMorning = 'Tomorrow morning (8am)';
  static const String remindPickTime = 'Pick a time';

  static String reminderSetFor(String time) => 'Reminder set for $time';

  static const String reminderNeedsPermission =
      'Reminders need notification permission.';

  static const String reminderBlocked =
      'Notifications are off for this app. Turn them on in Settings.';

  static const String reminderOpenSettings = 'Settings';

  static const String reminderTimePassed = 'That time has already passed.';
  static const String unmatchedReminderTitle = 'Reminder';
  static const String unmatchedReminderBody =
      'This reminder could not be matched to a prayer. '
      'A different prayer was not opened.';
  static const String unmatchedReminderClose = 'Close';

  static const String reminderFailed = 'That reminder could not be set.';

  static String prayerCounter(String need, int index, int total) {
    String label = need.trim();
    final RegExp prefix = RegExp(r'^prayer\s+for\s+', caseSensitive: false);
    if (prefix.hasMatch(label)) {
      label = label.replaceFirst(prefix, '');
    }
    return 'PRAYER FOR ${label.toUpperCase()} · $index OF $total';
  }

  static const String backToday = 'Today';
  static const String settingsTitle = 'Settings';
  static const String groupReading = 'READING';
  static const String groupAbout = 'ABOUT';
  static const String rowTextSize = 'Text size';
  static const String rowDailyPrayer = 'Daily prayer';
  static const String rowReminder = 'Reminder time';
  static const String rowAbout = 'About this app';
  static const String rowSources = 'Sources & credits';
  static const String rowContact = 'Contact';
  static const String chevronGlyph = '\u203A';
  static const String stepperGlyph = 'A';
  static const String stepperSmaller = 'Smaller text';
  static const String stepperLarger = 'Larger text';
  static const String timeAm = 'AM';
  static const String timePm = 'PM';

  static String timeLabel(int hour, int minute) {
    final int h = hour % 12 == 0 ? 12 : hour % 12;
    final String m = minute.toString().padLeft(2, '0');
    return '$h:$m ${hour < 12 ? timeAm : timePm}';
  }

  static const String savedTitle = 'Saved';
  static const String segPrayers = 'Prayers';
  static const String segIntentions = 'Intentions';
  static const String swipeRemove = 'Remove';

  static const String savedSwipeHint = 'Tap a row to swipe it open';

  static const String emptyPrayersLead = 'Nothing saved yet.';
  static const String emptyPrayersBody =
      'Prayers you save will be here, ready when you need them.';
  static const String emptyPrayersLink = 'Find a prayer';

  static const String emptyIntentionsLead = 'No one on your list yet.';
  static const String emptyIntentionsBody =
      'Light a candle for someone and their name stays here.';
  static const String emptyIntentionsLink = 'Add an intention';

  static String intentionMeta(int lit, String when) => lit == 0
      ? 'not lit yet'
      : 'lit $lit ${lit == 1 ? 'time' : 'times'} · $when';

  static const List<String> _months = <String>[
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December', //
  ];

  static String lastLitLabel(DateTime? at, DateTime now) {
    if (at == null) return '';
    final DateTime day = DateTime(at.year, at.month, at.day);
    final DateTime today = DateTime(now.year, now.month, now.day);
    final int days = today.difference(day).inDays;
    if (days <= 0) return 'today';
    if (days == 1) return 'yesterday';
    return '${at.day} ${_months[at.month - 1]}';
  }

  static const String addIntention = 'Add an intention';
  static const String addIntentionTitle = 'Who are you praying for?';
  static const String addIntentionHint = 'A name or a cause';
  static const String addIntentionConfirm = 'Add';
  static const String addIntentionCancel = 'Cancel';

  static const String lightSheetTitle = 'Light a candle for…';
  static const String lightSheetNew = 'Someone new';
  static const String lightSheetLight = 'Light';
  static String candleLitFor(String name) => 'A candle is lit for $name.';

  static String privacyPageTitle = "Pricacy Policy";
  static String privacyPolicyText = "Privacy Policy – Catholic Prayer Life";
  static String effective = "Effective date:";
  static String date = " October 15, 2026";
  static String personalInformation =
      "Catholic Prayer Life (the App) is published by Modern Life (we, us, our). This policy explains how the App handles your information. In short: we do not collect your personal information.";

  static String summary = "Summary";
  static String summaryText =
      "- The App does not require an account or sign-in.\n- We do not collect, store on our servers, sell, or share your personal information.\n- The App contains no advertising, analytics, or tracking.\n- Everything you create in the App stays on your device.";

  static String informationCollect = "Information we collect";
  static String informationText =
      "We do not collect any personal information through the App.";

  static String informationStored = "Information stored on your device";
  static String informationStoredText =
      "To work as you would expect, the App stores the following only on your device:";

  static String savedPrayers = "Saved prayers";
  static String choose = "– the prayers you choose to save.";

  static String prayerIntentions = "Prayer intentions";
  static String prayerIntentionsText =
      "– the intentions, people, and situations you add. You decide what to write.";

  static String candle = "Candles";
  static String candleText =
      "– the candles you light and any dedication you add";

  static String settingText = "– such as your reminder time and preferences";

  static String thisInformation =
      "This information is never sent to us or to any third party. It remains on your device until you delete it within the App or delete the App. Depending on your device settings, it may be included in your own device backups (for example, iCloud or Google backup), which are controlled by you and by Apple or Google under their own terms.";

  static String pleaseRemember =
      "Please remember that anything you enter, such as names or personal circumstances, is stored on your device, so you may wish to protect your device with a passcode.";

  static String notification = "Notifications";
  static String notificationText =
      "If you choose to turn on prayer reminders, the App asks for permission to send notifications. Reminders are local notifications scheduled on your device. They do not use a push notification service, and no information about them is sent to us. You can turn notifications off at any time in your device settings.";

  static String sharing = "Sharing";
  static String sharingText =
      "If you choose to share a prayer using your device's share feature, the content you select is passed to the app or service you pick. This happens only when you start it, and what happens next is governed by that app's or service's own privacy policy.";

  static String textSpeech = "Text-to-speech";
  static String textSpeechText =
      "If the App offers to read a prayer aloud, it uses your device's built-in speech features. We do not receive any text or audio.";

  static String purchases = "Purchases";
  static String purchasesText =
      "The App is sold through the Apple App Store (and, where available, other app stores). Payments are handled entirely by the store. We do not receive your name, address, or payment details. We may receive anonymous, aggregated sales and download reports from the store. The store's handling of your information is governed by its own privacy policy.";

  static String thirdParty = "Third-party services";
  static String thirdPartyText =
      "The App does not include third-party advertising, analytics, or tracking services, and does not connect to our servers.";

  static String childrenPrivacy = "Children's privacy";
  static String childrenPrivacyText =
      "The App does not collect personal information from anyone, including children under 13 (or the applicable age in your country).";

  static String yourRights = "Your rights";
  static String yourRightsText =
      "Because we do not collect or hold your personal information, there is no personal data on our side to access, correct, or delete. You can delete everything the App stores at any time by removing items within the App or by deleting the App from your device. If you have a privacy question or request, contact us using the details below.";

  static String internationalUser = "International users";
  static String internationalUserText =
      "The App works the same way worldwide. Because your information stays on your device, it is not transferred internationally by us.";

  static String changesPolicy = "Changes to this policy";
  static String changesPolicyText =
      "We may update this policy from time to time, for example if the App's features change. The effective date above shows when it was last updated. Material changes will be reflected in the updated policy and, where appropriate, in the App.";

  static String contact = "Contact";
  static String contactText =
      "Modern Life\n45 Palmer Road, Sandbach CW11 4EZ, United Kingdom\nEmail: hello@modernlife.studio\nWebsite: https://modernlife.studio ";

  static String contactInfo = "Get in touch";
  static String aboutQuestion =
      "Have a question about Modern Life’s Catholic apps, church IT services, or books? We’d love to hear from you. Send an email and we’ll get back to you as soon as we can.";

  static String canHelp = "How we can help";
  static String catholicApps = "Catholic apps";
  static String catholicAppText =
      "Questions about our App Store apps — Ave, Liturgia, Still, and Catholic Prayer Life — including features, support, and feedback.";

  static String churchServices = "Church IT services";
  static String churchServicesText =
      "Enquiries from parishes and dioceses about websites, livestreaming, digital giving, and parish tech audits.";

  static String books = "Books";
  static String booksText =
      "Questions about our books, availability, bulk orders, or press and review copies.";

  static String preferWrite = "Prefer to write directly?";
  static String preferWriteText =
      "Email is the best way to reach us. We read every message and reply as promptly as we can.";

  static const String aboutPageTitle = 'About this app';
  static const List<String> aboutPageBody = <String>[
    'A quiet place to pray, whatever the day has brought you.',
    'Browse prayers by what you need, save the ones you return to, and '
        'light a candle for the people on your heart.',
    'Everything works offline, and nothing you do here leaves your phone.',
  ];

  static const String sourcesTitle = 'Sources & credits';
  static const List<String> sourcesBody = <String>[
    'Each prayer names its author or tradition beneath its title. Texts are '
        'traditional prayers of the Catholic Church and writings of the '
        'saints, many from the Liturgy of the Hours.',
    'Typeface: EB Garamond, used under the SIL Open Font License.',
  ];

  static const String contactTitle = 'Contact';
  static const String contactEmail = 'hello@modernlife.studio';
  static const List<String> contactBody = <String>[
    'Questions, corrections or a prayer you would like to see here? '
        'We would love to hear from you.',
  ];

  static const String emptySectionLine =
      'Prayers for this section are on their way.';
  static const String emptySectionPrompt =
      'Until then, browse every need in Find.';
  static const String emptySectionLink = 'Find';

  static const String emptyNeedLine = 'Prayers for this need are on their way.';
  static const String emptyNeedPrompt =
      'Until then, browse every need in Find.';
  static const String emptyNeedLink = 'Find';

  static const String notifChannelId = 'prayers';
  static const String notifChannelName = 'Prayers';
  static const String notifChannelDescription =
      'One prayer each morning, at the time you choose.';
  static const String notifTitle = 'Prayer of the day';

  static const String notifOneOffTitle = 'A prayer for you';

  static String notifBody(String title, String fragment) {
    const int limit = 100;
    final String joined = '$title — $fragment';
    if (joined.length <= limit) return joined;
    return '${joined.substring(0, limit - 1).trimRight()}…';
  }

  static const String prePromptTitle = 'A prayer each morning?';
  static const String prePromptBody =
      'We can send one prayer a day, at a time you choose. '
      'No other notifications, ever.';
  static const String prePromptYes = 'Yes';
  static const String prePromptNo = 'Not now';

  static const String tabToday = 'Today';
  static const String tabFind = 'Find';
  static const String tabSaved = 'Saved';

  static const String eyebrowSections = 'Sections';
  static const String eyebrowNeeds = 'Pray for';
  static const String eyebrowSeason = 'Season';
  static const String eyebrowPrayers = 'Prayers';
  static const String eyebrowSource = 'Source';

  static const String actionBack = 'Back';
  static const String actionSave = 'Save';
  static const String actionSaved = 'Saved';
  static const String actionShare = 'Share';
  static const String actionOpenPdf = 'Open PDF';
  static const String actionClearFilters = 'Clear filters';
  static const String actionRetry = 'Try again';
  static const String actionDone = 'Done';

  static const String searchHint = 'Search a need, saint or psalm';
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

  static const String settingsTooltip = 'Settings';

  static const String aboutTitle = 'About';
  static const String aboutBody =
      'A reference collection of traditional Catholic prayers, '
      'gathered for daily use.';
}
