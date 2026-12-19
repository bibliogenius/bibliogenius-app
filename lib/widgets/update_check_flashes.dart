import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/update_check_provider.dart';
import '../services/translation_service.dart';
import '../utils/app_update.dart';

/// Key of the banner that asks, once, whether the app may look for updates.
/// Closing it without answering leaves the check off; the switch stays in
/// the settings.
const kUpdateCheckAskFlashKey = 'flash_update_check_ask';

/// Key of the banner that announces an update.
const kUpdateAvailableFlashKey = 'flash_update_available';

/// Where "learn more" leads from the page at [currentPath]: the update card
/// of the advanced settings. Null on that page itself.
///
/// A section page shows nothing without the settings list under it, which
/// loads what the sections share. From outside the settings the list is
/// opened first and opens the section; from inside it is already there, and
/// opening it again would stack a second copy.
String? updateCheckDetailsRoute(String? currentPath) {
  final path = currentPath ?? '';
  if (path == '/settings/advanced') return null;
  if (path == '/settings' || path.startsWith('/settings/')) {
    return '/settings/advanced?anchor=updates';
  }
  return '/settings?focus=updates';
}

String? _currentPath(BuildContext context) {
  try {
    return GoRouterState.of(context).uri.path;
  } catch (_) {
    // Built outside a route.
    return null;
  }
}

/// The button style shared by the answers of a flash card.
ButtonStyle compactFlashButton() => FilledButton.styleFrom(
  padding: const EdgeInsets.symmetric(horizontal: 16),
  minimumSize: const Size(0, 40),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
);

/// The question: why updates matter, what the check does, and two answers
/// side by side: a filled button to accept, a tonal one to refuse.
class UpdateCheckAsk extends StatelessWidget {
  const UpdateCheckAsk({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String t(String key) => TranslationService.translate(context, key);
    final updates = context.read<UpdateCheckProvider>();
    final detailsRoute = updateCheckDetailsRoute(_currentPath(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          t('update_check_ask_title'),
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          t('update_check_ask_body'),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.tonal(
              onPressed: () => updates.setEnabled(false),
              style: compactFlashButton(),
              child: Text(t('update_check_ask_refuse')),
            ),
            FilledButton(
              onPressed: () => updates.setEnabled(true),
              style: compactFlashButton(),
              child: Text(t('update_check_ask_accept')),
            ),
            // What the check does is described by its switch: the banner
            // stays short and this leads there.
            // An icon, so the three fit on one line on a phone.
            if (detailsRoute != null)
              IconButton(
                onPressed: () => context.push(detailsRoute),
                tooltip: t('update_check_ask_more'),
                icon: const Icon(Icons.info_outline),
              ),
          ],
        ),
      ],
    );
  }
}

/// The announcement: a newer version exists, or this one is no longer
/// supported, with a button to the store or the download page.
class UpdateAvailableNotice extends StatelessWidget {
  const UpdateAvailableNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final updates = context.watch<UpdateCheckProvider>();
    final unsupported = updates.status == AppUpdateStatus.unsupported;
    String t(String key) => TranslationService.translate(
      context,
      key,
      params: {'version': updates.latestVersion ?? ''},
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          t(unsupported ? 'update_unsupported_text' : 'update_available_text'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () async {
            final page = updates.updatePage;
            // No browser or no store on this device: the banner stays, the
            // text already says what to do.
            try {
              await launchUrl(page, mode: LaunchMode.externalApplication);
            } catch (e) {
              debugPrint('Update notice: could not open $page: $e');
            }
          },
          style: compactFlashButton(),
          child: Text(t('update_action')),
        ),
      ],
    );
  }
}
