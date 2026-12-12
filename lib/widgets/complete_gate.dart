import 'package:flutter/material.dart';

import '../core/entitlement.dart';
import '../core/strings_128.dart';
import '../data/unlock_moments.dart';
import 'paywall_sheet.dart';

/// Opens [open] for Complete owners; otherwise shows the paywall with
/// [lockedBody] and opens it only if the purchase completes.
Future<void> openIfComplete(
  BuildContext context, {
  required String lockedBody,
  required VoidCallback open,
  UnlockReason reason = UnlockReason.feature,
}) async {
  if (Entitlement.instance.isComplete) {
    open();
    return;
  }
  final bool unlocked = await PaywallSheet.show(
    context,
    leadBody: lockedBody,
    reason: reason,
  );
  if (unlocked && context.mounted) open();
}

/// 1.2.3: the gentle "third saved" moment. Shown once per kind, never to
/// Complete owners; closing it starts a quiet pause for other moments.
Future<void> maybeOfferSavedMoment(
  BuildContext context,
  UnlockReason kind,
  int savedCount, {
  DateTime? now,
}) async {
  final DateTime at = now ?? DateTime.now();
  if (!UnlockMoments.takeMilestone(kind, savedCount, at)) return;
  if (!context.mounted) return;
  final String k = kind.name;
  final bool unlocked = await PaywallSheet.show(
    context,
    leadTitle: S128.t('milestone_$k'),
    leadBody: S128.t('milestone_$k' 'Body'),
    reason: kind,
  );
  if (!unlocked) UnlockMoments.recordDismissed(at);
}
