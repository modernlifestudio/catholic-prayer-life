import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/strings_trial.dart';
import '../core/trial.dart';
import '../data/devotions.dart';
import '../data/notification_service.dart';
import '../data/prayer_repository.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/primary_button.dart';
import '../widgets/soft_prompt_dialog.dart';
import 'privacy_screen.dart';

/// How the first-open trial screen ended.
enum TrialWelcomeResult { started, restored, free }

/// 1.2.5: shown once, on the very first open. "Try everything free for 7
/// days": a £0 non-consumable in-app purchase (App Review Guideline 3.1.1)
/// that opens everything for 7 days from the purchase date. Nothing is
/// charged. "Continue with Free" keeps the free version and never touches
/// the App Store.
///
/// Before the trial starts the screen says how long it lasts, what locks
/// again when it ends, and the one-time price of unlocking everything.
class TrialWelcomeScreen extends StatefulWidget {
  const TrialWelcomeScreen({super.key, this.openTerms});

  /// Test hook for the Terms link.
  final VoidCallback? openTerms;

  static const String termsUrl =
      'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';

  /// Whether to show the screen now: never seen before (kept in the
  /// Keychain, so a reinstall does not bring it back), no trial yet, not an
  /// owner, and the store has the trial product.
  static Future<bool> shouldOffer() async {
    final Trial trial = Trial.instance;
    final Entitlement entitlement = Entitlement.instance;
    if (trial.offerSeen ||
        trial.start != null ||
        entitlement.ownsForGood ||
        entitlement.hasActiveSubscription) {
      return false;
    }
    final bool available = await trial.loadProduct().timeout(
      const Duration(seconds: 6),
      onTimeout: () => false,
    );
    if (entitlement.displayPrice == null) {
      // The unlock price is quoted on the screen: try for it too.
      await entitlement.loadProduct().timeout(
        const Duration(seconds: 4),
        onTimeout: () {},
      );
    }
    return TrialRules.offerDue(
      offerSeen: trial.offerSeen,
      start: trial.start,
      ownsForGood: entitlement.ownsForGood || entitlement.hasActiveSubscription,
      productAvailable: available,
    );
  }

  static Future<TrialWelcomeResult> show(BuildContext context) async {
    final TrialWelcomeResult? r =
        await Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute<TrialWelcomeResult>(
            fullscreenDialog: true,
            settings: const RouteSettings(name: '/trial'),
            builder: (_) => const TrialWelcomeScreen(),
          ),
        );
    return r ?? TrialWelcomeResult.free;
  }

  @override
  State<TrialWelcomeScreen> createState() => _TrialWelcomeScreenState();
}

class _TrialWelcomeScreenState extends State<TrialWelcomeScreen> {
  final Entitlement _entitlement = Entitlement.instance;
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    // Shown once: counted as seen the moment it is on screen.
    Trial.instance.markOfferSeen();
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

  /// The real content counts behind each benefit; nothing is made up.
  List<({IconData icon, String text})> _benefits() {
    final int prayers = PrayerRepository.uniquePrayerCount;
    final int novenas = Devotions.all
        .where((Devotion d) => d.kind == DevotionKind.novena)
        .length;
    final int saints = Devotions.all
        .where((Devotion d) => d.kind == DevotionKind.saint)
        .length;
    return <({IconData icon, String text})>[
      (
        icon: Icons.menu_book_outlined,
        text: STrial.t('b_prayers', <Object>[prayers]),
      ),
      (
        icon: Icons.event_repeat_outlined,
        text: novenas > 0
            ? STrial.t('b_novenas', <Object>[novenas])
            : STrial.t('b_novenasPlain'),
      ),
      (
        icon: Icons.volunteer_activism_outlined,
        text: saints > 0
            ? STrial.t('b_saints', <Object>[saints])
            : STrial.t('b_saintsPlain'),
      ),
      (icon: Icons.self_improvement_outlined, text: STrial.t('b_pwm')),
      (
        icon: Icons.local_fire_department_outlined,
        text: STrial.t('b_intentions'),
      ),
      (icon: Icons.edit_note_outlined, text: STrial.t('b_keep')),
    ];
  }

  Future<void> _start() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    final PurchaseOutcome outcome = await Trial.instance.startTrial();
    if (!mounted) return;
    switch (outcome) {
      case PurchaseOutcome.success:
        setState(() => _busy = false);
        await _offerReminder();
        if (mounted) Navigator.of(context).pop(TrialWelcomeResult.started);
      case PurchaseOutcome.pending:
        setState(() {
          _busy = false;
          _message = AppStrings.purchasePending;
        });
      case PurchaseOutcome.cancelled:
        setState(() => _busy = false);
      case PurchaseOutcome.failed:
        setState(() {
          _busy = false;
          _message = AppStrings.purchaseFailed;
        });
    }
  }

  /// One quiet question after the trial starts: a note on day 5. The day-5
  /// notification itself is scheduled by the reminder planner.
  Future<void> _offerReminder() async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        key: const Key('trial-remind-dialog'),
        backgroundColor: AppColors.paper,
        title: Text(STrial.t('remindTitle'), style: AppTextStyles.heading),
        content: Text(STrial.t('remindBody'), style: AppTextStyles.body),
        actions: <Widget>[
          TextButton(
            key: const Key('trial-remind-no'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(STrial.t('remindNo')),
          ),
          TextButton(
            key: const Key('trial-remind-yes'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(STrial.t('remindYes')),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      await SoftPromptDialog.ensurePermission(context, explained: true);
    }
    await NotificationService.instance.reschedule();
  }

  Future<void> _restore() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    final bool ok = await _entitlement.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      showAppSnackBar(context, AppStrings.restoreSuccess);
      Navigator.of(context).pop(TrialWelcomeResult.restored);
    } else {
      setState(() => _message = AppStrings.restoreNothing);
    }
  }

  void _free() => Navigator.of(context).pop(TrialWelcomeResult.free);

  void _openTerms() {
    final VoidCallback? hook = widget.openTerms;
    if (hook != null) {
      hook();
      return;
    }
    launchUrl(
      Uri.parse(TrialWelcomeScreen.termsUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  void _openPrivacy() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => PrivacyScreen()));
  }

  Widget _benefit(({IconData icon, String text}) b) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.ivory,
            border: Border.all(color: AppColors.hairline),
          ),
          child: Icon(b.icon, size: 16, color: AppColors.gilt),
        ),
        const SizedBox(width: AppSpacing.gap8),
        Expanded(
          child: Text(
            b.text,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              height: 1.2,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _link(String label, Key key, VoidCallback onTap) => TextButton(
    key: key,
    onPressed: _busy ? null : onTap,
    style: TextButton.styleFrom(
      minimumSize: const Size(44, 40),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gap12),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Text(
      label,
      style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final String? price = _entitlement.displayPrice;
    final List<({IconData icon, String text})> benefits = _benefits();
    final bool compact = MediaQuery.sizeOf(context).height < 720;
    final TextStyle small = AppTextStyles.meta.copyWith(
      fontSize: 11.5,
      height: 1.3,
      color: AppColors.inkSoft,
    );
    return Scaffold(
      key: const Key('trial-welcome'),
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
                      SizedBox(
                        height: compact ? AppSpacing.gap8 : AppSpacing.gap16,
                      ),
                      if (!compact)
                        Icon(
                          Icons.local_fire_department,
                          size: 30,
                          color: AppColors.gilt,
                        ),
                      Text(
                        STrial.t('welcome').toUpperCase(),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.gilt,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gap4),
                      Text(
                        STrial.t('title'),
                        key: const Key('trial-title'),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.title.copyWith(fontSize: 22),
                      ),
                      SizedBox(
                        height: compact ? AppSpacing.gap8 : AppSpacing.gap12,
                      ),
                      Column(
                        key: const Key('trial-benefits'),
                        children: <Widget>[
                          for (int i = 0; i < benefits.length; i += 2)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(child: _benefit(benefits[i])),
                                const SizedBox(width: AppSpacing.gap8),
                                Expanded(
                                  child: i + 1 < benefits.length
                                      ? _benefit(benefits[i + 1])
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                        ],
                      ),
                      SizedBox(
                        height: compact ? AppSpacing.gap8 : AppSpacing.gap12,
                      ),
                      Container(
                        key: const Key('trial-plan'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gap12,
                          vertical: AppSpacing.gap8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.ivory,
                          border: Border.all(color: AppColors.gilt, width: 2),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusCard,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              STrial.t('planTitle'),
                              style: AppTextStyles.heading,
                            ),
                            Text(
                              STrial.t('planLine'),
                              style: AppTextStyles.labelStrong.copyWith(
                                color: AppColors.gilt,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              price == null
                                  ? STrial.t('planAfterNoPrice')
                                  : STrial.t('planAfter', <Object>[price]),
                              style: AppTextStyles.secondary.copyWith(
                                fontSize: 12,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: compact ? AppSpacing.gap8 : AppSpacing.gap12,
                      ),
                      PrimaryButton(
                        key: const Key('trial-start'),
                        expand: true,
                        label: _busy ? STrial.t('ctaBusy') : STrial.t('cta'),
                        onPressed: _busy ? null : _start,
                      ),
                      if (_message != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.gap6),
                        Text(
                          _message!,
                          key: const Key('trial-message'),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.secondary,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.gap8),
                      Text(
                        STrial.t('smallLocks'),
                        key: const Key('trial-small-locks'),
                        textAlign: TextAlign.center,
                        style: small,
                      ),
                      const SizedBox(height: AppSpacing.gap4),
                      Text(
                        price == null
                            ? STrial.t('smallFreeNoPrice')
                            : STrial.t('smallFree', <Object>[price]),
                        key: const Key('trial-small-free'),
                        textAlign: TextAlign.center,
                        style: small,
                      ),
                      const SizedBox(height: AppSpacing.gap8),
                      PrimaryButton(
                        key: const Key('trial-free'),
                        quiet: true,
                        expand: true,
                        label: STrial.t('free'),
                        onPressed: _busy ? null : _free,
                      ),
                      const SizedBox(height: AppSpacing.gap2),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: <Widget>[
                          _link(
                            AppStrings.restorePurchases,
                            const Key('trial-restore'),
                            _restore,
                          ),
                          _link(
                            STrial.t('terms'),
                            const Key('trial-terms'),
                            _openTerms,
                          ),
                          _link(
                            STrial.t('privacy'),
                            const Key('trial-privacy'),
                            _openPrivacy,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gap4),
                    ],
                  ),
                ),
              ),
        ),
      ),
    );
  }
}
