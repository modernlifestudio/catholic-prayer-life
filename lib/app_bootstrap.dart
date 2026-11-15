import 'data/app_storage.dart';
import 'data/book_corpus.dart';
import 'data/notification_service.dart';
import 'data/prayer_repository.dart';

/// The same startup sequence [main] uses. Tests call this so they exercise
/// the manuscript install, not only the hand-authored fallback.
class AppBootstrap {
  const AppBootstrap._();

  static Future<void> prepare() async {
    await AppStorage.init();
    await NotificationService.instance.init();
    await installManuscript();
  }

  static Future<void> installManuscript() async {
    try {
      final book = await BookCorpus.load();
      if (book.isNotEmpty) PrayerRepository.install(book);
    } catch (_) {
      // Keep the original hand-authored library if the asset cannot be read.
    }
  }
}
