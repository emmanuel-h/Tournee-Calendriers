import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/application/ports/address_directory.dart';
import 'package:tournee_calendriers/application/ports/outside_streets.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/application/use_cases/coverage.dart';
import 'package:tournee_calendriers/application/use_cases/organise_centre.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';
import 'package:tournee_calendriers/presentation/street_part/street_part_state.dart';

/// The Couverture of one centre de secours.
///
/// `family`: one per centre. `autoDispose`: it is read again at each visit
/// of the CS page, which watches it for its COUVERTURE rows; the
/// Couverture and « Hors CS » screens, pushed over that page, watch the
/// same one, so opening them asks nothing again.
final coverageProvider = NotifierProvider.autoDispose
    .family<CoverageNotifier, CoverageState, RescueCentre>(
      CoverageNotifier.new,
    );

/// Reads the Couverture of a centre (`ReadCoverage`, PLAN §5.22), and sets
/// a gap aside (« Hors CS ») or puts a street back (« Rétablir »): once the
/// server has it, the Couverture is computed again from the BAN's answers
/// already read. Needs the network.
final class CoverageNotifier extends Notifier<CoverageState> {
  CoverageNotifier(this.centre);

  final RescueCentre centre;

  /// The CS's secteurs as the server gave them with the Couverture, by
  /// number: what the actions organising it (#178) are given.
  var _sectors = <SectorNumber, SectorOverview>{};

  @override
  CoverageState build() {
    // `unawaited`: `build` must return the state now, the answer sets it
    // later.
    unawaited(_load());
    return const CoverageLoading();
  }

  /// « Réessayer », after the server or the BAN could not answer.
  Future<void> retry() async {
    state = const CoverageLoading();
    await _load();
  }

  /// « Hors CS » on the gap of [street]. Null once done, or when nothing
  /// was done (no such gap, or already under way); otherwise why not.
  Future<OutsideActionFailure?> setAside(BanStreetId street) => _write(street, (
    shown,
  ) async {
    for (final gap in shown.coverage.gaps) {
      if (gap.street != street) continue;
      return switch (await ref.read(setStreetOutsideProvider)(centre, gap)) {
        Ok(:final value) => Ok((now) => now.coverage.setAside(value)),
        Err(:final failure) => Err(failure),
      };
    }
    return null;
  });

  /// « Rétablir » on [street] in the « Hors CS » list, as [setAside] says.
  Future<OutsideActionFailure?> restore(BanStreetId street) =>
      _write(street, (shown) async {
        if (!shown.coverage.outside.any((kept) => kept.id == street)) {
          return null;
        }
        return switch (await ref.read(restoreOutsideStreetProvider)(
          centre,
          street,
        )) {
          Ok() => Ok((now) => now.coverage.restore(street)),
          Err(:final failure) => Err(failure),
        };
      });

  /// Runs [act] on [street] while the Couverture is shown and nothing else
  /// is under way for it, [street] busy meanwhile; once it passes, the
  /// Couverture becomes what it gives.
  Future<OutsideActionFailure?> _write(
    BanStreetId street,
    Future<Result<_Change, OutsideFailure>?> Function(CoverageShown shown) act,
  ) async {
    final shown = state;
    if (shown is! CoverageShown || shown.busy.contains(street)) return null;
    state = shown.copyWith(busy: {...shown.busy, street});
    final done = await act(shown);
    if (!ref.mounted) return null;
    // What is shown now: another street may have changed meanwhile.
    final now = state;
    if (now is! CoverageShown) return null;
    final busy = {...now.busy}..remove(street);
    switch (done) {
      case null:
        state = now.copyWith(busy: busy);
        return null;
      case Ok(value: final change):
        state = now.copyWith(coverage: change(now), busy: busy);
        return null;
      case Err(:final failure):
        state = now.copyWith(busy: busy);
        return switch (failure) {
          OutsideFailure.noNetwork => OutsideActionFailure.noNetwork,
          OutsideFailure.notAllowed => OutsideActionFailure.notAllowed,
        };
    }
  }

  /// « + Ajouter au secteur 49 » on the gap of [street] (#178), with the
  /// part of it no secteur holds (`CentreCoverage.partOf`), or the [part]
  /// chosen on « Ajouter une partie… ».
  Future<OrganiseOutcome> addGap(
    BanStreetId street,
    SectorNumber to, {
    StreetPart? part,
  }) => _organiseGap(street, (shown) async {
    final target = _sectors[to];
    final gap = _gapOf(shown, street);
    if (target == null || gap == null) return null;
    return ref.read(addStreetToSectorProvider)(
      street,
      to: target,
      part: part ?? shown.coverage.partOf(gap),
    );
  });

  /// « Ajouter une partie… » on the gap of [street] (#178): « Partie de la
  /// rue » opens on the BAN's numbers, starting from the part no secteur
  /// holds, hatching what each secteur holds (#195). Null when there is no
  /// such gap.
  Future<Result<StreetPartRequest, OrganiseProblem>?> readGapPart(
    BanStreetId street,
  ) async {
    final shown = state;
    if (shown is! CoverageShown) return null;
    final gap = _gapOf(shown, street);
    if (gap == null) return null;
    return switch (await ref.read(readStreetNumbersProvider)(street)) {
      Ok(value: final numbers) => Ok(
        StreetPartRequest(
          streetName: numbers.name.text,
          choice: numbers.partChoice(part: shown.coverage.partOf(gap)),
          banId: street,
          // The secteur it goes to is chosen afterwards: every secteur
          // holding some of it is hatched.
          othersOf: OthersOfCentreSector(centre),
        ),
      ),
      Err(failure: AddressDirectoryFailure.noNetwork) => const Err(
        OrganiseProblem.noNetwork,
      ),
      Err() => const Err(OrganiseProblem.serviceUnavailable),
    };
  }

  /// « Déplacer vers le secteur 50 » on [street] of the secteur [from]
  /// (#178), with its marks.
  Future<OrganiseOutcome> move(
    StreetId street, {
    required SectorNumber from,
    required SectorNumber to,
  }) => _organiseStreet(street, () async {
    final (source, target) = (_sectors[from], _sectors[to]);
    if (source == null || target == null) return null;
    return ref.read(moveStreetProvider)(street, from: source, to: target);
  });

  /// « Retirer du secteur 49 » on [street] of the secteur [from] (#178):
  /// to its Corbeille.
  Future<OrganiseOutcome> remove(
    StreetId street, {
    required SectorNumber from,
  }) => _organiseStreet(street, () async {
    final source = _sectors[from];
    if (source == null) return null;
    return ref.read(removeStreetFromSectorProvider)(street, from: source);
  });

  /// « Modifier la partie › » on [street] of the secteur [of] (#178): what
  /// « Partie de la rue » opens on, hatching the secteurs other than [of]
  /// (#195), whichever the phone has open. Null when the secteur is not the
  /// CS's.
  Future<Result<StreetPartRequest, OrganiseProblem>?> readPart(
    StreetId street, {
    required SectorNumber of,
  }) async {
    final sector = _sectors[of];
    if (sector == null) return null;
    return switch (await ref.read(readSectorStreetPartChoiceProvider)(
      street,
      of: sector,
    )) {
      Ok(value: (final found, final choice)) => Ok(
        StreetPartRequest(
          streetName: found.name.text,
          choice: choice,
          banId: found.banId,
          othersOf: OthersOfCentreSector(centre, sector: sector.id),
        ),
      ),
      Err(:final failure) => Err(problemOfOrganise(failure)),
    };
  }

  /// « Valider » on « Partie de la rue » opened from the Couverture: [street]
  /// of the secteur [of] gets [part], asked first when numbers with marks
  /// leave ([OrganiseNeedsConfirmation]), then [confirmed].
  Future<OrganiseOutcome> changePart(
    StreetId street,
    StreetPart part, {
    required SectorNumber of,
    bool confirmed = false,
  }) async {
    final sector = _sectors[of];
    final shown = state;
    if (sector == null ||
        shown is! CoverageShown ||
        shown.busyStreets.contains(street)) {
      return const OrganiseSkipped();
    }
    state = shown.copyWith(busyStreets: {...shown.busyStreets, street});
    final changed = await ref.read(changeSectorStreetPartProvider)(
      street,
      part,
      of: sector,
      marksConfirmed: confirmed,
    );
    if (!ref.mounted) return const OrganiseSkipped();
    switch (changed) {
      case Ok():
        await _load();
        return const OrganiseDone();
      case Err(failure: SectorPartMarksLeaving(:final count)):
        _free(street: street);
        return OrganiseNeedsConfirmation(count);
      case Err(failure: SectorPartFailed(:final failure)):
        _free(street: street);
        return OrganiseRefused(problemOfOrganise(failure));
    }
  }

  /// The gap of [street] shown in [shown]; null when there is none.
  CoverageGap? _gapOf(CoverageShown shown, BanStreetId street) {
    for (final gap in shown.coverage.gaps) {
      if (gap.street == street) return gap;
    }
    return null;
  }

  /// Runs [act] on the gap of [street] while the Couverture is shown and
  /// nothing else is under way for it, [street] busy meanwhile; once it
  /// passes, the Couverture is read again.
  Future<OrganiseOutcome> _organiseGap(
    BanStreetId street,
    Future<Result<void, OrganiseFailure>?> Function(CoverageShown shown) act,
  ) async {
    final shown = state;
    if (shown is! CoverageShown || shown.busy.contains(street)) {
      return const OrganiseSkipped();
    }
    state = shown.copyWith(busy: {...shown.busy, street});
    final done = await act(shown);
    if (!ref.mounted) return const OrganiseSkipped();
    return _after(done, () => _free(gap: street));
  }

  /// [act] on the street [street] of « Rues dans un secteur » or of an
  /// overlap, as [_organiseGap] runs it on a gap.
  Future<OrganiseOutcome> _organiseStreet(
    StreetId street,
    Future<Result<void, OrganiseFailure>?> Function() act,
  ) async {
    final shown = state;
    if (shown is! CoverageShown || shown.busyStreets.contains(street)) {
      return const OrganiseSkipped();
    }
    state = shown.copyWith(busyStreets: {...shown.busyStreets, street});
    final done = await act();
    if (!ref.mounted) return const OrganiseSkipped();
    return _after(done, () => _free(street: street));
  }

  /// What [done] tells, the Couverture read again once it passed; [free]
  /// otherwise.
  Future<OrganiseOutcome> _after(
    Result<void, OrganiseFailure>? done,
    void Function() free,
  ) async {
    switch (done) {
      case null:
        free();
        return const OrganiseSkipped();
      case Ok():
        await _load();
        return const OrganiseDone();
      case Err(:final failure):
        free();
        // The street changed meanwhile: what is shown is no longer true.
        if (failure == OrganiseFailure.gone) unawaited(_load());
        return OrganiseRefused(problemOfOrganise(failure));
    }
  }

  /// [gap] or [street] no longer busy, in the Couverture shown now.
  void _free({BanStreetId? gap, StreetId? street}) {
    final now = state;
    if (now is! CoverageShown) return;
    state = now.copyWith(
      busy: {...now.busy}..remove(gap),
      busyStreets: {...now.busyStreets}..remove(street),
    );
  }

  Future<void> _load() async {
    final read = await ref.read(readCoverageProvider)(centre);
    if (!ref.mounted) return;
    if (read case Ok(:final value)) {
      _sectors = {for (final sector in value.sectors) sector.number: sector};
    }
    state = switch (read) {
      Ok(:final value) => CoverageShown(
        coverage: value.coverage,
        admin: value.admin,
        sectors: [for (final sector in value.sectors) sector.number],
      ),
      Err(failure: CoverageFailure.noNetwork) => const CoverageFailed(
        CoverageProblem.noNetwork,
      ),
      Err(failure: CoverageFailure.serviceUnavailable) => const CoverageFailed(
        CoverageProblem.serviceUnavailable,
      ),
      Err(failure: CoverageFailure.notAllowed) => const CoverageFailed(
        CoverageProblem.notAllowed,
      ),
    };
  }
}

/// The Couverture a write that passed leads to, from the one shown when it
/// ends.
typedef _Change = CentreCoverage Function(CoverageShown now);

/// [failure] of a use case organising the CS as the screens say it.
OrganiseProblem problemOfOrganise(OrganiseFailure failure) => switch (failure) {
  OrganiseFailure.noNetwork => OrganiseProblem.noNetwork,
  OrganiseFailure.notAllowed => OrganiseProblem.notAllowed,
  OrganiseFailure.serviceUnavailable => OrganiseProblem.serviceUnavailable,
  OrganiseFailure.gone => OrganiseProblem.gone,
  OrganiseFailure.alreadyHeld => OrganiseProblem.alreadyHeld,
};
