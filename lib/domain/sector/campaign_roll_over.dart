import 'package:tournee_calendriers/domain/sector/campaign_state.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';

// The year of a whole centre de secours (PLAN §5.10, §5.22): its secteurs
// start and end together, so what « Terminer », « Démarrer » and
// « Rouvrir » may do is decided from the campaigns of all of them.

/// Why the secteurs of a centre de secours cannot move to a new campaign
/// together (PLAN §5.10).
enum CentreRollOverRefusal {
  /// The centre has no secteur: nothing to start.
  noSector,

  /// Its secteurs do not all work on the same year. Which year each one
  /// should then move to is for the centre's own admin view to decide
  /// (being designed apart from #39); each secteur can still be moved on
  /// its own.
  mixedYears,
}

/// The one year every secteur of a centre works on ([currents]), when they
/// all agree: the year a new campaign of the whole centre starts from.
Result<CampaignYear, CentreRollOverRefusal> commonCampaignOf(
  Iterable<CampaignYear> currents,
) {
  final years = currents.toSet();
  if (years.isEmpty) return const Err(CentreRollOverRefusal.noSector);
  if (years.length > 1) return const Err(CentreRollOverRefusal.mixedYears);
  return Ok(years.single);
}

/// The campaign of a whole centre de secours, from the campaigns of its
/// [secteurs] (PLAN §5.22): the year they all work on, ended once every
/// one of them is. A « Terminer » cut off midway leaves the centre's year
/// running: « Terminer » again ends the rest.
Result<CampaignState, CentreRollOverRefusal> centreCampaignOf(
  Iterable<CampaignState> secteurs,
) {
  final states = secteurs.toList();
  return switch (commonCampaignOf([for (final state in states) state.year])) {
    Ok(:final value) => Ok(
      CampaignState(
        year: value,
        isEnded: states.every((state) => state.isEnded),
      ),
    ),
    Err(:final failure) => Err(failure),
  };
}

/// Why « Démarrer » cannot move the secteurs of a centre de secours to a
/// new year (PLAN §5.22).
enum CentreStartRefusal {
  /// The centre has no secteur.
  noSector,

  /// The secteurs not yet on the new year work on different years: no
  /// single year of the centre to start from.
  mixedYears,

  /// The new year is before the one the secteurs work on: a campaign never
  /// goes back.
  notLater,

  /// The year to leave is not ended for every secteur: « Terminer » comes
  /// first, so no tournée is still running when its year is frozen.
  notEnded,
}

/// Why the centre de secours whose secteurs work on [secteurs] cannot
/// start the year [to] (« Démarrer 2027 », PLAN §5.22), or null when it
/// can.
///
/// The secteurs already on [to] are those a « Démarrer » cut off midway
/// moved: they are left out, and the others must all be on one earlier
/// year, ended. Every secteur on [to] already: it can, which only finishes
/// what was left (the past years to drop).
CentreStartRefusal? refusalToStart(
  Iterable<CampaignState> secteurs,
  CampaignYear to,
) {
  final states = secteurs.toList();
  if (states.isEmpty) return CentreStartRefusal.noSector;
  final behind = [
    for (final state in states)
      if (state.year != to) state,
  ];
  if (behind.isEmpty) return null;
  return switch (commonCampaignOf([for (final state in behind) state.year])) {
    // Never `noSector`: [behind] holds a secteur.
    Err() => CentreStartRefusal.mixedYears,
    Ok(value: final from) when from.value > to.value =>
      CentreStartRefusal.notLater,
    Ok() =>
      behind.every((state) => state.isEnded)
          ? null
          : CentreStartRefusal.notEnded,
  };
}

/// Why « Terminer » cannot end a year of a centre de secours (PLAN
/// §5.22).
enum CentreEndRefusal {
  /// The centre has no secteur.
  noSector,

  /// Its secteurs work on different years (a « Démarrer » under way): it
  /// finishes first.
  mixedYears,

  /// The centre works on another year than the one to end: another admin
  /// started the next one meanwhile.
  otherYear,
}

/// Why the centre de secours whose secteurs work on [secteurs] cannot end
/// [year] (« Terminer 2026 », PLAN §5.22), or null when it can. A year
/// ended already may be ended again: a « Terminer » cut off midway ends the
/// rest.
CentreEndRefusal? refusalToEnd(
  Iterable<CampaignState> secteurs,
  CampaignYear year,
) => switch (centreCampaignOf(secteurs)) {
  Err(failure: CentreRollOverRefusal.noSector) => CentreEndRefusal.noSector,
  Err(failure: CentreRollOverRefusal.mixedYears) => CentreEndRefusal.mixedYears,
  Ok(:final value) => value.year == year ? null : CentreEndRefusal.otherYear,
};

/// Why an admin with « Campagne » cannot reopen a year of a centre de
/// secours (« Rouvrir 2026 », PLAN §5.22).
enum CentreReopenRefusal {
  /// The centre has no secteur.
  noSector,

  /// Some secteurs are on a later year already: once the next year has
  /// started, the year left stays frozen.
  nextYearStarted,

  /// No secteur of the centre has that year ended: nothing to reopen.
  notEnded,
}

/// Why an admin with « Campagne » cannot reopen [year] for the centre de
/// secours whose secteurs work on [secteurs] (« Rouvrir 2026 »), or null
/// when they can: the secteurs on [year] that have it ended are reopened (a
/// « Terminer » cut off midway ended only some).
CentreReopenRefusal? refusalToReopen(
  Iterable<CampaignState> secteurs,
  CampaignYear year,
) {
  final states = secteurs.toList();
  if (states.isEmpty) return CentreReopenRefusal.noSector;
  if (states.any((state) => state.year.value > year.value)) {
    return CentreReopenRefusal.nextYearStarted;
  }
  return states.any((state) => state.year == year && state.isEnded)
      ? null
      : CentreReopenRefusal.notEnded;
}

/// Where the year of a centre de secours stands on its page (PLAN §5.22),
/// from the campaigns of all its secteurs: what the CAMPAGNE card shows
/// and which of « Terminer », « Démarrer » and « Rouvrir » it offers.
/// `sealed`: the page handles each case.
sealed class CentreSeason {
  const CentreSeason();

  /// The year the card shows (« 2026 »).
  CampaignYear get year;
}

/// The year runs (« En cours »): « Terminer 2026 ». Also the year of a
/// « Terminer » cut off midway, some secteurs ended and others not: it
/// runs until every one is, and « Terminer » again ends the rest.
final class CentreYearRunning extends CentreSeason {
  const CentreYearRunning(this.year);

  @override
  final CampaignYear year;

  @override
  bool operator ==(Object other) =>
      other is CentreYearRunning && other.year == year;

  @override
  int get hashCode => Object.hash(CentreYearRunning, year);

  @override
  String toString() => 'CentreYearRunning(${year.value})';
}

/// The year is ended (« Terminée »): « Démarrer [next] », and « Rouvrir »
/// while [mayReopen].
///
/// Also a « Démarrer » cut off midway: some secteurs moved to [next]
/// already, the others still on [year]. « Démarrer [next] » again
/// finishes it; the year left can no longer be reopened then.
final class CentreYearEnded extends CentreSeason {
  const CentreYearEnded(
    this.year, {
    required this.next,
    required this.mayReopen,
  });

  @override
  final CampaignYear year;

  /// The year « Démarrer » moves the centre to; null after the last year
  /// the app takes (`CampaignYear.last`): nothing to start.
  final CampaignYear? next;

  /// Whether « Rouvrir » may undo the end (`refusalToReopen`): not once
  /// the next year has started in a secteur.
  final bool mayReopen;

  @override
  bool operator ==(Object other) =>
      other is CentreYearEnded &&
      other.year == year &&
      other.next == next &&
      other.mayReopen == mayReopen;

  @override
  int get hashCode => Object.hash(CentreYearEnded, year, next, mayReopen);

  @override
  String toString() =>
      'CentreYearEnded(${year.value} → ${next?.value}'
      '${mayReopen ? ', may reopen' : ''})';
}

/// The season of the centre de secours whose secteurs work on [secteurs]
/// (PLAN §5.22), or null when it has no secteur (nothing to end or start).
///
/// All on one year: it runs until every secteur has it ended, then it is
/// ended, « Démarrer » leading to the year after. Secteurs on different
/// years are a « Démarrer » cut off midway (the only way they part): the
/// earliest year shows as ended, « Démarrer » leading to the latest one,
/// which finishes it; whatever else is wrong, `refusalToStart` tells when
/// « Démarrer » is tapped.
CentreSeason? centreSeasonOf(Iterable<CampaignState> secteurs) {
  final states = secteurs.toList();
  if (states.isEmpty) return null;
  final years = [for (final state in states) state.year]
    ..sort((a, b) => a.value.compareTo(b.value));
  final (earliest, latest) = (years.first, years.last);
  if (earliest != latest) {
    return CentreYearEnded(earliest, next: latest, mayReopen: false);
  }
  if (!states.every((state) => state.isEnded)) {
    return CentreYearRunning(earliest);
  }
  return CentreYearEnded(
    earliest,
    next: switch (earliest.next) {
      Ok(:final value) => value,
      Err() => null,
    },
    mayReopen: refusalToReopen(states, earliest) == null,
  );
}
