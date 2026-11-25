import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/s12.dart';
import '../data/prayer_l10n.dart';
import '../data/prayer_notes.dart';
import '../models/need.dart';
import '../models/prayer.dart';
import 'complete_gate.dart';

/// Quiet tools under a prayer: copy the words, a private note, and a few
/// related prayers. Kept in the page rather than the action bar.
class PrayerTools extends StatefulWidget {
  const PrayerTools({
    super.key,
    required this.original,
    required this.shown,
    required this.onOpenRelated,
  });

  final Prayer original;
  final Prayer shown;
  final void Function(Need need, int index) onOpenRelated;

  @override
  State<PrayerTools> createState() => _PrayerToolsState();
}

class _PrayerToolsState extends State<PrayerTools> {
  Future<void> _copy() async {
    final Prayer p = widget.shown;
    await Clipboard.setData(ClipboardData(
      text: '${p.title}\n\n${p.paragraphs.join('\n\n')}\n\n${p.attribution}'.trim(),
    ));
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(S12.t('copied')), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _editNote() async {
    final TextEditingController field =
        TextEditingController(text: PrayerNotes.note(widget.original) ?? '');
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(S12.t('myNote')),
        content: TextField(
          key: const Key('note-field'),
          controller: field,
          maxLines: 6,
          minLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: S12.t('noteHint')),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S12.t('cancel')),
          ),
          TextButton(
            key: const Key('note-save'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(S12.t('save')),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      setState(() => PrayerNotes.setNote(widget.original, field.text));
    }
    field.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String? note =
        Entitlement.instance.isComplete ? PrayerNotes.note(widget.original) : null;
    final List<({Need need, int index})> related =
        PrayerNotes.related(widget.original);
    final TextStyle link = AppTextStyles.labelStrong.copyWith(color: AppColors.gilt);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 16,
          children: <Widget>[
            TextButton.icon(
              key: const Key('copy-prayer'),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 48)),
              onPressed: _copy,
              icon: Icon(Icons.copy, size: 18, color: AppColors.gilt),
              label: Text(S12.t('copy'), style: link),
            ),
            TextButton.icon(
              key: const Key('prayer-note'),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 48)),
              onPressed: () => openIfComplete(
                context,
                lockedBody: S12.t('notesLocked'),
                open: _editNote,
              ),
              icon: Icon(Icons.edit_note, size: 20, color: AppColors.gilt),
              label: Text(S12.t(note == null ? 'addNote' : 'editNote'), style: link),
            ),
          ],
        ),
        if (note != null) ...<Widget>[
          const SizedBox(height: AppSpacing.gap8),
          Text(S12.t('myNote'), style: AppTextStyles.label),
          const SizedBox(height: 4),
          Text(note, key: const Key('prayer-note-text'), style: AppTextStyles.body),
        ],
        if (related.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.gap16),
          Text(S12.t('related'), style: AppTextStyles.label),
          for (final ({Need need, int index}) r in related)
            InkWell(
              key: Key('related-${r.need.prayers[r.index].bookId ?? r.need.prayers[r.index].title}'),
              onTap: () => widget.onOpenRelated(r.need, r.index),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        PrayerL10n.title(r.need.prayers[r.index]),
                        style: AppTextStyles.body,
                      ),
                    ),
                    Text('›', style: AppTextStyles.chevron),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}
