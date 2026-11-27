import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../v12/screenshot_hook.dart';
import 'app_storage.dart';

/// Downloads the raw feed text. Returns null on any failure.
typedef IntentionsFeedFetch = Future<String?> Function(Uri uri);

/// One language's text for one month of the Pope's prayer intentions.
class FeedIntention {
  const FeedIntention({
    required this.title,
    required this.summary,
    required this.source,
  });

  /// The official title, as published by the Pope's Worldwide Prayer Network.
  final String title;

  /// Our short summary.
  final String summary;

  /// Where the official text is published (popesprayer.va or vatican.va).
  final String source;
}

/// The monthly Pope's intentions feed published at [url].
///
/// The app ships with the intentions known at build time (see
/// `PopeIntention`). This feed lets newly published months reach installed
/// copies without a release. It is:
/// - downloaded over HTTPS only, at most once per civil day, never during
///   onboarding, the screenshot slideshow or tests;
/// - validated strictly: a feed that is malformed, oversized, slow or not
///   JSON is ignored as a whole, and the app keeps what it already has;
/// - cached on the device, so it also works offline.
/// No personal data is sent: it is a plain GET with no query or cookies.
class IntentionsFeed {
  const IntentionsFeed._();

  static const String url = 'https://modernlife.studio/prayerlife/intentions.json';
  static const String schema = 'prayerlife.intentions';
  static const int version = 1;
  static const List<String> languages = <String>['en', 'es', 'fr', 'pt', 'it'];

  /// Per request step, and for the whole download.
  static const Duration timeout = Duration(seconds: 5);
  static const Duration totalTimeout = Duration(seconds: 8);

  /// Feeds larger than this are ignored.
  static const int maxBytes = 64 * 1024;
  static const int maxMonths = 48;
  static const int maxTitle = 160;
  static const int maxSummary = 600;
  static const int maxSource = 300;

  static const Set<String> sourceHosts = <String>{
    'popesprayer.va',
    'www.popesprayer.va',
    'vatican.va',
    'www.vatican.va',
    'vaticannews.va',
    'www.vaticannews.va',
  };

  static const String _cacheKey = 'intentions_feed_json';
  static const String _checkKey = 'intentions_feed_check_ms';

  static Map<String, Map<String, FeedIntention>> _months =
      <String, Map<String, FeedIntention>>{};

  /// Test hook: used instead of the network download.
  @visibleForTesting
  static IntentionsFeedFetch? debugFetch;

  /// When true, [maybeRefresh] runs under the test binding.
  @visibleForTesting
  static bool debugForce = false;

  /// Test hook: replaces [totalTimeout].
  @visibleForTesting
  static Duration? debugTimeout;

  @visibleForTesting
  static void debugReset() {
    debugFetch = null;
    debugForce = false;
    debugTimeout = null;
    _months = <String, Map<String, FeedIntention>>{};
  }

  /// Number of months currently installed from the feed.
  static int get monthCount => _months.length;

  static String monthKey(int year, int month) =>
      '$year-${month.toString().padLeft(2, '0')}';

  /// The feed's entry for [year]/[month] in [code] (English if [code] is not
  /// one of [languages]), or null if the feed has no such month.
  static FeedIntention? entry(int year, int month, String code) {
    final Map<String, FeedIntention>? m = _months[monthKey(year, month)];
    if (m == null) return null;
    return m[code] ?? m['en'];
  }

  /// Strictly validates [raw]. Returns the months, or null if anything is
  /// wrong (the whole feed is then ignored).
  static Map<String, Map<String, FeedIntention>>? parse(String raw) {
    try {
      if (raw.isEmpty || utf8.encode(raw).length > maxBytes) return null;
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['schema'] != schema) return null;
      if (decoded['version'] != version) return null;
      final Object? months = decoded['months'];
      if (months is! List || months.length > maxMonths) return null;
      final Map<String, Map<String, FeedIntention>> out =
          <String, Map<String, FeedIntention>>{};
      for (final Object? item in months) {
        if (item is! Map<String, dynamic>) return null;
        final Object? key = item['month'];
        if (key is! String || !_validMonth(key)) return null;
        if (out.containsKey(key)) return null;
        final Map<String, FeedIntention> langs = <String, FeedIntention>{};
        for (final String code in languages) {
          final FeedIntention? e = _entry(item[code]);
          if (e == null) return null;
          langs[code] = e;
        }
        out[key] = langs;
      }
      return out;
    } catch (_) {
      return null;
    }
  }

  static bool _validMonth(String key) {
    final Match? m = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(key);
    if (m == null) return false;
    final int year = int.parse(m.group(1)!);
    final int month = int.parse(m.group(2)!);
    return year >= 2024 && year <= 2100 && month >= 1 && month <= 12;
  }

  static FeedIntention? _entry(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final Object? title = raw['title'];
    final Object? summary = raw['summary'];
    final Object? source = raw['source'];
    if (title is! String || summary is! String || source is! String) {
      return null;
    }
    final String t = title.trim();
    final String s = summary.trim();
    if (t.isEmpty || t.length > maxTitle) return null;
    if (s.isEmpty || s.length > maxSummary) return null;
    if (!isAllowedSource(source)) return null;
    return FeedIntention(title: t, summary: s, source: source);
  }

  /// Sources must be HTTPS links to the Holy See's own sites.
  static bool isAllowedSource(String raw) {
    if (raw.length > maxSource) return false;
    final Uri? uri = Uri.tryParse(raw);
    if (uri == null || uri.scheme != 'https') return false;
    if (uri.userInfo.isNotEmpty || uri.hasPort) return false;
    return sourceHosts.contains(uri.host.toLowerCase());
  }

  /// Validates and installs [raw]. Returns whether it was accepted.
  static bool install(String raw) {
    final Map<String, Map<String, FeedIntention>>? parsed = parse(raw);
    if (parsed == null) return false;
    _months = parsed;
    return true;
  }

  /// At launch: installs the copy cached on the device, if any. Never throws.
  static void loadCached() {
    try {
      final String? raw = AppStorage.getStr(_cacheKey);
      if (raw != null) install(raw);
    } catch (_) {
      // Keep the bundled intentions.
    }
  }

  static DateTime? get lastChecked {
    final int? ms = int.tryParse(AppStorage.getStr(_checkKey) ?? '');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  static bool get underTest {
    if (debugForce) return false;
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains(
        'TestWidgetsFlutterBinding',
      );
    } catch (_) {
      return true;
    }
  }

  /// Whether a download should run now.
  static bool shouldCheck({
    required DateTime now,
    required DateTime? lastChecked,
    required bool onboardFinished,
    required bool screenshotPath,
    required bool underTest,
  }) {
    if (screenshotPath || underTest || !onboardFinished) return false;
    if (lastChecked != null &&
        lastChecked.year == now.year &&
        lastChecked.month == now.month &&
        lastChecked.day == now.day) {
      return false;
    }
    return true;
  }

  /// Maybe download the feed (at most once per civil day). Returns true if
  /// newly downloaded months were installed. Never throws.
  static Future<bool> maybeRefresh({DateTime? now}) async {
    try {
      if (ScreenshotHook.enabled) return false;
      if (!AppStorage.isReady && !debugForce) return false;
      final DateTime at = now ?? DateTime.now();
      if (!shouldCheck(
        now: at,
        lastChecked: lastChecked,
        onboardFinished: AppStorage.onboardSeen,
        screenshotPath: ScreenshotHook.enabled,
        underTest: underTest,
      )) {
        return false;
      }
      // Count the attempt, so a failing server is not retried until tomorrow.
      AppStorage.setStr(_checkKey, '${at.millisecondsSinceEpoch}');
      final Uri uri = Uri.parse(url);
      final IntentionsFeedFetch fetch = debugFetch ?? download;
      final String? raw = await fetch(uri).timeout(debugTimeout ?? totalTimeout);
      if (raw == null) return false;
      if (raw == AppStorage.getStr(_cacheKey) && _months.isNotEmpty) {
        return false;
      }
      if (!install(raw)) return false;
      AppStorage.setStr(_cacheKey, raw);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// HTTPS GET of [uri] with short timeouts and a size cap. Null on failure.
  static Future<String?> download(Uri uri) async {
    if (uri.scheme != 'https') return null;
    final HttpClient client = HttpClient();
    try {
      client.connectionTimeout = timeout;
      client.userAgent = 'CatholicPrayerLife';
      final HttpClientRequest req = await client.getUrl(uri).timeout(timeout);
      req.followRedirects = false;
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final HttpClientResponse res = await req.close().timeout(timeout);
      if (res.statusCode != 200) return null;
      if (res.contentLength > maxBytes) return null;
      final BytesBuilder bytes = BytesBuilder(copy: false);
      await for (final List<int> chunk in res.timeout(timeout)) {
        bytes.add(chunk);
        if (bytes.length > maxBytes) return null;
      }
      return utf8.decode(bytes.takeBytes());
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
