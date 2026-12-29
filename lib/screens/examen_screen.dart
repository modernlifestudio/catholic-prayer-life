import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/intentions_controller.dart';
import '../core/strings_150.dart';
import '../data/examen.dart';
import '../data/notification_service.dart';
import '../models/intention.dart';
import '../widgets/app_card.dart';
import '../widgets/intention_actions.dart';
import '../widgets/primary_button.dart';
import 'dart:async';

class ExamenScreen extends StatefulWidget {
  const ExamenScreen({super.key, this.now});

  final DateTime? now;

  static Route<void> route({DateTime? now}) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: '/examen'),
    builder: (_) => ExamenScreen(now: now),
  );

  @override
  State<ExamenScreen> createState() => _ExamenScreenState();
}

class _ExamenScreenState extends State<ExamenScreen> {
  int _step = -1;
  bool _busy = false;
  final ScrollController _scroll = ScrollController();

  DateTime get _now => widget.now ?? DateTime.now();
  int get _count => Examen.sources.length;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _go(int step) async {
    if (step >= _count) {
      Examen.complete(_now);
      if (Examen.reminderOn) {
        unawaited(NotificationService.instance.reschedule(now: widget.now));
      }
    }
    if (!mounted) return;
    setState(() => _step = step);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _toggle(bool on) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (on && !await IntentionActions.requestPermission(context)) return;
      Examen.setReminder(on);
      await NotificationService.instance.reschedule(now: widget.now);
      if (on && mounted) {
        IntentionActions.notice(context, Examen.minute, bedtime: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickTime() async {
    final int m = Examen.minute;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
    );
    if (picked == null || !mounted) return;
    final int minute = picked.hour * 60 + picked.minute;
    Examen.setReminder(Examen.reminderOn, minuteOfDay: minute);
    await NotificationService.instance.reschedule(now: widget.now);
    if (!mounted) return;
    setState(() {});
    if (Examen.reminderOn) {
      IntentionActions.notice(context, minute, bedtime: true);
    }
  }

  Future<void> _open(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      // The source remains available if the link cannot be opened.
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step < 0 || _step >= _count,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) _go(_step - 1);
      },
      child: Scaffold(
        backgroundColor: AppColors.paper,
        appBar: AppBar(
          backgroundColor: AppColors.paper,
          foregroundColor: AppColors.ink,
          elevation: 0,
          title: Text(S150.t('examen'), style: AppTextStyles.heading),
        ),
        body: SafeArea(
          child: Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  children: _step < 0
                      ? _intro()
                      : _step >= _count
                      ? <Widget>[
                          const SizedBox(height: 48),
                          Text(
                            S150.t('done'),
                            key: const Key('examen-done'),
                            style: AppTextStyles.prayLine,
                            textAlign: TextAlign.center,
                          ),
                        ]
                      : _stepContent(context),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Row(
                  children: <Widget>[
                    if (_step >= 0 && _step < _count) ...<Widget>[
                      IconButton(
                        key: const Key('examen-previous'),
                        tooltip: S150.t('previous'),
                        onPressed: () => _go(_step - 1),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: PrimaryButton(
                        key: const Key('examen-next'),
                        expand: true,
                        label: _step < 0
                            ? S150.t('begin')
                            : _step >= _count
                            ? S150.t('close')
                            : _step == _count - 1
                            ? S150.t('finish')
                            : S150.t('next'),
                        onPressed: () {
                          if (_step >= _count) {
                            Navigator.of(context).maybePop();
                          } else {
                            _go(_step + 1);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _intro() => <Widget>[
    Text(S150.t('examenIntro'), style: AppTextStyles.body),
    const SizedBox(height: 20),
    AppCard(
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  S150.t('bedtime'),
                  style: AppTextStyles.labelStrong,
                ),
              ),
              Switch(
                key: const Key('examen-reminder'),
                value: Examen.reminderOn,
                onChanged: _busy ? null : _toggle,
              ),
            ],
          ),
          if (Examen.reminderOn)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const Key('examen-reminder-time'),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: _busy ? null : _pickTime,
                child: Text(
                  S150.t('reminderTime', <Object>[
                    IntentionActions.time(context, Examen.minute),
                  ]),
                ),
              ),
            ),
        ],
      ),
    ),
    const SizedBox(height: 16),
    for (int i = 0; i < _count; i++)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          '${i + 1}.  ${S150.t('s${i + 1}')}',
          style: AppTextStyles.secondary,
        ),
      ),
  ];

  List<Widget> _stepContent(BuildContext context) {
    final String n = (_step + 1).toString();
    final ExamenSource source = Examen.sources[_step];
    final List<String> intentions = <String>[
      for (final Intention i in IntentionsScope.of(context).items)
        if (!i.answered) i.name,
    ];
    return <Widget>[
      Text(
        S150.t('step', <Object>[_step + 1, _count]),
        style: AppTextStyles.meta,
      ),
      const SizedBox(height: 8),
      LinearProgressIndicator(
        value: (_step + 1) / _count,
        color: AppColors.gilt,
        backgroundColor: AppColors.hairline,
        minHeight: 3,
      ),
      const SizedBox(height: 24),
      Text(S150.t('s$n'), style: AppTextStyles.title),
      const SizedBox(height: 16),
      Text(
        S150.t('b$n'),
        key: Key('examen-step-$n'),
        style: _step == _count - 1
            ? AppTextStyles.prayerBody
            : AppTextStyles.body,
      ),
      if (_step == _count - 1 && intentions.isNotEmpty) ...<Widget>[
        const SizedBox(height: 20),
        Text(S150.t('yourIntentions'), style: AppTextStyles.labelStrong),
        const SizedBox(height: 6),
        for (final String name in intentions.take(5))
          Text(name, style: AppTextStyles.secondary),
      ],
      const SizedBox(height: 24),
      Text(
        '“${S150.t('q$n')}”',
        style: AppTextStyles.secondary.copyWith(fontStyle: FontStyle.italic),
      ),
      const SizedBox(height: 4),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          key: Key('examen-source-$n'),
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            alignment: Alignment.centerLeft,
          ),
          onPressed: () => _open(source.url),
          child: Text(
            '${S150.t('catechism')} ${source.paragraph}',
            style: AppTextStyles.label.copyWith(
              color: AppColors.gilt,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ),
    ];
  }
}
