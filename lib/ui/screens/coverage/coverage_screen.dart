import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/presentation/centre/centre_notifier.dart';
import 'package:tournee_calendriers/presentation/centre/centre_state.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_notifier.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/ui/components/screen_problem.dart';
import 'package:tournee_calendriers/ui/components/section_header.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_words.dart';
import 'package:tournee_calendriers/ui/screens/coverage/gap_sheet.dart';
import 'package:tournee_calendriers/ui/screens/coverage/organise_actions.dart';
import 'package:tournee_calendriers/ui/screens/coverage/street_actions_sheet.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// The Couverture of a centre de secours (PLAN §5.22, mockup Couverture),
/// pushed from COUVERTURE on the CS page: a card per commune (« 412 rues ·
/// 393 dans un secteur · 5 hors CS »), « ⚠ SANS SECTEUR (n) » (three rows,
/// then « Voir les n autres »), each gap with « + ▾ » opening its sheet,
/// « ⚠ CHEVAUCHEMENTS (n) », each opening its sheet (#178), « Hors CS (n) › »
/// and « Rues dans un secteur (n) › ».
final class CoverageScreen extends ConsumerStatefulWidget {
  const CoverageScreen({super.key, required this.centre});

  final RescueCentre centre;

  @override
  ConsumerState<CoverageScreen> createState() => _CoverageScreenState();
}

final class _CoverageScreenState extends ConsumerState<CoverageScreen> {
  /// How many gaps show before « Voir les n autres ».
  static const _firstGaps = 3;

  /// Whether « Voir les n autres » was tapped.
  var _allGaps = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final centre = widget.centre;
    final provider = coverageProvider(centre);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    // The year from the CS page under this screen, which keeps it read.
    final year = switch (ref.watch(centreProvider(centre))) {
      CentreShown(card: final card?) => card.year.value,
      _ => null,
    };
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: AppSizes.titleBarWithSubtitleHeight,
        titleSpacing: 4,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            Text(l10n.coverageTitle),
            Text(
              year == null
                  ? centre.name
                  : l10n.coverageSubtitle(centre.name, year),
              style: AppTextStyles.small.copyWith(color: colors.muted),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: switch (state) {
          CoverageLoading() => const Center(child: CircularProgressIndicator()),
          CoverageFailed(:final problem) => ScreenProblem(
            message: problemWords(l10n, problem),
            messageKey: const Key('coverage.problem'),
            retryKey: const Key('coverage.retry'),
            // Asking again would be refused again: no « Réessayer ».
            onRetry: problem == CoverageProblem.notAllowed
                ? null
                : () => unawaited(notifier.retry()),
          ),
          final CoverageShown shown => _shown(context, shown),
        },
      ),
    );
  }

  Widget _shown(BuildContext context, CoverageShown shown) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final gaps = shown.coverage.gaps;
    final overlaps = shown.coverage.overlaps;
    final visibleGaps = _allGaps || gaps.length <= _firstGaps
        ? gaps
        : gaps.take(_firstGaps).toList();
    final border = BoxDecoration(
      border: Border(top: BorderSide(color: colors.divider)),
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        for (final card in shown.coverage.communes)
          _CommuneCard(
            key: ValueKey('coverage.commune.${card.commune.inseeCode.value}'),
            card: card,
          ),
        if (gaps.isNotEmpty) ...[
          _WarningHeader(l10n.coverageGapsHeader(gaps.length)),
          DecoratedBox(
            decoration: border,
            child: Column(
              children: [
                for (final gap in visibleGaps)
                  _GapTile(
                    key: ValueKey('coverage.gap.${gap.street.value}'),
                    gap: gap,
                    namesCommune: shown.namesCommunes,
                    busy: shown.busy.contains(gap.street),
                    onTap: () => _openGap(context, gap),
                  ),
                if (visibleGaps.length < gaps.length)
                  _SeeMoreTile(
                    count: gaps.length - visibleGaps.length,
                    onTap: () => setState(() => _allGaps = true),
                  ),
              ],
            ),
          ),
        ],
        if (overlaps.isNotEmpty) ...[
          _WarningHeader(l10n.coverageOverlapsHeader(overlaps.length)),
          DecoratedBox(
            decoration: border,
            child: Column(
              children: [
                for (final overlap in overlaps)
                  CoverageTile(
                    key: ValueKey('coverage.overlap.${overlap.street.value}'),
                    title: overlap.name.text,
                    details: _withCommune(
                      l10n,
                      l10n.coverageLine(
                        spanWords(l10n, overlap.numbers),
                        sectorsWords(l10n, overlap.sectors),
                      ),
                      overlap.commune.name,
                      shown.namesCommunes,
                    ),
                    trailing: _busyOr(
                      shown.coverage
                          .heldOf(overlap.street)
                          .any(
                            (held) => shown.busyStreets.contains(held.street),
                          ),
                      const RowChevron(),
                    ),
                    onTap: () => _openOverlap(context, shown, overlap),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSizes.gutter),
        DecoratedBox(
          decoration: border,
          child: CoverageTile(
            key: const Key('coverage.outside'),
            title: l10n.coverageOutsideRow(shown.coverage.outside.length),
            details: l10n.coverageOutsideRowDetail,
            trailing: const RowChevron(),
            onTap: () =>
                context.push(AppRoutes.coverageOutside, extra: widget.centre),
          ),
        ),
        CoverageTile(
          key: const Key('coverage.held'),
          title: l10n.coverageHeldRow(shown.coverage.held.length),
          details: l10n.coverageHeldRowDetail,
          trailing: const RowChevron(),
          onTap: () =>
              context.push(AppRoutes.coverageStreets, extra: widget.centre),
        ),
      ],
    );
  }

  /// The sheet of [overlap]: a block per secteur holding the street.
  Future<void> _openOverlap(
    BuildContext context,
    CoverageShown shown,
    CoverageOverlap overlap,
  ) async {
    final action = await showOverlapSheet(
      context,
      overlap,
      held: shown.coverage.heldOf(overlap.street),
      sectors: shown.sectors,
    );
    if (action == null || !context.mounted) return;
    await runStreetAction(context, ref, widget.centre, action);
  }

  /// The sheet of [gap], then what was chosen in it.
  Future<void> _openGap(BuildContext context, CoverageGap gap) async {
    final shown = ref.read(coverageProvider(widget.centre));
    if (shown is! CoverageShown) return;
    final choice = await showGapSheet(context, gap, sectors: shown.sectors);
    if (choice == null || !context.mounted) return;
    await runGapChoice(context, ref, widget.centre, gap, choice);
  }
}

/// A progress while [busy], [idle] otherwise.
Widget _busyOr(bool busy, Widget idle) => busy
    ? const SizedBox(
        width: AppSizes.minTapTarget,
        height: AppSizes.minTapTarget,
        child: Center(child: CircularProgressIndicator()),
      )
    : idle;

/// [details], then « · Gleizé » when the Couverture spans several
/// communes.
String _withCommune(
  AppLocalizations l10n,
  String details,
  String commune,
  bool namesCommune,
) => namesCommune ? l10n.coverageLine(details, commune) : details;

/// « ! SANS SECTEUR (14) »: the amber badge and the header.
final class _WarningHeader extends StatelessWidget {
  const _WarningHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
    child: Row(
      spacing: 8,
      children: [
        const WarningBadge(),
        Expanded(child: SectionHeader(label, padding: EdgeInsets.zero)),
      ],
    ),
  );
}

/// The card of a commune: « Villefranche-sur-Saône » over « 412 rues · 393
/// dans un secteur · 5 hors CS ».
final class _CommuneCard extends StatelessWidget {
  const _CommuneCard({super.key, required this.card});

  final CommuneCoverage card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSizes.gutter, 4, AppSizes.gutter, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.divider),
        borderRadius: BorderRadius.circular(AppSizes.campaignCardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          Text(
            card.commune.name,
            style: AppTextStyles.sectorRowTitle.copyWith(color: colors.ink),
          ),
          Text(
            countsWords(
              l10n,
              streets: card.streets,
              inSector: card.inSector,
              outside: card.outside,
            ),
            style: AppTextStyles.small.copyWith(color: colors.muted),
          ),
        ],
      ),
    );
  }
}

/// A gap: « Rue Pasteur » over « Toute la rue · 22 numéros », with « + ▾ »;
/// a tap on the row or the button opens its sheet. While it is being set
/// aside, a progress replaces the button.
final class _GapTile extends StatelessWidget {
  const _GapTile({
    super.key,
    required this.gap,
    required this.namesCommune,
    required this.busy,
    required this.onTap,
  });

  final CoverageGap gap;
  final bool namesCommune;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    return CoverageTile(
      title: gap.name.text,
      details: _withCommune(
        l10n,
        gapWords(l10n, gap.numbers),
        gap.commune.name,
        namesCommune,
      ),
      onTap: busy ? null : onTap,
      trailing: busy
          ? const SizedBox(
              width: AppSizes.minTapTarget,
              height: AppSizes.minTapTarget,
              child: Center(child: CircularProgressIndicator()),
            )
          : Semantics(
              container: true,
              button: true,
              label: l10n.coverageGapActions(gap.name.text),
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: OutlinedButton(
                  key: ValueKey('coverage.gap.${gap.street.value}.actions'),
                  onPressed: onTap,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.accent,
                    side: BorderSide(
                      color: colors.accent,
                      width: AppSizes.borderWidth,
                    ),
                    minimumSize: const Size(
                      AppSizes.minTapTarget,
                      AppSizes.pillHeight,
                    ),
                    tapTargetSize: MaterialTapTargetSize.padded,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    '+ ▾',
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// « Voir les 11 autres › ».
final class _SeeMoreTile extends StatelessWidget {
  const _SeeMoreTile({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: colors.surface,
      child: InkWell(
        key: const Key('coverage.seeMore'),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.divider)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).coverageSeeMore(count),
                  style: AppTextStyles.body.copyWith(color: colors.muted),
                ),
              ),
              const RowChevron(),
            ],
          ),
        ),
      ),
    );
  }
}
