import 'package:flutter/material.dart';

import '../core/liturgical_theme.dart';
import '../widgets/liturgical_look.dart';
import '../core/day_clock.dart';
import '../core/day_math.dart';
import '../core/journey_text.dart';
import '../data/journeys.dart';
import '../data/notification_service.dart';
import '../data/reminder_plan.dart';
import '../novenas/novena_catalogue.dart';
import '../core/circle_strings.dart';
import 'novena_circles_screen.dart';
import '../novenas/novena_strings.dart';
import '../widgets/app_card.dart';
import '../widgets/eyebrow_label.dart';
import 'journey_screen.dart';
import '../widgets/app_switch.dart';

class NovenaCatalogueScreen extends StatefulWidget {
  const NovenaCatalogueScreen({super.key});

  static Route<void> route() => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/journeys/catalogue'),
    builder: (_) => const NovenaCatalogueScreen(),
  );

  @override
  State<NovenaCatalogueScreen> createState() => _NovenaCatalogueScreenState();
}

class _NovenaCatalogueScreenState extends State<NovenaCatalogueScreen> {
  LiturgicalPalette get _p =>
      LiturgicalTheme.paletteFor(DayClock.instance.now());
  LookStyles get _s => LookStyles(_p);
  bool _byFeast = false;
  String? _intention;

  @override
  Widget build(BuildContext context) {
    return LookScope(
      palette: _p,
      child: Scaffold(
        backgroundColor: _p.background,
        appBar: AppBar(
          backgroundColor: _p.background,
          foregroundColor: _p.ink,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          title: Text(NovenaStrings.t('catalogue'), style: _s.heading),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListenableBuilder(
                listenable: Listenable.merge(<Listenable>[
                  Journeys.changes,
                  DayClock.instance.tick,
                ]),
                builder: (BuildContext context, _) {
                  final DateTime now = DayClock.instance.now();
                  final List<NovenaEntry> list = _byFeast
                      ? NovenaCatalogue.byFeast(now)
                      : <NovenaEntry>[
                          for (final NovenaEntry n in NovenaCatalogue.entries)
                            if (_intention == null ||
                                n.intentions.contains(_intention))
                              n,
                        ];
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    children: <Widget>[
                      SegmentedButton<bool>(
                        key: const Key('novena-browse-mode'),
                        showSelectedIcon: false,
                        segments: <ButtonSegment<bool>>[
                          ButtonSegment<bool>(
                            value: false,
                            label: Text(NovenaStrings.t('intention')),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            label: Text(NovenaStrings.t('feast')),
                          ),
                        ],
                        style: SegmentedButton.styleFrom(
                          backgroundColor: _p.card,
                          foregroundColor: _p.ink,
                          selectedBackgroundColor: _p.accent,
                          selectedForegroundColor: _p.onAccent,
                          side: BorderSide(color: _p.line),
                          textStyle: _s.label,
                        ),
                        selected: <bool>{_byFeast},
                        onSelectionChanged: (Set<bool> s) =>
                            setState(() => _byFeast = s.single),
                      ),
                      const SizedBox(height: 12),
                      if (!_byFeast) ...<Widget>[
                        DropdownButtonFormField<String>(
                          key: const Key('novena-intention'),
                          initialValue: _intention ?? '',
                          isExpanded: true,
                          style: _s.body,
                          dropdownColor: _p.card,
                          iconEnabledColor: _p.muted,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          items: <DropdownMenuItem<String>>[
                            DropdownMenuItem<String>(
                              value: '',
                              child: Text(NovenaStrings.t('all')),
                            ),
                            for (final String i in NovenaCatalogue.intentions)
                              DropdownMenuItem<String>(
                                value: i,
                                child: Text(NovenaStrings.t(i)),
                              ),
                          ],
                          onChanged: (String? v) => setState(
                            () =>
                                _intention = v == null || v.isEmpty ? null : v,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      const SizedBox(height: 4),
                      LookGroup(
                        palette: _p,
                        children: <Widget>[
                          LookRow(
                            key: const Key('novena-circles-row'),
                            palette: _p,
                            title: CircleStrings.t('title'),
                            subtitle: CircleStrings.t('rowSub'),
                            onTap: () => Navigator.of(
                              context,
                            ).push(NovenaCirclesScreen.route()),
                          ),
                          NovenaFeastReminderSwitch(
                            key: const Key('novena-all-feast-reminders'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final NovenaEntry n in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _entry(context, n, now),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _entry(BuildContext context, NovenaEntry n, DateTime now) {
    final JourneyProgress? p = Journeys.progress(n.journey.id);
    final NovenaFeast? f = n.feast;
    final String subtitle;
    if (_byFeast) {
      subtitle = f == null
          ? NovenaStrings.t('anytime')
          : [
              [
                NovenaStrings.t('feastDay'),
                journeyDate(f.nextFeast(now)),
              ].join(': '),
              [
                NovenaStrings.t('start'),
                journeyDate(DayMath.addDays(f.nextFeast(now), -9)),
              ].join(': '),
            ].join(String.fromCharCode(10));
    } else {
      subtitle = JourneyText.resolve(n.journey.summary);
    }
    return AppCard(
      key: Key('catalogue-${n.key}'),
      onTap: () => JourneyScreen.open(context, n.journey.id),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(JourneyText.resolve(n.journey.title), style: _s.rowTitle),
                const SizedBox(height: 4),
                Text(subtitle, style: _s.secondary),
                if (p != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    p.isComplete(n.journey)
                        ? JourneyStrings.t('completed')
                        : JourneyStrings.t('dayOf', <Object>[
                            p.displayIndex(n.journey, now) + 1,
                            n.journey.length,
                          ]),
                    style: _s.meta,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right, color: _p.muted),
        ],
      ),
    );
  }
}

class NovenaFeastReminderSwitch extends StatefulWidget {
  const NovenaFeastReminderSwitch({super.key, this.novena});

  final NovenaEntry? novena;

  @override
  State<NovenaFeastReminderSwitch> createState() =>
      _NovenaFeastReminderSwitchState();
}

class _NovenaFeastReminderSwitchState extends State<NovenaFeastReminderSwitch> {
  bool _busy = false;
  String? _error;

  Future<void> _change(bool on) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (on) {
        if (!ReminderStore.masterOn) {
          setState(() => _error = NovenaStrings.t('disabled'));
          return;
        }
        bool granted = false;
        try {
          granted = await NotificationService.instance.requestPermission();
        } catch (_) {}
        if (!granted) {
          if (mounted) setState(() => _error = NovenaStrings.t('denied'));
          return;
        }
      }
      final NovenaEntry? n = widget.novena;
      if (n == null) {
        NovenaCatalogue.setAll(on);
      } else {
        NovenaCatalogue.setReminder(n.key, on);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Journeys.changes,
      builder: (BuildContext context, _) {
        final NovenaEntry? n = widget.novena;
        final bool on = n == null
            ? NovenaCatalogue.allReminders
            : NovenaCatalogue.reminderOn(n.key);
        final LiturgicalPalette look =
            LookScope.maybeOf(context) ??
            LiturgicalTheme.paletteFor(DayClock.instance.now());
        final LookStyles styles = LookStyles(look);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            NovenaStrings.t(n == null ? 'general' : 'remind'),
                            style: styles.body.copyWith(height: 1.3),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            NovenaStrings.t('remindHelp'),
                            style: styles.meta,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppSwitch(value: on, onChanged: _busy ? null : _change),
                  ],
                ),
              ),
            ),
            if (_error != null) Text(_error!, style: styles.secondary),
          ],
        );
      },
    );
  }
}

class NovenaFeastDetails extends StatelessWidget {
  const NovenaFeastDetails({super.key, required this.novena});

  final NovenaEntry novena;

  @override
  Widget build(BuildContext context) {
    final NovenaFeast? f = novena.feast;
    if (f == null) return const SizedBox.shrink();
    final DateTime now = DayClock.instance.now();
    final LiturgicalPalette look = LiturgicalTheme.paletteFor(now);
    final LookStyles styles = LookStyles(look);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 16),
        LookGroup(
          palette: look,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                EyebrowLabel(NovenaStrings.t('feastDay')),
                const SizedBox(height: 4),
                Text(journeyDate(f.nextFeast(now)), style: styles.body),
                const SizedBox(height: 8),
                Text(
                  [
                    NovenaStrings.t('start'),
                    journeyDate(DayMath.addDays(f.nextFeast(now), -9)),
                  ].join(': '),
                  style: styles.secondary,
                ),
              ],
            ),
            NovenaFeastReminderSwitch(
              key: Key('novena-feast-reminder-${novena.key}'),
              novena: novena,
            ),
          ],
        ),
      ],
    );
  }
}
