import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/presentation/edit_street/move_street_notifier.dart';
import 'package:tournee_calendriers/ui/components/sheet_scaffold.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_words.dart';
import 'package:tournee_calendriers/ui/screens/coverage/sheet_rows.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// How « Déplacer Rue des Lilas » ended: the secteur chosen and what the
/// move gave.
typedef MoveSheetResult = ({SectorNumber to, OrganiseOutcome outcome});

/// « Déplacer Rue des Lilas » from edit mode (PLAN §5.22, #178, mockup
/// EditMove): « Ses numéros, ses immeubles et les marques de 2026 partent
/// avec elle. », « Vers le secteur 50 » per other secteur of the CS, and
/// « Connexion internet nécessaire. ». The sheet stays open while the
/// street moves (a progress on its row), then closes with the result;
/// null when it was closed before.
Future<MoveSheetResult?> showMoveSheet(
  BuildContext context, {
  required StreetId street,
  required String name,
  required int year,
}) => showAppBottomSheet<MoveSheetResult>(
  context: context,
  builder: (context) => _MoveSheet(street: street, name: name, year: year),
);

final class _MoveSheet extends ConsumerWidget {
  const _MoveSheet({
    required this.street,
    required this.name,
    required this.year,
  });

  final StreetId street;
  final String name;
  final int year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    // `watch`: the sheet keeps the notifier alive (it is `autoDispose`) and
    // shows each of its states.
    final state = ref.watch(moveStreetSheetProvider);
    final note = AppTextStyles.small.copyWith(color: colors.muted);
    return SheetScaffold(
      spacing: 0,
      children: [
        const SizedBox(height: 12),
        SheetHeading(
          title: l10n.editMoveTitle(name),
          subtitle: l10n.editMoveBody(year),
        ),
        switch (state) {
          MoveTargetsLoading() => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          MoveTargetsFailed(:final problem) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              problem == OrganiseProblem.gone
                  ? l10n.editMoveGone
                  : organiseProblemWords(l10n, problem),
              key: const Key('editMove.problem'),
              style: AppTextStyles.body.copyWith(color: colors.ink),
            ),
          ),
          MoveTargetsShown(:final sectors) when sectors.isEmpty => Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.editMoveNone,
              key: const Key('editMove.none'),
              style: AppTextStyles.body.copyWith(color: colors.ink),
            ),
          ),
          MoveTargetsShown(:final sectors, :final moving) => Column(
            children: [
              for (final to in sectors)
                SheetRow(
                  key: ValueKey('editMove.to.${to.value}'),
                  title: l10n.editMoveTo(to.value),
                  trailing: moving == to
                      ? const SizedBox(
                          width: AppSizes.smallIcon,
                          height: AppSizes.smallIcon,
                          child: CircularProgressIndicator(),
                        )
                      : null,
                  onTap: moving != null
                      ? null
                      : () async {
                          final outcome = await ref
                              .read(moveStreetSheetProvider.notifier)
                              .move(street, to);
                          if (context.mounted) {
                            Navigator.of(context)
                                .pop((to: to, outcome: outcome));
                          }
                        },
                ),
            ],
          ),
        },
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(l10n.editMoveNetwork, style: note),
        ),
      ],
    );
  }
}
