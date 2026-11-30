import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/presentation/centre/centre_notifier.dart';
import 'package:tournee_calendriers/presentation/centre/centre_state.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_notifier.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/ui/components/app_buttons.dart';
import 'package:tournee_calendriers/ui/components/screen_problem.dart';
import 'package:tournee_calendriers/ui/components/section_header.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';
import 'package:tournee_calendriers/ui/screens/centre/centre_dialogs.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_words.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// The CS page (PLAN §5.22, mockups Centre and CentreEnded), pushed by a
/// centre's header in « Tous les secteurs »: « CS Villefranche » over
/// « Centre de secours · 3 secteurs », the CAMPAGNE card (the year, « En
/// cours » or « Terminée », « Terminer 2026 », « Démarrer 2027 » and
/// « Rouvrir 2026 » for an admin holding « Campagne »), then SECTEURS, a
/// tap opening a secteur, and « + Nouveau secteur » for an admin holding
/// « Secteurs », and COUVERTURE for an admin holding « Rues » (#177).
/// Needs the network: offline it says so and offers « Réessayer ».
final class CentreScreen extends ConsumerWidget {
  const CentreScreen({super.key, required this.centre});

  final RescueCentre centre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final provider = centreProvider(centre);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: AppSizes.titleBarWithSubtitleHeight,
        titleSpacing: 4,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            Text(centre.name),
            if (state case CentreShown(:final sectors))
              Text(
                l10n.centreSubtitle(sectors.length),
                key: const Key('centre.subtitle'),
                style: AppTextStyles.small.copyWith(color: colors.muted),
              ),
          ],
        ),
      ),
      body: SafeArea(
        child: switch (state) {
          CentreLoading() => const Center(child: CircularProgressIndicator()),
          CentreOffline() => ScreenProblem(
            message: l10n.centreOffline,
            messageKey: const Key('centre.offline'),
            retryKey: const Key('centre.retry'),
            onRetry: () => unawaited(notifier.retry()),
          ),
          // Asking again would be refused again: no « Réessayer ».
          CentreNotAdmin() => ScreenProblem(
            message: l10n.notAdminAnyMore,
            messageKey: const Key('centre.notAdmin'),
          ),
          final CentreShown shown => ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              if (shown.card case final card?) ...[
                SectionHeader(l10n.centreCampaignHeader),
                _CampaignCardView(
                  card: card,
                  sectors: shown.sectors.length,
                  run: shown.run,
                  onEnd: () async {
                    final confirmed = await confirmEndCampaign(
                      context,
                      year: card.year.value,
                      sectors: shown.sectors.length,
                      centre: shown.name,
                    );
                    if (confirmed) await notifier.end();
                  },
                  onStart: () async {
                    final confirmed = await confirmStartCampaign(
                      context,
                      card: card,
                      sectors: shown.sectors.length,
                    );
                    if (confirmed) await notifier.start();
                  },
                  onReopen: () => unawaited(notifier.reopen()),
                ),
              ],
              SectionHeader(l10n.centreSectors(shown.sectors.length)),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colors.divider)),
                ),
                child: Column(
                  children: [
                    for (final row in shown.sectors)
                      _SectorTile(
                        key: ValueKey('centre.sector.${row.id.value}'),
                        row: row,
                        onTap: () async {
                          await notifier.open(row.id);
                          // Its screens are the normal ones: Accueil.
                          if (context.mounted) context.go(AppRoutes.home);
                        },
                      ),
                    if (shown.canCreateSector)
                      _NewSectorTile(
                        onTap: () =>
                            context.push(AppRoutes.create, extra: centre),
                      ),
                  ],
                ),
              ),
              if (shown.showsCoverage) _CoverageSummary(centre: centre),
            ],
          ),
        },
      ),
    );
  }
}

/// The CAMPAGNE card: « 2026 » with « ● En cours » or « ■ Terminée »; while
/// it runs, « 14 tournées validées dans les 3 secteurs. » and « ■ Terminer
/// 2026 »; once ended, « Par Léa, le 15 janv. », what to do next,
/// « ▶ Démarrer 2027 » and « Rouvrir 2026 ». While an action runs, a
/// progress replaces the buttons; a failure is said under them.
final class _CampaignCardView extends StatelessWidget {
  const _CampaignCardView({
    required this.card,
    required this.sectors,
    required this.run,
    required this.onEnd,
    required this.onStart,
    required this.onReopen,
  });

  final CampaignCard card;

  /// How many secteurs the centre has: « dans les 3 secteurs ».
  final int sectors;
  final CentreRun run;
  final VoidCallback onEnd;
  final VoidCallback onStart;
  final VoidCallback onReopen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final muted = AppTextStyles.body.copyWith(color: colors.muted, height: 1.4);
    final next = card.nextYear;
    final endedAt = card.endedAt;
    final busy = run is CentreRunning;
    return Container(
      key: const Key('centre.campaign'),
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.gutter),
      padding: const EdgeInsets.all(AppSizes.gutter),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.divider),
        borderRadius: BorderRadius.circular(AppSizes.campaignCardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${card.year.value}',
                  style: AppTextStyles.sectorTitle.copyWith(color: colors.ink),
                ),
              ),
              _SeasonWord(ended: card.ended),
            ],
          ),
          if (!card.ended)
            Text(
              l10n.centreRoundsIn(
                l10n.centreRounds(card.validatedRounds),
                sectors,
              ),
              key: const Key('centre.rounds'),
              style: muted,
            )
          else ...[
            if (endedAt != null)
              Text(
                switch (card.endedBy) {
                  final name? => l10n.centreEndedBy(name, endedAt),
                  null => l10n.centreEndedOn(endedAt),
                },
                key: const Key('centre.endedBy'),
                style: AppTextStyles.small.copyWith(color: colors.muted),
              ),
            Text(
              [
                l10n.centreEndedFrozen,
                if (next != null) l10n.centreEndedPrepare(next.value),
              ].join(' '),
              style: muted,
            ),
          ],
          if (busy)
            const SizedBox(
              height: AppSizes.compactButtonHeight,
              child: Center(
                child: CircularProgressIndicator(key: Key('centre.running')),
              ),
            )
          else ...[
            if (card.canEnd)
              SecondaryButton(
                key: const Key('centre.end'),
                label: l10n.centreEnd(card.year.value),
                strong: true,
                compact: true,
                leading: const Icon(Icons.stop),
                onPressed: onEnd,
              ),
            if (card.canStart && next != null)
              PrimaryButton(
                key: const Key('centre.start'),
                label: l10n.centreStart(next.value),
                compact: true,
                icon: Icons.play_arrow,
                onPressed: onStart,
              ),
            if (card.canReopen)
              TextButton(
                key: const Key('centre.reopen'),
                style: TextButton.styleFrom(
                  foregroundColor: colors.accent,
                  minimumSize: const Size.fromHeight(AppSizes.minTapTarget),
                ),
                onPressed: onReopen,
                child: Text(l10n.centreReopen(card.year.value)),
              ),
          ],
          if (run case CentreFailed(:final failure))
            Semantics(
              liveRegion: true,
              child: Text(
                switch (failure) {
                  CentreActionFailure.noNetwork => l10n.centreFailedNoNetwork,
                  CentreActionFailure.notAllowed => l10n.centreFailedNotAllowed,
                  CentreActionFailure.changedMeanwhile =>
                    l10n.centreFailedChanged,
                },
                key: const Key('centre.failure'),
                style: AppTextStyles.body.copyWith(color: colors.alert),
              ),
            ),
        ],
      ),
    );
  }
}

/// « ● En cours » in green, or « ■ Terminée » in grey: a glyph and a word,
/// never the colour alone.
final class _SeasonWord extends StatelessWidget {
  const _SeasonWord({required this.ended});

  final bool ended;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final colour = ended ? colors.muted : colors.doneInk;
    return Row(
      key: Key(ended ? 'centre.state.ended' : 'centre.state.running'),
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        if (ended)
          Icon(Icons.stop, size: AppSizes.campaignEndedGlyph, color: colour)
        else
          Container(
            width: AppSizes.roundDot,
            height: AppSizes.roundDot,
            decoration: BoxDecoration(shape: BoxShape.circle, color: colour),
          ),
        Text(
          ended ? l10n.centreEnded : l10n.centreRunning,
          style: AppTextStyles.small.copyWith(
            color: colour,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// « Secteur 49 › » over « 5 membres · 38 rues »; « Aucun membre » in red,
/// with its own words so not by colour alone.
final class _SectorTile extends StatelessWidget {
  const _SectorTile({super.key, required this.row, required this.onTap});

  final CentreSectorRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final title = l10n.centreSectorTitle(row.number);
    final details = l10n.centreSectorDetails(
      l10n.allSectorsMembers(row.members),
      l10n.centreSectorStreets(row.streets),
    );
    return Semantics(
      button: true,
      label: l10n.allSectorsRowSemantics(title, details),
      excludeSemantics: true,
      child: Material(
        color: colors.surface,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSizes.sectorRowHeight,
            ),
            padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.divider)),
            ),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.sectorRowTitle.copyWith(
                          color: colors.ink,
                        ),
                      ),
                      Text(
                        details,
                        style: AppTextStyles.small.copyWith(
                          color: row.members == 0
                              ? colors.accent
                              : colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: AppSizes.smallIcon,
                  color: colors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// « + Nouveau secteur », in red: « Nouveau secteur » with this centre
/// picked.
final class _NewSectorTile extends StatelessWidget {
  const _NewSectorTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: colors.surface,
      child: InkWell(
        key: const Key('centre.newSector'),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppSizes.choiceRowHeight,
          ),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.divider)),
          ),
          child: Text(
            AppLocalizations.of(context).centreNewSector,
            style: AppTextStyles.body.copyWith(
              color: colors.accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// COUVERTURE (PLAN §5.22, mockup Centre): « ! 14 rues sans secteur »
/// over « 412 rues · 398 dans un secteur », « ! 2 chevauchements », or
/// « ✓ Tout est couvert »; each opens the Couverture. Computed while the
/// page shows (`coverageProvider`, which the Couverture then reuses).
final class _CoverageSummary extends ConsumerWidget {
  const _CoverageSummary({required this.centre});

  final RescueCentre centre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final state = ref.watch(coverageProvider(centre));
    void open() => context.push(AppRoutes.coverage, extra: centre);
    final rows = switch (state) {
      CoverageLoading() => [
        CoverageTile(
          key: const Key('centre.coverage.loading'),
          title: l10n.centreCoverageLoading,
          trailing: const SizedBox(
            width: AppSizes.minTapTarget,
            height: AppSizes.minTapTarget,
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      ],
      CoverageFailed(:final problem) => [
        CoverageTile(
          key: const Key('centre.coverage.problem'),
          title: l10n.centreCoverageHeaderAlone,
          details: problemWords(l10n, problem),
          trailing: problem == CoverageProblem.notAllowed
              ? null
              : TextButton(
                  key: const Key('centre.coverage.retry'),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.accent,
                    minimumSize: const Size(
                      AppSizes.minTapTarget,
                      AppSizes.minTapTarget,
                    ),
                  ),
                  onPressed: () => unawaited(
                    ref.read(coverageProvider(centre).notifier).retry(),
                  ),
                  child: Text(l10n.retry),
                ),
        ),
      ],
      final CoverageShown shown => [
        if (shown.coverage.gaps.isNotEmpty)
          CoverageTile(
            key: const Key('centre.coverage.gaps'),
            leading: const WarningBadge(alert: true),
            title: l10n.centreCoverageGaps(shown.coverage.gaps.length),
            details: countsWords(
              l10n,
              streets: shown.streets,
              inSector: shown.inSector,
            ),
            trailing: const RowChevron(),
            onTap: open,
          ),
        if (shown.coverage.overlaps.isNotEmpty)
          CoverageTile(
            key: const Key('centre.coverage.overlaps'),
            leading: const WarningBadge(alert: true),
            title: l10n.centreCoverageOverlaps(shown.coverage.overlaps.length),
            details: l10n.centreCoverageOverlapsDetail,
            trailing: const RowChevron(),
            onTap: open,
          ),
        if (shown.allCovered)
          CoverageTile(
            key: const Key('centre.coverage.covered'),
            leading: Icon(
              Icons.check,
              size: AppSizes.coverageAlertBadge,
              color: colors.doneInk,
            ),
            title: l10n.centreCoverageAllCovered,
            details: countsWords(
              l10n,
              streets: shown.streets,
              inSector: shown.inSector,
            ),
            trailing: const RowChevron(),
            onTap: open,
          ),
      ],
    };
    final names = switch (state) {
      final CoverageShown shown => shown.communeNames,
      _ => const <String>[],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          names.isEmpty
              ? l10n.centreCoverageHeaderAlone
              : l10n.centreCoverageHeader(names.join(', ')),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.divider)),
          ),
          child: Column(children: rows),
        ),
      ],
    );
  }
}
