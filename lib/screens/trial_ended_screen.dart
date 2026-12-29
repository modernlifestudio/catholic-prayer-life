import 'package:flutter/material.dart';

import '../widgets/subscription_purchase.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/strings_trial.dart';
import '../core/trial.dart';
import '../data/devotions.dart';
import '../data/prayer_repository.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/primary_button.dart';

/// 1.2.5: the unlock screen shown once when the 7-day free trial ends.
/// One clear "Unlock everything" button at the App Store's own price, a
/// restore link, and "Continue with Free": after that the app falls back to
/// the free version and never asks again from here.
class TrialEndedScreen extends StatefulWidget {
  const TrialEndedScreen({super.key});

  /// Whether the screen is due now.
  static bool get due => TrialRules.endedPromptDue(
    phase: Trial.instance.phase,
    promptShown: Trial.instance.endedPromptShown,
    ownsForGood:
        Entitlement.instance.ownsForGood ||
        Entitlement.instance.hasActiveSubscription,
  );

  /// Shows it once if due. Counted as shown the moment it is on screen.
  static Future<void> maybeShow(BuildContext context) async {
    if (!due) return;
    await Trial.instance.markEndedPromptShown();
    Entitlement.instance.paywallSeenThisSession = true;
    if (Entitlement.instance.displayPrice == null) {
      Entitlement.instance.loadProduct();
    }
    if (!context.mounted) return;
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        settings: const RouteSettings(name: '/trial-ended'),
        builder: (_) => const TrialEndedScreen(),
      ),
    );
  }

  @override
  State<TrialEndedScreen> createState() => _TrialEndedScreenState();
}

class _TrialEndedScreenState extends State<TrialEndedScreen> {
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

  void _close(String? snack) {
    final NavigatorState navigator = Navigator.of(context);
    final BuildContext host = navigator.context;
    navigator.pop();
    if (snack != null && host.mounted) showAppSnackBar(host, snack);
  }

  Future<void> _buy() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final PurchaseOutcome outcome = await _entitlement.buy();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (outcome) {
      case PurchaseOutcome.success:
        _close(AppStrings.restoreSuccess);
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
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _close(AppStrings.restoreSuccess);
    } else {
      setState(() => _message = AppStrings.restoreNothing);
    }
  }

  Widget _row(String text) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.gap8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(Icons.check, size: 18, color: AppColors.gilt),
        ),
        const SizedBox(width: AppSpacing.gap8),
        Expanded(child: Text(text, style: AppTextStyles.body)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final String? price = _entitlement.displayPrice;
    final int prayers = PrayerRepository.uniquePrayerCount;
    final int novenas = Devotions.all
        .where((Devotion d) => d.kind == DevotionKind.novena)
        .length;
    return Scaffold(
      key: const Key('trial-ended'),
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) =>
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding + AppSpacing.gap8,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const SizedBox(height: AppSpacing.gap16),
                      Icon(
                        Icons.local_fire_department_outlined,
                        size: 32,
                        color: AppColors.gilt,
                      ),
                      const SizedBox(height: AppSpacing.gap12),
                      Text(
                        STrial.t('endTitle'),
                        key: const Key('trial-ended-title'),
                        style: AppTextStyles.title.copyWith(fontSize: 22),
                      ),
                      const SizedBox(height: AppSpacing.gap8),
                      Text(STrial.t('endBody'), style: AppTextStyles.body),
                      const SizedBox(height: AppSpacing.gap16),
                      _row(STrial.t('b_prayers', <Object>[prayers])),
                      _row(
                        novenas > 0
                            ? STrial.t('b_novenas', <Object>[novenas])
                            : STrial.t('b_novenasPlain'),
                      ),
                      _row(STrial.t('b_pwm')),
                      _row(STrial.t('b_intentions')),
                      _row(STrial.t('b_keep')),
                      const SizedBox(height: AppSpacing.gap16),
                      PrimaryButton(
                        key: const Key('trial-ended-buy'),
                        expand: true,
                        large: true,
                        label: price == null
                            ? STrial.t('endBuyNoPrice')
                            : STrial.t('endBuy', <Object>[price]),
                        onPressed: _busy || price == null ? null : _buy,
                      ),
                      if (price == null &&
                          _entitlement.productUnavailable) ...<Widget>[
                        const SizedBox(height: AppSpacing.gap8),
                        Text(
                          AppStrings.paywallUnavailable,
                          style: AppTextStyles.secondary,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.gap8),
                      MonthlyPurchaseOption(
                        prefix: 'trial-ended',
                        busy: _busy,
                        onBusy: (bool busy) => setState(() => _busy = busy),
                        onSuccess: () => _close(AppStrings.restoreSuccess),
                        onMessage: (String? message) =>
                            setState(() => _message = message),
                      ),
                      const SizedBox(height: AppSpacing.gap12),
                      PrimaryButton(
                        key: const Key('trial-ended-restore'),
                        quiet: true,
                        expand: true,
                        label: AppStrings.restorePurchases,
                        onPressed: _busy ? null : _restore,
                      ),
                      Center(
                        child: TextButton(
                          key: const Key('trial-ended-free'),
                          onPressed: _busy ? null : () => _close(null),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          child: Text(
                            STrial.t('endFree'),
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.greyWarm,
                            ),
                          ),
                        ),
                      ),
                      if (_busy) ...<Widget>[
                        const SizedBox(height: AppSpacing.gap8),
                        const Center(
                          child: CircularProgressIndicator.adaptive(),
                        ),
                      ],
                      if (_message != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.gap8),
                        Text(
                          _message!,
                          key: const Key('trial-ended-message'),
                          style: AppTextStyles.secondary,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.gap8),
                      Text(
                        price == null
                            ? AppStrings.paywallFooter
                            : STrial.t('endSmall', <Object>[price]),
                        key: const Key('trial-ended-small'),
                        style: AppTextStyles.meta,
                      ),
                      const PurchaseLegalLinks(prefix: 'trial-ended'),
                      const SizedBox(height: AppSpacing.gap16),
                    ],
                  ),
                ),
              ),
        ),
      ),
    );
  }
}
