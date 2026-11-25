import 'package:flutter/material.dart';

import '../core/app_text_styles.dart';
import '../core/s12.dart';

/// A small dialog with one multi-line field. Returns the text on Save and
/// null on Cancel. Owns its controller so it is disposed with the dialog.
Future<String?> showTextEntryDialog(
  BuildContext context, {
  required String title,
  String initial = '',
  String? hint,
  Key? fieldKey,
  Key? saveKey,
  List<String>? choices,
  ValueChanged<String>? onChoice,
  String? initialChoice,
  Key Function(String choice)? choiceKey,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TextEntryDialog(
      title: title,
      initial: initial,
      hint: hint,
      fieldKey: fieldKey,
      saveKey: saveKey,
      choices: choices,
      onChoice: onChoice,
      initialChoice: initialChoice,
      choiceKey: choiceKey,
    ),
  );
}

class _TextEntryDialog extends StatefulWidget {
  const _TextEntryDialog({
    required this.title,
    required this.initial,
    this.hint,
    this.fieldKey,
    this.saveKey,
    this.choices,
    this.onChoice,
    this.initialChoice,
    this.choiceKey,
  });

  final String title;
  final String initial;
  final String? hint;
  final Key? fieldKey;
  final Key? saveKey;
  final List<String>? choices;
  final ValueChanged<String>? onChoice;
  final String? initialChoice;
  final Key Function(String choice)? choiceKey;

  @override
  State<_TextEntryDialog> createState() => _TextEntryDialogState();
}

class _TextEntryDialogState extends State<_TextEntryDialog> {
  late final TextEditingController _field =
      TextEditingController(text: widget.initial);
  late String? _choice = widget.initialChoice;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (widget.choices case final List<String> choices) ...<Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  for (final String c in choices)
                    ChoiceChip(
                      key: widget.choiceKey?.call(c),
                      label: Text(S12.t(c)),
                      selected: _choice == c,
                      onSelected: (_) {
                        setState(() => _choice = c);
                        widget.onChoice?.call(c);
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.gap16),
            ],
            TextField(
              key: widget.fieldKey,
              controller: _field,
              maxLines: 6,
              minLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: widget.hint),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(S12.t('cancel')),
        ),
        TextButton(
          key: widget.saveKey,
          onPressed: () => Navigator.pop(context, _field.text),
          child: Text(S12.t('save')),
        ),
      ],
    );
  }
}
