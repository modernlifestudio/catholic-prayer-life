import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../data/notification_prompts.dart';
import '../data/notification_service.dart';
import '../data/app_storage.dart';
import 'app_card.dart';
import '../data/daily_use_l10n.dart';

/// Small, unobtrusive contextual notification invitation (Phase 2.2).
///
/// Respects iOS permission rules:
/// - Hidden automatically if notifications are already granted or recently dismissed.
/// - If permission is undetermined, requests native permission on tap.
/// - If permission was previously denied, never re-calls the native API; instead
///   shows an "Enable in Settings" button that opens iOS App Settings.
class ContextualNotificationBanner extends StatefulWidget {
  const ContextualNotificationBanner({
    super.key,
    required this.placement,
    this.onEnabled,
  });

  final NotificationPromptPlacement placement;
  final Future<void> Function()? onEnabled;

  @override
  State<ContextualNotificationBanner> createState() =>
      _ContextualNotificationBannerState();
}

class _ContextualNotificationBannerState
    extends State<ContextualNotificationBanner> {
  bool _loading = true;
  bool _visible = false;
  bool _blocked = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final NotificationService n = NotificationService.instance;
    final bool granted = await n.isPermissionGranted();
    final bool blocked = !granted && await n.isPermanentlyBlocked();
    final bool show = NotificationPrompts.shouldShow(
      widget.placement,
      permissionGranted: granted,
    );
    if (!mounted) return;
    if (show) NotificationPrompts.recordOfferShown(widget.placement);
    setState(() {
      _loading = false;
      _visible = show;
      _blocked = blocked;
    });
  }

  Future<void> _onAction() async {
    if (_busy) return;
    setState(() => _busy = true);
    final NotificationService n = NotificationService.instance;
    if (_blocked) {
      await n.openSystemSettings();
      if (mounted) setState(() => _busy = false);
      return;
    }

    NotificationPrompts.recordRequestShown(widget.placement);
    final bool granted = await n.requestPermission();
    NotificationPrompts.recordOutcome(
      placement: widget.placement,
      accepted: granted,
      state: granted
          ? NotificationPermissionState.authorized
          : NotificationPermissionState.denied,
    );
    if (granted) {
      if (NotificationPrompts.reminderOptedInAtOnboarding) {
        AppStorage.setDailyOn(true);
      }
      await widget.onEnabled?.call();
      await n.reschedule();
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _visible = !granted;
      _blocked = !granted;
    });
  }

  void _dismiss() {
    NotificationPrompts.dismissPlacement(widget.placement);
    setState(() => _visible = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || !_visible) return const SizedBox.shrink();
    final ContextualPromptCopy copy = NotificationPrompts.copyFor(
      widget.placement,
    );
    final String buttonLabel = _blocked
        ? DailyUseL10n.t('Enable in Settings')
        : DailyUseL10n.t(copy.actionLabel);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.gap12),
      child: AppCard(
        key: Key('contextual-notif-${widget.placement.name}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(DailyUseL10n.t(copy.message), style: AppTextStyles.body),
            if (_blocked) ...<Widget>[
              const SizedBox(height: AppSpacing.gap4),
              Text(
                DailyUseL10n.t('Notifications are currently turned off in iPhone Settings.'),
                style: AppTextStyles.meta,
              ),
            ],
            const SizedBox(height: AppSpacing.gap12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextButton(
                    key: Key('contextual-notif-action-${widget.placement.name}'),
                    onPressed: _busy ? null : _onAction,
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.gilt.withValues(alpha: 0.14),
                      foregroundColor: AppColors.ink,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gap12,
                        vertical: AppSpacing.gap8,
                      ),
                    ),
                    child: Text(buttonLabel, style: AppTextStyles.label),
                  ),
                ),
                const SizedBox(width: AppSpacing.gap8),
                TextButton(
                  key: Key('contextual-notif-dismiss-${widget.placement.name}'),
                  onPressed: _dismiss,
                  child: Text(
                    DailyUseL10n.t('Not now'),
                    style: AppTextStyles.meta,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
