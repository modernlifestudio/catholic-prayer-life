import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import 'liturgical_look.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.quiet = false,
    this.expand = false,
    this.large = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool quiet;
  final bool expand;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final look = LookScope.maybeOf(context);
    if (look != null) {
      return LookButton(
        palette: look,
        label: label,
        onPressed: onPressed,
        icon: icon,
        quiet: quiet,
        height: large ? 56 : 48,
      );
    }
    final bool enabled = onPressed != null;
    final Color foreground = quiet
        ? (enabled ? AppColors.ink : AppColors.greyWarm)
        : AppColors.paper;
    final Color fill = quiet
        ? Colors.transparent
        : (enabled ? AppColors.gilt : AppColors.hairline);

    final BorderRadius radius = BorderRadius.circular(AppSpacing.radiusCard);

    return Material(
      color: fill,
      borderRadius: radius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.gap24,
            vertical: large ? AppSpacing.gap24 : AppSpacing.gap16,
          ),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: quiet
                ? Border.all(color: AppColors.hairline, width: 1)
                : null,
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: AppSpacing.gap8),
              ],
              // Flexible so a long translated label (for example
              // "Restaurar compras" beside "Ahora no") wraps instead of
              // overflowing a half-width button.
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelStrong.copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
