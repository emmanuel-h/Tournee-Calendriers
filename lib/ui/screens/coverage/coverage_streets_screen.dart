import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_notifier.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/ui/components/screen_problem.dart';
import 'package:tournee_calendriers/ui/components/section_header.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_words.dart';
import 'package:tournee_calendriers/ui/screens/coverage/organise_actions.dart';
import 'package:tournee_calendriers/ui/screens/coverage/street_actions_sheet.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// « Rues dans un secteur » (PLAN §5.22, #178, mockups CoverageStreets and
/// CoverageStreetSheet), pushed from the Couverture: « CS Villefranche ·
/// 393 rues », « Chercher une rue », then the streets the CS's secteurs
/// hold, by secteur (« Secteur 49 (38) »), each with a ⋮ opening its
/// actions: move it, change its part, remove it from its secteur.
///
/// It shows the Couverture the CS page keeps read (the same provider), so
/// opening it asks nothing; an action reads it again.
final class CoverageStreetsScreen extends ConsumerStatefulWidget {
  const CoverageStreetsScreen({super.key, required this.centre});

  final RescueCentre centre;

  @override
  ConsumerState<CoverageStreetsScreen> createState() =>
      _CoverageStreetsScreenState();
}

/// A `State`: the screen owns the text searched.
final class _CoverageStreetsScreenState
    extends ConsumerState<CoverageStreetsScreen> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final provider = coverageProvider(widget.centre);
    final state = ref.watch(provider);
    final count = switch (state) {
      CoverageShown(:final coverage) => coverage.held.length,
      CoverageLoading() || CoverageFailed() => null,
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
            Text(l10n.coverageHeldTitle),
            Text(
              count == null
                  ? widget.centre.name
                  : l10n.coverageLine(
                      widget.centre.name,
                      l10n.coverageStreets(count),
                    ),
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
            messageKey: const Key('held.problem'),
            retryKey: const Key('held.retry'),
            onRetry: problem == CoverageProblem.notAllowed
                ? null
                : () => unawaited(ref.read(provider.notifier).retry()),
          ),
          final CoverageShown shown => _shown(context, shown),
        },
      ),
    );
  }

  Widget _shown(BuildContext context, CoverageShown shown) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final groups = shown.heldGroups(_query);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.gutter,
            4,
            AppSizes.gutter,
            4,
          ),
          child: TextField(
            key: const Key('held.search'),
            onChanged: (text) => setState(() => _query = text),
            style: AppTextStyles.bodyLarge,
            textInputAction: TextInputAction.search,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            decoration: InputDecoration(
              hintText: l10n.coverageHeldSearch,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            key: const Key('held.list'),
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              if (groups.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    l10n.coverageHeldNone,
                    key: const Key('held.none'),
                    style: AppTextStyles.body.copyWith(color: colors.muted),
                  ),
                ),
              for (final group in groups) ...[
                SectionHeader(
                  l10n.coverageHeldGroup(
                    group.sector.value,
                    group.streets.length,
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: colors.divider)),
                  ),
                  child: Column(
                    children: [
                      for (final street in group.streets)
                        _HeldTile(
                          key: ValueKey('held.${street.street.value}'),
                          street: street,
                          busy: shown.busyStreets.contains(street.street),
                          onTap: () => _open(context, shown, street),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// The sheet of [street], then what was chosen in it.
  Future<void> _open(
    BuildContext context,
    CoverageShown shown,
    HeldStreet street,
  ) async {
    final action = await showHeldStreetSheet(
      context,
      street,
      sectors: shown.sectors,
    );
    if (action == null || !context.mounted) return;
    await runStreetAction(context, ref, widget.centre, action);
  }
}

/// A street held: « Rue des Lilas » over « Impairs 1–57 · pairs 2–30 »,
/// with ⋮; a tap on the row or ⋮ opens its sheet. While an action runs on
/// it, a progress replaces ⋮.
final class _HeldTile extends StatelessWidget {
  const _HeldTile({
    super.key,
    required this.street,
    required this.busy,
    required this.onTap,
  });

  final HeldStreet street;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CoverageTile(
      title: street.name.text,
      details: heldPartWords(l10n, street),
      onTap: busy ? null : onTap,
      trailing: busy
          ? const SizedBox(
              width: AppSizes.minTapTarget,
              height: AppSizes.minTapTarget,
              child: Center(child: CircularProgressIndicator()),
            )
          : IconButton(
              key: ValueKey('held.${street.street.value}.actions'),
              tooltip: l10n.coverageStreetActions(street.name.text),
              onPressed: onTap,
              icon: const Icon(Icons.more_vert),
            ),
    );
  }
}
