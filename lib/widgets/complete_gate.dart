import 'package:flutter/material.dart';

import '../core/entitlement.dart';
import 'paywall_sheet.dart';

/// Opens [open] for Complete owners; otherwise shows the paywall with
/// [lockedBody] and opens it only if the purchase completes.
Future<void> openIfComplete(
  BuildContext context, {
  required String lockedBody,
  required VoidCallback open,
}) async {
  if (Entitlement.instance.isComplete) {
    open();
    return;
  }
  final bool unlocked = await PaywallSheet.show(context, leadBody: lockedBody);
  if (unlocked && context.mounted) open();
}
