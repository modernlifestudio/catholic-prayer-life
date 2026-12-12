import 'package:flutter/material.dart';
import '../data/unlock_moments.dart';

import '../data/review_prompt.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/intentions_controller.dart';
import '../data/free_tier.dart';
import 'paywall_sheet.dart';
import '../models/intention.dart';
import 'add_intention_dialog.dart';

/// "Light a candle for…": pick someone on the list, or add someone new.
/// Lights the candle and resolves to the name it was lit for, or null.
class LightCandleSheet extends StatelessWidget {
  const LightCandleSheet({super.key, required this.store});

  final IntentionsController store;

  static Future<String?> show(BuildContext context) {
    final IntentionsController store = IntentionsScope.of(context);
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.paper,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (_) => LightCandleSheet(store: store),
    );
  }

  Future<void> _addNew(BuildContext context) async {
    if (!FreeTier.canAddIntention(
      current: store.items.length,
      complete: Entitlement.instance.isComplete,
    )) {
      await PaywallSheet.show(
        context,
        leadBody: AppStrings.secondIntentionPrompt,
        reason: UnlockReason.intentions,
      );
      if (!context.mounted || !Entitlement.instance.isComplete) return;
    }
    final String? typed = await AddIntentionDialog.show(context);
    if (typed == null) return;
    final String? name = store.add(typed);
    if (name == null) return;
    store.light(name);
    recordCandleLit(DateTime.now());
    if (context.mounted) Navigator.of(context).pop(name);
  }

  void _light(BuildContext context, Intention intention) {
    store.light(intention.name);
    recordCandleLit(DateTime.now());
    Navigator.of(context).pop(intention.name);
  }

  @override
  Widget build(BuildContext context) {
    final List<Intention> items = store.items;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                AppSpacing.pagePadding,
                AppSpacing.pagePadding,
                AppSpacing.gap8,
              ),
              child: Text(
                AppStrings.lightSheetTitle,
                style: AppTextStyles.heading,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: <Widget>[
                  for (final Intention i in items)
                    _row(i.name, () => _light(context, i)),
                  _row(
                    AppStrings.lightSheetNew,
                    () => _addNew(context),
                    accent: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, VoidCallback onTap, {bool accent = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: AppSpacing.sheetRowHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              accent ? '+  $label' : label,
              style: accent
                  ? AppTextStyles.sheetLabel.copyWith(color: AppColors.gilt)
                  : AppTextStyles.sheetLabel,
            ),
          ),
        ),
      ),
    );
  }
}
