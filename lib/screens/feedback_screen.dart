import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../services/translation_service.dart';
import '../utils/support_mail.dart';
import '../widgets/genie_app_bar.dart';
import '../widgets/support_mail_fallback.dart';

/// "Report a problem": prepares an email to [supportEmail] that the user
/// reads here, then writes and sends from their own mail app. The app posts
/// nothing itself, so the report reaches no third party.
class FeedbackScreen extends StatefulWidget {
  /// Opens the `mailto:` link; replaced in tests.
  final UriLauncher launcher;

  const FeedbackScreen({super.key, this.launcher = launchExternalUri});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  bool _isBug = true; // true = problem, false = idea
  bool _mailAppMissing = false;
  String _appVersion = 'Unknown';

  @override
  void initState() {
    super.initState();
    _initPackageInfo();
  }

  Future<void> _initPackageInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) setState(() => _appVersion = info.version);
    } catch (e) {
      debugPrint('Error getting package info: $e');
    }
  }

  String _platformName() {
    if (kIsWeb) return 'Web';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isWindows) return 'Windows';
    if (Platform.isLinux) return 'Linux';
    return 'Unknown';
  }

  SupportMail _mail(BuildContext context) {
    String t(String key, [Map<String, String>? params]) =>
        TranslationService.translate(context, key, params: params);
    final language = context.watch<ThemeProvider>().locale.toLanguageTag();
    final body = [
      t('feedback_mail_version', {'version': _appVersion}),
      t('feedback_mail_system', {'system': _platformName()}),
      t('feedback_mail_language', {'language': language}),
      '',
      t(_isBug ? 'feedback_mail_prompt_bug' : 'feedback_mail_prompt_idea'),
      '',
    ].join('\n');
    return SupportMail(
      subject: t(
        _isBug ? 'feedback_mail_subject_bug' : 'feedback_mail_subject_idea',
      ),
      body: body,
    );
  }

  Future<void> _writeMail(SupportMail mail) async {
    final opened = await widget.launcher(mail.uri);
    if (mounted) setState(() => _mailAppMissing = !opened);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mail = _mail(context);
    String t(String key) => TranslationService.translate(context, key);

    return Scaffold(
      appBar: GenieAppBar(title: t('feedback_title')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t('feedback_intro'), style: theme.textTheme.bodyMedium),
            const SizedBox(height: 20),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(t('feedback_type_bug')),
                  icon: const Icon(Icons.bug_report),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(t('feedback_type_feature')),
                  icon: const Icon(Icons.lightbulb_outline),
                ),
              ],
              selected: {_isBug},
              onSelectionChanged: (selection) =>
                  setState(() => _isBug = selection.first),
            ),
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text(
                t('feedback_preview_label'),
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mail.subject,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    mail.body.trimRight(),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _writeMail(mail),
              icon: const Icon(Icons.mail_outline),
              label: Text(t('feedback_write_mail')),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            if (_mailAppMissing) ...[
              const SizedBox(height: 20),
              SupportMailFallback(mail: mail),
            ],
          ],
        ),
      ),
    );
  }
}
