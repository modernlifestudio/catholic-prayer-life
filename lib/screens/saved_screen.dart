import '../widgets/practice_170.dart';
import '../data/prayer_collections.dart';
import '../core/strings_170.dart';
import 'prayer_collections_screen.dart';
import 'package:flutter/material.dart';
import '../data/store_links.dart';
import '../data/unlock_moments.dart';

import '../data/review_prompt.dart';
import 'package:share_plus/share_plus.dart';

import '../core/entitlement.dart';
import '../data/free_tier.dart';
import '../widgets/paywall_sheet.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/ui_copy.dart';
import '../core/app_text_styles.dart';
import '../v12/strings.dart';
import '../core/intentions_controller.dart';
import '../core/saved_prayers_controller.dart';
import '../data/library_migration.dart';
import '../data/prayer_repository.dart';
import '../models/intention.dart';
import '../models/prayer.dart';
import '../models/saved_prayer.dart';
import '../widgets/add_intention_dialog.dart';
import '../widgets/app_segmented_control.dart';
import '../widgets/empty_state_block.dart';
import '../widgets/intention_row.dart';
import '../widgets/journal_panel.dart';
import '../widgets/text_entry_dialog.dart';
import '../core/s12.dart';
import '../data/intention_extras.dart';
import '../widgets/saved_prayer_row.dart';
import '../widgets/season_ribbon.dart';
import '../widgets/swipe_to_remove.dart';
import 'candle_screen.dart';
import 'find_screen.dart';
import 'main_shell.dart';
import 'prayer_detail_screen.dart';
import '../core/strings_150.dart';
import '../data/intention_reminders.dart';
import '../data/notification_service.dart';
import '../widgets/intention_actions.dart';

enum SavedScreenMode { full, candles, savedOnly }

class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    this.mode = SavedScreenMode.full,
    this.header,
    this.footer,
  });

  final SavedScreenMode mode;
  final Widget? header;
  final Widget? footer;

  /// Deep links ask for a segment here: 0 prayers, 1 intentions, 2 journal.
  static final ValueNotifier<int?> segmentRequest = ValueNotifier<int?>(null);

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  static const int _segPrayers = 0;

  int _segment = _segPrayers;

  bool get _listensToSegments => widget.mode != SavedScreenMode.savedOnly;

  @override
  void initState() {
    super.initState();
    Entitlement.instance.addListener(_onSavedChanged);
    if (_listensToSegments) {
      SavedScreen.segmentRequest.addListener(_onSegmentRequest);
      _onSegmentRequest();
    }
  }

  void _onSegmentRequest() {
    final int? seg = SavedScreen.segmentRequest.value;
    if (seg == null) return;
    SavedScreen.segmentRequest.value = null;
    if (mounted && seg != _segment) setState(() => _segment = seg);
  }

  List<SavedPrayer> get _prayers => _store.saved;

  SavedPrayersController get _store => SavedPrayersScope.of(context);

  SavedPrayersController? _listening;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final SavedPrayersController store = _store;
    if (!identical(store, _listening)) {
      _listening?.removeListener(_onSavedChanged);
      _listening = store..addListener(_onSavedChanged);
    }
    final IntentionsController intentions = _intentionStore;
    if (!identical(intentions, _listeningIntentions)) {
      _listeningIntentions?.removeListener(_onSavedChanged);
      _listeningIntentions = intentions..addListener(_onSavedChanged);
    }
  }

  void _onSavedChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    Entitlement.instance.removeListener(_onSavedChanged);
    SavedScreen.segmentRequest.removeListener(_onSegmentRequest);
    _listening?.removeListener(_onSavedChanged);
    _listeningIntentions?.removeListener(_onSavedChanged);
    super.dispose();
  }

  IntentionsController get _intentionStore => IntentionsScope.of(context);

  IntentionsController? _listeningIntentions;

  List<Intention> get _intentions => _intentionStore.items;

  /// 1.2.0: the paragraph written about an intention shows as a short
  /// snippet under it (the "prayer journal" is this, not a new screen).
  String? _metaWithReflection(String name, String? meta) {
    final String r = (IntentionExtras.reflection(name) ?? '').trim();
    if (r.isEmpty) return meta;
    final String snip = r.length > 70
        ? '${r.substring(0, 70).trimRight()}…'
        : r;
    return meta == null ? snip : '$meta\n$snip';
  }

  Future<void> _addIntention() async {
    if (!FreeTier.canAddIntention(
      current: _intentions.length,
      complete: Entitlement.instance.isComplete,
    )) {
      await PaywallSheet.show(
        context,
        leadBody: AppStrings.secondIntentionPrompt,
        reason: UnlockReason.intentions,
      );
      if (!mounted || !Entitlement.instance.isComplete) return;
    }
    final String? typed = await AddIntentionDialog.show(context);
    if (typed == null || !mounted) return;
    _intentionStore.add(typed);
  }

  void _lightFor(Intention intention) {
    _intentionStore.light(intention.name);
    recordCandleLit(DateTime.now());
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(CandleScreen.route(intention.name));
  }

  Future<void> _shareYouPrayed() async {
    StoreLinks.recordShareTap('saved');
    await SharePlus.instance.share(
      ShareParams(
        text: StoreLinks.applyTo(AppStrings.prayedShareText, 'saved'),
      ),
    );
  }

  Future<void> _intentionOptions(Intention n) async {
    final String? choice = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (!n.answered) ...<Widget>[
                ListTile(
                  key: const Key('opt-date'),
                  leading: const Icon(Icons.event_outlined),
                  title: Text(AppStrings.intentionDateLabel),
                  subtitle: n.date == null
                      ? null
                      : Text(AppStrings.shortDate(n.date!)),
                  onTap: () => Navigator.pop(context, 'date'),
                ),
                if (n.date != null)
                  ListTile(
                    title: Text(AppStrings.intentionDateClear),
                    onTap: () => Navigator.pop(context, 'nodate'),
                  ),
              ],
              ListTile(
                key: const Key('opt-answered'),
                leading: Icon(n.answered ? Icons.undo : Icons.check),
                title: Text(
                  n.answered
                      ? AppStrings.unmarkAnswered
                      : AppStrings.markAnswered,
                ),
                onTap: () =>
                    Navigator.pop(context, n.answered ? 'unanswer' : 'answer'),
              ),
              if (!n.answered)
                ListTile(
                  key: const Key('opt-reminder'),
                  leading: Icon(
                    Entitlement.instance.isComplete
                        ? Icons.notifications_none
                        : Icons.lock_outline,
                  ),
                  title: Text(S150.t('reminder')),
                  subtitle: Text(
                    !Entitlement.instance.isComplete
                        ? S150.t('complete')
                        : IntentionReminders.forName(n.name) == null
                        ? S150.t('chooseTime')
                        : S150.t('reminderTime', <Object>[
                            IntentionActions.time(
                              context,
                              IntentionReminders.forName(n.name)!.minuteOfDay,
                            ),
                          ]),
                  ),
                  onTap: () => Navigator.pop(context, 'reminder'),
                ),
              if (n.answered && Entitlement.instance.isComplete)
                ListTile(
                  key: const Key('opt-answered-date'),
                  leading: const Icon(Icons.event_available_outlined),
                  title: Text(S150.t('changeAnswered')),
                  subtitle: Text(AppStrings.shortDate(n.answeredAt!)),
                  onTap: () => Navigator.pop(context, 'answeredDate'),
                ),
              ListTile(
                key: const Key('opt-category'),
                leading: const Icon(Icons.label_outline),
                title: Text(S12.t('optCategory')),
                subtitle: IntentionExtras.category(n.name) == null
                    ? null
                    : Text(S12.t(IntentionExtras.category(n.name)!)),
                onTap: () => Navigator.pop(context, 'category'),
              ),
              ListTile(
                key: const Key('opt-reflection'),
                leading: const Icon(Icons.edit_note),
                title: Text(S12.t('optReflection')),
                subtitle: IntentionExtras.reflection(n.name) == null
                    ? null
                    : Text(
                        IntentionExtras.reflection(n.name)!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                onTap: () => Navigator.pop(context, 'reflection'),
              ),
              ListTile(
                key: const Key('opt-delete'),
                leading: const Icon(Icons.delete_outline),
                title: Text(S12.t('optDelete')),
                onTap: () => Navigator.pop(context, 'delete'),
              ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case 'date':
        final DateTime now = DateTime.now();
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: n.date ?? now,
          firstDate: DateTime(now.year - 1),
          lastDate: DateTime(now.year + 3),
        );
        if (picked != null && mounted) _intentionStore.setDate(n.name, picked);
      case 'nodate':
        _intentionStore.setDate(n.name, null);
      case 'answer':
      case 'answeredDate':
        final DateTime? at = choice == 'answeredDate'
            ? await IntentionActions.pickAnsweredDate(context, n)
            : await IntentionActions.answeredDate(context, n);
        if (at == null || !mounted) return;
        _intentionStore.setAnswered(n.name, true, at: at);
        if (IntentionReminders.isEnabled(n.name)) {
          await NotificationService.instance.reschedule();
        }
      case 'unanswer':
        _intentionStore.setAnswered(n.name, false);
        if (IntentionReminders.isEnabled(n.name)) {
          await NotificationService.instance.reschedule();
        }
      case 'reminder':
        await IntentionActions.chooseReminder(context, n.name);
        if (mounted) setState(() {});
      case 'category':
        await _pickCategory(n);
      case 'reflection':
        await _editReflection(n);
      case 'delete':
        IntentionExtras.forget(n.name);
        if (IntentionReminders.isEnabled(n.name)) {
          await IntentionActions.turnOff(n.name);
        }
        _intentionStore.remove(n.name);
    }
  }

  Future<void> _pickCategory(Intention n) async {
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final String k in IntentionExtras.categories)
                ListTile(
                  key: Key('cat-$k'),
                  title: Text(S12.t(k)),
                  trailing: IntentionExtras.category(n.name) == k
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () => Navigator.pop(context, k),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => IntentionExtras.setCategory(n.name, picked));
  }

  Future<void> _editReflection(Intention n) async {
    final String? text = await showTextEntryDialog(
      context,
      title: S12.t('optReflection'),
      initial: IntentionExtras.reflection(n.name) ?? '',
      hint: S12.t('reflectionHint'),
      fieldKey: const Key('reflection-field'),
      saveKey: const Key('reflection-save'),
    );
    if (text != null && mounted) {
      setState(() => IntentionExtras.setReflection(n.name, text));
    }
  }

  void _openFind() {
    final ShellScope? shell = ShellScope.maybeOf(context);
    if (shell != null) {
      shell.selectTab(MainShell.findTab);
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const FindScreen()));
  }

  String _savedSource(SavedPrayer saved) {
    final SavedResolution resolution = LibraryMigration.resolve(saved);
    final bool bookInstalled =
        PrayerRepository.activeSections != PrayerRepository.sections;
    if (bookInstalled && resolution.kept && resolution.prayer != null) {
      return '${saved.source} · kept from your earlier library';
    }
    if (resolution.prayer == null) {
      return '${saved.source} · kept on this device';
    }
    return saved.source;
  }

  void _openPrayer(SavedPrayer saved) {
    final SavedResolution resolution = LibraryMigration.resolve(saved);
    final Prayer? prayer = resolution.prayer;
    if (prayer == null) {
      showDialog<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: Text(saved.title),
          content: Text(V12.t('keptOnDevice')),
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
          need: LibraryMigration.needFor(saved, prayer),
          originLabel: AppStrings.backSaved,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            const SeasonRibbon(),
            Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pagePadding,
                      AppSpacing.scrollTopPadding,
                      AppSpacing.pagePadding,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (widget.header case final Widget header)
                          header
                        else if (widget.mode !=
                            SavedScreenMode.savedOnly) ...<Widget>[
                          Text(
                            AppStrings.savedTitle,
                            style: AppTextStyles.title,
                          ),
                          const SizedBox(height: AppSpacing.gap16),
                        ],
                        if (widget.mode !=
                            SavedScreenMode.savedOnly) ...<Widget>[
                          AppSegmentedControl(
                            labels: <String>[
                              AppStrings.segPrayers,
                              AppStrings.segIntentions,
                              S12.t('journalTitle'),
                            ],
                            selectedIndex: _segment,
                            onChanged: (int i) => setState(() => _segment = i),
                          ),
                          const SizedBox(height: AppSpacing.gap16),
                        ],
                        ...switch (widget.mode == SavedScreenMode.savedOnly
                            ? _segPrayers
                            : _segment) {
                          0 => _prayerList(),
                          1 => _intentionList(),
                          _ => <Widget>[const JournalPanel()],
                        },
                        if (widget.footer case final Widget footer) footer,
                        const SizedBox(height: AppSpacing.gap24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _savedRow(SavedPrayer row, int index) {
    return SwipeToRemove(
      itemKey: '${row.identity}#$index',
      onRemoved: () => _store.removeSaved(row),
      child: SavedPrayerRow(
        category: row.category,
        title: row.title,
        source: _savedSource(row),
        onTap: () => _openPrayer(row),
      ),
    );
  }

  Widget _collectionsEntry() => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.gap8),
    child: Entry170(
      key: const Key('collections-card'),
      title: S170.t('collections'),
      subtitle: S170.t('collectionsSub'),
      locked: !Entitlement.instance.isComplete,
      onTap: () => Navigator.of(
        context,
        rootNavigator: true,
      ).push(PrayerCollectionsScreen.route()),
    ),
  );

  List<Widget> _prayerList() {
    if (_prayers.isEmpty) {
      return <Widget>[
        if (PrayerCollections.load().isNotEmpty) _collectionsEntry(),
        _emptyState(
          lead: AppStrings.emptyPrayersLead,
          body: AppStrings.emptyPrayersBody,
          link: AppStrings.emptyPrayersLink,
        ),
      ];
    }

    return <Widget>[
      _collectionsEntry(),
      for (int i = 0; i < _prayers.length; i++) _savedRow(_prayers[i], i),
      _swipeHint(),
    ];
  }

  List<Widget> _intentionList() {
    final DateTime now = DateTime.now();
    final bool complete = Entitlement.instance.isComplete;
    return <Widget>[
      _addRow(),
      if (_intentions.isEmpty)
        _emptyState(
          lead: AppStrings.emptyIntentionsLead,
          body: AppStrings.emptyIntentionsBody,
          link: AppStrings.emptyIntentionsLink,
          onLink: _addIntention,
        )
      else ...<Widget>[
        for (final Intention n in _intentions.where(
          (Intention i) => !i.answered || !complete,
        ))
          SwipeToRemove(
            itemKey: n.name,
            onRemoved: () {
              IntentionExtras.forget(n.name);
              if (IntentionReminders.isEnabled(n.name)) {
                IntentionActions.turnOff(n.name);
              }
              _intentionStore.remove(n.name);
            },
            child: IntentionRow(
              name: n.name,
              litCount: n.litCount,
              lastLit: AppStrings.lastLitLabel(n.lastLitAt, now),
              meta: _metaWithReflection(
                n.name,
                n.answered
                    ? S150.t('answered')
                    : IntentionExtras.category(n.name) == null
                    ? null
                    : '${S12.t(IntentionExtras.category(n.name)!)} · '
                          '${AppStrings.intentionMeta(n.litCount, AppStrings.lastLitLabel(n.lastLitAt, now))}',
              ),
              onTap: n.answered ? null : () => _lightFor(n),
              onOptions: () => _intentionOptions(n),
              chipLabel: !n.answered && n.showLetThemKnow(now)
                  ? AppStrings.letThemKnow
                  : null,
              onChip: _shareYouPrayed,
            ),
          ),
        if (complete && _intentions.any((Intention i) => i.answered))
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              key: const Key('answered-group'),
              tilePadding: EdgeInsets.zero,
              title: Text(
                '${AppStrings.answeredGroup} (${_intentions.where((Intention i) => i.answered).length})',
                style: AppTextStyles.labelStrong,
              ),
              children: <Widget>[
                for (final Intention n
                    in (_intentions.where((Intention i) => i.answered).toList()
                      ..sort(
                        (Intention a, Intention b) =>
                            b.answeredAt!.compareTo(a.answeredAt!),
                      )))
                  IntentionRow(
                    name: n.name,
                    litCount: n.litCount,
                    lastLit: '',
                    meta: n.addedAt == null
                        ? '${AppStrings.answeredGroup} · ${AppStrings.shortDate(n.answeredAt!)}'
                        : AppStrings.answeredMeta(
                            AppStrings.shortDate(n.addedAt!),
                            AppStrings.shortDate(n.answeredAt!),
                          ),
                    onOptions: () => _intentionOptions(n),
                  ),
              ],
            ),
          ),
        if (!complete && _intentions.any((Intention i) => i.answered))
          ListTile(
            key: const Key('answered-locked'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.lock_outline),
            title: Text(
              AppStrings.answeredGroup,
              style: AppTextStyles.labelStrong,
            ),
            subtitle: Text(S150.t('historyLock'), style: AppTextStyles.meta),
            onTap: () =>
                IntentionActions.ensureComplete(context, S150.t('historyLock')),
          ),
        _swipeHint(),
      ],
    ];
  }

  Widget _addRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _addIntention,
      child: SizedBox(
        height: AppSpacing.hitTarget,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '+  ${AppStrings.addIntention}',
            style: AppTextStyles.labelStrong.copyWith(color: AppColors.gilt),
          ),
        ),
      ),
    );
  }

  Widget _swipeHint() {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.gap16),
      child: SizedBox(
        width: double.infinity,
        child: Text(
          AppStrings.savedSwipeHint,
          style: AppTextStyles.meta,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _emptyState({
    required String lead,
    required String body,
    required String link,
    VoidCallback? onLink,
  }) {
    return EmptyStateBlock(
      line: lead,
      prompt: body,
      linkLabel: link,
      onLinkTap: onLink ?? _openFind,
    );
  }
}
