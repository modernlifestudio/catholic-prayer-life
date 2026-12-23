import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../data/app_analytics.dart';
import '../data/scripture_daily.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/back_button_row.dart';
import '../widgets/eyebrow_label.dart';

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
      saved ? 'Scripture saved.' : 'Removed from saved Scripture.',
    );
  }

  Future<void> _share(DailyScriptureEntry entry) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: ScriptureDailyService.shareText(entry)),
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
                    'Today',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                TextButton(
                  key: const Key('scripture-save-button'),
                  onPressed: () => _toggleSave(entry),
                  child: Text(
                    isSaved ? 'Saved' : 'Save',
                    style: AppTextStyles.label.copyWith(
                      color: isSaved ? AppColors.gilt : AppColors.ink,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: TextButton(
                    key: const Key('scripture-share-button'),
                    onPressed: () => _share(entry),
                    child: Text('Share', style: AppTextStyles.label),
                  ),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: <Widget>[
                  const EyebrowLabel('SCRIPTURE OF THE DAY'),
                  const SizedBox(height: 6),
                  Text(entry.ref, style: AppTextStyles.title),
                  const SizedBox(height: 4),
                  Text(entry.translation, style: AppTextStyles.meta),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Text(
                      '“${entry.text}”',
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
                        const EyebrowLabel('SHORT EXPLANATION'),
                        const SizedBox(height: 8),
                        Text(entry.explanation, style: AppTextStyles.body),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const EyebrowLabel('CATHOLIC REFLECTION'),
                        const SizedBox(height: 8),
                        Text(entry.reflection, style: AppTextStyles.body),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const EyebrowLabel('RELATED PRAYER'),
                        const SizedBox(height: 8),
                        Text(entry.relatedPrayer, style: AppTextStyles.prayerBody),
                      ],
                    ),
                  ),
                  if (savedList.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 20),
                    EyebrowLabel('SAVED SCRIPTURE (${savedList.length})'),
                    const SizedBox(height: 8),
                    for (final DailyScriptureEntry s in savedList) ...<Widget>[
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(s.ref, style: AppTextStyles.heading),
                            const SizedBox(height: 4),
                            Text('“${s.text}”', style: AppTextStyles.secondary),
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
