import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../v12/screenshot_hook.dart';
import '../widgets/update_available_dialog.dart';
import 'app_storage.dart';

/// Looks up the installed marketing version (e.g. "1.2.0").
typedef InstalledVersionReader = Future<String?> Function();

/// Looks up the App Store marketing version.
typedef StoreVersionLookup = Future<String?> Function();

/// Opens the App Store listing. Returns whether the open succeeded.
typedef StoreLauncher = Future<bool> Function(Uri uri);

/// A calm, non-blocking "update available" prompt.
///
/// Checks the public iTunes lookup API at most once per civil day, and only
/// after onboarding has finished. Failures (offline, timeouts, bad data) are
/// silent. "Not now" hides the prompt for that store version for three days.
class AppUpdate {
  const AppUpdate._();

  static const String appId = '6820480958';
  static const String storeUrl = 'https://apps.apple.com/app/id6820480958';
  static const Duration timeout = Duration(seconds: 4);
  static const Duration snoozeFor = Duration(days: 3);

  static const String _checkKey = 'update_last_check_ms';
  static const String _snoozeVerKey = 'update_snooze_version';
  static const String _snoozeUntilKey = 'update_snooze_until_ms';

  /// Test hook: when set, used instead of [PackageInfo].
  @visibleForTesting
  static InstalledVersionReader? debugInstalled;

  /// Test hook: when set, used instead of the iTunes lookup.
  @visibleForTesting
  static StoreVersionLookup? debugLookup;

  /// Test hook: when set, used instead of [launchUrl].
  @visibleForTesting
  static StoreLauncher? debugLaunch;

  /// When true, [maybePrompt] runs even under the test binding, so tests can
  /// exercise the prompt. Automatic checks still skip the screenshot path
  /// and unfinished onboarding.
  @visibleForTesting
  static bool debugForcePrompt = false;

  @visibleForTesting
  static void debugReset() {
    debugInstalled = null;
    debugLookup = null;
    debugLaunch = null;
    debugForcePrompt = false;
  }

  /// Numeric compare of marketing versions. Build metadata (`+13`) is
  /// ignored; missing trailing parts are treated as zero (`1.2` == `1.2.0`).
  /// Returns a negative number if [a] is older, zero if equal, positive if
  /// [a] is newer. Unparseable values compare as null via [tryParse].
  static int compareVersions(String a, String b) {
    final List<int>? pa = tryParse(a);
    final List<int>? pb = tryParse(b);
    if (pa == null && pb == null) return 0;
    if (pa == null) return -1;
    if (pb == null) return 1;
    final int n = pa.length > pb.length ? pa.length : pb.length;
    for (int i = 0; i < n; i++) {
      final int x = i < pa.length ? pa[i] : 0;
      final int y = i < pb.length ? pb[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }

  /// The numeric parts of a marketing version, or null if none can be read.
  static List<int>? tryParse(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    String core = trimmed;
    final int plus = core.indexOf('+');
    if (plus >= 0) core = core.substring(0, plus);
    final Match? match = RegExp(r'^v?(\d+(?:\.\d+)*)').firstMatch(core.trim());
    if (match == null) return null;
    try {
      return <int>[
        for (final String p in match.group(1)!.split('.')) int.parse(p),
      ];
    } catch (_) {
      return null;
    }
  }

  /// True when [store] is a newer marketing version than [installed].
  static bool isStoreNewer(String store, String installed) {
    if (tryParse(store) == null || tryParse(installed) == null) return false;
    return compareVersions(store, installed) > 0;
  }

  /// Whether a store lookup should run now.
  static bool shouldCheck({
    required DateTime now,
    required DateTime? lastChecked,
    required bool onboardFinished,
    required bool screenshotPath,
    required bool underTest,
  }) {
    if (screenshotPath) return false;
    if (underTest) return false;
    if (!onboardFinished) return false;
    if (lastChecked != null && _sameCivilDay(lastChecked, now)) return false;
    return true;
  }

  /// Whether the prompt should be shown for [storeVersion].
  static bool shouldPrompt({
    required String? storeVersion,
    required String? installedVersion,
    required String? snoozedVersion,
    required DateTime? snoozedUntil,
    required DateTime now,
  }) {
    if (storeVersion == null || installedVersion == null) return false;
    if (!isStoreNewer(storeVersion, installedVersion)) return false;
    if (snoozedVersion == storeVersion &&
        snoozedUntil != null &&
        now.isBefore(snoozedUntil)) {
      return false;
    }
    return true;
  }

  static DateTime? get lastChecked => _ms(AppStorage.getStr(_checkKey));

  static String? get snoozedVersion => AppStorage.getStr(_snoozeVerKey);

  static DateTime? get snoozedUntil => _ms(AppStorage.getStr(_snoozeUntilKey));

  static void recordCheck(DateTime now) =>
      AppStorage.setStr(_checkKey, '${now.millisecondsSinceEpoch}');

  static void snooze(String storeVersion, DateTime now) {
    AppStorage.setStr(_snoozeVerKey, storeVersion);
    AppStorage.setStr(
      _snoozeUntilKey,
      '${now.add(snoozeFor).millisecondsSinceEpoch}',
    );
  }

  /// True when running under Flutter's test binding, unless [debugForcePrompt]
  /// is set. Also true when no binding is initialised (plain unit tests).
  static bool get underTest {
    if (debugForcePrompt) return false;
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains(
        'TestWidgetsFlutterBinding',
      );
    } catch (_) {
      // No binding (a plain unit test). Never show the prompt.
      return true;
    }
  }

  /// On launch (and when the home screen is shown again): maybe look up the
  /// store version and, if it is newer, show the prompt. Never throws.
  static Future<void> maybePrompt(
    BuildContext context, {
    DateTime? now,
  }) async {
    try {
      if (ScreenshotHook.enabled) return;
      if (!AppStorage.isReady && !debugForcePrompt) return;
      if (!AppStorage.onboardSeen) return;
      final DateTime at = now ?? DateTime.now();
      if (!shouldCheck(
        now: at,
        lastChecked: lastChecked,
        onboardFinished: AppStorage.onboardSeen,
        screenshotPath: ScreenshotHook.enabled,
        underTest: underTest,
      )) {
        return;
      }
      if (!context.mounted) return;
      // Don't cover a pushed route (a prayer, onboarding, a hub).
      if (ModalRoute.of(context)?.isCurrent != true) return;

      final String? installed = await _installedVersion();
      if (installed == null) return;
      final String? store = await _storeVersion();
      if (store == null) return;
      // A successful lookup counts as today's check, whether or not we show.
      recordCheck(at);
      if (!shouldPrompt(
        storeVersion: store,
        installedVersion: installed,
        snoozedVersion: snoozedVersion,
        snoozedUntil: snoozedUntil,
        now: at,
      )) {
        return;
      }
      if (!context.mounted) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;

      final bool? update = await UpdateAvailableDialog.show(context);
      if (update == true) {
        await openStore();
      } else {
        snooze(store, at);
      }
    } catch (_) {
      // Never interrupt use of the app.
    }
  }

  static Future<bool> openStore() async {
    final Uri uri = Uri.parse(storeUrl);
    try {
      final StoreLauncher launch = debugLaunch ?? _launch;
      return await launch(uri);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _launch(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  static Future<String?> _installedVersion() async {
    try {
      final InstalledVersionReader? hook = debugInstalled;
      if (hook != null) return await hook();
      final PackageInfo info = await PackageInfo.fromPlatform().timeout(
        timeout,
      );
      final String version = info.version.trim();
      return version.isEmpty ? null : version;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> _storeVersion() async {
    try {
      final StoreVersionLookup? hook = debugLookup;
      if (hook != null) return await hook();
      return await _lookupBoth().timeout(timeout);
    } catch (_) {
      return null;
    }
  }

  static Future<String?> _lookupBoth() async {
    final String? gb = await _lookupCountry('gb');
    if (gb != null && gb.isNotEmpty) return gb;
    final String? us = await _lookupCountry('us');
    if (us != null && us.isNotEmpty) return us;
    return null;
  }

  static Future<String?> _lookupCountry(String country) async {
    final HttpClient client = HttpClient();
    try {
      client.connectionTimeout = timeout;
      final Uri uri = Uri.https('itunes.apple.com', '/lookup', <String, String>{
        'id': appId,
        'country': country,
      });
      final HttpClientRequest req = await client.getUrl(uri).timeout(timeout);
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final HttpClientResponse res = await req.close().timeout(timeout);
      if (res.statusCode != 200) return null;
      final String body = await res
          .transform(utf8.decoder)
          .join()
          .timeout(timeout);
      final Object? decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return null;
      final Object? results = decoded['results'];
      if (results is! List || results.isEmpty) return null;
      final Object? first = results.first;
      if (first is! Map) return null;
      final Object? version = first['version'];
      if (version is! String) return null;
      final String trimmed = version.trim();
      return trimmed.isEmpty ? null : trimmed;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  static bool _sameCivilDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime? _ms(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final int? value = int.tryParse(raw);
    if (value == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(value);
  }
}
