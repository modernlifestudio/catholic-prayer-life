import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../core/app_text_styles.dart';

class EmptyStateBlock extends StatefulWidget {
  const EmptyStateBlock({
    super.key,
    required this.line,
    required this.prompt,
    this.linkLabel,
    this.onLinkTap,
    this.inlineLink = false,
  });

  final String line;

  final String prompt;

  final String? linkLabel;
  final VoidCallback? onLinkTap;

  final bool inlineLink;

  @override
  State<EmptyStateBlock> createState() => _EmptyStateBlockState();
}

class _EmptyStateBlockState extends State<EmptyStateBlock> {
  TapGestureRecognizer? _tap;

  @override
  void dispose() {
    _tap?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.emptyStateSidePadding,
        AppSpacing.emptyStateTopGap,
        AppSpacing.emptyStateSidePadding,
        0,
      ),
      child: Column(
        children: <Widget>[
          Text(
            widget.line,
            style: AppTextStyles.emptyLine,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.gap8),
          widget.inlineLink ? _promptWithLink() : _prompt(),
          if (!widget.inlineLink && widget.linkLabel != null) ...<Widget>[
            const SizedBox(height: AppSpacing.gap16),
            _linkLine(widget.linkLabel!),
          ],
        ],
      ),
    );
  }

  Widget _prompt() => Text(
    widget.prompt,
    style: AppTextStyles.emptyPrompt,
    textAlign: TextAlign.center,
  );

  Widget _promptWithLink() {
    final String? label = widget.linkLabel;
    if (label == null) return _prompt();

    final int at = widget.prompt.indexOf(label);
    if (at < 0) return _prompt();

    _tap ??= TapGestureRecognizer()..onTap = widget.onLinkTap;

    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(text: widget.prompt.substring(0, at)),
          TextSpan(
            text: label,
            style: AppTextStyles.emptyLinkInline,
            recognizer: _tap,
          ),
          TextSpan(text: widget.prompt.substring(at + label.length)),
        ],
      ),
      style: AppTextStyles.emptyPrompt,
      textAlign: TextAlign.center,
    );
  }

  Widget _linkLine(String label) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onLinkTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.hitTarget),
        child: Center(
          widthFactor: 1,
          child: Text(label, style: AppTextStyles.emptyLink),
        ),
      ),
    );
  }
}
