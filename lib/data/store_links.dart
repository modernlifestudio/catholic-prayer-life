import 'package:flutter/foundation.dart';

import '../core/app_strings.dart';
import 'app_analytics.dart';

/// App Store links used when sharing. A Custom Product Page can be chosen
/// per share type with its `ppid`; until one is set, the plain App Store
/// link is used. Sharing never carries a reward.
class StoreLinks {
  const StoreLinks._();

  static const String appId = '6820480958';
  static const String plainAppStoreUrl = AppStrings.appStoreLink;

  /// Share type -> Custom Product Page id. Empty until IOS Optimisation
  /// nominates an approved page for each share type.
  static const Map<String, String> shareProductPageIds = <String, String>{};

  /// Test override for [shareProductPageIds].
  @visibleForTesting
  static Map<String, String>? debugProductPageIds;

  static final RegExp _ppid = RegExp(r'^[A-Za-z0-9-]{1,64}$');

  /// The store link for [shareType] (`prayer`, `daily`, `saint`,
  /// `scripture`, `saved`), with `?ppid=` when a page is configured.
  static String shareUrl([String shareType = 'prayer']) {
    final String? ppid = (debugProductPageIds ?? shareProductPageIds)[shareType];
    if (ppid == null || !_ppid.hasMatch(ppid)) return plainAppStoreUrl;
    return '$plainAppStoreUrl?ppid=$ppid';
  }

  /// Records a share tap on the device. [shareType] is a fixed name such
  /// as `prayer`, `daily`, `saint`, `scripture`, `saved` or `invite`.
  static void recordShareTap(String shareType) {
    AppAnalytics.track(
      'share_tap',
      AnalyticsCategory.engagement,
      properties: <String, Object>{'placement': shareType},
    );
  }

  /// Replaces the plain App Store link inside [text] with the link for
  /// [shareType]. Unchanged while no Custom Product Page is configured.
  static String applyTo(String text, [String shareType = 'prayer']) {
    final String url = shareUrl(shareType);
    if (url == plainAppStoreUrl) return text;
    return text.replaceAll(plainAppStoreUrl, url);
  }
}
