import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/subscription_strings.dart';
import '../data/app_analytics.dart';
import 'primary_button.dart';

/// The monthly alternative to the lifetime unlock, with its renewal terms.
class MonthlyPurchaseOption extends StatefulWidget {
  const MonthlyPurchaseOption({
    super.key,
    required this.prefix,
    required this.busy,
    required this.onBusy,
    required this.onSuccess,
    required this.onMessage,
  });

  final String prefix;
  final bool busy;
  final ValueChanged<bool> onBusy;
  final VoidCallback onSuccess;
  final ValueChanged<String?> onMessage;

  static String lifetimeLine(String? price) => price == null
      ? SubscriptionStrings.t('lifetimeNoPrice')
      : SubscriptionStrings.t('lifetime', price);

  @override
  State<MonthlyPurchaseOption> createState() => _MonthlyPurchaseOptionState();
}

class _MonthlyPurchaseOptionState extends State<MonthlyPurchaseOption> {
  final Entitlement _e = Entitlement.instance;

  @override
  void initState() {
    super.initState();
    _e.addListener(_changed);
    _e.loadSubscriptionProduct();
  }

  @override
  void dispose() {
    _e.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _buy() async {
    AppAnalytics.track('purchase_started', AnalyticsCategory.revenue);
    widget.onBusy(true);
    widget.onMessage(null);
    final PurchaseOutcome outcome = await _e.buySubscription();
    if (!mounted) return;
    widget.onBusy(false);
    switch (outcome) {
      case PurchaseOutcome.success:
        AppAnalytics.track('purchase_completed', AnalyticsCategory.revenue);
        widget.onSuccess();
      case PurchaseOutcome.pending:
        widget.onMessage(AppStrings.purchasePending);
      case PurchaseOutcome.cancelled:
        break;
      case PurchaseOutcome.failed:
        widget.onMessage(AppStrings.purchaseFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String p = widget.prefix;
    if (_e.ownsForGood) return const SizedBox.shrink();
    if (_e.hasActiveSubscription) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.gap12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              SubscriptionStrings.t('active'),
              key: Key('$p-subscription-active'),
              style: AppTextStyles.labelStrong,
            ),
            const SizedBox(height: AppSpacing.gap6),
            Text(SubscriptionStrings.t('cancel'), style: AppTextStyles.meta),
          ],
        ),
      );
    }
    final String? raw = _e.subscriptionPrice;
    final String? price = raw == null || raw.trim().isEmpty ? null : raw;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.gap12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PrimaryButton(
            key: Key('$p-monthly'),
            quiet: true,
            expand: true,
            label: price == null
                ? SubscriptionStrings.t('monthlyNoPrice')
                : SubscriptionStrings.t('monthly', price),
            onPressed: widget.busy || price == null ? null : _buy,
          ),
          if (price == null && _e.subscriptionUnavailable) ...<Widget>[
            const SizedBox(height: AppSpacing.gap8),
            Text(
              SubscriptionStrings.t('unavailable'),
              key: Key('$p-monthly-unavailable'),
              style: AppTextStyles.secondary,
            ),
          ],
          const SizedBox(height: AppSpacing.gap8),
          Text(
            price == null
                ? SubscriptionStrings.t('termsNoPrice')
                : SubscriptionStrings.t('terms', price),
            key: Key('$p-renewal-terms'),
            style: AppTextStyles.meta,
          ),
        ],
      ),
    );
  }
}

/// Functional links required wherever an auto-renewing subscription is sold.
class PurchaseLegalLinks extends StatefulWidget {
  const PurchaseLegalLinks({super.key, required this.prefix});

  final String prefix;

  static const String termsUrl =
      'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';
  static const String privacyUrl = 'https://modernlife.studio/privacy-policy/';
  static const String manageUrl =
      'https://apps.apple.com/account/subscriptions';

  @override
  State<PurchaseLegalLinks> createState() => _PurchaseLegalLinksState();
}

class _PurchaseLegalLinksState extends State<PurchaseLegalLinks> {
  bool _failed = false;

  Future<void> _open(String url) async {
    bool ok = false;
    try {
      ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (mounted) setState(() => _failed = !ok);
  }

  Widget _link(String id, String url) => TextButton(
    key: Key('${widget.prefix}-$id'),
    onPressed: () => _open(url),
    child: Text(
      SubscriptionStrings.t(id),
      style: AppTextStyles.label.copyWith(
        color: AppColors.inkSoft,
        decoration: TextDecoration.underline,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Wrap(
        spacing: AppSpacing.gap8,
        children: <Widget>[
          _link('eula', PurchaseLegalLinks.termsUrl),
          _link('privacy', PurchaseLegalLinks.privacyUrl),
          if (Entitlement.instance.hasActiveSubscription)
            _link('manage', PurchaseLegalLinks.manageUrl),
        ],
      ),
      if (_failed)
        Text(SubscriptionStrings.t('linkFailed'), style: AppTextStyles.meta),
    ],
  );
}
