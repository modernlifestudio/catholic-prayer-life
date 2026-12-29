import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/entitlement.dart';
import 'paywall_sheet.dart';

/// Host for `catholicprayerlife://paywall`. It shows the existing unlock
/// sheet once, then returns to the screen underneath. Someone who already
/// has Complete simply lands back where they were.
class PaywallLinkScreen extends StatefulWidget {
  const PaywallLinkScreen({super.key});

  static Route<void> route() => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/paywall'),
    builder: (_) => const PaywallLinkScreen(),
  );

  @override
  State<PaywallLinkScreen> createState() => _PaywallLinkScreenState();
}

class _PaywallLinkScreenState extends State<PaywallLinkScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (!Entitlement.instance.isComplete) {
        await PaywallSheet.show(context);
      }
      if (!mounted) return;
      final NavigatorState nav = Navigator.of(context);
      if (nav.canPop()) nav.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('paywall-link'),
      backgroundColor: AppColors.paper,
      body: const SizedBox.shrink(),
    );
  }
}
