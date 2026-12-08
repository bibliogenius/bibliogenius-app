import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/update_check_provider.dart';
import '../services/translation_service.dart';
import '../utils/app_update.dart';

/// A settings row that looks for an update once, when the user asks. It
/// works whether the automatic check is on or off: a way to know without
/// allowing the daily request. Meant to sit in the card of the switch.
class UpdateCheckNowTile extends StatefulWidget {
  const UpdateCheckNowTile({super.key});

  @override
  State<UpdateCheckNowTile> createState() => _UpdateCheckNowTileState();
}

class _UpdateCheckNowTileState extends State<UpdateCheckNowTile> {
  bool _checking = false;
  bool _failed = false;
  ({AppUpdateStatus status, String latest})? _found;

  Future<void> _check() async {
    if (_checking) return;
    final updates = context.read<UpdateCheckProvider>();
    setState(() => _checking = true);
    final found = await updates.checkNow();
    if (!mounted) return;
    setState(() {
      _checking = false;
      _found = found;
      _failed = found == null;
    });
  }

  String _message(BuildContext context) {
    final found = _found;
    String t(String key) => TranslationService.translate(
      context,
      key,
      params: {'version': found?.latest ?? ''},
    );
    if (_failed) return t('update_check_now_failed');
    if (found == null) return t('update_check_now_desc');
    switch (found.status) {
      case AppUpdateStatus.upToDate:
        return t('update_check_now_up_to_date');
      case AppUpdateStatus.updateAvailable:
        return t('update_check_now_available');
      case AppUpdateStatus.unsupported:
        return t('update_unsupported_text');
    }
  }

  @override
  Widget build(BuildContext context) {
    final found = _found;
    final outdated =
        !_failed && found != null && found.status != AppUpdateStatus.upToDate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Icons.refresh),
          title: Text(
            TranslationService.translate(context, 'update_check_now_title'),
          ),
          // Announced when it changes: the answer replaces the description.
          subtitle: Semantics(liveRegion: true, child: Text(_message(context))),
          trailing: _checking
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
          enabled: !_checking,
          onTap: _check,
        ),
        if (outdated)
          Padding(
            padding: const EdgeInsets.fromLTRB(72, 0, 16, 12),
            child: FilledButton(
              onPressed: () async {
                final page = context.read<UpdateCheckProvider>().updatePage;
                try {
                  await launchUrl(page, mode: LaunchMode.externalApplication);
                } catch (e) {
                  debugPrint('Update check: could not open $page: $e');
                }
              },
              child: Text(
                TranslationService.translate(context, 'update_action'),
              ),
            ),
          ),
      ],
    );
  }
}
