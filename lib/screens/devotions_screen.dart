import 'package:flutter/material.dart';
import '../data/unlock_moments.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/entitlement.dart';
import '../core/app_text_styles.dart';
import '../core/s12.dart';
import '../core/strings_124.dart';
import '../v12/strings.dart';
import '../core/ui_copy.dart';
import '../data/devotions.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/paywall_sheet.dart';
import '../v12/hubs.dart';

/// List of the public-domain devotions, grouped by kind.
class DevotionsScreen extends StatelessWidget {
  const DevotionsScreen({super.key, this.kind});

  /// When set, only this kind is listed (the Saints and Novenas rows).
  final DevotionKind? kind;

  static Route<void> route({DevotionKind? kind}) =>
      MaterialPageRoute<void>(builder: (_) => DevotionsScreen(kind: kind));

  static String kindLabel(DevotionKind k) => switch (k) {
    DevotionKind.litany => S12.t('devotionsLitanies'),
    DevotionKind.stations => S12.t('devotionsStations'),
    DevotionKind.novena => S12.t('devotionsNovenas'),
    DevotionKind.saint => S124.t('devotionsSaints'),
  };

  /// Devotions are part of Prayer Life Complete (Tom's free tier: Essential
  /// prayers, prayer of the day, one intention, plus the approved 1.2.0 free
  /// features; devotions are not among them).
  static bool get locked =>
      Devotions.requiresComplete && !Entitlement.instance.isComplete;

  /// Devotions name their public-domain book; saints pages name where the
  /// life and prayers come from.
  static String sourceLine(Devotion d) => d.kind == DevotionKind.saint
      ? S124.t('saintSource', <Object>[d.book])
      : S12.t('devotionsSource', <Object>[d.book, d.year]);

  static Future<void> open(BuildContext context, Devotion d) async {
    if (locked) {
      await PaywallSheet.show(
        context,
        leadTitle: AppStrings.lockedSheetTitle,
        leadBody: AppStrings.lockedSheetBody,
        reason: d.kind == DevotionKind.saint
            ? UnlockReason.saint
            : d.kind == DevotionKind.novena
            ? UnlockReason.novena
            : UnlockReason.prayer,
      );
      if (!context.mounted || locked) return;
    }
    await Navigator.of(context).push(DevotionDetailScreen.route(d));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Entitlement.instance,
      builder: (BuildContext context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(
          kind == null ? S12.t('devotionsTitle') : kindLabel(kind!),
          style: AppTextStyles.heading,
        ),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('devotions-list'),
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: <Widget>[
            if (UiCopy.code != 'en' && !Devotions.allTranslated) ...<Widget>[
              Text(
                S12.t('devotionsEnglishOnly'),
                key: const Key('devotions-english-only'),
                style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
              ),
              const SizedBox(height: AppSpacing.gap12),
            ],
            for (final DevotionKind k in DevotionKind.values)
              if ((kind == null || kind == k) &&
                  Devotions.ofKind(k).isNotEmpty) ...<Widget>[
                if (kind == null) EyebrowLabel(kindLabel(k)),
                const SizedBox(height: AppSpacing.gap6),
                for (final Devotion d in Devotions.ofKind(k))
                  ListTile(
                    key: Key('devotion-${d.id}'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(d.title, style: AppTextStyles.body),
                    subtitle: Text(
                      DevotionsScreen.sourceLine(d),
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.greyWarm,
                      ),
                    ),
                    trailing: locked
                        ? Icon(
                            Icons.lock_outline,
                            size: 18,
                            color: AppColors.gilt,
                            key: Key('devotion-lock-${d.id}'),
                          )
                        : null,
                    onTap: () => open(context, d),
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
    final TextStyle meta = AppTextStyles.label.copyWith(
      color: AppColors.greyWarm,
    );
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(
          DevotionsScreen.kindLabel(d.kind),
          style: AppTextStyles.heading,
        ),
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
                DevotionsScreen.sourceLine(d),
                key: const Key('devotion-source'),
                style: meta,
              ),
              if (d.note.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.gap6),
                Text(d.note, style: meta),
              ],
              if (d.excerpt) ...<Widget>[
                const SizedBox(height: AppSpacing.gap6),
                Text(
                  S12.t('devotionsExcerpt'),
                  key: const Key('devotion-excerpt'),
                  style: meta,
                ),
              ],
              if (UiCopy.code != 'en') ...<Widget>[
                const SizedBox(height: AppSpacing.gap6),
                Text(
                  d.translated
                      ? V12.t('devotionInLanguage')
                      : S12.t('shownInEnglishShort'),
                  key: const Key('devotion-language'),
                  style: meta,
                ),
              ],
              if (d.kind == DevotionKind.novena)
                NovenaCompanion(id: d.id, title: d.title),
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
