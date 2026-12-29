import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/s12.dart';
import '../core/saved_prayers_controller.dart';
import '../core/strings_170.dart';
import '../core/ui_copy.dart';
import '../data/library_migration.dart';
import '../data/prayer_collections.dart';
import '../data/prayer_l10n.dart';
import '../models/need.dart';
import '../models/prayer.dart';
import '../models/saved_prayer.dart';
import '../widgets/practice_170.dart';
import '../widgets/practice_common.dart';
import 'prayer_detail_screen.dart';

String collectionPrayerTitle(SavedPrayer saved) {
  final Prayer? p = LibraryMigration.resolve(saved).prayer;
  return p == null ? saved.title : PrayerL10n.title(p);
}

Widget _collectionsGate(WidgetBuilder builder) => Gate170(
  title: S170.t('collections'),
  lockedBody: S170.t('collectionsLock'),
  builder: builder,
);

class PrayerCollectionsScreen extends StatelessWidget {
  const PrayerCollectionsScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const PrayerCollectionsScreen());

  void _openCollection(BuildContext context, String id) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PrayerCollectionScreen(id: id)),
    );
  }

  @override
  Widget build(BuildContext context) => _collectionsGate(
    (BuildContext context) => ValueListenableBuilder<int>(
      valueListenable: PrayerCollections.changes,
      builder: (BuildContext context, int _, Widget? _) {
        final List<PrayerCollection> all = PrayerCollections.load();
        final List<SavedPrayer> saved = SavedPrayersScope.of(context).saved;
        return Scaffold(
          backgroundColor: AppColors.paper,
          appBar: PracticeCommon.bar(S170.t('collections')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              children: <Widget>[
                Text(
                  S170.t('collectionsIntro'),
                  style: AppTextStyles.secondary,
                ),
                const SizedBox(height: AppSpacing.gap16),
                for (final PrayerCollection c in all)
                  Entry170(
                    key: Key('collection-${c.id}'),
                    title: c.name,
                    subtitle: S170.t('prayerCount', <Object>[
                      c.available(saved).length,
                    ]),
                    onTap: () => _openCollection(context, c.id),
                  ),
                const SizedBox(height: AppSpacing.gap16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    key: const Key('collection-new'),
                    onPressed: () async {
                      final PrayerCollection? created = await _newCollection(
                        context,
                      );
                      if (created == null || !context.mounted) return;
                      _openCollection(context, created.id);
                    },
                    icon: const Icon(Icons.add),
                    label: Text(S170.t('newCollection')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Future<PrayerCollection?> _newCollection(BuildContext context) async {
  PrayerCollection? created;
  await showDialog<void>(
    context: context,
    builder: (_) => _NameDialog(
      title: S170.t('newCollection'),
      onSave: (String name) => created = PrayerCollections.create(name),
    ),
  );
  return created;
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, required this.onSave, this.existing});
  final String title;
  final ValueChanged<String> onSave;
  final PrayerCollection? existing;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _text = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  CollectionNameError? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    if (!Entitlement.instance.isComplete) {
      Navigator.pop(context);
      return;
    }
    final CollectionNameError? error = PrayerCollections.validate(
      _text.text,
      except: widget.existing?.id,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    widget.onSave(_text.text);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: TextField(
      key: const Key('collection-name'),
      controller: _text,
      autofocus: true,
      maxLength: PrayerCollections.maxName,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _save(),
      decoration: InputDecoration(
        hintText: S170.t('collectionHint'),
        errorMaxLines: 3,
        errorText: switch (_error) {
          null => null,
          CollectionNameError.empty => S170.t('nameEmpty'),
          CollectionNameError.tooLong => S170.t('nameLong'),
          CollectionNameError.duplicate => S170.t('nameDuplicate'),
        },
      ),
    ),
    actions: <Widget>[
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(S12.t('cancel')),
      ),
      TextButton(
        key: const Key('collection-save'),
        onPressed: _save,
        child: Text(S12.t('save')),
      ),
    ],
  );
}

class PrayerCollectionScreen extends StatelessWidget {
  const PrayerCollectionScreen({super.key, required this.id});
  final String id;

  Future<void> _menu(
    BuildContext context,
    PrayerCollection c,
    String choice,
  ) async {
    if (choice == 'rename') {
      await showDialog<void>(
        context: context,
        builder: (_) => _NameDialog(
          title: S170.t('rename'),
          existing: c,
          onSave: (String name) => PrayerCollections.rename(id, name),
        ),
      );
      return;
    }
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        scrollable: true,
        title: Text(S170.t('deleteCollection')),
        content: Text(S170.t('deleteCollectionBody')),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S12.t('cancel')),
          ),
          TextButton(
            key: const Key('collection-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(S170.t('delete')),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      Navigator.of(context).pop();
      PrayerCollections.delete(id);
    }
  }

  @override
  Widget build(BuildContext context) => _collectionsGate(
    (BuildContext context) => ValueListenableBuilder<int>(
      valueListenable: PrayerCollections.changes,
      builder: (BuildContext context, int _, Widget? _) {
        final PrayerCollection? c = PrayerCollections.byId(id);
        if (c == null) {
          return Scaffold(
            backgroundColor: AppColors.paper,
            appBar: PracticeCommon.bar(S170.t('collections')),
          );
        }
        final List<SavedPrayer> saved = SavedPrayersScope.of(context).saved;
        final List<SavedPrayer> prayers = c.available(saved);
        final List<SavedPrayer> openable = <SavedPrayer>[
          for (final SavedPrayer s in prayers)
            if (LibraryMigration.resolve(s).prayer != null) s,
        ];
        return Scaffold(
          backgroundColor: AppColors.paper,
          appBar: PracticeCommon.bar(
            c.name,
            actions: <Widget>[
              PopupMenuButton<String>(
                key: const Key('collection-menu'),
                tooltip: S170.t('options'),
                onSelected: (String v) => _menu(context, c, v),
                itemBuilder: (_) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    key: const Key('collection-rename'),
                    value: 'rename',
                    child: Text(S170.t('rename')),
                  ),
                  PopupMenuItem<String>(
                    key: const Key('collection-delete'),
                    value: 'delete',
                    child: Text(S170.t('deleteCollection')),
                  ),
                ],
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              children: <Widget>[
                if (prayers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      S170.t('collectionEmpty'),
                      key: const Key('collection-empty'),
                      style: AppTextStyles.secondary,
                    ),
                  ),
                for (int i = 0; i < prayers.length; i++)
                  ListTile(
                    key: Key('collection-prayer-${prayers[i].identity}'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      collectionPrayerTitle(prayers[i]),
                      style: AppTextStyles.heading,
                    ),
                    onTap: () => _open(context, c.name, openable, prayers[i]),
                    trailing: PopupMenuButton<String>(
                      key: Key('collection-prayer-menu-$i'),
                      tooltip: S170.t('options'),
                      onSelected: (String v) {
                        final SavedPrayer p = prayers[i];
                        switch (v) {
                          case 'up':
                            PrayerCollections.move(id, p, -1, saved);
                          case 'down':
                            PrayerCollections.move(id, p, 1, saved);
                          case 'remove':
                            PrayerCollections.setPrayers(
                              id,
                              (PrayerCollections.byId(id)?.prayers ??
                                      const <SavedPrayer>[])
                                  .where(
                                    (SavedPrayer x) => x.identity != p.identity,
                                  )
                                  .toList(),
                            );
                        }
                      },
                      itemBuilder: (_) => <PopupMenuEntry<String>>[
                        if (i > 0)
                          PopupMenuItem<String>(
                            value: 'up',
                            child: Text(S170.t('moveUp')),
                          ),
                        if (i < prayers.length - 1)
                          PopupMenuItem<String>(
                            value: 'down',
                            child: Text(S170.t('moveDown')),
                          ),
                        PopupMenuItem<String>(
                          value: 'remove',
                          child: Text(S170.t('removeFromCollection')),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.gap24),
                if (openable.isNotEmpty) ...<Widget>[
                  FilledButton(
                    key: const Key('collection-pray'),
                    onPressed: () =>
                        _open(context, c.name, openable, openable.first),
                    child: Text(S170.t('prayCollection')),
                  ),
                  const SizedBox(height: AppSpacing.gap8),
                ],
                OutlinedButton(
                  key: const Key('collection-choose'),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useRootNavigator: true,
                    builder: (_) => _ChoosePrayers(id: id),
                  ),
                  child: Text(S170.t('choosePrayers')),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  void _open(
    BuildContext context,
    String name,
    List<SavedPrayer> openable,
    SavedPrayer s,
  ) {
    final int index = openable.indexWhere(
      (SavedPrayer x) => x.identity == s.identity,
    );
    if (index < 0) {
      showDialog<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: Text(s.title),
          content: Text(S170.t('unavailablePrayer')),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(UiCopy.t('close')),
            ),
          ],
        ),
      );
      return;
    }
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => PrayerDetailScreen(
          need: Need(
            name: name,
            description: '',
            prayers: <Prayer>[
              for (final SavedPrayer x in openable)
                LibraryMigration.resolve(x).prayer!,
            ],
          ),
          initialIndex: index,
          originLabel: name,
        ),
      ),
    );
  }
}

Widget _sheet(BuildContext context, List<Widget> children) => SafeArea(
  child: ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .8,
    ),
    child: ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      children: children,
    ),
  ),
);

class _ChoosePrayers extends StatelessWidget {
  const _ChoosePrayers({required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: PrayerCollections.changes,
    builder: (BuildContext context, int _, Widget? _) {
      final PrayerCollection? c = PrayerCollections.byId(id);
      final List<SavedPrayer> saved = SavedPrayersScope.of(context).saved;
      return _sheet(context, <Widget>[
        Text(S170.t('choosePrayers'), style: AppTextStyles.heading),
        const SizedBox(height: AppSpacing.gap12),
        if (saved.isEmpty)
          Text(S170.t('noSaved'), style: AppTextStyles.secondary),
        if (c != null)
          for (final SavedPrayer s in saved)
            CheckboxListTile(
              key: Key('choose-${s.identity}'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(collectionPrayerTitle(s)),
              value: c.contains(s),
              onChanged: (_) {
                if (Entitlement.instance.isComplete) {
                  PrayerCollections.toggle(id, s);
                }
              },
            ),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            key: const Key('choose-done'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(S170.t('done')),
          ),
        ),
      ]);
    },
  );
}

/// Opens the sheet that puts one prayer into any number of collections.
/// Choosing a collection also saves the prayer to favourites.
Future<void> showAddToCollection(BuildContext context, Prayer prayer) async {
  final SavedPrayersController store = SavedPrayersScope.of(context);
  if (!await PracticeCommon.unlock(context, S170.t('collectionsLock'))) {
    return;
  }
  if (!context.mounted) return;
  SavedPrayer? current() {
    for (final SavedPrayer s in store.saved) {
      if (s.matchesPrayer(prayer)) return s;
    }
    return null;
  }

  void toggle(String id) {
    if (!Entitlement.instance.isComplete) return;
    if (current() == null) store.toggle(prayer);
    final SavedPrayer? s = current();
    if (s != null) PrayerCollections.toggle(id, s);
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (BuildContext sheet) => ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        PrayerCollections.changes,
        store,
      ]),
      builder: (BuildContext sheet, Widget? _) {
        final SavedPrayer? now = current();
        return _sheet(sheet, <Widget>[
          Text(S170.t('addToCollection'), style: AppTextStyles.heading),
          const SizedBox(height: AppSpacing.gap12),
          for (final PrayerCollection c in PrayerCollections.load())
            CheckboxListTile(
              key: Key('pick-collection-${c.id}'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(c.name),
              value: now != null && c.contains(now),
              onChanged: (_) => toggle(c.id),
            ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              TextButton.icon(
                key: const Key('pick-collection-new'),
                onPressed: () async {
                  if (!Entitlement.instance.isComplete) return;
                  final PrayerCollection? c = await _newCollection(sheet);
                  if (c != null) toggle(c.id);
                },
                icon: const Icon(Icons.add),
                label: Text(S170.t('newCollection')),
              ),
              FilledButton(
                key: const Key('pick-collection-done'),
                onPressed: () => Navigator.of(sheet).pop(),
                child: Text(S170.t('done')),
              ),
            ],
          ),
        ]);
      },
    ),
  );
}
