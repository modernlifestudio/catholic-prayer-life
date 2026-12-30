import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/liturgical_theme.dart';
import '../core/app_refresh.dart';
import '../core/app_strings.dart';
import '../widgets/liturgical_look.dart';
import '../core/day_clock.dart';
import '../core/entitlement.dart';
import '../widgets/paywall_sheet.dart';
import '../core/day_math.dart';
import '../core/journey_text.dart';
import '../data/journeys.dart';
import '../data/lent_practices.dart';
import '../widgets/lent_daily.dart';
import '../data/notification_service.dart';
import '../data/reminder_plan.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/app_switch.dart';
import '../widgets/primary_button.dart';
import 'reminders_screen.dart';
import '../novenas/novena_catalogue.dart';
import 'novena_catalogue_screen.dart';

/// Shared by every journey, so a new journey needs no new screen.
class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key, this.journeyId = Journeys.novenaId});

  final String journeyId;

  static Route<void> route([String journeyId = Journeys.novenaId]) =>
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/journeys/$journeyId'),
        builder: (_) => JourneyScreen(journeyId: journeyId),
      );

  static Future<void> open(
    BuildContext context, [
    String journeyId = Journeys.novenaId,
  ]) => Navigator.of(context, rootNavigator: true).push(route(journeyId));

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

String journeyDate(DateTime date) => AppStrings.dayLabel(date);

class _JourneyScreenState extends State<JourneyScreen> {
  static const String _own = '__own__';

  final TextEditingController _custom = TextEditingController();
  final ScrollController _scroll = ScrollController();
  String? _choice;
  bool _restarting = false;
  bool _newReminders = false;
  bool _reminderTouched = false;
  bool _denied = false;
  bool _busy = false;

  late final Listenable _listen = Listenable.merge(<Listenable>[
    Journeys.changes,
    DayClock.instance.tick,
    AppRefresh.tick,
    Entitlement.instance,
  ]);

  LiturgicalPalette get _p =>
      LiturgicalTheme.paletteFor(DayClock.instance.now());
  LookStyles get _s => LookStyles(_p);

  JourneyDefinition get d => Journeys.byId(widget.journeyId)!;
  String _t(String key, [List<Object> args = const <Object>[]]) =>
      JourneyStrings.t(key, args);

  @override
  void initState() {
    super.initState();
    _listen.addListener(_redraw);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Journeys.focus(widget.journeyId);
    });
    unawaited(_loadPermission());
  }

  Future<void> _loadPermission() async {
    bool granted = false;
    try {
      granted = await NotificationService.instance.isPermissionGranted();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      if (!_reminderTouched) {
        _newReminders = granted && ReminderStore.masterOn;
      }
      _denied =
          !granted &&
          (_denied ||
              (Journeys.progress(widget.journeyId)?.remindersOn ?? false));
    });
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _listen.removeListener(_redraw);
    _custom.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _resetChoice() {
    _choice = null;
    _custom.clear();
  }

  Future<void> _setReminder(bool on) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _reminderTouched = true;
    });
    bool value = on;
    if (on) {
      try {
        value = await NotificationService.instance.requestPermission();
      } catch (_) {
        value = false;
      }
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _denied = on && !value;
      final JourneyProgress? p = Journeys.progress(d.id);
      if (p != null && !p.isComplete(d) && !_restarting) {
        Journeys.setReminders(d.id, value);
      } else {
        _newReminders = value;
      }
    });
  }

  bool get _canStart {
    final DateTime now = DayClock.instance.now();
    if (d.isHidden(now) || d.isAfterEnd(now)) return false;
    if (d.calendarBased && d.isLastDay(now)) return false;
    if (!d.needsOption) return true;
    if (_choice == _own) return _custom.text.trim().isNotEmpty;
    return d.option(_choice) != null;
  }

  void _start() {
    if (!_canStart || _busy) return;
    FocusScope.of(context).unfocus();
    final bool started = Journeys.start(
      d.id,
      optionId: _choice == _own ? null : _choice,
      customText: _choice == _own ? _custom.text : null,
      remindersOn: _newReminders,
    );
    if (!started) return;
    setState(() {
      _restarting = false;
      _resetChoice();
    });
    _toTop();
  }

  Future<void> _end() async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialog) => AlertDialog(
        backgroundColor: _p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(_t('endQuestion'), style: _s.heading),
        content: Text(_t('endBody'), style: _s.body),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(_t('cancel'), style: _s.labelStrong),
          ),
          TextButton(
            key: const Key('journey-end-confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(
              _t('endConfirm'),
              style: LookText.style(13, color: _p.destructive, weight: 600),
            ),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    Journeys.end(d.id);
    setState(() {
      _restarting = false;
      _denied = false;
      _resetChoice();
    });
    _toTop();
  }

  Future<void> _openSource(JourneySource source) async {
    bool opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(source.url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!opened && mounted) showAppSnackBar(context, _t('sourceFailed'));
  }

  Widget _source(JourneySource source) {
    final String quote = JourneyText.resolve(source.quote);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (quote.isNotEmpty) Text(quote, style: _s.secondary),
        TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            alignment: Alignment.centerLeft,
            minimumSize: const Size(44, 44),
          ),
          onPressed: () => _openSource(source),
          child: Text(
            JourneyText.resolve(source.reference),
            style: _s.meta.copyWith(
              color: _p.muted,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _choiceTile(String id, String label) {
    final bool selected = _choice == id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: AppCard(
          key: Key('journey-option-${id == _own ? 'own' : id}'),
          onTap: () => setState(() => _choice = id),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 28),
            child: Row(
              children: <Widget>[
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 22,
                  color: selected ? _p.ink : _p.muted,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: _s.body)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _reminder(bool on) {
    final int minute = Journeys.reminderMinute;
    String two(int n) => n.toString().padLeft(2, '0');
    final String hours = two(minute ~/ 60);
    final String minutes = two(minute % 60);
    final String time = '$hours:$minutes';
    final bool needsNote = _denied || !ReminderStore.masterOn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    _t('reminder', <Object>[time]),
                    style: _s.body.copyWith(height: 1.3),
                  ),
                ),
                const SizedBox(width: 8),
                AppSwitch(
                  key: const Key('journey-reminder'),
                  value: on,
                  onChanged: _busy ? null : _setReminder,
                ),
              ],
            ),
          ),
        ),
        if (needsNote)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (_denied) Text(_t('denied'), style: _s.meta),
                if (!ReminderStore.masterOn) Text(_t('paused'), style: _s.meta),
              ],
            ),
          ),
        Divider(height: 1, thickness: 1, color: _p.line),
        LookRow(
          palette: _p,
          title: _t('settings'),
          onTap: () async {
            await Navigator.of(context).push(RemindersScreen.route());
            if (mounted) await _loadPermission();
          },
        ),
      ],
    );
  }

  List<Widget> _locked() => <Widget>[
    Semantics(
      header: true,
      child: Text(
        _t('lockedTitle'),
        key: const Key('journey-locked'),
        style: _s.title,
      ),
    ),
    const SizedBox(height: 12),
    Text(_t('lockedBody', <Object>[d.freeDays ?? 0]), style: _s.body),
    const SizedBox(height: 16),
    PrimaryButton(
      key: const Key('journey-unlock'),
      label: _t('unlock'),
      expand: true,
      onPressed: () async {
        await PaywallSheet.show(context);
        unawaited(NotificationService.instance.reschedule());
      },
    ),
  ];

  List<Widget> _content(JourneyDay day) => <Widget>[
    LookCard(
      palette: _p,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (day.label != null) ...<Widget>[
            Text(
              JourneyText.resolve(day.label),
              key: const Key('journey-label'),
              style: LookText.style(13, color: _p.accent, weight: 600),
            ),
            const SizedBox(height: 8),
          ],
          Semantics(
            header: true,
            child: Text(
              JourneyText.resolve(day.title),
              style: LookText.style(
                21,
                color: _p.ink,
                serifFace: true,
                weight: 500,
                height: 1.25,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (day.reflection != null) ...<Widget>[
            Text(
              JourneyText.resolve(day.reflection),
              key: const Key('journey-reflection'),
              style: _s.body,
            ),
            const SizedBox(height: 16),
          ],
          Divider(height: 1, thickness: 1, color: _p.line),
          const SizedBox(height: 12),
          Text(
            JourneyText.resolve(day.prayer),
            style: LookText.style(
              17,
              color: _p.ink,
              serifFace: true,
              height: 1.5,
            ),
          ),
        ],
      ),
    ),
  ];

  /// Before the journey is started, the daily Lent reflection still opens
  /// first, followed by the usual choice to start the journey.
  List<Widget> _lentSetup(DateTime now) {
    final List<Widget> setup = _setup(now);
    if (d.id != 'lent' || !LentPractices.inSeason(now) || d.isLastDay(now)) {
      return setup;
    }
    final JourneyDay day = LentPractices.content(now);
    return <Widget>[
      if (Journeys.isLocked(d.id, now: now))
        ..._locked()
      else ...<Widget>[
        ..._content(day),
        if (day.source != null) ...<Widget>[
          const SizedBox(height: 8),
          _source(day.source!),
        ],
      ],
      const SizedBox(height: 24),
      const Divider(),
      const SizedBox(height: 24),
      ...setup,
    ];
  }

  List<Widget> _setup(DateTime now) {
    if (d.isAfterEnd(now) || d.isHidden(now)) {
      return <Widget>[
        Text(
          d.isAfterEnd(now)
              ? _t('ended')
              : _t('begins', <Object>[journeyDate(d.availableFrom!)]),
          key: const Key('journey-status'),
          style: _s.body,
        ),
      ];
    }
    if (d.calendarBased && d.isLastDay(now)) {
      final JourneyDay rest = d.restContent(now)!;
      return <Widget>[
        if (Journeys.isLocked(d.id, now: now))
          ..._locked()
        else ...<Widget>[
          ..._content(rest),
          if (rest.source != null) _source(rest.source!),
        ],
      ];
    }
    return <Widget>[
      Text(JourneyText.resolve(d.intro), style: _s.body),
      if (d.isBeforeStart(now)) ...<Widget>[
        const SizedBox(height: 12),
        Text(
          _t('begins', <Object>[journeyDate(d.availableFrom!)]),
          style: LookText.style(12, color: _p.accent, weight: 600),
        ),
      ],
      const SizedBox(height: 24),
      if (d.optionPrompt != null) ...<Widget>[
        Semantics(
          header: true,
          child: Text(JourneyText.resolve(d.optionPrompt), style: _s.heading),
        ),
        const SizedBox(height: 12),
      ],
      for (final JourneyOption o in d.options)
        _choiceTile(o.id, JourneyText.resolve(o.label)),
      if (d.allowCustomOption) _choiceTile(_own, _t('own')),
      if (_choice == _own) ...<Widget>[
        TextField(
          key: const Key('journey-custom'),
          controller: _custom,
          maxLength: Journeys.maxCustomLength,
          minLines: 1,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          style: _s.body,
          decoration: InputDecoration(
            hintText: _t('ownHint'),
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
      ],
      if (d.needsOption) ...<Widget>[
        Text(_t('private'), style: _s.meta),
        const SizedBox(height: 16),
      ],
      LookGroup(palette: _p, children: <Widget>[_reminder(_newReminders)]),
      const SizedBox(height: 16),
      Semantics(
        button: true,
        enabled: _canStart && !_busy,
        child: PrimaryButton(
          key: const Key('journey-start'),
          label: _t('start'),
          expand: true,
          onPressed: _canStart && !_busy ? _start : null,
        ),
      ),
      if (d.source != null) ...<Widget>[
        const SizedBox(height: 16),
        LookCard(palette: _p, child: _source(d.source!)),
      ],
      if (_restarting)
        TextButton(
          onPressed: () => setState(() {
            _restarting = false;
            _resetChoice();
          }),
          child: Text(_t('cancel')),
        ),
    ];
  }

  Widget _progress(JourneyProgress p, int dayNumber) {
    final String label = _t('dayOf', <Object>[dayNumber, d.length]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, key: const Key('journey-day'), style: _s.labelStrong),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          key: const Key('journey-progress'),
          value: p.completed / d.length,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
          color: _p.accent,
          backgroundColor: _p.soft,
          semanticsLabel: label,
        ),
      ],
    );
  }

  Widget _intention(JourneyProgress p) {
    final String label = Journeys.intentionLabel(p);
    if (label.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LookCard(
        palette: _p,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              d.id == Journeys.novenaId
                  ? _t('yourIntention')
                  : JourneyText.resolve(d.optionPrompt),
              style: _s.meta.copyWith(color: _p.muted),
            ),
            const SizedBox(height: 4),
            Text(label, key: const Key('journey-intention'), style: _s.body),
          ],
        ),
      ),
    );
  }

  List<Widget> _active(JourneyProgress p, DateTime now) {
    final int index = p.displayIndex(d, now);
    final JourneyDay? rest = d.restContent(now);
    final JourneyDay day = rest ?? d.days[index];
    final bool canPray = Journeys.canPray(d.id, now: now);
    final bool prayed = p.prayedOn(now);

    String? status;
    if (d.isBeforeStart(now)) {
      status = _t('begins', <Object>[journeyDate(d.availableFrom!)]);
    } else if (prayed) {
      status = d.isRestDay(DayMath.addDays(now, 1))
          ? _t('doneToday')
          : _t('prayedToday');
    } else if (d.isRestDay(now)) {
      status = _t('rest');
    }

    final bool waiting = d.calendarBased && d.isBeforeStart(now);
    final bool locked = !waiting && Journeys.isLocked(d.id, now: now);
    DateTime nextDate = DayMath.addDays(now, 1);
    while (d.restWeekdays.length < 7 &&
        (d.isRestDay(nextDate) || d.isBeforeStart(nextDate))) {
      nextDate = DayMath.addDays(nextDate, 1);
    }
    final String intention = Journeys.intentionPrayer(p);

    return <Widget>[
      if (rest == null) _progress(p, index + 1),
      if (rest == null) const SizedBox(height: 16),
      _intention(p),
      if (locked) ..._locked() else if (!waiting) ..._content(day),
      if (!locked && !waiting && intention.isNotEmpty) ...<Widget>[
        const SizedBox(height: 16),
        Text(
          intention,
          style: LookText.style(
            17,
            color: _p.ink,
            serifFace: true,
            height: 1.5,
          ),
        ),
      ],
      if (!locked && !waiting && day.source != null) ...<Widget>[
        const SizedBox(height: 8),
        _source(day.source!),
      ],
      const SizedBox(height: 24),
      if (canPray)
        PrimaryButton(
          key: const Key('journey-prayed'),
          label: _t('prayed'),
          expand: true,
          onPressed: () => Journeys.markPrayed(d.id, day: index + 1),
        ),
      if (status != null)
        Semantics(
          liveRegion: true,
          child: LookCard(
            palette: _p,
            child: Text(
              status,
              key: const Key('journey-status'),
              style: _s.body,
            ),
          ),
        ),
      if (prayed &&
          p.completed < d.length &&
          !p.isComplete(d) &&
          !d.isAfterEnd(nextDate)) ...<Widget>[
        const SizedBox(height: 8),
        Text(
          _t(
            DayMath.daysBetween(now, nextDate) == 1 ? 'tomorrow' : 'next',
            <Object>[
              JourneyText.resolve(
                d
                    .days[d.calendarBased
                        ? d.calendarIndex(nextDate)
                        : p.completed]
                    .title,
              ),
            ],
          ),
          style: _s.secondary,
        ),
      ],
      const SizedBox(height: 24),
      LookGroup(
        palette: _p,
        children: <Widget>[
          _reminder(p.remindersOn),
          LookExpandRow(
            palette: _p,
            title: _t('about'),
            children: <Widget>[
              Text(JourneyText.resolve(d.intro), style: _s.secondary),
              if (d.source != null) _source(d.source!),
              for (final JourneySource source in d.additionalSources)
                _source(source),
              const SizedBox(height: 12),
            ],
          ),
        ],
      ),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          key: const Key('journey-end'),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(44, 44),
            foregroundColor: _p.destructive,
          ),
          onPressed: _end,
          child: Text(
            _t('end'),
            style: LookText.style(13, color: _p.destructive),
          ),
        ),
      ),
    ];
  }

  List<Widget> _completed(JourneyProgress p) => <Widget>[
    _progress(p, d.length),
    const SizedBox(height: 24),
    Align(
      alignment: Alignment.centerLeft,
      child: Icon(Icons.check_circle_outline, size: 40, color: _p.accent),
    ),
    const SizedBox(height: 16),
    Semantics(
      header: true,
      child: Text(
        _t('completed'),
        key: const Key('journey-completed'),
        style: _s.title,
      ),
    ),
    const SizedBox(height: 16),
    Text(
      JourneyText.resolve(d.completion),
      style: LookText.style(17, color: _p.ink, serifFace: true, height: 1.5),
    ),
    const SizedBox(height: 24),
    _intention(p),
    if (Navigator.of(context).canPop()) ...<Widget>[
      PrimaryButton(
        key: const Key('journey-done'),
        label: _t('done'),
        expand: true,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      const SizedBox(height: 12),
    ],
    PrimaryButton(
      key: const Key('journey-again'),
      label: _t('again'),
      quiet: true,
      expand: true,
      onPressed: () {
        setState(() {
          _restarting = true;
          _resetChoice();
        });
        _toTop();
      },
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final DateTime now = DayClock.instance.now();
    final JourneyProgress? p = Journeys.progress(d.id);
    final List<Widget> body;
    if (d.calendarBased && d.isAfterEnd(now)) {
      body = _setup(now);
    } else if (p == null || (_restarting && p.isComplete(d))) {
      body = _lentSetup(now);
    } else if (d.calendarBased &&
        (d.isLastDay(now) || (p.isComplete(d) && p.prayedOn(now)))) {
      body = _active(p, now);
    } else if (p.isComplete(d)) {
      body = _completed(p);
    } else {
      body = _active(p, now);
    }
    return LookScope(
      palette: _p,
      child: Scaffold(
        backgroundColor: _p.background,
        appBar: AppBar(
          backgroundColor: _p.background,
          foregroundColor: _p.ink,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(JourneyText.resolve(d.title), style: _s.heading),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SingleChildScrollView(
                controller: _scroll,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ...body,
                    if (d.id == 'lent') const LentPracticesTracker(),
                    if (NovenaCatalogue.forJourney(d.id)
                        case final NovenaEntry n)
                      NovenaFeastDetails(novena: n),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
