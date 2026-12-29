import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/entitlement.dart';
import '../core/intentions_controller.dart';
import '../core/strings_150.dart';
import '../core/strings_160.dart';
import '../data/app_analytics.dart';
import '../data/app_storage.dart';
import '../data/cloud_sync.dart';
import '../data/custom_routines.dart';
import '../data/devotions.dart';
import '../data/examen.dart';
import '../data/journeys.dart';
import '../data/learn_prayers.dart';
import '../data/notification_service.dart';
import '../data/prayer_repository.dart';
import '../data/spiritual_days.dart';
import '../models/prayer.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/intention_actions.dart';
import '../widgets/practice_common.dart';
import '../widgets/primary_button.dart';

void _reschedule(DateTime? now) =>
    unawaited(NotificationService.instance.reschedule(now: now));

String _schedule(BuildContext context, CustomRoutine r) {
  final List<String> out = <String>[
    S160.t('steps', <Object>[r.steps.length]),
  ];
  if (r.minute != null) {
    out.add(IntentionActions.time(context, r.minute!));
    out.add(
      r.weekdays.length == 7
          ? S160.t('everyDay')
          : <String>[
              for (int d = 1; d <= 7; d++)
                if (r.weekdays.contains(d)) _weekday(context, d),
            ].join(', '),
    );
  }
  return out.join(' · ');
}

String _weekday(BuildContext context, int day) =>
    MaterialLocalizations.of(context).narrowWeekdays[day % 7];

class CustomRoutinesScreen extends StatefulWidget {
  const CustomRoutinesScreen({super.key, this.now, this.focusId});
  final DateTime? now;
  final String? focusId;

  static Route<void> route({DateTime? now, String? focusId}) =>
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/my-routines'),
        builder: (_) => CustomRoutinesScreen(now: now, focusId: focusId),
      );

  @override
  State<CustomRoutinesScreen> createState() => _CustomRoutinesScreenState();
}

class _CustomRoutinesScreenState extends State<CustomRoutinesScreen> {
  late final Listenable _changes = Listenable.merge(<Listenable>[
    Entitlement.instance,
    CloudSync.instance,
  ]);

  @override
  void initState() {
    super.initState();
    _changes.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _changes.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _edit([CustomRoutine? routine]) async {
    if (routine == null &&
        CustomRoutines.all().length >= CustomRoutines.maxRoutines) {
      showAppSnackBar(context, S160.t('limit'));
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomRoutineEditor(routine: routine, now: widget.now),
      ),
    );
    _refresh();
  }

  Future<void> _play(CustomRoutine r) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomRoutinePlayer(id: r.id, now: widget.now),
      ),
    );
    _refresh();
  }

  Future<void> _delete(CustomRoutine r) async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: Text(S160.t('deleteRoutine')),
        content: Text(r.title),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(S160.t('cancel')),
          ),
          TextButton(
            key: const Key('custom-delete-confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(S160.t('delete')),
          ),
        ],
      ),
    );
    if (yes != true) return;
    CustomRoutines.delete(r.id);
    _reschedule(widget.now);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final bool complete = PracticeCommon.complete;
    final List<CustomRoutine> list = CustomRoutines.all();
    final int focus = list.indexWhere(
      (CustomRoutine r) => r.id == widget.focusId,
    );
    if (focus > 0) list.insert(0, list.removeAt(focus));
    final Map<String, String> completed = CustomRoutines.completed();
    final String today = SpiritualDays.dayKey(widget.now ?? DateTime.now());
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: PracticeCommon.bar(S160.t('routines')),
      body: SafeArea(
        child: ListView(
          key: const Key('custom-routines-list'),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: <Widget>[
            Text(
              complete ? S160.t('routinesIntro') : S160.t('routinesLock'),
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 20),
            if (complete)
              PrimaryButton(
                key: const Key('custom-new'),
                label: S160.t('newRoutine'),
                expand: true,
                onPressed: () => _edit(),
              )
            else
              PrimaryButton(
                key: const Key('custom-unlock'),
                label: S160.t('unlock'),
                expand: true,
                onPressed: () async {
                  await PracticeCommon.unlock(context, S160.t('routinesLock'));
                  _refresh();
                },
              ),
            const SizedBox(height: 20),
            for (final CustomRoutine r in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  key: Key('custom-routine-${r.id}'),
                  onTap: complete ? () => _play(r) : null,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(r.title, style: AppTextStyles.labelStrong),
                            const SizedBox(height: 4),
                            Text(
                              _schedule(context, r),
                              style: AppTextStyles.secondary,
                            ),
                            if (completed[r.id] == today)
                              Text(
                                S160.t('completedToday'),
                                style: AppTextStyles.meta,
                              ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        key: Key('custom-menu-${r.id}'),
                        tooltip: S160.t('options'),
                        onSelected: (String v) {
                          if (v == 'edit') {
                            _edit(r);
                          } else {
                            _delete(r);
                          }
                        },
                        itemBuilder: (_) => <PopupMenuEntry<String>>[
                          if (complete)
                            PopupMenuItem<String>(
                              value: 'edit',
                              child: Text(S160.t('edit')),
                            ),
                          PopupMenuItem<String>(
                            value: 'delete',
                            child: Text(S160.t('delete')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CustomRoutineEditor extends StatefulWidget {
  const CustomRoutineEditor({super.key, this.routine, this.now});
  final CustomRoutine? routine;
  final DateTime? now;

  @override
  State<CustomRoutineEditor> createState() => _CustomRoutineEditorState();
}

class _CustomRoutineEditorState extends State<CustomRoutineEditor> {
  late final TextEditingController _name = TextEditingController(
    text: widget.routine?.name ?? '',
  );
  late final List<CustomStep> _steps = <CustomStep>[...?widget.routine?.steps];
  late int? _minute = widget.routine?.minute;
  late bool _reminder = widget.routine?.reminder ?? false;
  late final Set<int> _days = <int>{
    ...?widget.routine?.weekdays,
    if (widget.routine == null) ...<int>[1, 2, 3, 4, 5, 6, 7],
  };
  late final String _initial;
  late final String _id = widget.routine?.id ?? CustomRoutines.newId();
  late final int _created =
      widget.routine?.created ?? DateTime.now().millisecondsSinceEpoch;
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _initial = jsonEncode(_draft().toJson());
    _name.addListener(_changed);
    Entitlement.instance.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    Entitlement.instance.removeListener(_changed);
    _name.dispose();
    super.dispose();
  }

  CustomRoutine _draft() => CustomRoutine(
    id: _id,
    name: _name.text.trim(),
    steps: List<CustomStep>.unmodifiable(_steps),
    created: _created,
    minute: _minute,
    reminder: _reminder && _minute != null,
    weekdays: Set<int>.of(_days),
  );

  bool get _dirty => !_saved && jsonEncode(_draft().toJson()) != _initial;

  Future<void> _leave() async {
    if (_saving) return;
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: Text(S160.t('discard')),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(S160.t('keepEditing')),
          ),
          TextButton(
            key: const Key('custom-discard'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(S160.t('discardYes')),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      setState(() => _saved = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    }
  }

  Future<void> _add() async {
    FocusScope.of(context).unfocus();
    if (_steps.length >= CustomRoutines.maxSteps) {
      showAppSnackBar(context, S160.t('limit'));
      return;
    }
    final CustomStep? step = await Navigator.of(context).push<CustomStep>(
      MaterialPageRoute<CustomStep>(
        builder: (_) => CustomStepPicker(now: widget.now),
      ),
    );
    if (step != null && mounted) setState(() => _steps.add(step));
  }

  void _move(int from, int to) {
    if (to < 0 || to >= _steps.length) return;
    setState(() {
      final CustomStep s = _steps.removeAt(from);
      _steps.insert(to, s);
    });
  }

  Future<void> _time() async {
    final int? m = await PracticeCommon.pickTime(context, _minute ?? 8 * 60);
    if (m != null && mounted) setState(() => _minute = m);
  }

  Future<void> _save() async {
    if (_saving || !PracticeCommon.complete) return;
    if (_steps.isEmpty) {
      showAppSnackBar(context, S160.t('needSteps'));
      return;
    }
    setState(() => _saving = true);
    CustomRoutine draft = _draft();
    final CustomRoutine? before = CustomRoutines.byId(_id);
    final bool newReminder =
        draft.reminder &&
        (before == null || !before.reminder || before.minute != draft.minute);
    if (newReminder && !await IntentionActions.requestPermission(context)) {
      draft = draft.copyWith(reminder: false);
    }
    if (!mounted) return;
    if (!PracticeCommon.complete) {
      setState(() => _saving = false);
      return;
    }
    if (!CustomRoutines.save(draft)) {
      setState(() => _saving = false);
      showAppSnackBar(context, S160.t('limit'));
      return;
    }
    AppAnalytics.track('custom_routine_saved', AnalyticsCategory.engagement);
    _reschedule(widget.now);
    if (draft.reminder && draft.minute != null) {
      IntentionActions.notice(context, draft.minute!);
    }
    setState(() {
      _saving = false;
      _saved = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<String> fullDays = <String>[
      for (int d = 1; d <= 7; d++)
        MaterialLocalizations.of(context).narrowWeekdays[d % 7],
    ];
    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) unawaited(_leave());
      },
      child: Scaffold(
        backgroundColor: AppColors.paper,
        appBar: PracticeCommon.bar(
          S160.t(widget.routine == null ? 'newRoutine' : 'editRoutine'),
        ),
        body: SafeArea(
          child: Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  key: const Key('custom-editor-list'),
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  children: <Widget>[
                    TextField(
                      key: const Key('custom-name'),
                      controller: _name,
                      maxLength: CustomRoutines.maxName,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(labelText: S160.t('name')),
                    ),
                    const SizedBox(height: 8),
                    for (int i = 0; i < _steps.length; i++)
                      Container(
                        key: ValueKey<String>('custom-edit-$i'),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.hairline),
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                '${i + 1}.  ${CustomRoutines.title(_steps[i])}',
                                style: AppTextStyles.body,
                              ),
                            ),
                            PopupMenuButton<String>(
                              key: Key('custom-step-menu-$i'),
                              tooltip: S160.t('options'),
                              onSelected: (String v) {
                                if (v == 'up') _move(i, i - 1);
                                if (v == 'down') _move(i, i + 1);
                                if (v == 'remove') {
                                  setState(() => _steps.removeAt(i));
                                }
                              },
                              itemBuilder: (_) => <PopupMenuEntry<String>>[
                                if (i > 0)
                                  PopupMenuItem<String>(
                                    key: Key('custom-up-$i'),
                                    value: 'up',
                                    child: Text(S160.t('moveUp')),
                                  ),
                                if (i < _steps.length - 1)
                                  PopupMenuItem<String>(
                                    key: Key('custom-down-$i'),
                                    value: 'down',
                                    child: Text(S160.t('moveDown')),
                                  ),
                                PopupMenuItem<String>(
                                  key: Key('custom-remove-$i'),
                                  value: 'remove',
                                  child: Text(S160.t('removeStep')),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: const Key('custom-add'),
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: _add,
                        icon: const Icon(Icons.add),
                        label: Text(S160.t('addStep')),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              TextButton.icon(
                                key: const Key('custom-time'),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                ),
                                onPressed: _saving ? null : _time,
                                icon: const Icon(Icons.schedule),
                                label: Text(
                                  _minute == null
                                      ? S160.t('addTime')
                                      : S160.t('routineTime', <Object>[
                                          IntentionActions.time(
                                            context,
                                            _minute!,
                                          ),
                                        ]),
                                ),
                              ),
                              if (_minute != null)
                                TextButton(
                                  key: const Key('custom-remove-time'),
                                  onPressed: _saving
                                      ? null
                                      : () => setState(() {
                                          _minute = null;
                                          _reminder = false;
                                        }),
                                  child: Text(S160.t('removeTime')),
                                ),
                            ],
                          ),
                          if (_minute != null) ...<Widget>[
                            const SizedBox(height: 8),
                            Text(S160.t('days'), style: AppTextStyles.label),
                            Wrap(
                              spacing: 6,
                              runSpacing: 2,
                              children: <Widget>[
                                for (int d = 1; d <= 7; d++)
                                  FilterChip(
                                    key: Key('custom-day-$d'),
                                    tooltip: MaterialLocalizations.of(
                                      context,
                                    ).formatFullDate(DateTime(2027, 1, 3 + d)),
                                    label: Text(fullDays[d - 1]),
                                    selected: _days.contains(d),
                                    showCheckmark: false,
                                    onSelected: (bool on) => setState(() {
                                      if (on) {
                                        _days.add(d);
                                      } else if (_days.length > 1) {
                                        _days.remove(d);
                                      }
                                    }),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    S160.t('reminder'),
                                    style: AppTextStyles.labelStrong,
                                  ),
                                ),
                                Switch(
                                  key: const Key('custom-reminder'),
                                  value: _reminder,
                                  onChanged: _saving
                                      ? null
                                      : (bool v) =>
                                            setState(() => _reminder = v),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: PrimaryButton(
                  key: const Key('custom-save'),
                  label: S160.t('save'),
                  expand: true,
                  onPressed: _saving || _steps.isEmpty ? null : _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomStepPicker extends StatefulWidget {
  const CustomStepPicker({super.key, this.now});
  final DateTime? now;

  @override
  State<CustomStepPicker> createState() => _CustomStepPickerState();
}

class _CustomStepPickerState extends State<CustomStepPicker> {
  int _category = 0;
  String _query = '';
  bool _loadingDevotions = false;

  @override
  void initState() {
    super.initState();
    if (Devotions.all.isEmpty) {
      _loadingDevotions = true;
      unawaited(
        Devotions.load().whenComplete(() {
          if (mounted) setState(() => _loadingDevotions = false);
        }),
      );
    }
  }

  List<CustomStep> _items() {
    final DateTime now = widget.now ?? DateTime.now();
    switch (_category) {
      case 0:
        final List<LearnPrayer> ordered = LearnPrayers.all();
        final Map<String, Prayer> byPayload = <String, Prayer>{
          for (final Prayer p in LearnPrayers.prayers())
            PrayerRepository.payloadFor(p): p,
        };
        final bool book = byPayload.keys.any(
          (String k) => k.startsWith(PrayerRepository.bookPayloadPrefix),
        );
        final List<CustomStep> out = <CustomStep>[];
        for (final LearnPrayer l in ordered) {
          final List<String>? e = LearnPrayers.essentials[l.id];
          final String ref = e == null
              ? l.id
              : book
              ? PrayerRepository.bookPayloadPrefix + e[0]
              : PrayerRepository.originalPayloadPrefix + e[1];
          if (byPayload.containsKey(ref)) {
            out.add(CustomStep(CustomStepKind.prayer, ref));
          }
        }
        return out;
      case 1:
        return <CustomStep>[
          for (final JourneyDefinition d in Journeys.registered)
            if (d.id != 'lent' && !d.isHidden(now) && !d.isAfterEnd(now))
              CustomStep(CustomStepKind.journey, d.id),
          for (final Devotion d in Devotions.ofKind(DevotionKind.novena))
            CustomStep(CustomStepKind.devotion, d.id),
        ];
      case 2:
        return <CustomStep>[
          for (final Devotion d in Devotions.all)
            if (d.kind != DevotionKind.novena)
              CustomStep(CustomStepKind.devotion, d.id),
        ];
      default:
        final DateTime at = now;
        final JourneyDefinition? lent = Journeys.byId('lent');
        return <CustomStep>[
          const CustomStep(CustomStepKind.examen),
          const CustomStep(CustomStepKind.decade),
          const CustomStep(CustomStepKind.intentions),
          const CustomStep(CustomStepKind.silence),
          if (lent != null &&
              !lent.isBeforeStart(at) &&
              !lent.isAfterEnd(at) &&
              !lent.isHidden(at))
            CustomStep(CustomStepKind.journey, lent.id),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final String q = _query.trim().toLowerCase();
    final List<CustomStep> items = <CustomStep>[
      for (final CustomStep s in _items())
        if (q.isEmpty || CustomRoutines.title(s).toLowerCase().contains(q)) s,
    ];
    const List<String> categories = <String>[
      'prayers',
      'novenas',
      'devotions',
      'other',
    ];
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: PracticeCommon.bar(S160.t('addStep')),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: <Widget>[
                      for (int i = 0; i < categories.length; i++)
                        ChoiceChip(
                          key: Key('custom-category-${categories[i]}'),
                          label: Text(S160.t(categories[i])),
                          selected: _category == i,
                          onSelected: (_) => setState(() => _category = i),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('custom-search'),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: S160.t('learnSearch'),
                    ),
                    onChanged: (String v) => setState(() => _query = v),
                  ),
                ],
              ),
            ),
            if (_loadingDevotions && (_category == 1 || _category == 2))
              const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: items.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        S160.t('noResults'),
                        style: AppTextStyles.secondary,
                      ),
                    )
                  : ListView.builder(
                      key: const Key('custom-picker-list'),
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                      itemCount: items.length,
                      itemBuilder: (BuildContext context, int i) {
                        final CustomStep s = items[i];
                        return ListTile(
                          key: Key('custom-pick-${s.kind.name}-${s.ref}'),
                          title: Text(
                            CustomRoutines.title(s),
                            style: AppTextStyles.body,
                          ),
                          trailing: const Icon(Icons.add),
                          onTap: () => Navigator.of(context).pop(s),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayerPart {
  const _PlayerPart(this.step, this.part);
  final int step;
  final CustomPart part;
}

class CustomRoutinePlayerRoute {
  const CustomRoutinePlayerRoute._();

  static Route<void> route(String id) {
    if (CustomRoutines.byId(id) == null) return CustomRoutinesScreen.route();
    return MaterialPageRoute<void>(
      settings: const RouteSettings(name: '/my-routines/pray'),
      builder: (_) => CustomRoutinePlayer(id: id),
    );
  }
}

class CustomRoutinePlayer extends StatefulWidget {
  const CustomRoutinePlayer({super.key, required this.id, this.now});
  final String id;
  final DateTime? now;

  @override
  State<CustomRoutinePlayer> createState() => _CustomRoutinePlayerState();
}

class _CustomRoutinePlayerState extends State<CustomRoutinePlayer> {
  final ScrollController _scroll = ScrollController();
  List<_PlayerPart> _parts = <_PlayerPart>[];
  CustomRoutine? _routine;
  int _index = 0;
  bool _started = false;
  bool _loaded = false;

  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _routine = CustomRoutines.byId(widget.id);
    Entitlement.instance.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    Entitlement.instance.removeListener(_changed);
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _begin() async {
    final CustomRoutine? r = CustomRoutines.byId(widget.id);
    if (r == null) return;
    if (r.steps.any((CustomStep s) => s.kind == CustomStepKind.devotion) &&
        Devotions.all.isEmpty) {
      await Devotions.load();
      if (!mounted) return;
    }
    final List<String> controller = CustomRoutines.openIntentions(
      IntentionsScope.of(context).items,
    );
    final List<String> intentions = controller.isNotEmpty
        ? controller
        : CustomRoutines.openIntentions(AppStorage.loadIntentions());
    final List<_PlayerPart> parts = <_PlayerPart>[];
    for (int i = 0; i < r.steps.length; i++) {
      for (final CustomPart p in CustomRoutines.parts(
        r.steps[i],
        _now,
        intentions: intentions,
      )) {
        parts.add(_PlayerPart(i, p));
      }
    }
    AppAnalytics.track('custom_routine_start', AnalyticsCategory.engagement);
    setState(() {
      _routine = r;
      _parts = parts;
      _index = 0;
      _started = true;
      _loaded = true;
    });
  }

  void _top() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  final Map<String, String> _intentions = <String, String>{};

  bool _needsIntention(CustomPart p) {
    final JourneyDefinition? d = Journeys.byId(p.journeyId);
    if (d == null || !d.needsOption || p.journeyDay == null) return false;
    final JourneyProgress? existing = Journeys.progress(d.id);
    return existing == null ||
        (existing.isComplete(d) &&
            !existing.prayedOn(_now) &&
            !d.calendarBased);
  }

  String _intentionFor(JourneyDefinition d) {
    final String? chosen = _intentions[d.id];
    if (chosen != null) return chosen;
    for (final JourneyOption o in d.options) {
      if (o.id == 'guidance') return o.id;
    }
    return d.options.first.id;
  }

  void _next() {
    if (!_loaded || _index >= _parts.length || !PracticeCommon.complete) {
      return;
    }
    final DateTime now = _now;
    final CustomPart p = _parts[_index].part;
    if (p.journeyId != null && p.journeyDay != null) {
      final String id = p.journeyId!;
      final JourneyDefinition? d = Journeys.byId(id);
      final JourneyProgress? existing = Journeys.progress(id);
      if (d != null &&
          (existing == null ||
              (existing.isComplete(d) && !existing.prayedOn(now)))) {
        if (existing != null && d.calendarBased) {
          // A finished calendar journey stays finished.
        } else if (d.needsOption) {
          Journeys.start(
            id,
            now: now,
            optionId: d.options.isNotEmpty ? _intentionFor(d) : null,
            remindersOn: false,
          );
        } else {
          Journeys.start(id, now: now, remindersOn: false);
        }
      }
      Journeys.markPrayed(id, now: now, day: p.journeyDay);
    }
    if (p.examenEnd) Examen.complete(now);
    final int next = _index + 1;
    if (next >= _parts.length) {
      CustomRoutines.complete(widget.id, now);
      AppAnalytics.track(
        'custom_routine_complete',
        AnalyticsCategory.engagement,
      );
      _reschedule(widget.now);
    }
    setState(() => _index = next);
    _top();
  }

  void _previous() {
    if (_index <= 0) return;
    setState(() => _index--);
    _top();
  }

  Future<void> _source(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final CustomRoutine? r = _routine;
    final bool complete = PracticeCommon.complete;
    final bool finished = _started && _index >= _parts.length;
    final _PlayerPart? current = _started && !finished ? _parts[_index] : null;

    List<Widget> content;
    Widget? button;
    if (!complete) {
      content = <Widget>[
        Text(S160.t('routinesLock'), style: AppTextStyles.body),
      ];
      button = PrimaryButton(
        label: S160.t('unlock'),
        expand: true,
        onPressed: () => PracticeCommon.unlock(context, S160.t('routinesLock')),
      );
    } else if (r == null || r.steps.isEmpty) {
      content = <Widget>[
        Text(S160.t('unavailable'), style: AppTextStyles.body),
      ];
    } else if (!_started) {
      content = <Widget>[
        for (int i = 0; i < r.steps.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              '${i + 1}.  ${CustomRoutines.title(r.steps[i])}',
              style: AppTextStyles.body,
            ),
          ),
      ];
      button = PrimaryButton(
        key: const Key('custom-begin'),
        label: S150.t('begin'),
        expand: true,
        onPressed: _begin,
      );
    } else if (finished) {
      content = <Widget>[
        const SizedBox(height: 48),
        Text(
          S160.t('routineDone'),
          key: const Key('custom-done'),
          style: AppTextStyles.prayLine,
          textAlign: TextAlign.center,
        ),
      ];
      button = PrimaryButton(
        key: const Key('custom-close'),
        label: S150.t('close'),
        expand: true,
        onPressed: () => Navigator.of(context).pop(),
      );
    } else {
      final CustomPart p = current!.part;
      final int sourceIndex = p.source == null
          ? -1
          : Examen.sources.indexWhere((ExamenSource e) => e.url == p.source);
      content = <Widget>[
        Text(
          S150.t('step', <Object>[current.step + 1, r.steps.length]),
          style: AppTextStyles.meta,
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (_index + 1) / _parts.length,
          color: AppColors.gilt,
          backgroundColor: AppColors.hairline,
          minHeight: 3,
        ),
        const SizedBox(height: 24),
        Text(
          p.title,
          key: const Key('custom-part-title'),
          style: AppTextStyles.title,
        ),
        if (p.subtitle.isNotEmpty) ...<Widget>[
          const SizedBox(height: 6),
          Text(p.subtitle, style: AppTextStyles.secondary),
        ],
        const SizedBox(height: 16),
        Text(
          p.text,
          key: const Key('custom-part-text'),
          style: AppTextStyles.prayerBody,
        ),
        if (_needsIntention(p)) ...<Widget>[
          const SizedBox(height: 20),
          Text(
            JourneyText.resolve(
                  Journeys.byId(p.journeyId)!.optionPrompt,
                ).isEmpty
                ? S150.t('yourIntentions')
                : JourneyText.resolve(Journeys.byId(p.journeyId)!.optionPrompt),
            style: AppTextStyles.labelStrong,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              for (final JourneyOption o in Journeys.byId(p.journeyId)!.options)
                ChoiceChip(
                  key: Key('custom-intention-${o.id}'),
                  label: Text(JourneyText.resolve(o.label)),
                  selected: _intentionFor(Journeys.byId(p.journeyId)!) == o.id,
                  onSelected: (_) =>
                      setState(() => _intentions[p.journeyId!] = o.id),
                ),
            ],
          ),
        ],
        if (p.quote.isNotEmpty) ...<Widget>[
          const SizedBox(height: 24),
          Text(
            '“${p.quote}”',
            style: AppTextStyles.secondary.copyWith(
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
        if (p.source != null && p.source!.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              onPressed: () => _source(p.source!),
              child: Text(
                p.quote.isNotEmpty && sourceIndex >= 0
                    ? '${S150.t('catechism')} ${Examen.sources[sourceIndex].paragraph}'
                    : Uri.tryParse(p.source!)?.host ?? p.source!,
                style: AppTextStyles.label.copyWith(
                  color: AppColors.gilt,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
      ];
      final bool last = _index == _parts.length - 1;
      button = PrimaryButton(
        key: const Key('custom-next'),
        label: S150.t(last ? 'finish' : 'next'),
        expand: true,
        onPressed: _next,
      );
    }

    return PopScope(
      canPop: !_started || finished || _index == 0 || !complete,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) _previous();
      },
      child: Scaffold(
        backgroundColor: AppColors.paper,
        appBar: PracticeCommon.bar(r?.title ?? S160.t('routines')),
        body: SafeArea(
          child: Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  children: content,
                ),
              ),
              if (button != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Row(
                    children: <Widget>[
                      if (complete &&
                          current != null &&
                          _index > 0) ...<Widget>[
                        IconButton(
                          key: const Key('custom-previous'),
                          tooltip: S150.t('previous'),
                          onPressed: _previous,
                          icon: const Icon(Icons.arrow_back),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(child: button),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
