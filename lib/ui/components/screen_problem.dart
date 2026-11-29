import 'package:flutter/material.dart';
import 'package:tournee_calendriers/ui/components/app_buttons.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// Why a screen read from the server cannot be shown, centred in it:
/// « Pas de réseau : la liste ne peut pas être affichée. » with
/// « Réessayer » ([onRetry], named [retryKey] for tests), or « Vous n'êtes
/// plus administrateur. » alone (« Tous les secteurs », the CS page).
final class ScreenProblem extends StatelessWidget {
  const ScreenProblem({
    super.key,
    required this.message,
    required this.messageKey,
    this.onRetry,
    this.retryKey,
  });

  final String message;
  final Key messageKey;
  final VoidCallback? onRetry;
  final Key? retryKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final onRetry = this.onRetry;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                key: messageKey,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: colors.muted),
              ),
            ),
            if (onRetry != null)
              PillButton(key: retryKey, label: l10n.retry, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
