import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_strings.dart';
import '../core/app_text_styles.dart';
import '../core/day_clock.dart';
import '../core/email_strings.dart';
import '../data/email_updates.dart';
import '../data/growth_session.dart';
import '../data/speech_service.dart';
import 'app_card.dart';
import 'back_button_row.dart';

class EmailUpdatesPrompt extends StatefulWidget {
  const EmailUpdatesPrompt({super.key, this.now});

  final DateTime? now;

  @override
  State<EmailUpdatesPrompt> createState() => _EmailUpdatesPromptState();
}

class _EmailUpdatesPromptState extends State<EmailUpdatesPrompt> {
  String? _visibleDay;
  bool _scheduled = false;
  bool _retainResult = false;

  DateTime get _now => widget.now ?? DayClock.instance.now();

  @override
  void initState() {
    super.initState();
    EmailUpdates.changes.addListener(_onChange);
    DayClock.instance.tick.addListener(_onChange);
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    EmailUpdates.changes.removeListener(_onChange);
    DayClock.instance.tick.removeListener(_onChange);
    super.dispose();
  }

  bool _inFront() {
    if (!EmailUpdates.todayTabVisible) return false;
    // Most prayers and Settings open on the root navigator, above Today.
    ModalRoute<dynamic>? route = ModalRoute.of(context);
    while (route != null) {
      if (!route.isCurrent) return false;
      final BuildContext? parent = route.navigator?.context;
      route = parent == null ? null : ModalRoute.of(parent);
    }
    return true;
  }

  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) return;
      final DateTime current = _now;
      GrowthSession.prepareReviewPriority(current);
      if (!_inFront() || SpeechService.instance.isSpeaking) return;
      if (!EmailUpdates.canShow(current)) return;
      EmailUpdates.recordShown(current);
      setState(() => _visibleDay = GrowthSession.dayKey(current));
    });
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = _now;
    final String today = GrowthSession.dayKey(now);
    if (_retainResult) {
      if (GrowthSession.reviewShownOn(now) || _visibleDay != today) {
        return const SizedBox.shrink();
      }
      return _wrap();
    }
    if (!EmailUpdates.canShow(now)) {
      if (GrowthSession.reviewHasPriority(now)) _schedulePriority();
      return const SizedBox.shrink();
    }
    if (_visibleDay == today && GrowthSession.emailShownOn(now)) {
      return _wrap();
    }
    _schedule();
    return const SizedBox.shrink();
  }

  void _schedulePriority() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) return;
      GrowthSession.prepareReviewPriority(_now);
    });
  }

  Widget _wrap() => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.gap16),
    child: AppCard(
      key: const Key('email-updates-card'),
      child: EmailUpdatesForm(
        placement: 'today',
        now: widget.now,
        onRetainResult: (bool retain) => _retainResult = retain,
      ),
    ),
  );
}

class EmailUpdatesScreen extends StatelessWidget {
  const EmailUpdatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            BackButtonRow(
              AppStrings.settingsTitle,
              onTap: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(EmailStrings.t('title'), style: AppTextStyles.title),
                    const SizedBox(height: AppSpacing.gap24),
                    const EmailUpdatesForm(placement: 'settings'),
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

class EmailUpdatesForm extends StatefulWidget {
  const EmailUpdatesForm({
    super.key,
    required this.placement,
    this.now,
    this.onRetainResult,
  });

  final String placement;
  final DateTime? now;
  final ValueChanged<bool>? onRetainResult;

  @override
  State<EmailUpdatesForm> createState() => _EmailUpdatesFormState();
}

class _EmailUpdatesFormState extends State<EmailUpdatesForm> {
  final TextEditingController _email = TextEditingController();
  EmailSubscribeResult? _result;
  bool _busy = false;

  bool get _home => widget.placement == 'today';
  DateTime get _now => widget.now ?? DayClock.instance.now();
  String _lastSaved = '';

  @override
  void initState() {
    super.initState();
    _lastSaved = EmailUpdates.newsletter.savedEmail ?? '';
    _email.text = _lastSaved;
    _result = EmailSubscribeResultState.from(EmailUpdates.newsletter.result);
    EmailUpdates.changes.addListener(_sync);
  }

  void _sync() {
    if (!mounted) return;
    final String saved = EmailUpdates.newsletter.savedEmail ?? '';
    final EmailSubscribeResult? result = EmailSubscribeResultState.from(
      EmailUpdates.newsletter.result,
    );
    setState(() {
      if (!_busy && !EmailUpdates.inFlight) {
        if (EmailUpdates.subscribed) {
          _email.clear();
          _lastSaved = '';
          _result = result;
        } else {
          if (saved != _lastSaved) {
            _email.text = saved;
            _lastSaved = saved;
          }
          if (result != null) _result = result;
        }
      }
    });
  }

  @override
  void dispose() {
    EmailUpdates.changes.removeListener(_sync);
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || EmailUpdates.inFlight) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _result = null;
    });
    widget.onRetainResult?.call(true);
    final EmailSubscribeResult result = await EmailUpdates.subscribe(
      _email.text,
      placement: widget.placement,
    );
    if (!mounted) {
      EmailUpdates.changed();
      return;
    }
    setState(() {
      _busy = false;
      _result = result;
      _lastSaved = EmailUpdates.newsletter.savedEmail ?? '';
      if (result.accepted) _email.clear();
    });
    EmailUpdates.changed();
  }

  void _finish() {
    widget.onRetainResult?.call(false);
    if (_home) {
      EmailUpdates.changed();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (EmailUpdates.subscribed) {
      final EmailSubscribeResult? saved = EmailSubscribeResultState.from(
        EmailUpdates.newsletter.result,
      );
      final String key = switch (saved) {
        EmailSubscribeResult.success => 'success',
        EmailSubscribeResult.alreadySubscribed => 'alreadySubscribed',
        _ => 'subscribed',
      };
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            liveRegion: true,
            child: Text(
              EmailStrings.t(key),
              key: const Key('email-updates-success'),
              style: AppTextStyles.body,
            ),
          ),
          if (!_home)
            TextButton(
              key: const Key('email-updates-another'),
              onPressed: EmailUpdates.inFlight
                  ? null
                  : () {
                      EmailUpdates.resetSubscription();
                      setState(() {
                        _email.clear();
                        _lastSaved = '';
                        _result = null;
                      });
                    },
              child: Text(EmailStrings.t('another'), style: AppTextStyles.meta),
            ),
          if (_home)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _finish,
                child: Text(EmailStrings.t('done'), style: AppTextStyles.label),
              ),
            ),
        ],
      );
    }

    final bool busy = _busy || EmailUpdates.inFlight;
    final String? error = switch (_result) {
      EmailSubscribeResult.failed => EmailStrings.t(
        EmailUpdates.newsletter.retryPending ? 'error' : 'retryFailed',
      ),
      EmailSubscribeResult.rateLimited => EmailStrings.t('rateLimited'),
      EmailSubscribeResult.rejected => EmailStrings.t('retryFailed'),
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (_home) ...<Widget>[
          Text(EmailStrings.t('offer'), style: AppTextStyles.label),
          const SizedBox(height: AppSpacing.gap4),
        ],
        Text(EmailStrings.t('message'), style: AppTextStyles.body),
        const SizedBox(height: AppSpacing.gap12),
        TextField(
          key: const Key('email-updates-field'),
          controller: _email,
          enabled: !busy,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const <String>[AutofillHints.email],
          style: AppTextStyles.body,
          decoration: InputDecoration(
            labelText: EmailStrings.t('email'),
            border: const OutlineInputBorder(),
            errorText: _result == EmailSubscribeResult.invalid
                ? EmailStrings.t('invalid')
                : null,
            errorMaxLines: 3,
          ),
          onChanged: (String value) {
            EmailUpdates.newsletter.edited(value);
            _lastSaved = EmailUpdates.newsletter.savedEmail ?? '';
            if (_result != null) {
              setState(() => _result = null);
            }
          },
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: AppSpacing.gap8),
        Text(
          EmailStrings.t('consent'),
          style: AppTextStyles.meta.copyWith(color: AppColors.inkSoft),
        ),
        if (error != null &&
            _result != EmailSubscribeResult.invalid) ...<Widget>[
          const SizedBox(height: AppSpacing.gap8),
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              key: const Key('email-updates-error'),
              style: AppTextStyles.label.copyWith(color: AppColors.ink),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.gap8),
        Wrap(
          spacing: AppSpacing.gap8,
          runSpacing: AppSpacing.gap4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            TextButton(
              key: const Key('email-updates-subscribe'),
              onPressed: busy ? null : _submit,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.gilt.withValues(alpha: 0.14),
                foregroundColor: AppColors.ink,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gap16,
                  vertical: AppSpacing.gap8,
                ),
              ),
              child: Text(
                EmailStrings.t(busy ? 'sending' : 'subscribe'),
                style: AppTextStyles.label,
              ),
            ),
            if (!_home && EmailUpdates.newsletter.retryPending)
              TextButton(
                key: const Key('email-updates-cancel'),
                onPressed: busy
                    ? null
                    : () {
                        EmailUpdates.newsletter.cancel();
                        setState(() {
                          _email.clear();
                          _lastSaved = '';
                          _result = null;
                        });
                      },
                child: Text(
                  EmailStrings.t('cancel'),
                  style: AppTextStyles.meta,
                ),
              ),
            if (_home)
              TextButton(
                key: const Key('email-updates-dismiss'),
                onPressed: busy
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();
                        widget.onRetainResult?.call(false);
                        setState(() {});
                        EmailUpdates.dismiss(_now);
                      },
                child: Text(
                  EmailStrings.t('notNow'),
                  style: AppTextStyles.meta,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
