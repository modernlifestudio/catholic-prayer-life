import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/s12.dart';
import '../core/strings_170.dart';
import '../core/ui_copy.dart';
import 'practice_common.dart';
import 'liturgical_look.dart';

/// Shows [child] only while Complete is unlocked, including when the screen
/// is opened by a deep link or a subscription ends.
class Gate170 extends StatelessWidget {
  const Gate170({
    super.key,
    required this.title,
    required this.lockedBody,
    required this.builder,
  });

  final String title;
  final String lockedBody;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Entitlement.instance,
    builder: (BuildContext context, Widget? _) {
      if (Entitlement.instance.isComplete) return builder(context);
      return Scaffold(
        backgroundColor: AppColors.paper,
        appBar: PracticeCommon.bar(title),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.lock_outline, color: AppColors.gilt),
                  const SizedBox(height: AppSpacing.gap16),
                  Text(
                    lockedBody,
                    key: const Key('gate170-body'),
                    style: AppTextStyles.body,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.gap24),
                  FilledButton(
                    key: const Key('gate170-unlock'),
                    onPressed: () => PracticeCommon.unlock(context, lockedBody),
                    child: Text(S170.t('unlock')),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class Source170 extends StatelessWidget {
  const Source170({super.key, required this.label, required this.url});
  final String label;
  final String url;

  static String ccc(String page) =>
      'https://www.vatican.va/archive/ENG0015/__$page.HTM';

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(48, 48),
        foregroundColor: AppColors.gilt,
      ),
      onPressed: () async {
        bool ok = false;
        try {
          ok = await launchUrl(
            Uri.parse(url),
            mode: LaunchMode.externalApplication,
          );
        } catch (_) {}
        if (!ok && context.mounted) {
          ScaffoldMessenger.maybeOf(
            context,
          )?.showSnackBar(SnackBar(content: Text(S170.t('linkFailed'))));
        }
      },
      icon: const Icon(Icons.open_in_new, size: 16),
      label: Text(label),
    ),
  );
}

class Controls170 extends StatelessWidget {
  const Controls170({
    super.key,
    required this.prefix,
    required this.onBack,
    required this.onNext,
    this.nextLabel,
  });

  final String prefix;
  final VoidCallback? onBack;
  final VoidCallback onNext;
  final String? nextLabel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.gap8),
    child: Row(
      children: <Widget>[
        Flexible(
          child: TextButton(
            key: Key('$prefix-back'),
            onPressed: onBack,
            child: Text(S12.t('back')),
          ),
        ),
        const SizedBox(width: AppSpacing.gap8),
        const Spacer(),
        Flexible(
          flex: 2,
          child: FilledButton(
            key: Key('$prefix-next'),
            onPressed: onNext,
            child: Text(
              nextLabel ?? S12.t('next'),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    ),
  );
}

class Done170 extends StatelessWidget {
  const Done170({
    super.key,
    required this.prefix,
    required this.text,
    required this.again,
  });

  final String prefix;
  final String text;
  final VoidCallback again;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            text,
            key: Key('$prefix-done'),
            style: AppTextStyles.prayerBody,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.gap24),
          FilledButton(
            key: Key('$prefix-close'),
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(UiCopy.t('close')),
          ),
          TextButton(
            key: Key('$prefix-again'),
            onPressed: again,
            child: Text(S170.t('again')),
          ),
        ],
      ),
    ),
  );
}

class Entry170 extends StatelessWidget {
  const Entry170({
    super.key,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.locked = false,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final look = LookScope.maybeOf(context);
    if (look != null) {
      final LookStyles styles = LookStyles(look);
      return LookCard(
        palette: look,
        onTap: onTap,
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: styles.heading),
                  if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(subtitle!, style: styles.secondary),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              locked ? Icons.lock_outline : Icons.chevron_right,
              size: 20,
              color: locked ? look.accent : look.muted,
            ),
          ],
        ),
      );
    }
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.hairline)),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppTextStyles.heading),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Text(
                      subtitle!,
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.greyWarm,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.gap8),
            Icon(
              locked ? Icons.lock_outline : Icons.chevron_right,
              size: 18,
              color: locked ? AppColors.gilt : AppColors.greyWarm,
            ),
          ],
        ),
      ),
    );
  }
}
