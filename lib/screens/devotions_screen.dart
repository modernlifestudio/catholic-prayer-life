import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/s12.dart';
import '../core/ui_copy.dart';
import '../data/devotions.dart';
import '../widgets/eyebrow_label.dart';

/// List of the public-domain devotions, grouped by kind.
class DevotionsScreen extends StatelessWidget {
  const DevotionsScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const DevotionsScreen());

  static String kindLabel(DevotionKind k) => switch (k) {
    DevotionKind.litany => S12.t('devotionsLitanies'),
    DevotionKind.stations => S12.t('devotionsStations'),
    DevotionKind.novena => S12.t('devotionsNovenas'),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(S12.t('devotionsTitle'), style: AppTextStyles.heading),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('devotions-list'),
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: <Widget>[
            if (UiCopy.code != 'en') ...<Widget>[
              Text(
                S12.t('devotionsEnglishOnly'),
                key: const Key('devotions-english-only'),
                style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
              ),
              const SizedBox(height: AppSpacing.gap12),
            ],
            for (final DevotionKind k in DevotionKind.values)
              if (Devotions.ofKind(k).isNotEmpty) ...<Widget>[
                EyebrowLabel(kindLabel(k)),
                const SizedBox(height: AppSpacing.gap6),
                for (final Devotion d in Devotions.ofKind(k))
                  ListTile(
                    key: Key('devotion-${d.id}'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(d.title, style: AppTextStyles.body),
                    subtitle: Text(
                      S12.t('devotionsSource', <Object>[d.book, d.year]),
                      style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
                    ),
                    onTap: () => Navigator.of(context).push(
                      DevotionDetailScreen.route(d),
                    ),
                  ),
                const SizedBox(height: AppSpacing.gap12),
              ],
          ],
        ),
      ),
    );
  }
}

/// One devotion, shown in full with its source.
class DevotionDetailScreen extends StatelessWidget {
  const DevotionDetailScreen({super.key, required this.devotion});

  final Devotion devotion;

  static Route<void> route(Devotion d) => MaterialPageRoute<void>(
    builder: (_) => DevotionDetailScreen(devotion: d),
  );

  @override
  Widget build(BuildContext context) {
    final Devotion d = devotion;
    final TextStyle meta = AppTextStyles.label.copyWith(color: AppColors.greyWarm);
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(DevotionsScreen.kindLabel(d.kind), style: AppTextStyles.heading),
      ),
      body: SafeArea(
        child: SelectionArea(
          child: ListView(
            key: Key('devotion-detail-${d.id}'),
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            children: <Widget>[
              Text(d.title, style: AppTextStyles.title),
              const SizedBox(height: AppSpacing.gap6),
              Text(
                S12.t('devotionsSource', <Object>[d.book, d.year]),
                key: const Key('devotion-source'),
                style: meta,
              ),
              if (d.note.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.gap6),
                Text(d.note, style: meta),
              ],
              if (d.excerpt) ...<Widget>[
                const SizedBox(height: AppSpacing.gap6),
                Text(S12.t('devotionsExcerpt'), key: const Key('devotion-excerpt'), style: meta),
              ],
              if (UiCopy.code != 'en') ...<Widget>[
                const SizedBox(height: AppSpacing.gap6),
                Text(S12.t('shownInEnglishShort'), style: meta),
              ],
              const SizedBox(height: AppSpacing.gap16),
              for (final DevotionSection s in d.sections) ...<Widget>[
                if (s.heading.isNotEmpty) ...<Widget>[
                  Text(s.heading, style: AppTextStyles.heading),
                  const SizedBox(height: AppSpacing.gap8),
                ],
                for (final String p in s.paragraphs) ...<Widget>[
                  Text(p, style: AppTextStyles.prayerBody),
                  const SizedBox(height: AppSpacing.gap8),
                ],
                const SizedBox(height: AppSpacing.gap12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
