import 'app_storage.dart';

/// One app session (a launch, or a return after a long time in the
/// background is still the same process session). Used so that only one
/// prompt, a reminder invitation or the native review prompt, is offered in
/// any one session, and so the review prompt never appears in the first
/// session.
class GrowthSession {
  const GrowthSession._();

  static const String countKey = 'cpl_growth_session_count_v1';

  static bool _notificationPromptShown = false;
  static bool _reviewPromptShown = false;

  /// True while the first-run welcome is on screen. No prompt is offered
  /// during onboarding.
  static bool onboardingVisible = false;

  /// Counts this launch as a session.
  static void start() {
    AppStorage.setInt(countKey, count + 1);
    _notificationPromptShown = false;
    _reviewPromptShown = false;
  }

  static int get count => AppStorage.getInt(countKey, fallback: 0);

  /// True during the very first session of this install.
  static bool get isFirstSession => count <= 1;

  static bool get notificationPromptShown => _notificationPromptShown;
  static bool get reviewPromptShown => _reviewPromptShown;

  /// True when any prompt has already been offered in this session.
  static bool get promptShownThisSession =>
      _notificationPromptShown || _reviewPromptShown;

  static void markNotificationPromptShown() => _notificationPromptShown = true;
  static void markReviewPromptShown() => _reviewPromptShown = true;

  static void debugReset() {
    _notificationPromptShown = false;
    _reviewPromptShown = false;
    onboardingVisible = false;
  }
}
