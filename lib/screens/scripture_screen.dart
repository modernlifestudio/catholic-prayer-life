import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../data/store_links.dart';
import '../data/app_analytics.dart';
import '../data/scripture_daily.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/back_button_row.dart';
import '../widgets/eyebrow_label.dart';
import '../data/daily_use_l10n.dart';

/// Scripture of the Day screen (Phase 9), free for all users.
class ScriptureScreen extends StatefulWidget {
  const ScriptureScreen({super.key, this.now});

  final DateTime? now;

  static Route<void> route({DateTime? now}) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/scripture'),
    builder: (_) => ScriptureScreen(now: now),
  );

  @override
  State<ScriptureScreen> createState() => _ScriptureScreenState();
}

class _ScriptureScreenState extends State<ScriptureScreen> {
  DateTime get _day => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    AppAnalytics.track(
      'scripture_viewed',
      AnalyticsCategory.engagement,
      now: _day,
    );
  }

  void _toggleSave(DailyScriptureEntry entry) {
    final bool saved = ScriptureDailyService.toggleSaved(entry, now: _day);
    setState(() {});
    showAppSnackBar(
      context,
      saved
          ? DailyUseL10n.t('Scripture saved.')
          : DailyUseL10n.t('Removed from saved Scripture.'),
    );
  }

  Future<void> _share(DailyScriptureEntry entry) async {
    StoreLinks.recordShareTap('scripture');
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: StoreLinks.applyTo(
            DailyUseL10n.scriptureShareText(entry),
            'scripture',
          ),
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final DailyScriptureEntry entry = ScriptureDailyService.forDay(_day);
    final bool isSaved = ScriptureDailyService.isSaved(entry.ref);
    final List<DailyScriptureEntry> savedList = ScriptureDailyService.saved();

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: BackButtonRow(
                    DailyUseL10n.t('Today'),
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                Flexible(
                  child: TextButton(
                    key: const Key('saint-favourite-button'),
                    onPressed: () => _toggleSave(entry),
                    child: Text(
                      isSaved
                          ? DailyUseL10n.t('Saved')
                          : DailyUseL10n.t('Save'),
                      style: AppTextStyles.label.copyWith(
                        color: isSaved ? AppColors.gilt : AppColors.ink,
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: TextButton(
                      key: const Key('scripture-share-button'),
                      onPressed: () => _share(entry),
                      child: Text(
                        DailyUseL10n.t('Share'),
                        style: AppTextStyles.label,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: <Widget>[
                  EyebrowLabel(DailyUseL10n.t('SCRIPTURE OF THE DAY')),
                  const SizedBox(height: 6),
                  Text(DailyUseL10n.ref(entry.ref), style: AppTextStyles.title),
                  const SizedBox(height: 4),
                  Text(
                    DailyUseL10n.t(entry.translation),
                    style: AppTextStyles.meta,
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Text(
                      '“${DailyUseL10n.t(entry.text)}”',
                      style: AppTextStyles.prayerBody.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('SHORT EXPLANATION')),
                        const SizedBox(height: 8),
                        Text(
                          DailyUseL10n.explanation(entry.ref),
                          style: AppTextStyles.body,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('CATHOLIC REFLECTION')),
                        const SizedBox(height: 8),
                        Text(
                          DailyUseL10n.t(entry.reflection),
                          style: AppTextStyles.body,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('RELATED PRAYER')),
                        const SizedBox(height: 8),
                        Text(
                          DailyUseL10n.t(entry.relatedPrayer),
                          style: AppTextStyles.prayerBody,
                        ),
                      ],
                    ),
                  ),
                  if (savedList.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 20),
                    EyebrowLabel(
                      DailyUseL10n.f('SAVED SCRIPTURE ({0})', <Object>[
                        savedList.length,
                      ]),
                    ),
                    const SizedBox(height: 8),
                    for (final DailyScriptureEntry s in savedList) ...<Widget>[
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              DailyUseL10n.ref(s.ref),
                              style: AppTextStyles.heading,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '“${DailyUseL10n.t(s.text)}”',
                              style: AppTextStyles.secondary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
