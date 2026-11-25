import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_refresh.dart';
import '../core/entitlement.dart';
import '../core/intentions_controller.dart';
import '../data/app_storage.dart';
import 'church_today_screen.dart';
import 'hubs.dart';

/// Store-screenshot slideshow for the cloud simulator.
///
/// Only compiled in when the simulator build passes
/// `--dart-define=PL_SLIDESHOW=true` (a compile-time constant, so release
/// builds never contain it). The app then steps through [steps] on a fixed
/// timer and the build script takes a screenshot of each.
/// Environment variables and launch arguments did not reach the app on the
/// EAS simulator, so nothing here reads runtime input.
class ScreenshotHook {
  const ScreenshotHook._();

  static const bool enabled = bool.fromEnvironment('PL_SLIDESHOW');

  /// Seconds after the first frame when step 0 is shown, and per step.
  static const int firstAt = 12;
  static const int every = 12;

  static const List<String> enPages = <String>[
    'today', 'church', 'pray', 'prepare', 'family', 'remember', 'moment',
  ];
  static const List<String> otherPages = <String>[
    'today', 'church', 'pray', 'prepare', 'moment', 'remember',
  ];

  /// (language, page) in order. The build script uses the same order.
  static List<(String, String)> get steps => <(String, String)>[
        for (final String p in enPages) ('en', p),
        for (final String l in <String>['es', 'fr', 'pt', 'it'])
          for (final String p in otherPages) (l, p),
      ];

  static void prepare() {
    if (!enabled) return;
    AppStorage.setOnboardSeen();
    AppStorage.setUiLanguage('en');
  }

  static void open(NavigatorState? nav) {
    if (!enabled || nav == null) return;
    // A Complete owner with three intentions (the free tier keeps one).
    // ignore: invalid_use_of_visible_for_testing_member
    Entitlement.instance.debugSet(complete: true);
    final IntentionsController store = IntentionsScope.of(nav.context);
    if (store.items.isEmpty) {
      for (final String n in <String>['Mum', 'Peace in the world', 'James, recovering']) {
        store.add(n);
      }
      store.light('Mum');
    }
    final List<(String, String)> all = steps;
    for (int i = 0; i < all.length; i++) {
      Timer(Duration(seconds: firstAt + every * i), () => _show(nav, all[i].$1, all[i].$2));
    }
  }

  static void _show(NavigatorState nav, String lang, String page) {
    nav.popUntil((Route<dynamic> r) => r.isFirst);
    if (AppStorage.uiLanguage != lang) {
      AppStorage.setUiLanguage(lang);
      AppRefresh.bump();
    }
    final Route<void>? r = switch (page) {
      'church' => MaterialPageRoute<void>(builder: (_) => const ChurchTodayScreen()),
      'pray' => HubScreen.route(Hub.pray),
      'prepare' => HubScreen.route(Hub.prepare),
      'family' => HubScreen.route(Hub.family),
      'remember' => HubScreen.route(Hub.remember),
      'moment' => MomentScreen.route(),
      _ => null,
    };
    if (r != null) Future<void>.delayed(const Duration(seconds: 1), () => nav.push(r));
  }
}
