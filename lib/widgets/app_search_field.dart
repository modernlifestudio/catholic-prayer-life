import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

class AppSearchField extends StatelessWidget {
  const AppSearchField(this.hint, {super.key, this.onTap})
    : controller = null,
      onChanged = null,
      onClear = null;

  const AppSearchField.editable(
    this.hint, {
    super.key,
    required TextEditingController this.controller,
    this.onChanged,
    this.onClear,
  }) : onTap = null;

  final String hint;
  final VoidCallback? onTap;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final TextEditingController? c = controller;
    if (c == null) return _box(child: _hintText(), hasQuery: false);

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: c,
      builder: (BuildContext context, TextEditingValue value, _) {
        final bool hasQuery = value.text.isNotEmpty;
        return _box(
          hasQuery: hasQuery,
          child: TextField(
            controller: c,
            onChanged: onChanged,
            style: AppTextStyles.queryText,
            cursorColor: AppColors.gilt,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: AppTextStyles.searchPlaceholder,
            ),
          ),
          trailing: hasQuery ? _clearButton() : null,
        );
      },
    );
  }

  Widget _box({
    required Widget child,
    required bool hasQuery,
    Widget? trailing,
  }) {
    final BorderRadius radius = BorderRadius.circular(AppSpacing.radiusCard);

    return Material(
      color: AppColors.ivory,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          height: AppSpacing.searchFieldHeight,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      color: hasQuery
                          ? AppColors.hairlineDeep
                          : AppColors.hairline,
                      width: AppSpacing.hairlineWidth,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.cardPadding,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.search,
                      size: AppSpacing.searchIconSize,
                      color: AppColors.greyWarm,
                    ),
                    const SizedBox(width: AppSpacing.gap8),
                    Expanded(child: Center(child: child)),
                    ?trailing,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hintText() => Text(
    hint,
    style: AppTextStyles.searchPlaceholder,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );

  Widget _clearButton() {
    return Semantics(
      button: true,
      label: AppStrings.clearTooltip,
      child: GestureDetector(
        onTap: onClear,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: AppSpacing.hitTarget,
          height: AppSpacing.hitTarget,
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: AppSpacing.clearButtonSize,
              height: AppSpacing.clearButtonSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.hairline,
                shape: BoxShape.circle,
              ),
              child: Text(
                AppStrings.clearGlyph,
                style: AppTextStyles.clearGlyph,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
