import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/application/use_cases/organise_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/sector/sector_summary.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_notifier.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';
import 'package:tournee_calendriers/presentation/my_sectors/my_sectors_notifier.dart';

/// What « Déplacer Rue des Lilas » shows (#178, mockup EditMove).
/// `sealed`: the sheet handles each case.
sealed class MoveStreetState {
  const MoveStreetState();
}

/// The other secteurs of the CS are being read.
final class MoveTargetsLoading extends MoveStreetState {
  const MoveTargetsLoading();

  @override
  bool operator ==(Object other) => other is MoveTargetsLoading;

  @override
  int get hashCode => (MoveTargetsLoading).hashCode;
}

/// The other secteurs could not be read, for [problem].
final class MoveTargetsFailed extends MoveStreetState {
  const MoveTargetsFailed(this.problem);

  final OrganiseProblem problem;

  @override
  bool operator ==(Object other) =>
      other is MoveTargetsFailed && other.problem == problem;

  @override
  int get hashCode => problem.hashCode;

  @override
  String toString() => 'MoveTargetsFailed(${problem.name})';
}

/// « Vers le secteur 50 », one row per other secteur of the CS, by number;
/// [moving] is the one the street is being moved to.
final class MoveTargetsShown extends MoveStreetState {
  MoveTargetsShown(List<SectorNumber> sectors, {this.moving})
    : sectors = List.unmodifiable(sectors);

  /// Read-only; empty for a CS of one secteur.
  final List<SectorNumber> sectors;
  final SectorNumber? moving;

  @override
  bool operator ==(Object other) =>
      other is MoveTargetsShown &&
      other.moving == moving &&
      other.sectors.length == sectors.length &&
      other.sectors.indexed.every((entry) => sectors[entry.$1] == entry.$2);

  @override
  int get hashCode => Object.hash(moving, Object.hashAll(sectors));

  @override
  String toString() => 'MoveTargetsShown($sectors, moving: $moving)';
}

/// The sheet « Déplacer Rue des Lilas » of edit mode (#178). `autoDispose`:
/// the other secteurs are read again each time the sheet opens, and
/// forgotten when it closes.
final moveStreetSheetProvider =
    NotifierProvider.autoDispose<MoveStreetNotifier, MoveStreetState>(
      MoveStreetNotifier.new,
    );

/// Reads the other secteurs of the open secteur's CS (`ListMoveTargets`),
/// then moves a street there (`MoveStreet`). Needs the network.
final class MoveStreetNotifier extends Notifier<MoveStreetState> {
  /// What [ListMoveTargets] gave: the open secteur and the others by
  /// number.
  MoveTargets? _targets;

  @override
  MoveStreetState build() {
    // `read`, not `watch`: the sheet lists the secteurs of the secteur
    // open when it opened; a switch closes edit mode anyway.
    final sector = ref.read(currentSectorProvider);
    if (sector == null) return const MoveTargetsFailed(OrganiseProblem.gone);
    // `unawaited`: `build` must return the state now, the answer sets it
    // later.
    unawaited(_load(sector));
    return const MoveTargetsLoading();
  }

  Future<void> _load(SectorSummary sector) async {
    final read = await ref.read(listMoveTargetsProvider)(
      sector.id,
      sector.centre,
    );
    if (!ref.mounted) return;
    switch (read) {
      case Ok(:final value):
        _targets = value;
        state = MoveTargetsShown([for (final to in value.to) to.number]);
      case Err(:final failure):
        state = MoveTargetsFailed(problemOfOrganise(failure));
    }
  }

  /// « Vers le secteur [to] »: [street] goes there with its numbers, its
  /// buildings and this year's marks. Once done the open secteur no longer
  /// shows it.
  Future<OrganiseOutcome> move(StreetId street, SectorNumber to) async {
    final shown = state;
    final targets = _targets;
    if (shown is! MoveTargetsShown || shown.moving != null || targets == null) {
      return const OrganiseSkipped();
    }
    final SectorOverview target;
    switch ([
      for (final each in targets.to)
        if (each.number == to) each,
    ]) {
      case [final only]:
        target = only;
      case _:
        return const OrganiseSkipped();
    }
    state = MoveTargetsShown(shown.sectors, moving: to);
    final moved = await ref.read(moveStreetProvider)(
      street,
      from: targets.from,
      to: target,
    );
    if (!ref.mounted) return const OrganiseSkipped();
    state = MoveTargetsShown(shown.sectors);
    return switch (moved) {
      Ok() => const OrganiseDone(),
      Err(:final failure) => OrganiseRefused(problemOfOrganise(failure)),
    };
  }
}
