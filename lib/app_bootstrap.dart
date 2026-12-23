import 'dart:async';

import 'core/entitlement.dart';
import 'data/app_storage.dart';
import 'data/book_corpus.dart';
import 'data/church_calendar.dart';
import 'data/cloud_sync.dart';
import 'data/notification_service.dart';
import 'data/prayer_l10n.dart';
import 'data/content_l10n.dart';
import 'data/daily_use_l10n.dart';
import 'data/devotions.dart';
import 'data/human_voice.dart';
import 'data/intentions_feed.dart';
import 'data/learn_pages.dart';
import 'data/prayer_repository.dart';
import 'v12/extras.dart';

/// The same startup sequence [main] uses. Tests call this so they exercise
/// the manuscript install, not only the hand-authored fallback.
class AppBootstrap {
  const AppBootstrap._();

  /// Never throws: each step is guarded and time-limited so the app always
  /// reaches runApp, falling back to defaults if a step fails.
  static Future<void> prepare() async {
    await _guard(AppStorage.init);
    // 1.2.1: merge with the user's own iCloud before anything is shown, so
    // a reinstalled app opens with its saved prayers and intentions.
    await _guard(CloudSync.instance.start, timeout: const Duration(seconds: 3));
    // The Pope's intentions feed cached on the device (no network here).
    IntentionsFeed.loadCached();
    await _guard(NotificationService.instance.init);
    await _guard(installManuscript, timeout: const Duration(seconds: 20));
    await _guard(Entitlement.instance.init);
  }

  static Future<void> _guard(
    Future<void> Function() step, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    try {
      await step().timeout(timeout);
    } catch (_) {
      // Start with defaults rather than fail to launch.
    }
  }

  static Future<void> installManuscript() async {
    try {
      await PrayerL10n.load();
      await ChurchCalendar.load();
      await ContentL10n.load();
      await DailyUseL10n.load();
      await Devotions.load();
      await LearnPages.load();
      await Scripture.load();
      await HumanVoice.load();
      final book = await BookCorpus.load();
      if (book.isNotEmpty) PrayerRepository.install(book);
    } catch (_) {
      // Keep the original hand-authored library if the asset cannot be read.
    }
  }
}
