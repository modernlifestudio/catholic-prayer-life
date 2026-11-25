import 'package:in_app_review/in_app_review.dart';

import '../core/entitlement.dart';
import 'app_storage.dart';

/// A native review prompt is only appropriate after real use.
/// It is never decided at launch, and not while speech is playing.
bool reviewShouldAsk({
  required int completedPrayers,
  required int distinctDays,
  required bool speaking,
  required DateTime? lastAsked,
  required DateTime now,
}) {
  if (speaking) return false;
  if (completedPrayers < 3 || distinctDays < 2) return false;
  if (lastAsked != null && now.difference(lastAsked).inDays < 120) return false;
  return true;
}

/// Records one finished prayer and returns whether to show the native prompt.
bool recordPrayerFinished(DateTime now, {required bool speaking}) {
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
  );
}

/// Set when a completed prayer (or a lit candle) qualifies for the native
/// prompt. The prompt itself only fires on the return to the home screen,
/// never mid-prayer ([maybeAskOnHome]).
bool reviewPending = false;

/// Pray mode "Amen" or the end of a prayer's detail view.
void recordCompletion(DateTime now, {required bool speaking}) {
  if (recordPrayerFinished(now, speaking: speaking)) reviewPending = true;
}

/// Lighting a candle for an intention also counts as using the app.
void recordCandleLit(DateTime now) => recordCompletion(now, speaking: false);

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
