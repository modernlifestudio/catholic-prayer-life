import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/entitlement.dart';
import 'app_analytics.dart';
import 'app_storage.dart';
import 'growth_session.dart';
import 'review_prompt.dart';

enum EmailSubscribeResult { success, invalid, failed }

class EmailUpdates {
  const EmailUpdates._();

  static const String subscribedKey = 'cpl_email_subscribed_v1';
  static const String dismissedKey = 'cpl_email_dismissed_ms_v1';
  static const int snoozeDays = 30;
  static const int minDistinctDays = 3;

  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  /// The Today tab may remain mounted behind another tab.
  static bool todayTabVisible = true;

  @visibleForTesting
  static Future<bool> Function(Uri uri)? debugOpen;

  static bool _inFlight = false;
  static bool get inFlight => _inFlight;

  static bool get subscribed => AppStorage.getFlag(subscribedKey);

  static void changed() => changes.value++;

  static Set<String> useDays() => <String>{
    ...AppStorage.reviewDays,
    ...AppAnalytics.activeDays(),
  };

  static bool isValidEmail(String input) {
    final String email = input.trim();
    if (email.isEmpty || email.length > 254) return false;
    final List<String> parts = email.split('@');
    if (parts.length != 2) return false;
    final String local = parts[0];
    final String domain = parts[1];
    if (local.isEmpty ||
        local.length > 64 ||
        local.startsWith('.') ||
        local.endsWith('.') ||
        local.contains('..') ||
        !RegExp(r"^[A-Za-z0-9.!#$%&'*+/=?^_{}|~-]+$").hasMatch(local)) {
      return false;
    }
    final List<String> labels = domain.split('.');
    if (labels.length < 2) return false;
    final RegExp label = RegExp(
      r'^[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?$',
    );
    if (labels.any((String l) => !label.hasMatch(l))) return false;
    return RegExp(r'^[A-Za-z]{2,63}$').hasMatch(labels.last);
  }

  static DateTime? get dismissedAt {
    final int ms = AppStorage.getInt(dismissedKey);
    return ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  static bool canShow(DateTime now) {
    if (!AppStorage.isReady || subscribed) return false;
    if (GrowthSession.isFirstSession ||
        GrowthSession.onboardingVisible ||
        !AppStorage.onboardSeen) {
      return false;
    }
    final String today = GrowthSession.dayKey(now);
    final int days = useDays()
        .where((String d) => d.compareTo(today) <= 0)
        .length;
    if (days < minDistinctDays) return false;
    if (GrowthSession.reviewShownOn(now) ||
        GrowthSession.reviewHasPriority(now)) {
      return false;
    }
    final DateTime? dismissed = dismissedAt;
    if (dismissed != null &&
        now.difference(dismissed) < const Duration(days: snoozeDays)) {
      return false;
    }
    if (!GrowthSession.emailShownOn(now)) {
      if (reviewPending ||
          GrowthSession.notificationPromptShown ||
          GrowthSession.reviewPromptShown ||
          Entitlement.instance.paywallSeenThisSession) {
        return false;
      }
    }
    return true;
  }

  static void recordShown(DateTime now) {
    if (!canShow(now) || GrowthSession.emailShownOn(now)) return;
    GrowthSession.markEmailPromptShown(now);
    AppAnalytics.track(
      'email_signup_shown',
      AnalyticsCategory.engagement,
      properties: const <String, Object>{'placement': 'today'},
      now: now,
    );
  }

  static void dismiss(DateTime now, {String placement = 'today'}) {
    AppStorage.setInt(dismissedKey, now.millisecondsSinceEpoch);
    AppAnalytics.track(
      'email_signup_dismissed',
      AnalyticsCategory.engagement,
      properties: <String, Object>{'placement': placement},
      now: now,
    );
    changed();
  }

  static Uri subscribeUri(String email) => Uri.parse(
    'https://modernlifemagazine.substack.com/subscribe?email=${Uri.encodeComponent(email.trim())}',
  );

  /// Opens the Modern Life subscription page with the address filled in.
  /// Only a page that opened successfully marks this device as subscribed.
  static Future<EmailSubscribeResult> subscribe(
    String input, {
    required String placement,
  }) async {
    final String email = input.trim();
    if (!isValidEmail(email)) {
      AppAnalytics.track(
        'email_signup_failed',
        AnalyticsCategory.engagement,
        properties: <String, Object>{
          'placement': placement,
          'reason': 'invalid_email',
        },
      );
      return EmailSubscribeResult.invalid;
    }
    if (subscribed) return EmailSubscribeResult.success;
    if (_inFlight) return EmailSubscribeResult.failed;
    _inFlight = true;
    changed();
    try {
      AppAnalytics.track(
        'email_signup_submitted',
        AnalyticsCategory.engagement,
        properties: <String, Object>{'placement': placement},
      );
      bool opened = false;
      try {
        final Uri uri = subscribeUri(email);
        opened = debugOpen != null
            ? await debugOpen!(uri)
            : await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      } catch (_) {
        opened = false;
      }
      if (opened) {
        AppStorage.setFlag(subscribedKey, true);
        AppAnalytics.track(
          'email_signup_subscribed',
          AnalyticsCategory.engagement,
          properties: <String, Object>{
            'placement': placement,
            'method': 'browser',
          },
        );
        return EmailSubscribeResult.success;
      }
      AppAnalytics.track(
        'email_signup_failed',
        AnalyticsCategory.engagement,
        properties: <String, Object>{
          'placement': placement,
          'reason': 'browser_failed',
        },
      );
      return EmailSubscribeResult.failed;
    } finally {
      _inFlight = false;
      changed();
    }
  }
}
