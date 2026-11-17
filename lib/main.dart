import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_bootstrap.dart';
import 'core/app_colors.dart';
import 'core/app_refresh.dart';
import 'core/app_strings.dart';
import 'core/app_text_styles.dart';
import 'core/intentions_controller.dart';
import 'core/saved_prayers_controller.dart';
import 'core/text_scale_controller.dart';
import 'data/advent_christmas.dart';
import 'data/app_storage.dart';
import 'data/notification_service.dart';
import 'data/prayer_repository.dart';
import 'models/need.dart';
import 'screens/advent_christmas_screen.dart';
import 'screens/prayer_detail_screen.dart';
import 'screens/main_shell.dart';
import 'screens/unmatched_reminder_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await AppBootstrap.prepare();
  } catch (_) {
    // prepare() already guards each step; this is a last resort so the app
    // always starts.
  }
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

    NotificationService.instance.onSelect = _openPrayer;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final String? pending = NotificationService.instance.takePendingPayload();
      if (pending != null) _openPrayer(pending);
      _topUpSchedule();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => AppRefresh.bump();

  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async {
    if (AdventChristmas.matchesUri(routeInformation.uri)) {
      _openAdventChristmas();
      return true;
    }
    return false;
  }

  @override
  Future<bool> didPushRoute(String route) async {
    if (AdventChristmas.matchesRoute(route)) {
      _openAdventChristmas();
      return true;
    }
    return false;
  }

  void _openAdventChristmas() {
    final NavigatorState? navigator = navigatorKey.currentState;
    if (navigator == null) return;
    if (AdventChristmas.section() == null) return;
    navigator.push(AdventChristmasScreen.route());
  }

  Future<void> _topUpSchedule() async {
    final NotificationService notifications = NotificationService.instance;
    if (!(AppStorage.dailyOn ?? true)) return;
    if (await notifications.isPermissionGranted()) {
      await notifications.scheduleDaily(
        AppStorage.reminderTime ?? NotificationService.defaultReminderTime,
      );
    }
  }

  void _openPrayer(String payload) {
    final NavigatorState? navigator = navigatorKey.currentState;
    if (navigator == null) return;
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
            mode == 'dark' || (mode != 'light' && platform == Brightness.dark);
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
                  if (AdventChristmas.matchesRoute(initialRoute) &&
                      AdventChristmas.section() != null) {
                    routes.add(AdventChristmasScreen.route());
                  }
                  return routes;
                },
                onGenerateRoute: (RouteSettings settings) {
                  if (AdventChristmas.matchesRoute(settings.name) &&
                      AdventChristmas.section() != null) {
                    return AdventChristmasScreen.route(settings: settings);
                  }
                  return null;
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
