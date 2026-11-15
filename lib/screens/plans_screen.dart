import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_colors.dart';
import '../core/app_text_styles.dart';
import '../core/ui_copy.dart';
import '../widgets/back_button_row.dart';
import '../widgets/settings_row.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> items = <String>[
      UiCopy.t('newsMore'),
      UiCopy.t('newsGroups'),
      UiCopy.t('newsChapel'),
      UiCopy.t('newsMission'),
      UiCopy.t('newsLocal'),
    ];
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            BackButtonRow(UiCopy.t('close'), onTap: () => Navigator.of(context).pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: <Widget>[
                  Text(UiCopy.t('news'), style: AppTextStyles.title),
                  const SizedBox(height: 12),
                  Text(UiCopy.t('newsIntro'), style: AppTextStyles.body),
                  const SizedBox(height: 12),
                  for (final String item in items)
                    SettingsRow(
                      item,
                      onTap: () {
                        showDialog<void>(
                          context: context,
                          builder: (BuildContext context) => AlertDialog(
                            title: Text(item),
                            content: Text(UiCopy.t('notYet')),
                            actions: <Widget>[
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: Text(UiCopy.t('close')),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SuggestionScreen extends StatefulWidget {
  const SuggestionScreen({super.key});

  @override
  State<SuggestionScreen> createState() => _SuggestionScreenState();
}

class _SuggestionScreenState extends State<SuggestionScreen> {
  final TextEditingController _text = TextEditingController();
  String? _status;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: <Widget>[
            BackButtonRow(UiCopy.t('close'), onTap: () => Navigator.of(context).pop()),
            Text(UiCopy.t('suggest'), style: AppTextStyles.title),
            const SizedBox(height: 12),
            Text(UiCopy.t('suggestNote'), style: AppTextStyles.body),
            const SizedBox(height: 12),
            TextField(
              controller: _text,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(hintText: UiCopy.t('suggestHint')),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _open,
              child: Text(UiCopy.t('suggestOpen')),
            ),
            if (_status != null) Text(_status!, style: AppTextStyles.body),
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: _text.text.trim()));
                if (!mounted) return;
                setState(() => _status = UiCopy.t('suggestCopied'));
              },
              child: Text(UiCopy.t('copy')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open() async {
    final String message = _text.text.trim();
    if (message.isEmpty) {
      setState(() => _status = UiCopy.t('suggestEmpty'));
      return;
    }
    final Uri uri = Uri.parse(
      'mailto:hello@modernlife.studio?subject=${Uri.encodeComponent('Catholic Prayer Life suggestion')}&body=${Uri.encodeComponent(message)}',
    );
    bool opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!mounted) return;
    setState(() {
      _status = opened ? UiCopy.t('suggestNote') : UiCopy.t('suggestNoMail');
    });
  }
}

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: <Widget>[
            BackButtonRow(UiCopy.t('close'), onTap: () => Navigator.of(context).pop()),
            Text(UiCopy.t('community'), style: AppTextStyles.title),
            const SizedBox(height: 12),
            Text(UiCopy.t('communityOff'), style: AppTextStyles.heading),
            const SizedBox(height: 12),
            Text(UiCopy.t('communityWhy'), style: AppTextStyles.body),
          ],
        ),
      ),
    );
  }
}
