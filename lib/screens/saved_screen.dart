import 'package:flutter/material.dart';

import '../core/entitlement.dart';
import '../data/free_tier.dart';
import '../widgets/paywall_sheet.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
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
import '../widgets/saved_prayer_row.dart';
import '../widgets/season_ribbon.dart';
import '../widgets/swipe_to_remove.dart';
import 'candle_screen.dart';
import 'find_screen.dart';
import 'main_shell.dart';
import 'prayer_detail_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  /// Deep links ask for a segment here: 0 prayers, 1 intentions.
  static final ValueNotifier<int?> segmentRequest = ValueNotifier<int?>(null);

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  static const int _segPrayers = 0;

  int _segment = _segPrayers;

  @override
  void initState() {
    super.initState();
    SavedScreen.segmentRequest.addListener(_onSegmentRequest);
    _onSegmentRequest();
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
    SavedScreen.segmentRequest.removeListener(_onSegmentRequest);
    _listening?.removeListener(_onSavedChanged);
    _listeningIntentions?.removeListener(_onSavedChanged);
    super.dispose();
  }

  IntentionsController get _intentionStore => IntentionsScope.of(context);

  IntentionsController? _listeningIntentions;

  List<Intention> get _intentions => _intentionStore.items;

  bool get _onPrayers => _segment == _segPrayers;

  Future<void> _addIntention() async {
    if (!FreeTier.canAddIntention(
      current: _intentions.length,
      complete: Entitlement.instance.isComplete,
    )) {
      await PaywallSheet.show(context, leadBody: AppStrings.secondIntentionPrompt);
      if (!mounted || !Entitlement.instance.isComplete) return;
    }
    final String? typed = await AddIntentionDialog.show(context);
    if (typed == null || !mounted) return;
    _intentionStore.add(typed);
  }

  void _lightFor(Intention intention) {
    _intentionStore.light(intention.name);
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(CandleScreen.route(intention.name));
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
          content: Text(
            'Kept on this device (${saved.category}). '
            'This title is not in the current library, so it was not removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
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
                        Text(AppStrings.savedTitle, style: AppTextStyles.title),
                        const SizedBox(height: AppSpacing.gap16),
                        ...<Widget>[
                          AppSegmentedControl(
                            labels: const <String>[
                              AppStrings.segPrayers,
                              AppStrings.segIntentions,
                            ],
                            selectedIndex: _segment,
                            onChanged: (int i) => setState(() => _segment = i),
                          ),
                          const SizedBox(height: AppSpacing.gap16),
                        ],
                        ..._onPrayers ? _prayerList() : _intentionList(),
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

  List<Widget> _prayerList() {
    if (_prayers.isEmpty) {
      return <Widget>[
        _emptyState(
          lead: AppStrings.emptyPrayersLead,
          body: AppStrings.emptyPrayersBody,
          link: AppStrings.emptyPrayersLink,
        ),
      ];
    }

    return <Widget>[
      for (int i = 0; i < _prayers.length; i++) _savedRow(_prayers[i], i),
      _swipeHint(),
    ];
  }

  List<Widget> _intentionList() {
    final DateTime now = DateTime.now();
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
        for (final Intention n in _intentions)
          SwipeToRemove(
            itemKey: n.name,
            onRemoved: () => _intentionStore.remove(n.name),
            child: IntentionRow(
              name: n.name,
              litCount: n.litCount,
              lastLit: AppStrings.lastLitLabel(n.lastLitAt, now),
              onTap: () => _lightFor(n),
            ),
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
