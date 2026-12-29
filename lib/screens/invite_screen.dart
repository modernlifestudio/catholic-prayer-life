import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/strings_127.dart';
import '../data/store_links.dart';
import '../data/referral.dart';
import '../v12/hubs.dart';
import '../widgets/primary_button.dart';

/// Invite a friend: share a personal code, or note the code you were
/// invited with. Kept on the device; nothing unlocks from a code.
class InviteScreen extends StatefulWidget {
  const InviteScreen({super.key, this.now});

  final DateTime? now;

  static Route<void> route() => MaterialPageRoute<void>(builder: (_) => const InviteScreen());

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  final TextEditingController _field = TextEditingController();
  String? _message;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _save() {
    final ReferralResult r = Referral.recordInvite(_field.text, widget.now ?? DateTime.now());
    setState(() {
      _message = switch (r) {
        ReferralResult.saved || ReferralResult.alreadySet => null,
        ReferralResult.invalid => S127.t('inviteInvalid'),
        ReferralResult.own => S127.t('inviteOwn'),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final String code = Referral.myCode();
    final String? invited = Referral.invitedBy();
    return V12Page(
      title: S127.t('inviteRow'),
      listKey: const Key('invite-list'),
      children: <Widget>[
        Text(S127.t('inviteBody'), style: AppTextStyles.body),
        GroupLabel(S127.t('inviteYourCode')),
        SelectableText(code,
            key: const Key('invite-code'),
            style: AppTextStyles.title.copyWith(letterSpacing: 4, color: AppColors.ink)),
        const SizedBox(height: AppSpacing.gap16),
        PrimaryButton(
          key: const Key('invite-share'),
          label: S127.t('inviteShare'),
          onPressed: () {
            StoreLinks.recordShareTap('invite');
            SharePlus.instance.share(
              ShareParams(text: S127.t('inviteText', <Object>[Referral.link(code), code])),
            );
          },
        ),
        GroupLabel(S127.t('inviteGot')),
        if (invited != null)
          Text(S127.t('inviteSaved', <Object>[invited]),
              key: const Key('invite-saved'), style: AppTextStyles.body)
        else ...<Widget>[
          TextField(
            key: const Key('invite-field'),
            controller: _field,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            maxLength: 8,
            decoration: InputDecoration(hintText: S127.t('inviteHint'), counterText: ''),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: AppSpacing.gap8),
          PrimaryButton(key: const Key('invite-save'), label: S127.t('inviteSave'), quiet: true, onPressed: _save),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.gap8),
              child: Text(_message!, key: const Key('invite-message'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
            ),
        ],
        const SizedBox(height: AppSpacing.gap24),
        Text(S127.t('invitePrivacy'), style: AppTextStyles.label.copyWith(color: AppColors.greyWarm)),
      ],
    );
  }
}
