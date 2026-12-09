import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/translation_service.dart';
import '../utils/support_mail.dart';
import 'app_snack_bar.dart';

/// Copies [mail] (address first) and confirms it in a snack bar, which screen
/// readers announce.
Future<void> copySupportMail(BuildContext context, SupportMail mail) async {
  final copied = TranslationService.translate(context, 'support_mail_copied');
  await Clipboard.setData(ClipboardData(text: mail.clipboardText));
  if (context.mounted) AppSnackBar.success(context, copied);
}

/// Shown when no mail app opened a `mailto:` to [supportEmail], common on a
/// computer without a mail client: the address in full, selectable, and a
/// button that copies it with the prepared text.
class SupportMailFallback extends StatelessWidget {
  final SupportMail mail;

  /// Runs instead of the default copy, e.g. to close a dialog first so the
  /// confirmation is not hidden behind its barrier.
  final VoidCallback? onCopy;

  const SupportMailFallback({super.key, required this.mail, this.onCopy});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      // Appears after a failed tap: announce it rather than leave it silent.
      liveRegion: true,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            TranslationService.translate(context, 'support_mail_no_app'),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          SelectableText(
            supportEmail,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onCopy ?? () => copySupportMail(context, mail),
            icon: const Icon(Icons.copy),
            label: Text(
              TranslationService.translate(context, 'support_mail_copy'),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}
