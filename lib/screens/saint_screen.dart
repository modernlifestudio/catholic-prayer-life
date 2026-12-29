import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../data/store_links.dart';
import '../data/app_analytics.dart';
import '../data/app_storage.dart';
import '../data/notification_service.dart';
import '../data/reminder_plan.dart';
import '../data/saints_catalog.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/app_switch.dart';
import '../widgets/back_button_row.dart';
import '../widgets/eyebrow_label.dart';
import '../widgets/settings_row.dart';
import '../data/daily_use_l10n.dart';

/// Saint of the Day screen (Phase 8).
class SaintScreen extends StatefulWidget {
  const SaintScreen({super.key, this.saintId, this.now});

  final String? saintId;
  final DateTime? now;

  static Route<void> route({String? saintId, DateTime? now}) =>
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/saint'),
        builder: (_) => SaintScreen(saintId: saintId, now: now),
      );

  @override
  State<SaintScreen> createState() => _SaintScreenState();
}

class _SaintScreenState extends State<SaintScreen> {
  DateTime get _day => widget.now ?? DateTime.now();

  SaintEntry get _saint =>
      (widget.saintId != null ? SaintsCatalog.byId(widget.saintId!) : null) ??
      SaintsCatalog.forDay(_day);

  @override
  void initState() {
    super.initState();
    AppAnalytics.track(
      'saint_viewed',
      AnalyticsCategory.engagement,
      properties: <String, Object>{'id': _saint.id},
      now: _day,
    );
  }

  void _toggleFavourite() {
    final bool saved = SaintsCatalog.toggleFavourite(_saint.id, now: _day);
    setState(() {});
    showAppSnackBar(
      context,
      saved
          ? DailyUseL10n.t('Saved to favourite saints.')
          : DailyUseL10n.t('Removed from favourite saints.'),
    );
  }

  Future<void> _toggleReminder(bool on) async {
    AppStorage.setFlag(ReminderStore.saintOnKey, on);
    await NotificationService.instance.reschedule(now: _day);
    if (mounted) setState(() {});
  }

  Future<void> _share() async {
    final SaintEntry s = _saint;
    final String text =
        '${DailyUseL10n.t(s.name)} (${DailyUseL10n.f('Feast: {0}', <Object>[DailyUseL10n.t(s.feastLabel)])})\n\n“${DailyUseL10n.t(s.quotation)}”\n— ${DailyUseL10n.t(s.quotationAttribution)}\n\n${DailyUseL10n.t(s.relatedPrayerText)}\n\n${DailyUseL10n.t('Shared from Catholic Prayer Life')}\n${StoreLinks.shareUrl('saint')}';
    StoreLinks.recordShareTap('saint');
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final SaintEntry s = _saint;
    final bool fav = SaintsCatalog.isFavourite(s.id);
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
                    onPressed: _toggleFavourite,
                    child: Text(
                      fav ? DailyUseL10n.t('Saved') : DailyUseL10n.t('Save'),
                      style: AppTextStyles.label.copyWith(
                        color: fav ? AppColors.gilt : AppColors.ink,
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: TextButton(
                      key: const Key('saint-share-button'),
                      onPressed: _share,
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
                  EyebrowLabel(
                    DailyUseL10n.f('SAINT OF THE DAY · FEAST {0}', <Object>[
                      DailyUseL10n.t(s.feastLabel).toUpperCase(),
                    ]),
                  ),
                  const SizedBox(height: 6),
                  Text(DailyUseL10n.t(s.name), style: AppTextStyles.title),
                  const SizedBox(height: 6),
                  Text(
                    DailyUseL10n.f('Patronage: {0}', <Object>[
                      DailyUseL10n.t(s.patronage),
                    ]),
                    style: AppTextStyles.meta,
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('QUOTATION')),
                        const SizedBox(height: 8),
                        Text(
                          '“${DailyUseL10n.t(s.quotation)}”',
                          style: AppTextStyles.prayerBody.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '— ${DailyUseL10n.t(s.quotationAttribution)}',
                          style: AppTextStyles.meta,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        EyebrowLabel(DailyUseL10n.t('BIOGRAPHY')),
                        const SizedBox(height: 8),
                        Text(
                          DailyUseL10n.t(s.biography),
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
                        EyebrowLabel(DailyUseL10n.t('HISTORICAL CONTEXT')),
                        const SizedBox(height: 8),
                        Text(
                          DailyUseL10n.t(s.historicalContext),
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
                        EyebrowLabel(DailyUseL10n.t('TEACHINGS')),
                        const SizedBox(height: 8),
                        Text(
                          DailyUseL10n.t(s.teachings),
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
                        EyebrowLabel(
                          DailyUseL10n.t(s.relatedPrayerTitle).toUpperCase(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          DailyUseL10n.t(s.relatedPrayerText),
                          style: AppTextStyles.prayerBody,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SettingsRow(
                    DailyUseL10n.t('Saint of the Day reminder'),
                    subtitle: DailyUseL10n.t(
                      'Daily gentle reminder at 9:30 AM',
                    ),
                    trailing: AppSwitch(
                      key: const Key('saint-reminder-switch'),
                      value: ReminderStore.saintOn,
                      onChanged: _toggleReminder,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
