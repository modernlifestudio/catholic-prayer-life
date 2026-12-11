import 'package:in_app_review/in_app_review.dart';

import '../core/entitlement.dart';
import 'app_storage.dart';
import 'spiritual_days.dart';

/// A native review prompt is only appropriate after real use.
/// It is never decided at launch, and not while speech is playing.
///
/// [warmMoment] is true for a lit candle or the last day of a novena: a
/// natural good moment, so 2 completions (the moment counts as one) on 2
/// different days are enough instead of 3. Every other rule is unchanged.
bool reviewShouldAsk({
  required int completedPrayers,
  required int distinctDays,
  required bool speaking,
  required DateTime? lastAsked,
  required DateTime now,
  bool warmMoment = false,
}) {
  if (speaking) return false;
  if (completedPrayers < (warmMoment ? 2 : 3) || distinctDays < 2) return false;
  if (lastAsked != null && now.difference(lastAsked).inDays < 120) return false;
  return true;
}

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
  AppStorage.setReviewDays(days.length > 14 ? days.sublist(days.length - 14) : days);
  final int completed = AppStorage.reviewCompleted + 1;
  AppStorage.setReviewCompleted(completed);
  // Never in the same session as a paywall view or a purchase.
  if (Entitlement.instance.paywallSeenThisSession) return false;
  return reviewShouldAsk(
    completedPrayers: completed,
    distinctDays: days.toSet().length,
    speaking: speaking,
    lastAsked: AppStorage.reviewAskedAt,
    now: now,
    warmMoment: warmMoment,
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

/// Lighting a candle for an intention also counts as using the app, and is a
/// warm moment (2 completions on 2 days are enough).
void recordCandleLit(DateTime now) =>
    recordCompletion(now, speaking: false, warmMoment: true);

/// "I prayed today's novena" (days 1 to 9). It counts as one completion.
/// Day 9, the novena finished, is a warm moment like a lit candle.
void recordNovenaDayPrayed(DateTime now, {required int day}) =>
    recordCompletion(now, speaking: false, warmMoment: day >= 9);

/// Called when the home screen becomes visible again.
Future<void> maybeAskOnHome(DateTime now) async {
  if (!reviewPending) return;
  reviewPending = false;
  if (Entitlement.instance.paywallSeenThisSession) return;
  await requestNativeReview(now);
}

Future<void> requestNativeReview(DateTime now) async {
  AppStorage.setReviewAskedAt(now);
  try {
    final InAppReview review = InAppReview.instance;
    if (await review.isAvailable()) {
      await review.requestReview();
    }
  } catch (_) {}
}
