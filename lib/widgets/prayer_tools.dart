import '../core/strings_170.dart';
import '../screens/prayer_collections_screen.dart';
import 'package:flutter/material.dart';
import '../data/unlock_moments.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/s12.dart';
import '../core/strings_123.dart';
import '../data/prayer_l10n.dart';
import '../data/prayer_notes.dart';
import '../models/need.dart';
import '../models/prayer.dart';
import 'complete_gate.dart';
import 'text_entry_dialog.dart';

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
    final String? text = await showTextEntryDialog(
      context,
      title: S12.t('myNote'),
      initial: PrayerNotes.note(widget.original) ?? '',
      hint: S12.t('noteHint'),
      fieldKey: const Key('note-field'),
      saveKey: const Key('note-save'),
    );
    if (text != null && mounted) {
      setState(() => PrayerNotes.setNote(widget.original, text));
    }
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
                reason: UnlockReason.notes,
                open: _editNote,
              ),
              // 1.2.3: private notes are part of Complete; a small lock in
              // place of the pencil says so before the tap (QA TC-11).
              icon: Entitlement.instance.isComplete
                  ? Icon(Icons.edit_note, size: 20, color: AppColors.gilt)
                  : Icon(
                      Icons.lock_outline,
                      key: const Key('note-lock'),
                      size: 18,
                      color: AppColors.gilt,
                      semanticLabel: S123.t('paidOnly'),
                    ),
              label: Text(S12.t(note == null ? 'addNote' : 'editNote'), style: link),
            ),
            TextButton.icon(
              key: const Key('prayer-add-collection'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(48, 48),
              ),
              onPressed: () => showAddToCollection(context, widget.original),
              icon: Icon(
                Entitlement.instance.isComplete
                    ? Icons.library_add_outlined
                    : Icons.lock_outline,
                size: 18,
                color: AppColors.gilt,
              ),
              label: Text(S170.t('addToCollection'), style: link),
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
