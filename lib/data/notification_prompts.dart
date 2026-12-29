import 'package:flutter/foundation.dart';

import 'app_analytics.dart';
import 'app_storage.dart';
import 'growth_session.dart';

/// Recorded notification permission state (Phase 2.1).
enum NotificationPermissionState {
  notDetermined,
  authorized,
  denied,
  provisional,
}

/// Contextual placements where the app invites the user to enable reminders.
enum NotificationPromptPlacement {
  firstLaunch,
  firstPrayerCompleted,
  dailyPrayerViewed,
  programmeStarted,
  intentionCreated,
  returningUser,
}

@immutable
class ContextualPromptCopy {
  const ContextualPromptCopy({
    required this.message,
    required this.actionLabel,
  });

  final String message;
  final String actionLabel;
}

/// Tracks notification permission state, onboarding request history, and
/// per-placement contextual prompt cooldowns so users who decline are respected.
class NotificationPrompts {
  const NotificationPrompts._();

  static const String stateKey = 'cpl_notif_perm_state_v1';
  static const String lastAskedMsKey = 'cpl_notif_last_asked_ms_v1';
  static const String lastOutcomeKey = 'cpl_notif_last_outcome_v1';
  /// Legacy per-placement cooldown, kept for stored values only.
  static const int cooldownDays = 7;

  /// "Not now" hides the reminder invitation everywhere in the app for
  /// this many days.
  static const int globalCooldownDays = 14;

  /// At most this many automatic invitations, ever.
  static const int maxAutomaticOffers = 2;

  static const String globalDismissMsKey = 'cpl_notif_prompt_dismiss_global_v1';
  static const String offersKey = 'cpl_notif_prompt_offers_v1';
  static const String reminderOptInKey = 'cpl_reminder_opt_in_v1';

  static String _dismissKey(NotificationPromptPlacement p) =>
      'cpl_notif_prompt_dismiss_${p.name}';
  static String _shownKey(NotificationPromptPlacement p) =>
      'cpl_notif_prompt_shown_${p.name}';

  static NotificationPermissionState get recordedState {
    final String? raw = AppStorage.getStr(stateKey);
    for (final NotificationPermissionState s
        in NotificationPermissionState.values) {
      if (s.name == raw) return s;
    }
    return NotificationPermissionState.notDetermined;
  }

  static void recordPermissionState(
    NotificationPermissionState state, {
    DateTime? now,
  }) {
    AppStorage.setStr(stateKey, state.name);
  }

  static DateTime? get lastAskedAt {
    final int ms = AppStorage.getInt(lastAskedMsKey, fallback: 0);
    return ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  /// 'accepted', 'declined', or null.
  static String? get lastOutcome => AppStorage.getStr(lastOutcomeKey);

  static void recordRequestShown(
    NotificationPromptPlacement placement, {
    DateTime? now,
  }) {
    final DateTime when = now ?? DateTime.now();
    AppStorage.setInt(lastAskedMsKey, when.millisecondsSinceEpoch);
    AppStorage.setInt(_shownKey(placement), when.millisecondsSinceEpoch);
    AppAnalytics.track(
      'notification_permission_requested',
      AnalyticsCategory.notifications,
      properties: <String, Object>{'placement': placement.name},
      now: when,
    );
  }

  static void recordOutcome({
    required NotificationPromptPlacement placement,
    required bool accepted,
    NotificationPermissionState? state,
    DateTime? now,
  }) {
    final DateTime when = now ?? DateTime.now();
    AppStorage.setInt(lastAskedMsKey, when.millisecondsSinceEpoch);
    AppStorage.setStr(lastOutcomeKey, accepted ? 'accepted' : 'declined');
    if (state != null) {
      recordPermissionState(state, now: when);
    } else {
      recordPermissionState(
        accepted
            ? NotificationPermissionState.authorized
            : NotificationPermissionState.denied,
        now: when,
      );
    }
    if (!accepted) {
      AppStorage.setInt(_dismissKey(placement), when.millisecondsSinceEpoch);
    }
    AppAnalytics.track(
      'notification_permission_result',
      AnalyticsCategory.notifications,
      properties: <String, Object>{
        'placement': placement.name,
        'result': accepted ? 'granted' : 'denied',
      },
      now: when,
    );
    AppAnalytics.track(
      accepted
          ? 'notification_permission_granted'
          : 'notification_permission_denied',
      AnalyticsCategory.notifications,
      properties: <String, Object>{'placement': placement.name},
      now: when,
    );
  }

  static void dismissPlacement(
    NotificationPromptPlacement placement, {
    DateTime? now,
  }) {
    final DateTime when = now ?? DateTime.now();
    AppStorage.setInt(_dismissKey(placement), when.millisecondsSinceEpoch);
    AppStorage.setInt(globalDismissMsKey, when.millisecondsSinceEpoch);
    AppAnalytics.track(
      'notification_prompt_dismissed',
      AnalyticsCategory.notifications,
      properties: <String, Object>{'placement': placement.name},
      now: when,
    );
  }

  /// True when the person chose a reminder time during onboarding. The
  /// permission itself is only asked later, from a contextual invitation.
  static bool get reminderOptedInAtOnboarding =>
      AppStorage.getFlag(reminderOptInKey);

  static void recordOnboardingChoice({required bool wantsReminder}) {
    AppStorage.setFlag(reminderOptInKey, wantsReminder);
  }

  static int get automaticOffers => AppStorage.getInt(offersKey, fallback: 0);

  static DateTime? get globalDismissedAt {
    final int ms = AppStorage.getInt(globalDismissMsKey, fallback: 0);
    return ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  /// Called when an invitation actually appears. Counts once per session.
  static void recordOfferShown(
    NotificationPromptPlacement placement, {
    DateTime? now,
  }) {
    if (GrowthSession.notificationPromptShown) return;
    GrowthSession.markNotificationPromptShown();
    AppStorage.setInt(offersKey, automaticOffers + 1);
    AppAnalytics.track(
      'notification_prompt_shown',
      AnalyticsCategory.notifications,
      properties: <String, Object>{'placement': placement.name},
      now: now,
    );
  }

  /// Whether a contextual prompt at [placement] should be shown.
  ///
  /// One global rule for every placement: never during onboarding, never
  /// once permission is granted, never within [globalCooldownDays] of a
  /// "Not now" anywhere in the app, at most [maxAutomaticOffers] automatic
  /// offers, and never in a session that already offered a prompt (the
  /// reminder invitation or the review prompt). An invitation already shown
  /// in this session stays visible on its own screen.
  static bool shouldShow(
    NotificationPromptPlacement placement, {
    required bool permissionGranted,
    DateTime? now,
  }) {
    if (permissionGranted) return false;
    if (placement == NotificationPromptPlacement.firstLaunch) return false;
    if (GrowthSession.onboardingVisible) return false;
    final DateTime ref = now ?? DateTime.now();
    final DateTime? dismissed = globalDismissedAt;
    if (dismissed != null &&
        ref.difference(dismissed).inDays < globalCooldownDays) {
      return false;
    }
    // Legacy per-placement dismissals from earlier versions still count.
    final int dismissedMs = AppStorage.getInt(_dismissKey(placement), fallback: 0);
    if (dismissedMs > 0) {
      final DateTime d = DateTime.fromMillisecondsSinceEpoch(dismissedMs);
      if (ref.difference(d).inDays < globalCooldownDays) return false;
    }
    if (GrowthSession.notificationPromptShown) return false;
    if (GrowthSession.reviewPromptShown) return false;
    if (GrowthSession.emailPromptShown) return false;
    if (automaticOffers >= maxAutomaticOffers) return false;
    return true;
  }

  /// Exact contextual copy from Phase 2.2 of the brief.
  static ContextualPromptCopy copyFor(NotificationPromptPlacement placement) =>
      switch (placement) {
        NotificationPromptPlacement.firstPrayerCompleted =>
          const ContextualPromptCopy(
            message: 'Would you like a reminder to pray again tomorrow?',
            actionLabel: 'Enable Daily Reminders',
          ),
        NotificationPromptPlacement.dailyPrayerViewed =>
          const ContextualPromptCopy(
            message:
                'Never miss your daily prayer. Enable a gentle reminder each morning.',
            actionLabel: 'Enable Daily Reminders',
          ),
        NotificationPromptPlacement.programmeStarted =>
          const ContextualPromptCopy(
            message:
                'Would you like us to remind you when your next prayer is ready?',
            actionLabel: 'Enable Programme Reminders',
          ),
        NotificationPromptPlacement.intentionCreated =>
          const ContextualPromptCopy(
            message: 'Would you like a reminder to return to this intention?',
            actionLabel: 'Enable Intention Reminder',
          ),
        NotificationPromptPlacement.returningUser =>
          const ContextualPromptCopy(
            message:
                'A gentle daily reminder can help you keep a calm rhythm of prayer.',
            actionLabel: 'Enable Prayer Reminders',
          ),
        NotificationPromptPlacement.firstLaunch =>
          const ContextualPromptCopy(
            message:
                'Receive gentle reminders for daily prayers, Scripture, special feast days and moments of reflection.',
            actionLabel: 'Enable Prayer Reminders',
          ),
      };
}
