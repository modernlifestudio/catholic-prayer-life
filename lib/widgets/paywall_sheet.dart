import 'package:flutter/material.dart';

import 'subscription_purchase.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../data/app_analytics.dart';
import '../core/strings_128.dart';
import '../data/prayer_repository.dart';
import '../data/unlock_moments.dart';
import '../screens/complete_compare_screen.dart';
import 'app_snack_bar.dart';
import 'primary_button.dart';

/// The soft Prayer Life Complete sheet. Shown only when someone taps a locked
/// prayer or goes past a free limit, or from Settings. Never at launch.
class PaywallSheet extends StatefulWidget {
  const PaywallSheet({super.key, this.leadTitle, this.leadBody, this.reason});

  /// 1.2.3: what was just tapped, so the sheet leads with that benefit.
  final UnlockReason? reason;

  /// Optional context line, e.g. the locked-prayer title or the
  /// second-intention prompt.
  final String? leadTitle;
  final String? leadBody;

  /// Resolves to true if Complete is unlocked when the sheet closes.
  static Future<bool> show(
    BuildContext context, {
    String? leadTitle,
    String? leadBody,
    UnlockReason? reason,
  }) async {
    final Entitlement entitlement = Entitlement.instance;
    AppAnalytics.track('paywall_viewed', AnalyticsCategory.revenue);
    entitlement.paywallSeenThisSession = true;
    if (entitlement.displayPrice == null) {
      // Try again in case the product could not load at launch.
      entitlement.loadProduct();
    }
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (_) => PaywallSheet(
        leadTitle: leadTitle,
        leadBody: leadBody,
        reason: reason,
      ),
    );
    return entitlement.isComplete;
  }

  @override
  State<PaywallSheet> createState() => _PaywallSheetState();
}

class _PaywallSheetState extends State<PaywallSheet> {
  final Entitlement _entitlement = Entitlement.instance;
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _entitlement.addListener(_changed);
  }

  @override
  void dispose() {
    _entitlement.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _buy() async {
    AppAnalytics.track('purchase_started', AnalyticsCategory.revenue);
    setState(() {
      _busy = true;
      _message = null;
    });
    final PurchaseOutcome outcome = await _entitlement.buy();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (outcome) {
      case PurchaseOutcome.success:
        AppAnalytics.track('purchase_completed', AnalyticsCategory.revenue);
        _closeWith(AppStrings.restoreSuccess);
      case PurchaseOutcome.pending:
        setState(() => _message = AppStrings.purchasePending);
      case PurchaseOutcome.cancelled:
        break;
      case PurchaseOutcome.failed:
        setState(() => _message = AppStrings.purchaseFailed);
    }
  }

  Future<void> _restore() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final bool ok = await _entitlement.restore();
    if (ok) AppAnalytics.track('purchase_restored', AnalyticsCategory.revenue);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _closeWith(AppStrings.restoreSuccess);
    } else {
      setState(() => _message = AppStrings.restoreNothing);
    }
  }

  void _closeWith(String message) {
    final NavigatorState navigator = Navigator.of(context);
    final BuildContext host = navigator.context;
    navigator.pop();
    if (host.mounted) showAppSnackBar(host, message);
  }

  @override
  Widget build(BuildContext context) {
    final String? price = _entitlement.displayPrice;
    final int count = PrayerRepository.uniquePrayerCount;
    final String buyLabel = price == null
        ? AppStrings.unlockAll(count)
        : AppStrings.unlockAllOnce(count, price);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding + AppSpacing.gap8,
          AppSpacing.gap24,
          AppSpacing.pagePadding + AppSpacing.gap8,
          AppSpacing.gap16,
        ),
        child: Column(
          key: const Key('paywall'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (widget.reason != null) ...<Widget>[
              Text(
                UnlockMoments.benefit(widget.reason!),
                key: const Key('paywall-benefit'),
                style: AppTextStyles.labelStrong.copyWith(
                  color: AppColors.gilt,
                ),
              ),
              const SizedBox(height: AppSpacing.gap6),
            ],
            if (widget.leadTitle != null) ...<Widget>[
              Text(widget.leadTitle!, style: AppTextStyles.heading),
              const SizedBox(height: AppSpacing.gap6),
            ],
            if (widget.leadBody != null) ...<Widget>[
              Text(widget.leadBody!, style: AppTextStyles.secondary),
              const SizedBox(height: AppSpacing.gap16),
              Divider(color: AppColors.hairline),
              const SizedBox(height: AppSpacing.gap16),
            ],
            Text(AppStrings.completeTitle, style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.gap8),
            Text(AppStrings.paywallHeadline(count), style: AppTextStyles.body),
            const SizedBox(height: AppSpacing.gap16),
            for (final String bullet in AppStrings.paywallBullets(count))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.gap8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(Icons.check, size: 18, color: AppColors.gilt),
                    ),
                    const SizedBox(width: AppSpacing.gap8),
                    Expanded(child: Text(bullet, style: AppTextStyles.body)),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.gap8),
            Text(
              MonthlyPurchaseOption.lifetimeLine(price),
              key: const Key('paywall-pay-once'),
              style: AppTextStyles.labelStrong,
            ),
            const SizedBox(height: AppSpacing.gap12),
            PrimaryButton(
              key: const Key('paywall-buy'),
              expand: true,
              large: true,
              label: buyLabel,
              onPressed: _busy || price == null ? null : _buy,
            ),
            if (price == null && _entitlement.productUnavailable) ...<Widget>[
              const SizedBox(height: AppSpacing.gap8),
              Text(
                AppStrings.paywallUnavailable,
                style: AppTextStyles.secondary,
              ),
            ],
            const SizedBox(height: AppSpacing.gap8),
            MonthlyPurchaseOption(
              prefix: 'paywall',
              busy: _busy,
              onBusy: (bool busy) => setState(() => _busy = busy),
              onSuccess: () => _closeWith(AppStrings.restoreSuccess),
              onMessage: (String? message) =>
                  setState(() => _message = message),
            ),
            const SizedBox(height: AppSpacing.gap12),
            PrimaryButton(
              key: const Key('paywall-restore'),
              quiet: true,
              expand: true,
              label: AppStrings.restorePurchases,
              onPressed: _busy ? null : _restore,
            ),
            Center(
              child: TextButton(
                key: const Key('paywall-compare'),
                onPressed: _busy
                    ? null
                    : () {
                        final NavigatorState nav = Navigator.of(context);
                        nav.pop();
                        nav.push(CompleteCompareScreen.route());
                      },
                child: Text(
                  S128.t('compareTitle'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.label.copyWith(color: AppColors.gilt),
                ),
              ),
            ),
            Center(
              child: TextButton(
                key: const Key('paywall-dismiss'),
                onPressed: _busy ? null : () => Navigator.of(context).pop(),
                child: Text(
                  AppStrings.paywallDismiss,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.greyWarm,
                  ),
                ),
              ),
            ),
            if (_busy) ...<Widget>[
              const SizedBox(height: AppSpacing.gap12),
              const Center(child: CircularProgressIndicator.adaptive()),
            ],
            if (_message != null) ...<Widget>[
              const SizedBox(height: AppSpacing.gap12),
              Text(_message!, style: AppTextStyles.secondary),
            ],
            const SizedBox(height: AppSpacing.gap12),
            Text(AppStrings.paywallFooter, style: AppTextStyles.meta),
            const PurchaseLegalLinks(prefix: 'paywall'),
          ],
        ),
      ),
    );
  }
}
