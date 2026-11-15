import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';

/// Asks for a name or cause. Resolves to the trimmed text, or null.
class AddIntentionDialog extends StatefulWidget {
  const AddIntentionDialog({super.key});

  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (_) => const AddIntentionDialog(),
    );
  }

  @override
  State<AddIntentionDialog> createState() => _AddIntentionDialogState();
}

class _AddIntentionDialogState extends State<AddIntentionDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String text = _controller.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      title: Text(AppStrings.addIntentionTitle, style: AppTextStyles.heading),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        style: AppTextStyles.body,
        cursorColor: AppColors.gilt,
        decoration: InputDecoration(
          hintText: AppStrings.addIntentionHint,
          hintStyle: AppTextStyles.body.copyWith(color: AppColors.greyWarm),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.hairline),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.gilt),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            AppStrings.addIntentionCancel,
            style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
          ),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(
            AppStrings.addIntentionConfirm,
            style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
          ),
        ),
      ],
    );
  }
}
