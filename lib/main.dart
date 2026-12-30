import 'screens/prayer_year_screen.dart';
import 'data/guided_audio.dart';
import 'screens/guided_audio_screen.dart';
import 'screens/holy_hour_screen.dart';
import 'screens/divine_mercy_screen.dart';
import 'screens/prayer_collections_screen.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_bootstrap.dart';
import 'core/app_colors.dart';
import 'core/app_refresh.dart';
import 'core/day_clock.dart';
import 'core/app_strings.dart';
import 'core/app_text_styles.dart';
import 'core/entitlement.dart';
import 'core/trial.dart';
import 'core/intentions_controller.dart';
import 'screens/today_screen.dart';
import 'core/saved_prayers_controller.dart';
import 'core/text_scale_controller.dart';
import 'data/advent_christmas.dart';
import 'data/app_analytics.dart';
import 'data/daily_prayer.dart';
import 'data/deep_links.dart';
import 'data/growth_session.dart';
import 'data/reengagement.dart';
import 'data/lent_easter.dart';
import 'models/section.dart';
import 'screens/saved_screen.dart';
import 'screens/rosary_screen.dart';
import 'screens/pray_with_me_screen.dart';
import 'widgets/paywall_link_screen.dart';
import 'data/guided_programmes.dart';
import 'screens/section_detail_screen.dart';
import 'data/app_storage.dart';
import 'data/email_updates.dart';
import 'data/cloud_sync.dart';
import 'data/journal.dart';
import 'data/notification_service.dart';
import 'data/prayer_repository.dart';
import 'data/watch_sync.dart';
import 'data/widget_sync.dart';
import 'models/need.dart';
import 'screens/advent_christmas_screen.dart';
import 'screens/prayer_detail_screen.dart';
import 'screens/main_shell.dart';
import 'saintle/saintle_screen.dart';
import 'screens/unmatched_reminder_screen.dart';
import 'screens/routine_screen.dart';
import 'screens/church_calendar_screen.dart';
import 'screens/daily_prayer_screen.dart';
import 'screens/prayer_journey_screen.dart';
import 'screens/journey_screen.dart';
import 'data/journeys.dart';
import 'novenas/novena_catalogue.dart';
import 'screens/novena_catalogue_screen.dart';
import 'screens/novena_circles_screen.dart';
import 'screens/programmes_screen.dart';
import 'screens/saint_screen.dart';
import 'screens/scripture_screen.dart';
import 'screens/time_of_day_prayer_screen.dart';
import 'screens/devotions_screen.dart';
import 'data/devotions.dart';
import 'v12/church_today_screen.dart';
import 'v12/hubs.dart';
import 'v12/screenshot_hook.dart';
import 'screens/examen_screen.dart';
import 'screens/learn_prayers_screen.dart';
import 'screens/custom_routines_screen.dart';
import 'screens/send_candle_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await AppBootstrap.prepare();
  } catch (_) {
    // prepare() already guards each step; this is a last resort so the app
    // always starts.
  }
  ScreenshotHook.prepare();
  runApp(const CatholicPrayerApp());
}

class CatholicPrayerApp extends StatefulWidget {
  const CatholicPrayerApp({super.key});

  @override
  State<CatholicPrayerApp> createState() => _CatholicPrayerAppState();
}

class _CatholicPrayerAppState extends State<CatholicPrayerApp>
    with WidgetsBindingObserver {
  final TextScaleController _textScale = TextScaleController();

  final SavedPrayersController _saved = SavedPrayersController(
    initial: AppStorage.loadSaved(),
    onChanged: AppStorage.saveSaved,
  );

  final IntentionsController _intentions = IntentionsController(
    initial: AppStorage.loadIntentions(),
    onChanged: AppStorage.saveIntentions,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final DateTime launchNow = DateTime.now();
    AppAnalytics.recordSession(launchNow);
    GrowthSession.start();
    ReengagementService.recordActivity(launchNow);
    NotificationService.instance.onSelect = _openPrayer;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(EmailUpdates.newsletter.start());
      final String? pending = NotificationService.instance.takePendingPayload();
      if (pending != null) _openPrayer(pending);
      ScreenshotHook.open(navigatorKey.currentState);
      _topUpSchedule();
      _pushWatch();
    });
    _intentions.addListener(_pushWatch);
    Entitlement.instance.addListener(_pushWatch);
    _trialSignature =
        '${Entitlement.instance.ownsForGood}|${Entitlement.instance.hasActiveSubscription}|${Entitlement.instance.isComplete}|${Trial.instance.reminderAt}';
    Entitlement.instance.addListener(_onTrialOrOwnership);
    CloudSync.instance.onApplied = _onCloudMerge;
    AppRefresh.tick.addListener(_onRefresh);
    DayClock.instance.date.addListener(_onNewDay);
    DayClock.instance.start();
  }

  /// A new local day (midnight with the app open, or a resume on a later
  /// day): rebuild every screen so the prayer of the day, date line, Today
  /// in the Church and seasonal card move on; resend the watch's week and
  /// top up the reminder schedule.
  void _onNewDay() {
    Trial.instance.checkClock();
    AppAnalytics.recordSession(DayClock.instance.now());
    _rebuildAll();
    _topUpSchedule();
  }

  void _rebuildAll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      void rebuild(Element e) {
        e.markNeedsBuild();
        e.visitChildren(rebuild);
      }

      (context as Element).visitChildren(rebuild);
      _pushWatch();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// A language or appearance change must reach screens that are already
  /// built (the tabs' const roots and anything pushed on them), not only the
  /// MaterialApp. Rebuild every element once after the change, and resend
  /// the watch labels in the new language.
  void _onRefresh() => _rebuildAll();

  /// Another device changed something in iCloud: show the merged data.
  void _onCloudMerge(Set<String> changed) {
    if (!mounted) return;
    if (changed.contains('saved')) _saved.replaceAll(AppStorage.loadSaved());
    if (changed.contains('intentions')) {
      _intentions.replaceAll(AppStorage.loadIntentions());
    }
    if (changed.contains('journal')) Journal.instance.reload();
    if (changed.contains('kv') || changed.contains('intentions')) _rebuildAll();
    const Set<String> preferenceChanges = <String>{
      'settings',
      'reminders',
      'intentionreminders',
      'candledays',
      'prayerchainbest',
      'favouritesaints',
      'journeys',
      'learnprayers',
      'learnreminders',
      'customroutines',
      'customroutinedays',
    };
    if (changed.contains('settings')) {
      AppRefresh.bump();
    } else if (changed.any(preferenceChanges.contains)) {
      _rebuildAll();
    }
    const Set<String> reminderChanges = <String>{
      'settings',
      'reminders',
      'intentionreminders',
      'intentions',
      'journeys',
      'learnreminders',
      'customroutines',
      'customroutinedays',
    };
    if (changed.any(reminderChanges.contains)) unawaited(_topUpSchedule());
  }

  String? _trialSignature;

  /// 1.2.5: the day-5 trial reminder follows the trial and the unlock: when
  /// the trial starts, ends, or the unlock is bought, the schedule is rebuilt.
  void _onTrialOrOwnership() {
    final String sig =
        '${Entitlement.instance.ownsForGood}|${Entitlement.instance.hasActiveSubscription}|${Entitlement.instance.isComplete}|${Trial.instance.reminderAt}';
    if (sig == _trialSignature) return;
    _trialSignature = sig;
    _topUpSchedule();
  }

  /// Keeps the Apple Watch companion current (phone → watch only, on-device).
  void _pushWatch() {
    WatchSync.push(
      intentions: _intentions.items,
      complete: Entitlement.instance.isComplete,
    );
    // 1.2.6: the home-screen widget follows the app language and Complete.
    WidgetSync.push(complete: Entitlement.instance.isComplete);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      EmailUpdates.newsletter.pause();
    }
    if (state == AppLifecycleState.resumed) {
      unawaited(EmailUpdates.newsletter.opened());
      Entitlement.instance.checkSubscriptionClock();
      unawaited(Entitlement.instance.refresh());
      // 1.2.5: tells everything when the 7-day free trial has just ended.
      Trial.instance.checkClock();
      // A date change rebuilds everything (and pushes the watch) itself.
      if (!DayClock.instance.check()) _pushWatch();
      _onResumeReminders();
      unawaited(CloudSync.instance.syncNow());
    }
  }

  /// After travel, reminders keep their local wall-clock times.
  Future<void> _onResumeReminders() async {
    if (await NotificationService.instance.refreshTimeZone()) {
      await _topUpSchedule();
    }
  }

  @override
  void dispose() {
    EmailUpdates.newsletter.stop();
    if (CloudSync.instance.onApplied == _onCloudMerge) {
      CloudSync.instance.onApplied = null;
    }
    AppRefresh.tick.removeListener(_onRefresh);
    DayClock.instance.date.removeListener(_onNewDay);
    DayClock.instance.stop();
    _intentions.removeListener(_pushWatch);
    Entitlement.instance.removeListener(_pushWatch);
    Entitlement.instance.removeListener(_onTrialOrOwnership);
    WidgetsBinding.instance.removeObserver(this);
    Entitlement.instance.cancelStoreTimeouts();
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => AppRefresh.bump();

  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async {
    final DeepLink? link = DeepLinks.parseUri(routeInformation.uri);
    // Our own scheme is always handled here: an unknown path keeps the app
    // where it is (home on launch) and never reaches the Navigator.
    if (link == null) return DeepLinks.isOwnLink(routeInformation.uri);
    _openLink(link);
    return true;
  }

  @override
  Future<bool> didPushRoute(String route) async {
    final DeepLink? link = DeepLinks.parseRoute(route);
    if (link == null) return DeepLinks.isOwnLink(Uri.tryParse(route));
    _openLink(link);
    return true;
  }

  /// Opens a link while the app is running (warm start).
  void _openLink(DeepLink link) {
    AppAnalytics.track(
      'deep_link_open',
      AnalyticsCategory.acquisition,
      properties: <String, Object>{'route': link.kind.name},
    );
    final NavigatorState? navigator = navigatorKey.currentState;
    if (navigator == null) return;
    final Route<void>? route = _routeFor(link);
    if (route != null) {
      navigator.popUntil((Route<dynamic> r) => r.isFirst);
      navigator.push(route);
      return;
    }
    navigator.popUntil((Route<dynamic> r) => r.isFirst);
    _requestTab(link);
  }

  /// Screen routes for links that open a page; null for tab links.
  static Route<void>? _routeFor(DeepLink link) {
    switch (link.kind) {
      case LinkKind.advent:
        if (AdventChristmas.section() == null) return null;
        return AdventChristmasScreen.route();
      case LinkKind.lent:
        final Section? lent = LentEaster.section();
        if (lent == null) return null;
        return AdventChristmasScreen.sectionRoute(
          lent,
          name: LentEaster.routeName,
        );
      case LinkKind.need:
        final Section? section = DeepLinks.sectionFor(link.slug ?? '');
        if (section == null) return null;
        return MaterialPageRoute<void>(
          settings: RouteSettings(name: '/need/${link.slug}'),
          builder: (_) => SectionDetailScreen(section: section),
        );
      case LinkKind.page:
        return switch (link.slug) {
          'pray' => HubScreen.route(Hub.pray),
          'prepare' => HubScreen.route(Hub.prepare),
          'family' => HubScreen.route(Hub.family),
          'remember' => HubScreen.route(Hub.remember),
          'church' => MaterialPageRoute<void>(
            builder: (_) => const ChurchTodayScreen(),
          ),
          'moment' => MomentScreen.route(),
          'routine' => RoutineScreen.route(),
          'calendar' => ChurchCalendarScreen.route(),
          'daily' => DailyPrayerScreen.route(),
          'morning' => TimeOfDayPrayerScreen.route(PrayerTimeSlot.morning),
          'midday' => TimeOfDayPrayerScreen.route(PrayerTimeSlot.midday),
          'evening' => TimeOfDayPrayerScreen.route(PrayerTimeSlot.evening),
          'scripture' => ScriptureScreen.route(),
          'saintle' => MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/saintle'),
            builder: (_) => const SaintleScreen(),
          ),
          'saint' => SaintScreen.route(),
          'programmes' => ProgrammesScreen.route(),
          'journey' => PrayerJourneyScreen.route(),
          'examen' => ExamenScreen.route(),
          'learn-by-heart' => LearnPrayersScreen.route(),
          'prayer-year' => PrayerYearScreen.route(),
          'holy-hour' => HolyHourScreen.route(),
          'divine-mercy' => DivineMercyScreen.route(),
          'collections' => PrayerCollectionsScreen.route(),
          'audio' => GuidedAudioScreen.route(),
          'audio/rosary' => GuidedAudioPlayerScreen.route(
            GuidedAudioKind.rosary,
          ),
          'audio/night-prayer' => GuidedAudioPlayerScreen.route(
            GuidedAudioKind.nightPrayer,
          ),
          'audio/sleep' => GuidedAudioPlayerScreen.route(GuidedAudioKind.sleep),
          'my-routines' => CustomRoutinesScreen.route(),
          String slug when slug.startsWith('my-routines/') =>
            CustomRoutinePlayerRoute.route(slug.substring('my-routines/'.length)),
          _ => null,
        };
      case LinkKind.prayerJourney:
        if (link.slug == NovenaCatalogue.routeId) {
          return NovenaCatalogueScreen.route();
        }
        final JourneyDefinition? journey = Journeys.byId(link.slug);
        if (journey == null) return null;
        return JourneyScreen.route(journey.id);
      case LinkKind.novena:
        final Devotion? d = Devotions.byId(link.slug ?? '');
        if (d == null) return null;
        return DevotionDetailScreen.route(d);
      case LinkKind.prayer:
        final ({Need need, int index})? target = PrayerRepository.locate(
          DeepLinks.prayerPayload(link.slug ?? ''),
        );
        if (target == null) return null;
        return MaterialPageRoute<void>(
          settings: RouteSettings(name: '/prayer/${link.slug}'),
          builder: (_) =>
              PrayerDetailScreen(need: target.need, initialIndex: target.index),
        );
      case LinkKind.programme:
        final String? pid = link.slug;
        // An unknown programme falls back to the programmes list.
        if (pid == null || GuidedProgrammes.byId(pid) == null) {
          return ProgrammesScreen.route();
        }
        return ProgrammeDetailScreen.route(pid);
      case LinkKind.intention:
        return PrayerJourneyScreen.route(focusIntention: link.slug);
      case LinkKind.saint:
        return SaintScreen.route(saintId: link.slug);
      case LinkKind.rosary:
        return RosaryScreen.route();
      case LinkKind.prayWithMe:
        return PrayWithMeScreen.route();
      case LinkKind.receivedCandle:
        return ReceivedCandleScreen.route(link.slug);
      case LinkKind.paywall:
        return PaywallLinkScreen.route();
      case LinkKind.novenaCircle:
        return NovenaCirclesScreen.route(joinCode: link.slug);
      case LinkKind.find:
      case LinkKind.journal:
      case LinkKind.intentions:
      case LinkKind.candles:
      case LinkKind.saved:
      case LinkKind.today:
        return null;
    }
  }

  /// Tab changes are applied after the current frame, never during build.
  static void _requestTab(DeepLink link) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyTab(link));
    WidgetsBinding.instance.scheduleFrame();
  }

  static void _applyTab(DeepLink link) {
    switch (link.kind) {
      case LinkKind.intentions:
        SavedScreen.segmentRequest.value = 1;
        MainShell.tabRequest.value = MainShell.candlesTab;
      case LinkKind.candles:
        SavedScreen.segmentRequest.value = 1;
        MainShell.tabRequest.value = MainShell.candlesTab;
      case LinkKind.saved:
        SavedScreen.segmentRequest.value = 0;
        MainShell.tabRequest.value = MainShell.savedTab;
      case LinkKind.today:
        MainShell.tabRequest.value = MainShell.todayTab;
      case LinkKind.find:
        MainShell.tabRequest.value = MainShell.findTab;
      // The Journal segment shows its existing Complete unlock when locked.
      case LinkKind.journal:
        SavedScreen.segmentRequest.value = 2;
        MainShell.tabRequest.value = MainShell.candlesTab;
      case LinkKind.advent:
      case LinkKind.lent:
      case LinkKind.need:
      case LinkKind.page:
      case LinkKind.novena:
      case LinkKind.prayerJourney:
      case LinkKind.prayer:
      case LinkKind.programme:
      case LinkKind.intention:
      case LinkKind.rosary:
      case LinkKind.prayWithMe:
      case LinkKind.paywall:
      case LinkKind.saint:
      case LinkKind.novenaCircle:
      case LinkKind.receivedCandle:
        break;
    }
  }

  /// Rebuilds the rolling reminder plan (launch, new day, time zone
  /// change). It never holds more than the iOS limit allows.
  Future<void> _topUpSchedule() async {
    await NotificationService.instance.reschedule();
  }

  void _openPrayer(String payload) {
    AppAnalytics.track(
      'notification_opened',
      AnalyticsCategory.notifications,
      properties: <String, Object>{'payload': payload},
    );
    final NavigatorState? navigator = navigatorKey.currentState;
    if (navigator == null) return;
    if (payload == NotificationService.todayPayload) {
      navigator.popUntil((Route<dynamic> r) => r.isFirst);
      MainShell.tabRequest.value = MainShell.todayTab;
      return;
    }
    // 1.2.3 reminders: open:moment, open:intentions, open:novena/<id> ...
    final DeepLink? link = NotificationService.linkForPayload(payload);
    if (link != null) {
      _openLink(link);
      return;
    }
    final ({Need need, int index})? target = PrayerRepository.locate(payload);
    if (target == null) {
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const UnmatchedReminderScreen(),
        ),
      );
      return;
    }

    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) =>
            PrayerDetailScreen(need: target.need, initialIndex: target.index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppRefresh.tick,
      builder: (BuildContext context, int _, Widget? _) {
        final String mode = AppStorage.appearance;
        final Brightness platform =
            WidgetsBinding.instance.platformDispatcher.platformBrightness;
        AppColors.dark =
            AppColors.sanctuary ||
            mode == 'dark' ||
            (mode != 'light' && platform == Brightness.dark);
        final String? language = AppStorage.uiLanguage;
        return SavedPrayersScope(
          controller: _saved,
          child: IntentionsScope(
            controller: _intentions,
            child: TextScaleScope(
              controller: _textScale,
              child: MaterialApp(
                title: AppStrings.appName,
                debugShowCheckedModeBanner: false,
                navigatorKey: navigatorKey,
                navigatorObservers: <NavigatorObserver>[homeRouteObserver],
                theme: _theme,
                locale: language == null ? null : Locale(language),
                supportedLocales: const <Locale>[
                  Locale('en'),
                  Locale('es'),
                  Locale('fr'),
                  Locale('pt'),
                  Locale('it'),
                ],
                localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                onGenerateInitialRoutes: (String initialRoute) {
                  final List<Route<dynamic>> routes = <Route<dynamic>>[
                    MaterialPageRoute<void>(
                      settings: const RouteSettings(name: '/'),
                      builder: (_) => const MainShell(),
                    ),
                  ];
                  final DeepLink? link = DeepLinks.parseRoute(initialRoute);
                  if (link != null) {
                    AppAnalytics.track(
                      'deep_link_open',
                      AnalyticsCategory.acquisition,
                      properties: <String, Object>{'route': link.kind.name},
                    );
                    final Route<void>? route = _routeFor(link);
                    if (route != null) {
                      routes.add(route);
                    } else {
                      _requestTab(link);
                    }
                  }
                  return routes;
                },
                onGenerateRoute: (RouteSettings settings) {
                  final DeepLink? link = DeepLinks.parseRoute(settings.name);
                  if (link == null) return null;
                  final Route<void>? route = _routeFor(link);
                  if (route != null) return route;
                  _requestTab(link);
                  return MaterialPageRoute<void>(
                    settings: const RouteSettings(name: '/'),
                    builder: (_) => const MainShell(),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  ThemeData get _theme {
    ColorScheme scheme = ColorScheme.light(
      surface: AppColors.paper,
      primary: AppColors.gilt,
      onPrimary: AppColors.paper,
      onSurface: AppColors.ink,
      outline: AppColors.hairline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.paper,
      dividerColor: AppColors.hairline,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      textTheme: TextTheme(
        titleMedium: AppTextStyles.title,
        titleSmall: AppTextStyles.heading,
        bodyLarge: AppTextStyles.prayerBody,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.secondary,
        labelMedium: AppTextStyles.label,
        labelSmall: AppTextStyles.eyebrow,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          overlayColor: WidgetStateProperty.all(Colors.transparent),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          overlayColor: WidgetStateProperty.all(Colors.transparent),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.hairline,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
