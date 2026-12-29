import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_strings.dart';
import '../models/prayer.dart';
import '../v12/strings.dart';
import '../widgets/share_card.dart';
import 'liturgical_calendar.dart';
import 'rights_flags.dart';
import 'store_links.dart';

/// The one Share flow for a prayer: a branded image card (drawn on the
/// device) together with the same text as before, which ends with the App
/// Store link. If the card can't be drawn, or the prayer's printed wording
/// is rights-flagged, the text goes alone.
class PrayerShare {
  const PrayerShare._();

  static String cardTitle(String title) =>
      title.replaceFirst(RegExp(r'^\s*\d+\.\s+'), '').trim();

  static String shareText(Prayer shown) => StoreLinks.applyTo(
        AppStrings.shareText(shown.title, shown.attribution, shown.spokenText),
      );

  static bool canDrawCard(Prayer shown) =>
      !isRightsFlagged(shown.bookId) && shown.spokenText.trim().isNotEmpty;

  static Future<ShareCard> card(Prayer shown, {DateTime? now}) async => ShareCard(
        label: V12.t('shareCardLabel'),
        title: cardTitle(shown.title),
        body: shown.spokenText,
        moreLine: V12.t('shareCardMore'),
        style: ShareCardStyle.forSeason(LiturgicalCalendar.seasonFor(now ?? DateTime.now())),
        mark: await ShareCard.loadMark(),
      );

  static Future<Uint8List?> cardPng(Prayer shown, {DateTime? now}) async {
    if (!canDrawCard(shown)) return null;
    try {
      return await (await card(shown, now: now)).toPng();
    } catch (_) {
      return null;
    }
  }

  /// Replaced in tests to capture what would be shared.
  @visibleForTesting
  static Future<void> Function(ShareParams params)? debugSink;

  static Future<void> share(Prayer shown, {Rect? origin, DateTime? now}) async {
    StoreLinks.recordShareTap('prayer');
    final String text = shareText(shown);
    final Uint8List? png = await cardPng(shown, now: now);
    final ShareParams params = png == null
        ? ShareParams(text: text, sharePositionOrigin: origin)
        : ShareParams(
            text: text,
            files: <XFile>[XFile.fromData(png, mimeType: 'image/png', name: 'catholic-prayer-life.png')],
            fileNameOverrides: const <String>['catholic-prayer-life.png'],
            sharePositionOrigin: origin,
          );
    final Future<void> Function(ShareParams)? sink = debugSink;
    if (sink != null) return sink(params);
    try {
      await SharePlus.instance.share(params);
    } catch (_) {
      if (png == null) rethrow;
      // Some targets refuse files: fall back to the text alone.
      await SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: origin));
    }
  }
}
