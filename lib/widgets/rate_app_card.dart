import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../providers/app_rating_provider.dart';
import '../services/translation_service.dart';
import 'update_check_flashes.dart' show compactFlashButton;

/// Key of the card that offers, once, to rate the app on Google Play.
/// Either answer closes it for good; the link stays on the help screen.
const kRateAppFlashKey = 'flash_rate_app';

/// The one-time card: one sentence, a button that opens the store page and
/// one that declines. No question comes first and no rating is suggested:
/// every reader past the usage threshold sees the same card.
class RateAppCard extends StatelessWidget {
  const RateAppCard({super.key, required this.dismiss});

  /// Closes the card for good.
  final VoidCallback dismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String t(String key) => TranslationService.translate(context, key);
    final rating = context.read<AppRatingProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          t('flash_rate_app_text'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            FilledButton.tonal(
              onPressed: dismiss,
              style: compactFlashButton(),
              child: Text(t('flash_rate_app_decline')),
            ),
            FilledButton(
              onPressed: () {
                // Closed whether or not a store opened: the card is shown
                // once, and the help screen keeps the link.
                rating.openRatingPage();
                dismiss();
              },
              style: compactFlashButton(),
              child: Text(t('flash_rate_app_action')),
            ),
          ],
        ),
      ],
    );
  }
}
