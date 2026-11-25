import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/s12.dart';
import '../data/journal.dart';
import 'paywall_sheet.dart';

/// The Journal segment of Saved. Private, on the device, Complete only.
class JournalPanel extends StatefulWidget {
  const JournalPanel({super.key});

  @override
  State<JournalPanel> createState() => _JournalPanelState();
}

class _JournalPanelState extends State<JournalPanel> {
  @override
  void initState() {
    super.initState();
    Journal.instance.addListener(_changed);
    Entitlement.instance.addListener(_changed);
  }

  @override
  void dispose() {
    Journal.instance.removeListener(_changed);
    Entitlement.instance.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _new() async {
    String kind = Journal.kinds.first;
    final TextEditingController field = TextEditingController();
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter set) => AlertDialog(
          title: Text(S12.t('journalNew')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    for (final String k in Journal.kinds)
                      ChoiceChip(
                        key: Key('journal-kind-$k'),
                        label: Text(S12.t(k)),
                        selected: kind == k,
                        onSelected: (_) => set(() => kind = k),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gap16),
                TextField(
                  key: const Key('journal-field'),
                  controller: field,
                  maxLines: 6,
                  minLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(hintText: S12.t('journalHint')),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(S12.t('cancel')),
            ),
            TextButton(
              key: const Key('journal-save'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(S12.t('save')),
            ),
          ],
        ),
      ),
    );
    if (ok == true) Journal.instance.add(kind, field.text);
    field.dispose();
  }

  Future<void> _confirmDelete(JournalEntry e) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        content: Text(S12.t('deleteEntry')),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S12.t('cancel')),
          ),
          TextButton(
            key: const Key('journal-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(S12.t('delete')),
          ),
        ],
      ),
    );
    if (ok == true) Journal.instance.remove(e);
  }

  @override
  Widget build(BuildContext context) {
    if (!Entitlement.instance.isComplete) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(S12.t('journalEmpty'), style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.gap16),
          Text(S12.t('journalLocked'), style: AppTextStyles.secondary),
          TextButton(
            key: const Key('journal-unlock'),
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => PaywallSheet.show(context, leadBody: S12.t('journalLocked')),
            child: Text(
              AppStrings.settingsCardTitle,
              style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
            ),
          ),
        ],
      );
    }
    final List<JournalEntry> list = Journal.instance.entries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GestureDetector(
          key: const Key('journal-new'),
          behavior: HitTestBehavior.opaque,
          onTap: _new,
          child: SizedBox(
            height: AppSpacing.hitTarget,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '+  ${S12.t('journalNew')}',
                style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
              ),
            ),
          ),
        ),
        if (list.isEmpty)
          Text(S12.t('journalEmpty'), style: AppTextStyles.secondary),
        for (final JournalEntry e in list)
          Padding(
            key: Key('journal-entry-${e.at.millisecondsSinceEpoch}'),
            padding: const EdgeInsets.only(bottom: AppSpacing.gap16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${S12.t(e.kind)} · ${AppStrings.shortDate(e.at)}',
                        style: AppTextStyles.label,
                      ),
                      const SizedBox(height: 4),
                      Text(e.text, style: AppTextStyles.body),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: S12.t('delete'),
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(e),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
