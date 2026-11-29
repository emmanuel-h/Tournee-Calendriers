import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/presentation/campaign/open_campaign_ended.dart';
import 'package:tournee_calendriers/presentation/my_sectors/my_sectors_notifier.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// The top of Accueil's list once the centre de secours ended the year
/// (PLAN §5.22, RunEnded mockup), where « Commencer une tournée » was:
/// « ■ Campagne 2026 terminée » over « Merci ! Les maisons ne peuvent plus
/// être marquées. La prochaine campagne démarrera plus tard. ». Nothing
/// while the year runs, nor while its end is not known yet. Known from the
/// phone's copy, so an offline start shows it too.
final class CampaignEndedNote extends ConsumerWidget {
  const CampaignEndedNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ended = ref.watch(openCampaignEndedProvider).value ?? false;
    final year = ref.watch(
      currentSectorProvider.select((sector) => sector?.campaign.value),
    );
    if (!ended || year == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      // A status for screen readers: said when it appears.
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Container(
          key: const Key('home.campaignEnded'),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: colors.ground,
            border: Border.all(color: colors.divider),
            borderRadius: BorderRadius.circular(AppSizes.campaignCardRadius),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Icon(Icons.stop, size: AppSizes.smallIcon, color: colors.muted),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      l10n.homeCampaignEndedTitle(year),
                      style: AppTextStyles.body.copyWith(
                        color: colors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.homeCampaignEndedBody,
                      style: AppTextStyles.body.copyWith(
                        color: colors.muted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
