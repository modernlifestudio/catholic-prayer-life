import 'prayer_year.dart';
import 'dart:convert';

import 'package:in_app_review/in_app_review.dart';

import '../core/entitlement.dart';
import 'app_analytics.dart';
import 'email_updates.dart';
import 'app_storage.dart';
import 'growth_session.dart';
import 'speech_service.dart';
import 'spiritual_days.dart';

/// Days on which a prayer must have been marked prayed before the native
/// review prompt may be requested: the 3rd distinct day.
const int reviewMinDistinctDays = 3;

/// At most this many requests in any rolling 365 days (Apple's limit).
const int reviewMaxPerYear = 3;

/// At least this many days between two requests.
const int reviewCooldownDays = 120;

const String reviewRequestsKey = 'cpl_review_requests_ms_v1';

/// Times the native prompt was requested, oldest first.
List<DateTime> reviewRequests() {
  final String? raw = AppStorage.getStr(reviewRequestsKey);
  final List<DateTime> out = <DateTime>[];
  if (raw != null) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is List) {
        for (final Object? v in decoded) {
          if (v is int) out.add(DateTime.fromMillisecondsSinceEpoch(v));
        }
      }
    } catch (_) {}
  }
  // Earlier versions only kept the last request time.
  final DateTime? last = AppStorage.reviewAskedAt;
  if (last != null && !out.contains(last)) out.add(last);
  out.sort();
  return out;
}

void _recordReviewRequest(DateTime now) {
  final List<DateTime> all = reviewRequests()..add(now);
  final List<DateTime> kept = all.length > 12
      ? all.sublist(all.length - 12)
      : all;
  AppStorage.setStr(
    reviewRequestsKey,
    jsonEncode(<int>[for (final DateTime d in kept) d.millisecondsSinceEpoch]),
  );
  AppStorage.setReviewAskedAt(now);
}

/// A native review prompt is only appropriate after real use.
/// It is never decided at launch, and not while speech is playing.
///
/// It needs a prayer marked prayed on at least [reviewMinDistinctDays]
/// distinct days, including for a lit candle or the last day of a novena
/// ([warmMoment] no longer lowers the bar). At most [reviewMaxPerYear]
/// requests in any rolling 365 days, and at least [reviewCooldownDays]
/// days between requests.
bool reviewShouldAsk({
  required int completedPrayers,
  required int distinctDays,
  required bool speaking,
  required DateTime? lastAsked,
  required DateTime now,
  bool warmMoment = false,
  List<DateTime>? requests,
  bool firstSession = false,
  bool onboarding = false,
}) {
  if (speaking) return false;
  if (firstSession || onboarding) return false;
  if (completedPrayers < (warmMoment ? 2 : 3)) return false;
  if (distinctDays < reviewMinDistinctDays) return false;
  final List<DateTime> history = requests ?? <DateTime>[?lastAsked];
  DateTime? latest = lastAsked;
  for (final DateTime r in history) {
    if (latest == null || r.isAfter(latest)) latest = r;
  }
  if (latest != null && now.difference(latest).inDays < reviewCooldownDays) {
    return false;
  }
  final int inYear = history
      .where((DateTime r) => now.difference(r).inDays < 365 && !r.isAfter(now))
      .length;
  if (inYear >= reviewMaxPerYear) return false;
  return true;
}

bool _blockedByContext() =>
    Entitlement.instance.paywallSeenThisSession ||
    GrowthSession.isFirstSession ||
    GrowthSession.onboardingVisible;

/// Records one finished prayer and returns whether to show the native prompt.
bool recordPrayerFinished(
  DateTime now, {
  required bool speaking,
  bool warmMoment = false,
}) {
  final String day =
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  final List<String> days = <String>[...AppStorage.reviewDays];
  if (!days.contains(day)) days.add(day);
  AppStorage.setReviewDays(
    days.length > 14 ? days.sublist(days.length - 14) : days,
  );
  final int completed = AppStorage.reviewCompleted + 1;
  AppStorage.setReviewCompleted(completed);
  // Never in the same session as a paywall view or a purchase, in the first
  // session, or during onboarding.
  if (_blockedByContext()) return false;
  return reviewShouldAsk(
    completedPrayers: completed,
    distinctDays: days.toSet().length,
    speaking: speaking,
    lastAsked: AppStorage.reviewAskedAt,
    now: now,
    warmMoment: warmMoment,
    requests: reviewRequests(),
  );
}

/// Set when a completed prayer, a lit candle or a prayed novena day qualifies for the native
/// prompt. The prompt itself only fires on the return to the home screen,
/// never mid-prayer ([maybeAskOnHome]).
bool reviewPending = false;

/// Pray mode "Amen" or the end of a prayer's detail view.
void recordCompletion(
  DateTime now, {
  required bool speaking,
  bool warmMoment = false,
}) {
  // A quiet light in the Candle Sanctuary for the day (no count is shown).
  SpiritualDays.record(now);
  if (recordPrayerFinished(now, speaking: speaking, warmMoment: warmMoment)) {
    reviewPending = true;
  }
}

/// Lighting a candle for an intention also counts as using the app.
void recordCandleLit(DateTime now) {
  PrayerYear.record(YearActivity.candle, now);
  recordCompletion(now, speaking: false, warmMoment: true);
}

/// "I prayed today's novena" (days 1 to 9). It counts as one completion.
void recordNovenaDayPrayed(DateTime now, {required int day}) {
  PrayerYear.record(YearActivity.novena, now);
  recordCompletion(now, speaking: false, warmMoment: day >= 9);
}

/// Called when the home screen becomes visible again.
Future<void> maybeAskOnHome(DateTime now) async {
  GrowthSession.prepareReviewPriority(now);
  if (GrowthSession.reviewHasPriority(now) &&
      AppStorage.getStr(GrowthSession.reviewPriorityKey) ==
          GrowthSession.dayKey(now)) {
    reviewPending = true;
  }
  if (!reviewPending) return;
  if (GrowthSession.emailShownOn(now)) {
    GrowthSession.deferReview(now);
    return;
  }
  // Only one prompt per session: if the reminder invitation was already
  // offered, keep the review for a later session.
  if (GrowthSession.promptShownThisSession) return;
  reviewPending = false;
  if (_blockedByContext()) return;
  if (SpeechService.instance.isSpeaking) return;
  final List<String> days = AppStorage.reviewDays;
  if (!reviewShouldAsk(
    completedPrayers: AppStorage.reviewCompleted,
    distinctDays: days.toSet().length,
    speaking: false,
    lastAsked: AppStorage.reviewAskedAt,
    now: now,
    warmMoment: true,
    requests: reviewRequests(),
  )) {
    return;
  }
  await requestNativeReview(now);
}

Future<void> requestNativeReview(DateTime now) async {
  if (GrowthSession.emailShownOn(now)) {
    reviewPending = true;
    GrowthSession.deferReview(now);
    return;
  }
  AppStorage.setStrQuiet(GrowthSession.reviewDayKey, GrowthSession.dayKey(now));
  GrowthSession.clearDeferredReview();
  _recordReviewRequest(now);
  GrowthSession.markReviewPromptShown();
  EmailUpdates.changed();
  AppAnalytics.track(
    'review_prompt_requested',
    AnalyticsCategory.engagement,
    now: now,
  );
  try {
    final InAppReview review = InAppReview.instance;
    if (await review.isAvailable()) {
      await review.requestReview();
    }
  } catch (_) {}
}
