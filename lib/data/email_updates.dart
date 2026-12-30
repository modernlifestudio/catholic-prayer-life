import 'package:flutter/foundation.dart';

import '../core/entitlement.dart';
import 'app_analytics.dart';
import 'app_storage.dart';
import 'growth_session.dart';
import 'newsletter.dart';
import 'review_prompt.dart';

enum EmailSubscribeResult {
  success,
  alreadySubscribed,
  invalid,
  rateLimited,
  failed,
  rejected,
}

extension EmailSubscribeResultState on EmailSubscribeResult {
  bool get accepted =>
      this == EmailSubscribeResult.success ||
      this == EmailSubscribeResult.alreadySubscribed;

  static EmailSubscribeResult? from(NewsletterResult? result) =>
      switch (result) {
        NewsletterResult.pending => EmailSubscribeResult.success,
        NewsletterResult.alreadySubscribed =>
          EmailSubscribeResult.alreadySubscribed,
        NewsletterResult.invalid => EmailSubscribeResult.invalid,
        NewsletterResult.rateLimited => EmailSubscribeResult.rateLimited,
        NewsletterResult.failed ||
        NewsletterResult.busy => EmailSubscribeResult.failed,
        NewsletterResult.rejected => EmailSubscribeResult.rejected,
        null => null,
      };
}

class EmailUpdates {
  const EmailUpdates._();

  static const String subscribedKey = 'cpl_email_subscribed_v1';
  static const String dismissedKey = 'cpl_email_dismissed_ms_v1';
  static const int snoozeDays = 30;
  static const int minDistinctDays = 3;

  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  /// The Today tab may remain mounted behind another tab.
  static bool todayTabVisible = true;

  static const String newsletterKey = 'cpl_email_newsletter_v2';

  static final Newsletter newsletter = Newsletter(
    source: 'prayer-life-app',
    read: () => AppStorage.getStr(newsletterKey),
    write: (String? value) => AppStorage.writeTypedQuiet(newsletterKey, value),
    onSuccess: (NewsletterResult result) =>
        AppStorage.setFlag(subscribedKey, true),
  )..addListener(changed);

  static bool get inFlight => newsletter.busy;

  static bool get subscribed => AppStorage.getFlag(subscribedKey);

  static void changed() => changes.value++;

  static Set<String> useDays() => <String>{
    ...AppStorage.reviewDays,
    ...AppAnalytics.activeDays(),
  };

  static bool isValidEmail(String input) => Newsletter.isValidEmail(input);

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
    if (!newsletter.accepted) newsletter.cancel();
    AppStorage.setInt(dismissedKey, now.millisecondsSinceEpoch);
    AppAnalytics.track(
      'email_signup_dismissed',
      AnalyticsCategory.engagement,
      properties: <String, Object>{'placement': placement},
      now: now,
    );
    changed();
  }

  static Future<EmailSubscribeResult> subscribe(
    String input, {
    required String placement,
    String? firstName,
  }) async {
    final String email = input.trim();
    if (!isValidEmail(email)) {
      await newsletter.cancel();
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
    if (subscribed) {
      return EmailSubscribeResultState.from(newsletter.result) ==
              EmailSubscribeResult.success
          ? EmailSubscribeResult.success
          : EmailSubscribeResult.alreadySubscribed;
    }
    if (inFlight) return EmailSubscribeResult.failed;
    AppAnalytics.track(
      'email_signup_submitted',
      AnalyticsCategory.engagement,
      properties: <String, Object>{'placement': placement},
    );
    final EmailSubscribeResult result = EmailSubscribeResultState.from(
      await newsletter.subscribe(email, firstName: firstName),
    )!;
    trackResult(result, placement);
    changed();
    return result;
  }

  static void trackResult(EmailSubscribeResult result, String placement) {
    if (result.accepted) {
      AppAnalytics.track(
        'email_signup_subscribed',
        AnalyticsCategory.engagement,
        properties: <String, Object>{
          'placement': placement,
          'method': 'website',
        },
      );
    } else {
      AppAnalytics.track(
        'email_signup_failed',
        AnalyticsCategory.engagement,
        properties: <String, Object>{
          'placement': placement,
          'reason': result.name,
        },
      );
    }
  }

  static void resetSubscription() {
    AppStorage.setFlag(subscribedKey, false);
    newsletter.cancel();
    changed();
  }
}
