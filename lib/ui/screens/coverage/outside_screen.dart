import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_notifier.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/ui/components/action_snack_bar.dart';
import 'package:tournee_calendriers/ui/components/screen_problem.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_words.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// « Hors CS » (PLAN §5.22, mockup CoverageOutside), pushed from the
/// Couverture: the streets set aside for the centre, the latest first,
/// each « Villefranche-sur-Saône · par Léa, le 12 déc. » with
/// « Rétablir », which counts it « sans secteur » again.
final class OutsideScreen extends ConsumerWidget {
  const OutsideScreen({super.key, required this.centre});

  final RescueCentre centre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final provider = coverageProvider(centre);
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
            Text(l10n.coverageOutsideTitle),
            Text(
              l10n.coverageOutsideSubtitle(centre.name),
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
            messageKey: const Key('outside.problem'),
            retryKey: const Key('outside.retry'),
            onRetry: problem == CoverageProblem.notAllowed
                ? null
                : () => unawaited(notifier.retry()),
          ),
          final CoverageShown shown => ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  shown.outside.isEmpty
                      ? l10n.coverageOutsideNone
                      : l10n.coverageOutsideIntro,
                  key: const Key('outside.intro'),
                  style: AppTextStyles.body.copyWith(
                    color: colors.muted,
                    height: 1.4,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colors.divider)),
                ),
                child: Column(
                  children: [
                    for (final row in shown.outside)
                      CoverageTile(
                        key: ValueKey('outside.${row.street.value}'),
                        title: row.name,
                        details: _byWords(l10n, row),
                        trailing: _RestoreButton(
                          row: row,
                          busy: shown.busy.contains(row.street),
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final failure = await notifier.restore(row.street);
                            if (failure != null) {
                              showMessageSnackBar(
                                messenger,
                                message: outsideFailureWords(l10n, failure),
                              );
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        },
      ),
    );
  }

  /// « Villefranche-sur-Saône · par Léa, le 12 déc. ».
  String _byWords(AppLocalizations l10n, OutsideRow row) {
    if (row.byMe) return l10n.coverageOutsideByMe(row.commune, row.setAt);
    return switch (row.byName) {
      final name? => l10n.coverageOutsideBy(row.commune, name, row.setAt),
      null => l10n.coverageOutsideOn(row.commune, row.setAt),
    };
  }
}

/// « Rétablir », in red; a progress while it is under way.
final class _RestoreButton extends StatelessWidget {
  const _RestoreButton({
    required this.row,
    required this.busy,
    required this.onPressed,
  });

  final OutsideRow row;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    if (busy) {
      return const SizedBox(
        width: AppSizes.minTapTarget,
        height: AppSizes.minTapTarget,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Semantics(
      container: true,
      button: true,
      label: l10n.coverageRestoreSemantics(row.name),
      excludeSemantics: true,
      child: TextButton(
        key: ValueKey('outside.${row.street.value}.restore'),
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: colors.accent,
          minimumSize: const Size(AppSizes.minTapTarget, AppSizes.minTapTarget),
        ),
        child: Text(
          l10n.coverageRestore,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
