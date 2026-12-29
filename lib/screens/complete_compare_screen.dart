import 'package:flutter/material.dart';

import '../widgets/subscription_purchase.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/strings_128.dart';
import '../data/prayer_repository.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/primary_button.dart';

/// One row of the Free / Complete comparison. A null value is a quiet
/// dash (not included), "" is a gilt tick (included), anything else is
/// shown as text.
class CompareRow {
  const CompareRow(this.label, this.free, this.complete);
  final String label;
  final String? free;
  final String? complete;
}

/// "What's in Prayer Life Complete": a calm Free and Complete comparison,
/// opened quietly from Settings or Home. Live App Store price, Purchase
/// and Restore Purchases. Nothing here is timed or pushed.
class CompleteCompareScreen extends StatefulWidget {
  const CompleteCompareScreen({super.key});

  static Route<void> route() => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/complete-compare'),
    builder: (_) => const CompleteCompareScreen(),
  );

  static List<CompareRow> rows(int count) => <CompareRow>[
    CompareRow(S128.t('rowToday'), '', ''),
    CompareRow(S128.t('rowChapters'), '', ''),
    CompareRow(S128.t('rowSanctuary'), '', ''),
    CompareRow(S128.t('rowPwm'), S128.t('valDays3'), S128.t('valDays30')),
    CompareRow(
      S128.t('rowIntentions'),
      S128.t('valOne'),
      S128.t('valUnlimited'),
    ),
    CompareRow(S128.t('rowAll', <Object>[count]), null, ''),
    CompareRow(S128.t('rowNovenas'), null, ''),
    CompareRow(S128.t('rowKeep'), null, ''),
    CompareRow(S128.t('rowScripture'), null, ''),
    CompareRow(S128.t('rowMusic'), null, ''),
    CompareRow(S128.t('rowCalendar'), null, ''),
    CompareRow(S128.t('rowFamily'), null, ''),
  ];

  @override
  State<CompleteCompareScreen> createState() => _CompleteCompareScreenState();
}

class _CompleteCompareScreenState extends State<CompleteCompareScreen> {
  final Entitlement _entitlement = Entitlement.instance;
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _entitlement.addListener(_changed);
    _entitlement.paywallSeenThisSession = true;
    if (_entitlement.displayPrice == null) _entitlement.loadProduct();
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
    setState(() {
      _busy = true;
      _message = null;
    });
    final PurchaseOutcome outcome = await _entitlement.buy();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (outcome) {
      case PurchaseOutcome.success:
        showAppSnackBar(context, AppStrings.restoreSuccess);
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
    setState(() {
      _busy = false;
      _message = ok ? null : AppStrings.restoreNothing;
    });
    if (ok) showAppSnackBar(context, AppStrings.restoreSuccess);
  }

  Widget _cell(String? value, {required bool complete}) {
    if (value == null) {
      return Semantics(
        label: S128.t('notIncluded'),
        child: ExcludeSemantics(
          child: Text(
            '–',
            textAlign: TextAlign.center,
            style: AppTextStyles.secondary,
          ),
        ),
      );
    }
    if (value.isEmpty) {
      return Semantics(
        label: S128.t('included'),
        child: ExcludeSemantics(
          child: Icon(
            Icons.check,
            size: 18,
            color: complete ? AppColors.gilt : AppColors.inkSoft,
          ),
        ),
      );
    }
    return Text(
      value,
      textAlign: TextAlign.center,
      style: AppTextStyles.label.copyWith(
        color: complete ? AppColors.gilt : AppColors.inkSoft,
      ),
    );
  }

  Widget _row(CompareRow r) => Container(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap12),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: AppColors.hairline,
          width: AppSpacing.hairlineWidth,
        ),
      ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(flex: 5, child: Text(r.label, style: AppTextStyles.body)),
        const SizedBox(width: AppSpacing.gap8),
        Expanded(flex: 2, child: Center(child: _cell(r.free, complete: false))),
        Expanded(
          flex: 2,
          child: Center(child: _cell(r.complete, complete: true)),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final int count = PrayerRepository.uniquePrayerCount;
    final String? price = _entitlement.displayPrice;
    final bool owned = _entitlement.ownsForGood;
    return Scaffold(
      key: const Key('complete-compare'),
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('complete-compare-list'),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            0,
            AppSpacing.pagePadding,
            AppSpacing.gap40,
          ),
          children: <Widget>[
            Text(S128.t('compareTitle'), style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.gap8),
            Text(S128.t('compareIntro'), style: AppTextStyles.secondary),
            const SizedBox(height: AppSpacing.gap16),
            Row(
              children: <Widget>[
                const Expanded(flex: 5, child: SizedBox.shrink()),
                const SizedBox(width: AppSpacing.gap8),
                Expanded(
                  flex: 2,
                  child: Text(
                    S128.t('colFree'),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelStrong.copyWith(
                      color: AppColors.greyWarm,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    S128.t('colComplete'),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelStrong.copyWith(
                      color: AppColors.gilt,
                    ),
                  ),
                ),
              ],
            ),
            Divider(color: AppColors.hairline, height: AppSpacing.gap16),
            for (final CompareRow r in CompleteCompareScreen.rows(count))
              _row(r),
            const SizedBox(height: AppSpacing.gap24),
            if (owned)
              Text(
                S128.t('compareOwned'),
                key: const Key('compare-owned'),
                style: AppTextStyles.body,
              )
            else ...<Widget>[
              Text(
                MonthlyPurchaseOption.lifetimeLine(price),
                key: const Key('compare-pay-once'),
                style: AppTextStyles.labelStrong,
              ),
              const SizedBox(height: AppSpacing.gap12),
              PrimaryButton(
                key: const Key('compare-buy'),
                expand: true,
                large: true,
                label: price == null
                    ? AppStrings.unlockAll(count)
                    : AppStrings.unlockAllOnce(count, price),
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
                prefix: 'compare',
                busy: _busy,
                onBusy: (bool busy) => setState(() => _busy = busy),
                onSuccess: () =>
                    showAppSnackBar(context, AppStrings.restoreSuccess),
                onMessage: (String? message) =>
                    setState(() => _message = message),
              ),
              const SizedBox(height: AppSpacing.gap12),
              PrimaryButton(
                key: const Key('compare-restore'),
                quiet: true,
                expand: true,
                label: AppStrings.restorePurchases,
                onPressed: _busy ? null : _restore,
              ),
              if (_busy) ...<Widget>[
                const SizedBox(height: AppSpacing.gap12),
                const Center(child: CircularProgressIndicator.adaptive()),
              ],
              if (_message != null) ...<Widget>[
                const SizedBox(height: AppSpacing.gap12),
                Text(
                  _message!,
                  key: const Key('compare-message'),
                  style: AppTextStyles.secondary,
                ),
              ],
              const SizedBox(height: AppSpacing.gap12),
              Text(AppStrings.paywallFooter, style: AppTextStyles.meta),
              const PurchaseLegalLinks(prefix: 'compare'),
            ],
          ],
        ),
      ),
    );
  }
}
