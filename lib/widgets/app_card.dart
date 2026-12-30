import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import 'liturgical_look.dart';

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap});

  final Widget child;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final look = LookScope.maybeOf(context);
    if (look != null) {
      return LookCard(palette: look, onTap: onTap, child: child);
    }
    final BorderRadius radius = BorderRadius.circular(AppSpacing.radiusCard);

    final Widget body = Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: AppColors.hairline,
          width: AppSpacing.hairlineWidth,
        ),
      ),
      child: child,
    );

    return Material(
      color: AppColors.ivory,
      borderRadius: radius,
      child: onTap == null
          ? body
          : InkWell(onTap: onTap, borderRadius: radius, child: body),
    );
  }
}
