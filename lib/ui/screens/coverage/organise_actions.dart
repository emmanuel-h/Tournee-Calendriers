import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_notifier.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/ui/components/action_snack_bar.dart';
import 'package:tournee_calendriers/ui/components/confirm_dialog.dart';
import 'package:tournee_calendriers/ui/components/street_part_words.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_words.dart';
import 'package:tournee_calendriers/ui/screens/coverage/gap_sheet.dart';
import 'package:tournee_calendriers/ui/screens/coverage/street_actions_sheet.dart';
import 'package:tournee_calendriers/ui/screens/street_part/street_part_screen.dart';

// What the Couverture and « Rues dans un secteur » do once a sheet was
// answered (PLAN §5.22, #178): the notifier asked, a confirmation or
// « Partie de la rue » first when needed, the end said in a snackbar.

/// Runs [choice], made in the sheet of [gap].
Future<void> runGapChoice(
  BuildContext context,
  WidgetRef ref,
  RescueCentre centre,
  CoverageGap gap,
  GapChoice choice,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final notifier = ref.read(coverageProvider(centre).notifier);
  switch (choice) {
    case GapAside():
      final failure = await notifier.setAside(gap.street);
      if (failure != null) {
        showMessageSnackBar(
          messenger,
          message: outsideFailureWords(l10n, failure),
        );
      }
    case GapToSector(:final sector):
      _say(
        messenger,
        l10n,
        await notifier.addGap(gap.street, sector),
        done: l10n.coverageAdded(gap.name.text, sector.value),
        target: sector,
      );
    case GapPart():
      final request = await notifier.readGapPart(gap.street);
      if (request == null || !context.mounted) return;
      switch (request) {
        case Err(:final failure):
          showMessageSnackBar(
            messenger,
            message: organiseProblemWords(l10n, failure),
          );
        case Ok(value: final request):
          final part = await showStreetPart(context, request);
          if (part == null || !context.mounted) return;
          final shown = ref.read(coverageProvider(centre));
          if (shown is! CoverageShown) return;
          final sector = await showPartTargetSheet(
            context,
            street: gap.name.text,
            part: streetPartText(l10n, part, capitalised: false),
            sectors: shown.sectors,
          );
          if (sector == null) return;
          _say(
            messenger,
            l10n,
            await notifier.addGap(gap.street, sector, part: part),
            done: l10n.coverageAdded(gap.name.text, sector.value),
            target: sector,
          );
      }
  }
}

/// Runs [action], chosen for a street a secteur holds.
Future<void> runStreetAction(
  BuildContext context,
  WidgetRef ref,
  RescueCentre centre,
  StreetAction action,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final notifier = ref.read(coverageProvider(centre).notifier);
  final street = action.street;
  final name = street.name.text;
  switch (action) {
    case MoveStreetTo(:final to):
      _say(
        messenger,
        l10n,
        await notifier.move(street.street, from: street.sector, to: to),
        done: l10n.coverageMoved(name, to.value),
        target: to,
      );
    case RemoveStreetFrom():
      final confirmed = await showConfirmDialog(
        context,
        name: 'coverage.confirmRemove',
        title: l10n.coverageRemoveTitle(name, street.sector.value),
        body: l10n.coverageRemoveBody(street.sector.value),
        confirmLabel: l10n.coverageRemoveOk,
        destructive: true,
      );
      if (!confirmed) return;
      _say(
        messenger,
        l10n,
        await notifier.remove(street.street, from: street.sector),
        done: l10n.coverageRemoved(name, street.sector.value),
        target: street.sector,
      );
    case ChangeStreetPartOf():
      final request = await notifier.readPart(street.street, of: street.sector);
      if (request == null || !context.mounted) return;
      switch (request) {
        case Err(:final failure):
          showMessageSnackBar(
            messenger,
            message: organiseProblemWords(l10n, failure, target: street.sector),
          );
        case Ok(value: final request):
          final part = await showStreetPart(context, request);
          if (part == null || !context.mounted) return;
          var outcome = await notifier.changePart(
            street.street,
            part,
            of: street.sector,
          );
          if (outcome case OrganiseNeedsConfirmation(:final count)) {
            if (!context.mounted) return;
            final confirmed = await showConfirmDialog(
              context,
              name: 'coverage.confirmPart',
              title: l10n.streetPartConfirmTitle,
              body: l10n.streetPartConfirmBody(count),
              confirmLabel: l10n.streetPartConfirmOk,
            );
            if (!confirmed) return;
            outcome = await notifier.changePart(
              street.street,
              part,
              of: street.sector,
              confirmed: true,
            );
          }
          _say(messenger, l10n, outcome, target: street.sector);
      }
  }
}

/// Says how [outcome] ended: [done] once it passed (nothing when null), its
/// problem otherwise.
void _say(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  OrganiseOutcome outcome, {
  String? done,
  required SectorNumber target,
}) {
  final message = switch (outcome) {
    OrganiseDone() => done,
    OrganiseRefused(:final problem) => organiseProblemWords(
      l10n,
      problem,
      target: target,
    ),
    OrganiseSkipped() || OrganiseNeedsConfirmation() => null,
  };
  if (message != null) showMessageSnackBar(messenger, message: message);
}
