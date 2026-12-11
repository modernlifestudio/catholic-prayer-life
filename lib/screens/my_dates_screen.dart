import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/strings_125.dart';
import '../core/ui_copy.dart';
import '../data/notification_service.dart';
import '../data/personal_dates.dart';
import '../widgets/app_switch.dart';
import '../widgets/settings_row.dart';
import '../widgets/soft_prompt_dialog.dart';

/// "My dates": baptism, anniversaries and days to remember, each with an
/// optional calm note of thanks on the morning.
class MyDatesScreen extends StatefulWidget {
  const MyDatesScreen({super.key, this.now});

  final DateTime? now;

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const MyDatesScreen());

  static String dateLabel(PersonalDate d) {
    final String m = UiCopy.month(d.month, AppStrings.monthNames[d.month - 1]);
    final String base = UiCopy.code == 'en' ? '${d.day} $m' : '${d.day} ${UiCopy.tr('dateOf', '')}$m';
    return d.year == null ? base : '$base ${d.year}';
  }

  @override
  State<MyDatesScreen> createState() => _MyDatesScreenState();
}

class _MyDatesScreenState extends State<MyDatesScreen> {
  Future<void> _edit([PersonalDate? existing]) async {
    final PersonalDate? d = await showModalBottomSheet<PersonalDate>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      builder: (BuildContext context) => PersonalDateSheet(existing: existing, now: widget.now ?? DateTime.now()),
    );
    if (d == null || !mounted) return;
    if (d.remind && !await SoftPromptDialog.ensurePermission(context)) {
      PersonalDates.upsert(d.copyWith(remind: false));
    } else {
      PersonalDates.upsert(d);
    }
    await NotificationService.instance.reschedule();
    if (mounted) setState(() {});
  }

  Future<void> _toggle(PersonalDate d, bool on) async {
    if (on && !await SoftPromptDialog.ensurePermission(context)) return;
    PersonalDates.upsert(d.copyWith(remind: on));
    await NotificationService.instance.reschedule();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final List<PersonalDate> dates = PersonalDates.load();
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(S125.t('myDates'), style: AppTextStyles.heading),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('my-dates-list'),
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: <Widget>[
            Text(S125.t('myDatesIntro'), style: AppTextStyles.secondary),
            const SizedBox(height: AppSpacing.gap16),
            if (dates.isEmpty)
              Text(S125.t('myDatesEmpty'), key: const Key('my-dates-empty'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
            for (final PersonalDate d in dates)
              SettingsRow(
                d.label,
                key: Key('my-date-${d.id}'),
                subtitle: MyDatesScreen.dateLabel(d),
                onTap: () => _edit(d),
                trailing: AppSwitch(value: d.remind, onChanged: (bool on) => _toggle(d, on)),
              ),
            const SizedBox(height: AppSpacing.gap16),
            InkWell(
              key: const Key('my-dates-add'),
              onTap: _edit,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap12),
                child: Text(S125.t('myDatesAdd'), style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Add or change one date.
class PersonalDateSheet extends StatefulWidget {
  const PersonalDateSheet({super.key, this.existing, required this.now});

  final PersonalDate? existing;
  final DateTime now;

  @override
  State<PersonalDateSheet> createState() => _PersonalDateSheetState();
}

class _PersonalDateSheetState extends State<PersonalDateSheet> {
  late PersonalDateKind _kind = widget.existing?.kind ?? PersonalDateKind.baptism;
  late final TextEditingController _title = TextEditingController(text: widget.existing?.title ?? '');
  late final TextEditingController _year = TextEditingController(text: widget.existing?.year?.toString() ?? '');
  late int _month = widget.existing?.month ?? widget.now.month;
  late int _day = widget.existing?.day ?? widget.now.day;
  late bool _remind = widget.existing?.remind ?? true;

  @override
  void dispose() {
    _title.dispose();
    _year.dispose();
    super.dispose();
  }

  void _save() {
    final int? y = int.tryParse(_year.text.trim());
    final int last = DateTime(2024, _month + 1, 0).day;
    Navigator.of(context).pop(PersonalDate(
      id: widget.existing?.id ?? PersonalDates.newId(DateTime.now()),
      kind: _kind,
      title: _title.text.trim(),
      month: _month,
      day: _day > last ? last : _day,
      year: (y != null && y > 1900 && y <= widget.now.year) ? y : null,
      remind: _remind,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final int last = DateTime(2024, _month + 1, 0).day;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Wrap(
                spacing: AppSpacing.gap6,
                runSpacing: AppSpacing.gap6,
                children: <Widget>[
                  for (final PersonalDateKind k in PersonalDateKind.values)
                    ChoiceChip(
                      key: Key('pd-kind-${k.name}'),
                      label: Text(S125.t('pdKind_${k.name}')),
                      selected: _kind == k,
                      onSelected: (_) => setState(() => _kind = k),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.gap12),
              TextField(
                key: const Key('pd-title'),
                controller: _title,
                decoration: InputDecoration(labelText: S125.t('pdTitle')),
              ),
              const SizedBox(height: AppSpacing.gap12),
              Text(S125.t('pdDate'), style: AppTextStyles.labelStrong),
              Row(
                children: <Widget>[
                  DropdownButton<int>(
                    key: const Key('pd-day'),
                    value: _day > last ? last : _day,
                    items: <DropdownMenuItem<int>>[
                      for (int d = 1; d <= last; d++) DropdownMenuItem<int>(value: d, child: Text('$d')),
                    ],
                    onChanged: (int? v) => setState(() => _day = v ?? _day),
                  ),
                  const SizedBox(width: AppSpacing.gap12),
                  DropdownButton<int>(
                    key: const Key('pd-month'),
                    value: _month,
                    items: <DropdownMenuItem<int>>[
                      for (int m = 1; m <= 12; m++)
                        DropdownMenuItem<int>(value: m, child: Text(UiCopy.month(m, AppStrings.monthNames[m - 1]))),
                    ],
                    onChanged: (int? v) => setState(() => _month = v ?? _month),
                  ),
                ],
              ),
              TextField(
                key: const Key('pd-year'),
                controller: _year,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: S125.t('pdYear')),
              ),
              const SizedBox(height: AppSpacing.gap8),
              SwitchListTile(
                key: const Key('pd-remind'),
                contentPadding: EdgeInsets.zero,
                title: Text(S125.t('pdRemind'), style: AppTextStyles.body),
                value: _remind,
                onChanged: (bool v) => setState(() => _remind = v),
              ),
              const SizedBox(height: AppSpacing.gap8),
              Row(
                children: <Widget>[
                  if (widget.existing != null)
                    TextButton(
                      key: const Key('pd-delete'),
                      onPressed: () {
                        PersonalDates.remove(widget.existing!.id);
                        NotificationService.instance.reschedule();
                        Navigator.of(context).pop();
                      },
                      child: Text(S125.t('pdDelete')),
                    ),
                  const Spacer(),
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(S125.t('pdCancel'))),
                  FilledButton(key: const Key('pd-save'), onPressed: _save, child: Text(S125.t('pdSave'))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
