import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/hub_directory_provider.dart';
import '../services/translation_service.dart';

/// Name to show for the library behind a wishlist row (who holds a wanted
/// book, who wants an owned one).
///
/// The core names paired peers from their peer record. A followed library
/// that is not paired has no such record, so the core falls back to its
/// node id, which is no name for a reader nor for a screen reader. That
/// case resolves here, where the names of followed libraries live: the
/// user's custom name, then the names learned from the directory. When
/// none is known yet, a generic label stands in for the raw id.
///
/// [listen] rebuilds the caller when the directory learns a name; leave it
/// off from screens that should not rebuild on every directory change.
String librarySourceName(
  BuildContext context, {
  required String sourceName,
  required String? nodeId,
  bool listen = true,
}) {
  if (nodeId == null || nodeId.isEmpty || sourceName != nodeId) {
    return sourceName;
  }
  final hub = Provider.of<HubDirectoryProvider?>(context, listen: listen);
  return hub?.displayNameFor(nodeId) ??
      TranslationService.translate(context, 'wishlist_source_unnamed_library');
}
