import 'dart:async';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/circle_strings.dart';
import '../core/day_clock.dart';
import '../core/entitlement.dart';
import '../data/journeys.dart';
import '../data/notification_service.dart';
import '../data/novena_circles.dart';
import '../novenas/novena_catalogue.dart';
import '../v12/hubs.dart';
import '../widgets/list_row.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/primary_button.dart';
import 'journey_screen.dart';

String circleNovenaTitle(String id) {
  final JourneyDefinition? d = Journeys.byId(id);
  return d == null ? CircleStrings.t('novena') : JourneyText.resolve(d.title);
}

String circleErrorText(Object e) {
  if (e is! CircleException) return CircleStrings.t('error');
  return switch (e.error) {
    CircleError.network => CircleStrings.t('offline'),
    CircleError.notFound || CircleError.notMember => CircleStrings.t('gone'),
    CircleError.full => CircleStrings.t('full'),
    CircleError.badName => CircleStrings.t('badName'),
    CircleError.badCode => CircleStrings.t('badCode'),
    CircleError.server => CircleStrings.t('error'),
  };
}

/// Novena Circles: your circles, start one, or join one with a code.
class NovenaCirclesScreen extends StatefulWidget {
  const NovenaCirclesScreen({super.key, this.joinCode, this.now});

  /// A code from an invite link, which opens the join form.
  final String? joinCode;
  final DateTime? now;

  static Route<void> route({String? joinCode}) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/circle'),
    builder: (_) => NovenaCirclesScreen(joinCode: joinCode),
  );

  @override
  State<NovenaCirclesScreen> createState() => _NovenaCirclesScreenState();
}

class _NovenaCirclesScreenState extends State<NovenaCirclesScreen> {
  @override
  void initState() {
    super.initState();
    final String? code = widget.joinCode;
    if (code != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final CircleMembership? existing = NovenaCircles.membership(code);
        if (existing != null) {
          Navigator.of(context).push(CircleScreen.route(code));
        } else {
          Navigator.of(context).push(CircleJoinScreen.route(code: code));
        }
      });
    }
    unawaited(_refreshAll());
  }

  Future<void> _refreshAll() async {
    for (final CircleMembership m in NovenaCircles.all()) {
      try {
        await NovenaCircles.refresh(m.code);
      } catch (_) {
        // Keep the last saved copy.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        NovenaCircles.changes,
        Entitlement.instance,
      ]),
      builder: (BuildContext context, _) {
        final List<CircleMembership> circles = NovenaCircles.all();
        final bool canHost = NovenaCircles.canHost;
        final DateTime now = widget.now ?? DayClock.instance.now();
        return V12Page(
          title: CircleStrings.t('title'),
          listKey: const Key('circles-list'),
          children: <Widget>[
            Text(CircleStrings.t('intro'), style: AppTextStyles.body),
            const SizedBox(height: 16),
            PrimaryButton(
              key: const Key('circle-start'),
              label: CircleStrings.t('start'),
              expand: true,
              onPressed: () async {
                if (!canHost) {
                  await PaywallSheet.show(
                    context,
                    leadBody: CircleStrings.t('startLocked'),
                  );
                  return;
                }
                await Navigator.of(context).push(CircleCreateScreen.route());
              },
            ),
            if (!canHost)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  CircleStrings.t('startLocked'),
                  key: const Key('circle-start-locked'),
                  style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
                ),
              ),
            const SizedBox(height: 8),
            PrimaryButton(
              key: const Key('circle-join'),
              label: CircleStrings.t('join'),
              quiet: true,
              expand: true,
              onPressed: () =>
                  Navigator.of(context).push(CircleJoinScreen.route()),
            ),
            GroupLabel(CircleStrings.t('yourCircles')),
            if (circles.isEmpty)
              Text(
                CircleStrings.t('none'),
                key: const Key('circles-none'),
                style: AppTextStyles.body,
              ),
            for (final CircleMembership m in circles)
              ListRow(
                key: Key('circle-row-${m.code}'),
                title: circleNovenaTitle(m.cached?.novenaId ?? ''),
                subtitle: m.cached == null
                    ? m.code
                    : m.cached!.finished(now)
                    ? CircleStrings.t('finished')
                    : CircleStrings.t('day', <Object>[
                        m.cached!.dayOn(now),
                        CircleState.length,
                      ]),
                onTap: () =>
                    Navigator.of(context).push(CircleScreen.route(m.code)),
              ),
            const SizedBox(height: 24),
            Text(
              CircleStrings.t('privacy'),
              style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
            ),
          ],
        );
      },
    );
  }
}

Widget _nameField(TextEditingController c) => TextField(
  key: const Key('circle-name'),
  controller: c,
  textCapitalization: TextCapitalization.words,
  maxLength: NovenaCircles.maxName,
  decoration: InputDecoration(
    labelText: CircleStrings.t('name'),
    helperText: CircleStrings.t('nameHelp'),
    counterText: '',
  ),
);

/// Start a circle for a novena. Only reachable with paid access.
class CircleCreateScreen extends StatefulWidget {
  const CircleCreateScreen({super.key, this.novenaId});

  final String? novenaId;

  static Route<void> route({String? novenaId}) => MaterialPageRoute<void>(
    builder: (_) => CircleCreateScreen(novenaId: novenaId),
  );

  @override
  State<CircleCreateScreen> createState() => _CircleCreateScreenState();
}

class _CircleCreateScreenState extends State<CircleCreateScreen> {
  late final TextEditingController _name = TextEditingController(
    text: NovenaCircles.savedName() ?? '',
  );
  late String _novena = widget.novenaId ?? Journeys.novenaId;
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!NovenaCircles.validName(_name.text)) {
      setState(() => _message = CircleStrings.t('badName'));
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final CircleMembership m = await NovenaCircles.create(
        novenaId: _novena,
        name: _name.text,
        now: DayClock.instance.now(),
      );
      unawaited(NotificationService.instance.reschedule());
      if (!mounted) return;
      Navigator.of(context).pushReplacement(CircleScreen.route(m.code));
    } catch (e) {
      if (mounted) setState(() => _message = circleErrorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> ids = <String>[
      Journeys.novenaId,
      for (final NovenaEntry n in NovenaCatalogue.entries) n.journey.id,
    ];
    if (!ids.contains(_novena)) _novena = Journeys.novenaId;
    return V12Page(
      title: CircleStrings.t('start'),
      children: <Widget>[
        DropdownButtonFormField<String>(
          key: const Key('circle-novena'),
          initialValue: _novena,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: CircleStrings.t('novena'),
            border: const OutlineInputBorder(),
          ),
          items: <DropdownMenuItem<String>>[
            for (final String id in ids)
              DropdownMenuItem<String>(
                value: id,
                child: Text(
                  circleNovenaTitle(id),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (String? v) => setState(() => _novena = v ?? _novena),
        ),
        const SizedBox(height: 16),
        _nameField(_name),
        const SizedBox(height: 16),
        PrimaryButton(
          key: const Key('circle-create'),
          label: CircleStrings.t('createButton'),
          expand: true,
          onPressed: _busy ? null : _create,
        ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _message!,
              key: const Key('circle-message'),
              style: AppTextStyles.body,
            ),
          ),
        const SizedBox(height: 24),
        Text(
          CircleStrings.t('privacy'),
          style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
        ),
      ],
    );
  }
}

/// Join a circle with a code or invite link. Free.
class CircleJoinScreen extends StatefulWidget {
  const CircleJoinScreen({super.key, this.code});

  final String? code;

  static Route<void> route({String? code}) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/circle/join'),
    builder: (_) => CircleJoinScreen(code: code),
  );

  @override
  State<CircleJoinScreen> createState() => _CircleJoinScreenState();
}

class _CircleJoinScreenState extends State<CircleJoinScreen> {
  late final TextEditingController _code = TextEditingController(
    text: widget.code ?? '',
  );
  late final TextEditingController _name = TextEditingController(
    text: NovenaCircles.savedName() ?? '',
  );
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (NovenaCircles.codeFrom(_code.text) == null) {
      setState(() => _message = CircleStrings.t('badCode'));
      return;
    }
    if (!NovenaCircles.validName(_name.text)) {
      setState(() => _message = CircleStrings.t('badName'));
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final CircleMembership m = await NovenaCircles.join(
        code: _code.text,
        name: _name.text,
      );
      unawaited(NotificationService.instance.reschedule());
      if (!mounted) return;
      Navigator.of(context).pushReplacement(CircleScreen.route(m.code));
    } catch (e) {
      if (mounted) setState(() => _message = circleErrorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return V12Page(
      title: CircleStrings.t('join'),
      children: <Widget>[
        TextField(
          key: const Key('circle-code'),
          controller: _code,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          decoration: InputDecoration(labelText: CircleStrings.t('code')),
        ),
        const SizedBox(height: 16),
        _nameField(_name),
        const SizedBox(height: 16),
        PrimaryButton(
          key: const Key('circle-join-button'),
          label: CircleStrings.t('joinButton'),
          expand: true,
          onPressed: _busy ? null : _join,
        ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _message!,
              key: const Key('circle-message'),
              style: AppTextStyles.body,
            ),
          ),
        const SizedBox(height: 24),
        Text(
          CircleStrings.t('privacy'),
          style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
        ),
      ],
    );
  }
}

/// One circle: its day, who prayed today, invite, reminder and leave.
class CircleScreen extends StatefulWidget {
  const CircleScreen({super.key, required this.code, this.now});

  final String code;
  final DateTime? now;

  static Route<void> route(String code) => MaterialPageRoute<void>(
    settings: RouteSettings(name: '/circle/${code.toLowerCase()}'),
    builder: (_) => CircleScreen(code: code),
  );

  @override
  State<CircleScreen> createState() => _CircleScreenState();
}

class _CircleScreenState extends State<CircleScreen> {
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  DateTime get _now => widget.now ?? DayClock.instance.now();

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _message = circleErrorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refresh() => _run(() async {
    await NovenaCircles.refresh(widget.code);
    await NovenaCircles.syncPrayed(widget.code, _now);
  });

  Future<void> _leave(bool host) async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        content: Text(CircleStrings.t(host ? 'closeAsk' : 'leaveAsk')),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(CircleStrings.t('cancel')),
          ),
          TextButton(
            key: const Key('circle-leave-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(CircleStrings.t(host ? 'close' : 'leave')),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await _run(() => NovenaCircles.leave(widget.code));
    unawaited(NotificationService.instance.reschedule());
    if (mounted && NovenaCircles.membership(widget.code) == null) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: NovenaCircles.changes,
      builder: (BuildContext context, _) {
        final CircleMembership? m = NovenaCircles.membership(widget.code);
        final CircleState? s = m?.cached;
        final DateTime now = _now;
        if (m == null) {
          return V12Page(
            title: CircleStrings.t('title'),
            children: <Widget>[
              Text(
                _message ?? CircleStrings.t('gone'),
                key: const Key('circle-gone'),
                style: AppTextStyles.body,
              ),
            ],
          );
        }
        final String me = NovenaCircles.deviceId();
        final bool iPrayed = s?.member(me)?.prayedOn(now) ?? false;
        final List<CircleMember> prayed =
            s?.prayedOn(now) ?? const <CircleMember>[];
        return V12Page(
          title: s == null
              ? CircleStrings.t('title')
              : circleNovenaTitle(s.novenaId),
          listKey: const Key('circle-detail'),
          children: <Widget>[
            if (s != null) ...<Widget>[
              Text(
                s.finished(now)
                    ? CircleStrings.t('finished')
                    : CircleStrings.t('day', <Object>[
                        s.dayOn(now),
                        CircleState.length,
                      ]),
                key: const Key('circle-day'),
                style: AppTextStyles.title,
              ),
              GroupLabel(CircleStrings.t('prayedToday')),
              Text(
                prayed.isEmpty
                    ? CircleStrings.t('nobody')
                    : prayed.map((CircleMember p) => p.name).join(', '),
                key: const Key('circle-prayed-today'),
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 16),
              if (!s.finished(now))
                PrimaryButton(
                  key: const Key('circle-prayed'),
                  label: CircleStrings.t(iPrayed ? 'undoPrayed' : 'iPrayed'),
                  quiet: iPrayed,
                  expand: true,
                  onPressed: _busy
                      ? null
                      : () => _run(
                          () => NovenaCircles.markPrayed(
                            widget.code,
                            now,
                            on: !iPrayed,
                          ),
                        ),
                ),
              const SizedBox(height: 8),
              PrimaryButton(
                key: const Key('circle-open-novena'),
                label: CircleStrings.t('openNovena'),
                quiet: true,
                expand: true,
                onPressed: () => JourneyScreen.open(context, s.novenaId),
              ),
              GroupLabel(CircleStrings.t('members')),
              for (final CircleMember p in s.members)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    <String>[
                      p.name,
                      if (p.device == me) '(${CircleStrings.t('you')})',
                      if (p.host) '· ${CircleStrings.t('host')}',
                    ].join(' '),
                    style: AppTextStyles.body,
                  ),
                ),
            ],
            GroupLabel(CircleStrings.t('circleCode')),
            SelectableText(
              widget.code,
              key: const Key('circle-code-display'),
              style: AppTextStyles.title.copyWith(
                letterSpacing: 3,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              key: const Key('circle-invite'),
              label: CircleStrings.t('invite'),
              expand: true,
              onPressed: () => SharePlus.instance.share(
                ShareParams(
                  text: CircleStrings.t('shareText', <Object>[
                    NovenaCircles.inviteLink(widget.code),
                    widget.code,
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              key: const Key('circle-reminder'),
              contentPadding: EdgeInsets.zero,
              title: Text(CircleStrings.t('reminder'), style: AppTextStyles.body),
              value: m.remindersOn,
              onChanged: (bool on) {
                NovenaCircles.setReminders(widget.code, on);
                unawaited(NotificationService.instance.reschedule());
              },
            ),
            if (_message != null)
              Text(
                _message!,
                key: const Key('circle-message'),
                style: AppTextStyles.body,
              ),
            const SizedBox(height: 8),
            PrimaryButton(
              key: const Key('circle-refresh'),
              label: CircleStrings.t('refresh'),
              quiet: true,
              expand: true,
              onPressed: _busy ? null : _refresh,
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              key: const Key('circle-leave'),
              label: CircleStrings.t(m.host ? 'close' : 'leave'),
              quiet: true,
              expand: true,
              onPressed: _busy ? null : () => _leave(m.host),
            ),
            const SizedBox(height: 24),
            Text(
              CircleStrings.t('privacy'),
              style: AppTextStyles.label.copyWith(color: AppColors.greyWarm),
            ),
          ],
        );
      },
    );
  }
}

