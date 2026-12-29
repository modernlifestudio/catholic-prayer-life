import 'app_storage.dart';

/// One app session (a launch, or a return after a long time in the
/// background is still the same process session). Used so that only one
/// prompt, a reminder invitation or the native review prompt, is offered in
/// any one session, and so the review prompt never appears in the first
/// session.
class GrowthSession {
  const GrowthSession._();

  static const String countKey = 'cpl_growth_session_count_v1';
  static const String emailShownDayKey = 'cpl_email_prompt_shown_day_v1';
  static const String reviewDayKey = 'cpl_review_prompt_shown_day_v1';
  static const String reviewDeferredKey = 'cpl_email_deferred_review_day_v1';
  static const String reviewPriorityKey = 'cpl_email_review_priority_day_v1';

  static bool _notificationPromptShown = false;
  static bool _reviewPromptShown = false;
  static bool _emailPromptShown = false;

  /// True while the first-run welcome is on screen. No prompt is offered
  /// during onboarding.
  static bool onboardingVisible = false;

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Counts this launch as a session.
  static void start() {
    AppStorage.setInt(countKey, count + 1);
    _notificationPromptShown = false;
    _reviewPromptShown = false;
    _emailPromptShown = false;
  }

  static int get count => AppStorage.getInt(countKey, fallback: 0);

  /// True during the very first session of this install.
  static bool get isFirstSession => count <= 1;

  static bool get notificationPromptShown => _notificationPromptShown;
  static bool get reviewPromptShown => _reviewPromptShown;
  static bool get emailPromptShown => _emailPromptShown;

  /// True when any prompt has already been offered in this session.
  static bool get promptShownThisSession =>
      _notificationPromptShown || _reviewPromptShown || _emailPromptShown;

  static bool emailShownOn(DateTime now) =>
      AppStorage.getStr(emailShownDayKey) == dayKey(now);

  static bool reviewShownOn(DateTime now) {
    final DateTime? asked = AppStorage.reviewAskedAt;
    return AppStorage.getStr(reviewDayKey) == dayKey(now) ||
        (asked != null && dayKey(asked) == dayKey(now));
  }

  /// The next day of use after a review was held back by the email card is
  /// reserved for the review, so an ignored card cannot postpone it forever.
  static bool reviewHasPriority(DateTime now) {
    final String? deferred = AppStorage.getStr(reviewDeferredKey);
    if (deferred == null) return false;
    final String today = dayKey(now);
    if (today.compareTo(deferred) <= 0) return false;
    final String? priority = AppStorage.getStr(reviewPriorityKey);
    return priority == null || priority == today;
  }

  static void prepareReviewPriority(DateTime now) {
    final String? deferred = AppStorage.getStr(reviewDeferredKey);
    if (deferred == null) return;
    final String today = dayKey(now);
    if (today.compareTo(deferred) <= 0) return;
    final String? priority = AppStorage.getStr(reviewPriorityKey);
    if (priority == null) {
      AppStorage.setStrQuiet(reviewPriorityKey, today);
    } else if (priority.compareTo(today) < 0) {
      clearDeferredReview();
    }
  }

  static void deferReview(DateTime now) {
    AppStorage.setStrQuiet(reviewDeferredKey, dayKey(now));
    AppStorage.setStrQuiet(reviewPriorityKey, null);
  }

  static void clearDeferredReview() {
    if (AppStorage.getStr(reviewDeferredKey) == null &&
        AppStorage.getStr(reviewPriorityKey) == null) {
      return;
    }
    AppStorage.setStrQuiet(reviewDeferredKey, null);
    AppStorage.setStrQuiet(reviewPriorityKey, null);
  }

  static void markNotificationPromptShown() => _notificationPromptShown = true;
  static void markReviewPromptShown() => _reviewPromptShown = true;

  static void markEmailPromptShown(DateTime now) {
    _emailPromptShown = true;
    AppStorage.setStrQuiet(emailShownDayKey, dayKey(now));
  }

  static void debugReset() {
    _notificationPromptShown = false;
    _reviewPromptShown = false;
    _emailPromptShown = false;
    onboardingVisible = false;
  }
}
