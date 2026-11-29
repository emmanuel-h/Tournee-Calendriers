import 'package:tournee_calendriers/application/ports/campaign_store.dart';
import 'package:tournee_calendriers/application/ports/member_account.dart';
import 'package:tournee_calendriers/application/ports/my_sectors_store.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/campaign_retention.dart';
import 'package:tournee_calendriers/domain/sector/campaign_roll_over.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_summary.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/shared/same_items.dart';
import 'package:tournee_calendriers/domain/street/setup_tally.dart';
import 'package:tournee_calendriers/domain/street/street.dart';

// The year of a centre de secours (PLAN §5.10, §5.22): an admin with
// « Campagne » ends it for every secteur of the CS ([EndCampaign]), and
// may reopen it ([ReopenCampaign]) until the next one starts;
// once ended, an admin moves every secteur of the CS to the next year
// ([StartCampaign], over the core [RollOverSector]). Every phone of those
// teams follows ([FollowCampaign], [WatchCampaignEnded]).

/// Why a secteur did not move to a new campaign, or did not finish.
enum RollOverFailure {
  /// The phone could not reach the server. What was done stays done:
  /// moving the secteur to the same year again finishes the rest.
  noNetwork,

  /// The server refused: the phone is no longer an admin's (PLAN §5.12).
  notAdmin,

  /// The year is before the one the secteur works on: a campaign never
  /// goes back.
  notLater,
}

/// Moves the secteur [SectorId] from its current campaign `from` to the
/// later campaign `to` (admins only, PLAN §5.10, §5.12). Needs the
/// network.
///
/// The streets of `from` are read from the server, the setup of each one
/// copied into `to` (`Street.forNextCampaign`: the Corbeille is not), and
/// only then the secteur switched to it, so no phone ever opens a
/// half-copied year. Then the years before `to` that the secteur no longer
/// keeps are deleted (`yearsToDeleteAtRollOver`: only the latest one with
/// a validated tournée stays).
///
/// Resumable: cut off midway, the same call finishes what is left; once
/// the secteur is on `to` (`from` == `to`), only the deletions are done
/// again, which delete nothing more once done.
final class RollOverSector {
  const RollOverSector(this._campaigns);

  final CampaignStore _campaigns;

  Future<Result<void, RollOverFailure>> call(
    SectorId sector, {
    required CampaignYear from,
    required CampaignYear to,
  }) async {
    if (to.value < from.value) return const Err(RollOverFailure.notLater);
    if (to.value > from.value) {
      final failure = await _copyAndSwitch(sector, from, to);
      if (failure != null) return Err(_failureOf(failure));
    }
    final failure = await _dropPastYears(sector, to);
    if (failure != null) return Err(_failureOf(failure));
    return const Ok(null);
  }

  /// Copies the setup of [sector] from [from] into [to], then switches it:
  /// null once done, or the step's failure.
  Future<CampaignFailure?> _copyAndSwitch(
    SectorId sector,
    CampaignYear from,
    CampaignYear to,
  ) async {
    final List<Street> streets;
    switch (await _campaigns.streetsOf(sector, from)) {
      case Ok(:final value):
        streets = value;
      case Err(:final failure):
        return failure;
    }
    final copies = await _campaigns.writeCopies(
      sector,
      from: from,
      to: to,
      streets: List.unmodifiable(
        streets.map((street) => street.forNextCampaign()).nonNulls,
      ),
    );
    if (copies case Err(:final failure)) return failure;
    return _failureIn(await _campaigns.switchTo(sector, to));
  }

  /// Deletes the years before [year] that [sector] no longer keeps: null
  /// once done, or the step's failure. [year] itself, and anything after
  /// it, is never deleted.
  Future<CampaignFailure?> _dropPastYears(
    SectorId sector,
    CampaignYear year,
  ) async {
    final List<CampaignRecord> records;
    switch (await _campaigns.campaignsOf(sector)) {
      case Ok(:final value):
        records = value;
      case Err(:final failure):
        return failure;
    }
    final gone = yearsToDeleteAtRollOver(
      records.where((record) => record.year.value < year.value),
    );
    if (gone.isEmpty) return null;
    return _failureIn(await _campaigns.delete(sector, gone));
  }

  CampaignFailure? _failureIn(Result<void, CampaignFailure> result) =>
      switch (result) {
        Ok() => null,
        Err(:final failure) => failure,
      };

  RollOverFailure _failureOf(CampaignFailure failure) => switch (failure) {
    CampaignFailure.noNetwork => RollOverFailure.noNetwork,
    CampaignFailure.notAdmin => RollOverFailure.notAdmin,
  };
}

/// Why the secteurs of a centre did not move to a new campaign together.
enum StartCampaignFailure {
  /// The phone could not reach the server. The secteurs already moved stay
  /// moved: « Démarrer » again finishes the others.
  noNetwork,

  /// The server refused: the phone no longer holds « Campagne » in the CS.
  notAdmin,

  /// The centre has no secteur.
  noSector,

  /// The secteurs not yet on the new year do not all work on the same
  /// year: nothing is done.
  mixedYears,

  /// The year is before the one the secteurs work on. (The year they are
  /// all on already changes nothing but the deletions [RollOverSector]
  /// does again.)
  notLater,

  /// The year to leave is not ended for every secteur (PLAN §5.22):
  /// « Terminer » first. Nothing is done.
  notEnded,
}

/// « Démarrer 2027 » (PLAN §5.10, §5.22): moves every secteur of a centre
/// de secours to the campaign [CampaignYear] with [RollOverSector], one
/// after the other (an admin with « Campagne » in the CS). Only once the
/// year left is ended for all of them, read from the server
/// (`refusalToStart`): otherwise nothing is done.
///
/// Resumable: cut off midway, the secteurs already on the new year are
/// left as they are (their past years dropped again) and the others are
/// moved.
final class StartCampaign {
  const StartCampaign(this._directory, this._account, this._campaigns);

  final SectorDirectory _directory;
  final MemberAccount _account;
  final CampaignStore _campaigns;

  Future<Result<void, StartCampaignFailure>> call(
    RescueCentre centre,
    CampaignYear year,
  ) async {
    final List<SectorOverview> sectors;
    switch (await _centreSectors(_directory, _account, centre)) {
      case Ok(value: (_, final value)):
        sectors = value;
      case Err(failure: DirectoryFailure.noNetwork):
        return const Err(StartCampaignFailure.noNetwork);
      case Err(failure: DirectoryFailure.notAdmin):
        return const Err(StartCampaignFailure.notAdmin);
    }
    switch (refusalToStart([
      for (final sector in sectors) sector.campaignState,
    ], year)) {
      case null:
        break;
      case CentreStartRefusal.noSector:
        return const Err(StartCampaignFailure.noSector);
      case CentreStartRefusal.mixedYears:
        return const Err(StartCampaignFailure.mixedYears);
      case CentreStartRefusal.notLater:
        return const Err(StartCampaignFailure.notLater);
      case CentreStartRefusal.notEnded:
        return const Err(StartCampaignFailure.notEnded);
    }
    final rollOver = RollOverSector(_campaigns);
    for (final sector in sectors) {
      switch (await rollOver(sector.id, from: sector.campaign, to: year)) {
        case Ok():
          break;
        case Err(failure: RollOverFailure.noNetwork):
          return const Err(StartCampaignFailure.noNetwork);
        // Never `notLater`: `refusalToStart` made sure no secteur is past
        // [year].
        case Err(failure: RollOverFailure.notAdmin || RollOverFailure.notLater):
          return const Err(StartCampaignFailure.notAdmin);
      }
    }
    return const Ok(null);
  }
}

/// Why « Terminer » did not end the year of a centre de secours.
enum EndCampaignFailure {
  /// The phone could not reach the server. The secteurs already ended stay
  /// ended: « Terminer » again ends the others.
  noNetwork,

  /// The server refused: the phone no longer holds « Campagne » in the CS.
  notAdmin,

  /// The centre has no secteur.
  noSector,

  /// Its secteurs work on different years (a « Démarrer » under way):
  /// nothing is done.
  mixedYears,

  /// The centre works on another year than the one to end: another admin
  /// started the next one meanwhile. Nothing is done.
  otherYear,
}

/// « Terminer 2026 » (PLAN §5.22): ends the year [CampaignYear] for every
/// secteur of a centre de secours (an admin with « Campagne » in the CS),
/// read from the server, one after the other, recording who ended it:
/// marks, tournées and dons are frozen from then on (an open or unsent
/// tournée is refused, PLAN §5.16), the setup stays editable by the
/// admins with « Rues » alone. Needs the network.
///
/// Resumable: cut off midway, the secteurs ended stay ended, and the same
/// call ends the others.
final class EndCampaign {
  const EndCampaign(this._directory, this._account, this._campaigns);

  final SectorDirectory _directory;
  final MemberAccount _account;
  final CampaignStore _campaigns;

  Future<Result<void, EndCampaignFailure>> call(
    RescueCentre centre,
    CampaignYear year,
  ) async {
    final MemberId admin;
    final List<SectorOverview> sectors;
    switch (await _centreSectors(_directory, _account, centre)) {
      case Ok(value: (final caller, final value)):
        (admin, sectors) = (caller, value);
      case Err(failure: DirectoryFailure.noNetwork):
        return const Err(EndCampaignFailure.noNetwork);
      case Err(failure: DirectoryFailure.notAdmin):
        return const Err(EndCampaignFailure.notAdmin);
    }
    switch (refusalToEnd([
      for (final sector in sectors) sector.campaignState,
    ], year)) {
      case null:
        break;
      case CentreEndRefusal.noSector:
        return const Err(EndCampaignFailure.noSector);
      case CentreEndRefusal.mixedYears:
        return const Err(EndCampaignFailure.mixedYears);
      case CentreEndRefusal.otherYear:
        return const Err(EndCampaignFailure.otherYear);
    }
    for (final sector in sectors) {
      if (sector.campaignEnded) continue;
      switch (await _campaigns.end(sector.id, year, by: admin)) {
        case Ok():
          break;
        case Err(failure: CampaignFailure.noNetwork):
          return const Err(EndCampaignFailure.noNetwork);
        case Err(failure: CampaignFailure.notAdmin):
          return const Err(EndCampaignFailure.notAdmin);
      }
    }
    return const Ok(null);
  }
}

/// Why « Rouvrir » did not reopen the year of a centre de secours.
enum ReopenCampaignFailure {
  /// The phone could not reach the server. The secteurs already reopened
  /// stay open: « Rouvrir » again reopens the others.
  noNetwork,

  /// The server refused: only an admin with « Campagne » in the CS
  /// reopens a year (PLAN §5.22); the phone no longer holds that.
  notAdmin,

  /// The centre has no secteur.
  noSector,

  /// A secteur of the centre is on a later year already: the year left
  /// stays frozen. Nothing is done.
  nextYearStarted,

  /// No secteur of the centre has that year ended: nothing to reopen.
  notEnded,
}

/// « Rouvrir 2026 » (PLAN §5.22): an admin with « Campagne » undoes
/// « Terminer » for every secteur of a centre de secours that has the year
/// [CampaignYear] ended, read from the server, while the next year has not
/// started. Marking and tournées are open again. Needs the network;
/// resumable as [EndCampaign].
final class ReopenCampaign {
  const ReopenCampaign(this._directory, this._account, this._campaigns);

  final SectorDirectory _directory;
  final MemberAccount _account;
  final CampaignStore _campaigns;

  Future<Result<void, ReopenCampaignFailure>> call(
    RescueCentre centre,
    CampaignYear year,
  ) async {
    final List<SectorOverview> sectors;
    switch (await _centreSectors(_directory, _account, centre)) {
      case Ok(value: (_, final value)):
        sectors = value;
      case Err(failure: DirectoryFailure.noNetwork):
        return const Err(ReopenCampaignFailure.noNetwork);
      case Err(failure: DirectoryFailure.notAdmin):
        return const Err(ReopenCampaignFailure.notAdmin);
    }
    switch (refusalToReopen([
      for (final sector in sectors) sector.campaignState,
    ], year)) {
      case null:
        break;
      case CentreReopenRefusal.noSector:
        return const Err(ReopenCampaignFailure.noSector);
      case CentreReopenRefusal.nextYearStarted:
        return const Err(ReopenCampaignFailure.nextYearStarted);
      case CentreReopenRefusal.notEnded:
        return const Err(ReopenCampaignFailure.notEnded);
    }
    for (final sector in sectors) {
      if (sector.campaign != year || !sector.campaignEnded) continue;
      switch (await _campaigns.reopen(sector.id, year)) {
        case Ok():
          break;
        case Err(failure: CampaignFailure.noNetwork):
          return const Err(ReopenCampaignFailure.noNetwork);
        case Err(failure: CampaignFailure.notAdmin):
          return const Err(ReopenCampaignFailure.notAdmin);
      }
    }
    return const Ok(null);
  }
}

/// One secteur on the CS page (« Secteur 49 · 5 membres · 38 rues », PLAN
/// §5.22): as « Tous les secteurs » lists it, with its streets counted.
final class CentreSector {
  const CentreSector({required this.overview, required this.streets});

  final SectorOverview overview;

  /// Its streets in the year it works on, those in the Corbeille left out.
  final int streets;

  @override
  bool operator ==(Object other) =>
      other is CentreSector &&
      other.overview == overview &&
      other.streets == streets;

  @override
  int get hashCode => Object.hash(overview, streets);

  @override
  String toString() => 'CentreSector($overview, $streets streets)';
}

/// What the CS page shows of a centre de secours (PLAN §5.22, mockups
/// Centre, CentreEnded): its secteurs, where its year stands, how many
/// tournées were validated in it, who ended it and when, and the setup
/// « Démarrer » would carry over.
final class CentreReport {
  CentreReport({
    required this.centre,
    required List<CentreSector> sectors,
    required this.season,
    required this.validatedRounds,
    required this.setup,
    this.end,
  }) : sectors = List.unmodifiable(sectors);

  final RescueCentre centre;

  /// Its secteurs, by number.
  final List<CentreSector> sectors;

  /// Where its year stands; null when it has no secteur.
  final CentreSeason? season;

  /// The validated tournées of every secteur, each in the year it works
  /// on.
  final int validatedRounds;

  /// The streets, numbers and buildings of every secteur, each in the year
  /// it works on: what « Démarrer » copies.
  final SetupTally setup;

  /// The latest end of the season's year among the secteurs, null while
  /// none has ended it.
  final CampaignEnd? end;

  @override
  bool operator ==(Object other) =>
      other is CentreReport &&
      other.centre == centre &&
      sameItems(other.sectors, sectors) &&
      other.season == season &&
      other.validatedRounds == validatedRounds &&
      other.setup == setup &&
      other.end == end;

  @override
  int get hashCode => Object.hash(
    centre,
    Object.hashAll(sectors),
    season,
    validatedRounds,
    setup,
    end,
  );

  @override
  String toString() =>
      'CentreReport(${centre.name}, $sectors, $season, '
      '$validatedRounds rounds, $setup, $end)';
}

/// The CS page (PLAN §5.22): every secteur of the centre de secours
/// [RescueCentre], read from the server with its campaign's validated
/// tournées, its end and its streets, for an admin holding any permission
/// in the CS. Needs the network: fails with [DirectoryFailure.noNetwork]
/// offline, and with [DirectoryFailure.notAdmin] when the server refuses.
final class ReadCentre {
  const ReadCentre(this._directory, this._account, this._campaigns);

  final SectorDirectory _directory;
  final MemberAccount _account;
  final CampaignStore _campaigns;

  Future<Result<CentreReport, DirectoryFailure>> call(
    RescueCentre centre,
  ) async {
    final List<SectorOverview> overviews;
    switch (await _centreSectors(_directory, _account, centre)) {
      case Ok(value: (_, final value)):
        overviews = [...value]
          ..sort((a, b) => a.number.value.compareTo(b.number.value));
      case Err(:final failure):
        return Err(failure);
    }
    // Every secteur asked at once: each answer waits for the server.
    final read = await Future.wait([
      for (final sector in overviews) _read(sector),
    ]);
    final sectors = <CentreSector>[];
    var setup = SetupTally.none;
    var rounds = 0;
    final ends = <(CampaignYear, CampaignEnd)>[];
    for (final (index, answer) in read.indexed) {
      switch (answer) {
        case Err(failure: CampaignFailure.noNetwork):
          return const Err(DirectoryFailure.noNetwork);
        case Err(failure: CampaignFailure.notAdmin):
          return const Err(DirectoryFailure.notAdmin);
        case Ok(value: (final tally, final facts)):
          final overview = overviews[index];
          sectors.add(CentreSector(overview: overview, streets: tally.streets));
          setup += tally;
          rounds += facts.validatedRounds;
          if (facts.end case final end?) ends.add((overview.campaign, end));
      }
    }
    final season = centreSeasonOf([
      for (final sector in overviews) sector.campaignState,
    ]);
    return Ok(
      CentreReport(
        centre: centre,
        sectors: sectors,
        season: season,
        validatedRounds: rounds,
        setup: setup,
        end: _latestEnd(ends, season?.year),
      ),
    );
  }

  /// The setup and the facts of [sector]'s campaign, or the first failure.
  Future<Result<(SetupTally, CampaignFacts), CampaignFailure>> _read(
    SectorOverview sector,
  ) async {
    final streets = await _campaigns.streetsOf(sector.id, sector.campaign);
    final facts = await _campaigns.factsOf(sector.id, sector.campaign);
    return switch ((streets, facts)) {
      (Ok(value: final streets), Ok(value: final facts)) => Ok((
        SetupTally.of(streets),
        facts,
      )),
      (Err(:final failure), _) || (_, Err(:final failure)) => Err(failure),
    };
  }

  /// The latest of [ends] made in [year]: « Par Léa, le 15 janv. ».
  CampaignEnd? _latestEnd(
    List<(CampaignYear, CampaignEnd)> ends,
    CampaignYear? year,
  ) {
    CampaignEnd? latest;
    for (final (endedYear, end) in ends) {
      if (endedYear != year) continue;
      if (latest == null || end.at.isAfter(latest.at)) latest = end;
    }
    return latest;
  }
}

/// The admin on the phone (signed in first when it has no account yet) and
/// every secteur of [centre], matched by station, read from the server.
/// Fails with [DirectoryFailure.noNetwork] when the phone cannot sign in or
/// reach the server, and with [DirectoryFailure.notAdmin] when the server
/// refuses it the CS's secteurs.
Future<Result<(MemberId, List<SectorOverview>), DirectoryFailure>>
_centreSectors(
  SectorDirectory directory,
  MemberAccount account,
  RescueCentre centre,
) async {
  final MemberId admin;
  switch (await account.signInIfNeeded()) {
    case Ok(:final value):
      admin = value;
    case Err():
      return const Err(DirectoryFailure.noNetwork);
  }
  switch (await directory.allSectors(admin, centres: {centre.key})) {
    case Err(:final failure):
      return Err(failure);
    case Ok(:final value):
      return Ok((
        admin,
        [
          for (final sector in value)
            if (sector.centre.isSameStationAs(centre)) sector,
        ],
      ));
  }
}

/// The campaign the secteur [SectorId] works on, from the server, now and
/// after each change (`SectorDirectory.watchCurrentCampaign`): what
/// [FollowCampaign] moves the phone to.
final class WatchCampaign {
  const WatchCampaign(this._directory);

  final SectorDirectory _directory;

  Stream<CampaignYear> call(SectorId sector) =>
      _directory.watchCurrentCampaign(sector);
}

/// Whether the campaign [CampaignYear] of the secteur [SectorId] is ended
/// (PLAN §5.22), now and after each change, from the phone's copy first:
/// what Accueil follows to offer no « Commencer une tournée » once the CS
/// ended the year (#40).
final class WatchCampaignEnded {
  const WatchCampaignEnded(this._directory);

  final SectorDirectory _directory;

  Stream<bool> call(SectorId sector, CampaignYear year) =>
      _directory.watchCampaignEnded(sector, year);
}

/// Moves the phone's secteur [SectorId] to the campaign [CampaignYear] its
/// team now works on (a new campaign started, PLAN §5.10): the title
/// shows the new year, and the streets, the Collecte and the offline
/// download follow the open secteur's campaign. Returns the secteur as
/// kept now, or null when nothing changed: the phone has that year or a
/// later one already, does not know the secteur, or only waits for an
/// answer to its request (it cannot read the secteur).
final class FollowCampaign {
  const FollowCampaign(this._store);

  final MySectorsStore _store;

  Future<SectorSummary?> call(SectorId id, CampaignYear year) async {
    final mine = _store.mySectors;
    final sector = mine.find(id);
    if (sector == null || sector.isPending) return null;
    final followed = sector.followedTo(year);
    if (followed == null) return null;
    await _store.save(mine.remember(followed));
    return followed;
  }
}
