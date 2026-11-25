import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/entitlement.dart';
import '../data/app_storage.dart';
import '../models/intention.dart';
import 'church_today_screen.dart';
import 'hubs.dart';

/// Debug builds only: the cloud simulator smoke test launches the app with
/// `SIMCTL_CHILD_PL_SHOT=screen` to open one screen for a screenshot.
/// Never active in release builds (kDebugMode is a compile-time constant).
class ScreenshotHook {
  const ScreenshotHook._();

  /// The cloud simulator passes `-flutter.pl_shot <screen>` (and optionally
  /// `-flutter.pl_lang <code>`) as launch arguments. iOS puts launch
  /// arguments in the UserDefaults argument domain, which
  /// shared_preferences reads. SIMCTL_CHILD_ environment variables did not
  /// reach the app on the EAS simulator, so both are checked.
  static String? _arg(String key, String env) {
    if (!kDebugMode) return null;
    String? s;
    try {
      s = Platform.environment[env];
    } catch (_) {}
    if (s == null || s.isEmpty) s = AppStorage.getStr(key);
    return (s == null || s.isEmpty) ? null : s;
  }

  static String? get shot => _arg('pl_shot', 'PL_SHOT');

  /// Before the first frame: skip onboarding, and for the music check act as
  /// a Complete owner so the music switch is available.
  static void prepare() {
    final String? s = shot;
    if (s == null) return;
    AppStorage.setOnboardSeen();
    final String? lang = _arg('pl_lang', 'PL_LANG');
    if (lang != null) AppStorage.setUiLanguage(lang);
    // ignore: invalid_use_of_visible_for_testing_member
    if (s == 'moment-music' || s == 'family-wheel') Entitlement.instance.debugSet(complete: true);
    if (s == 'moment-music') AppStorage.setFlag('moment_music', true);
    if (s == 'today') {
      // Store screenshot of the new Today: a Complete owner with three
      // intentions (the free tier keeps one).
      // ignore: invalid_use_of_visible_for_testing_member
      Entitlement.instance.debugSet(complete: true);
      if (AppStorage.loadIntentions().isEmpty) {
        final DateTime now = DateTime.now();
        AppStorage.saveIntentions(<Intention>[
          for (final String n in <String>['Mum', 'Peace in the world', 'James, recovering'])
            Intention(name: n, addedAt: now),
        ]);
      }
    }
  }

  static void open(NavigatorState? nav) {
    final String? s = shot;
    if (s == null || nav == null) return;
    final Route<void>? r = switch (s) {
      'church' => MaterialPageRoute<void>(builder: (_) => const ChurchTodayScreen()),
      'pray' => HubScreen.route(Hub.pray),
      'prepare' => HubScreen.route(Hub.prepare),
      'family' => HubScreen.route(Hub.family),
      'remember' => HubScreen.route(Hub.remember),
      'moment' => MomentScreen.route(),
      'moment-music' => MaterialPageRoute<void>(builder: (_) => const MomentScreen(autostart: true)),
      'family-wheel' => FamilyWheelScreen.route(),
      'breath' => BreathScreen.route(),
      _ => null,
    };
    if (r != null) nav.push(r);
  }
}
