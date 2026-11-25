import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../v12/strings.dart';
import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/s12.dart';
import '../core/ui_copy.dart';
import '../data/learn_pages.dart';

/// List of the examination of conscience and teaching pages.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key, required this.pages});

  final List<LearnPage> pages;

  static Route<void> route(List<LearnPage> pages) =>
      MaterialPageRoute<void>(builder: (_) => LearnScreen(pages: pages));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(S12.t('learnTitle'), style: AppTextStyles.heading),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: <Widget>[
            for (final LearnPage p in pages)
              ListTile(
                key: Key('learn-${p.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(p.title, style: AppTextStyles.body),
                onTap: () =>
                    Navigator.of(context).push(LearnPageScreen.route(p)),
              ),
          ],
        ),
      ),
    );
  }
}

class LearnPageScreen extends StatelessWidget {
  const LearnPageScreen({super.key, required this.page});

  final LearnPage page;

  static Route<void> route(LearnPage p) =>
      MaterialPageRoute<void>(builder: (_) => LearnPageScreen(page: p));

  @override
  Widget build(BuildContext context) {
    final TextStyle meta = AppTextStyles.label.copyWith(
      color: AppColors.greyWarm,
    );
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          key: Key('learn-page-${page.id}'),
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: <Widget>[
            Text(page.title, style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.gap6),
            Text(S12.t('learnNotFromBook'), style: meta),
            if (UiCopy.code != 'en')
              Text(S12.t('shownInEnglishShort'), style: meta),
            const SizedBox(height: AppSpacing.gap16),
            for (final String x in page.intro) ...<Widget>[
              Text(x, style: AppTextStyles.body),
              const SizedBox(height: AppSpacing.gap8),
            ],
            for (final LearnSection s in page.sections) ...<Widget>[
              const SizedBox(height: AppSpacing.gap8),
              Text(s.heading, style: AppTextStyles.heading),
              if (s.refs.isNotEmpty) Text(s.refs, style: meta),
              const SizedBox(height: AppSpacing.gap8),
              for (final String x in s.paragraphs) ...<Widget>[
                Text(
                  page.isExamination ? '•  $x' : x,
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: AppSpacing.gap6),
              ],
            ],
            for (final String x in page.closing) ...<Widget>[
              const SizedBox(height: AppSpacing.gap8),
              Text(x, style: AppTextStyles.body),
            ],
            if (page.sources.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.gap24),
              Text(V12.t('sources'), style: AppTextStyles.heading),
              const SizedBox(height: AppSpacing.gap6),
              for (final List<String> src in page.sources)
                InkWell(
                  key: Key('source-${src[1]}'),
                  onTap: () => launchUrl(
                    Uri.parse(src[1]),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.gap6,
                    ),
                    child: Text(
                      src[0],
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.gilt,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.gap8),
              Text(
                'Our own words, from these sources. Short quotations are attributed.',
                style: meta,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
