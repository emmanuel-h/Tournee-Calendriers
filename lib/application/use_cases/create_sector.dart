import 'dart:math';

import 'package:tournee_calendriers/application/ports/admin_status.dart';
import 'package:tournee_calendriers/application/ports/clock.dart';
import 'package:tournee_calendriers/application/ports/id_generator.dart';
import 'package:tournee_calendriers/application/ports/member_account.dart';
import 'package:tournee_calendriers/application/ports/my_sectors_store.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/application/use_cases/admins.dart';
import 'package:tournee_calendriers/domain/sector/campaign_roll_over.dart';
import 'package:tournee_calendriers/domain/sector/campaign_state.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/join_code.dart';
import 'package:tournee_calendriers/domain/sector/member.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector.dart';
import 'package:tournee_calendriers/domain/sector/sector_commune.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/sector/sector_repository.dart';
import 'package:tournee_calendriers/domain/sector/sector_summary.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';

// « Nouveau secteur » (PLAN §5.2, §5.23): the centres de secours to pick
// from, the year of the one picked, the check that number + centre is
// free, and the creation itself. All of it needs the network: only the
// server knows the other secteurs.

/// The centres de secours already known to the app, by name, for the
/// creator to pick from. Fails with [DirectoryFailure.noNetwork] offline.
final class ListRescueCentres {
  const ListRescueCentres(this._directory);

  final SectorDirectory _directory;

  Future<Result<List<RescueCentre>, DirectoryFailure>> call() =>
      _directory.rescueCentres();
}

/// The year of the CS [RescueCentre] (PLAN §5.22, « Secteurs follow the
/// CS »): the campaign all its secteurs work on, and whether it is ended
/// (once every one of them has it ended), which a new secteur there is
/// created in. Null when it has no secteur yet, or when its secteurs
/// disagree (nothing then says which year is the CS's: the creator
/// chooses, as for a new CS). Signs in first when the phone has no
/// account yet; fails with [DirectoryFailure.noNetwork] offline, and with
/// [DirectoryFailure.notAdmin] when the server refuses the phone the
/// CS's secteurs.
final class ReadCentreYear {
  const ReadCentreYear(this._directory, this._account);

  final SectorDirectory _directory;
  final MemberAccount _account;

  Future<Result<CampaignState?, DirectoryFailure>> call(
    RescueCentre centre,
  ) async {
    final MemberId admin;
    switch (await _account.signInIfNeeded()) {
      case Ok(:final value):
        admin = value;
      case Err():
        return const Err(DirectoryFailure.noNetwork);
    }
    switch (await _directory.allSectors(admin, centres: {centre.key})) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final sectors):
        return Ok(switch (centreCampaignOf([
          for (final sector in sectors)
            if (sector.centre.isSameStationAs(centre)) sector.campaignState,
        ])) {
          Ok(:final value) => value,
          Err() => null,
        });
    }
  }
}

/// Whether the secteur [SectorNumber] of [RescueCentre] already exists,
/// asked while the creator types (« Le secteur 49 du CS Villefranche
/// existe déjà »). Fails with [DirectoryFailure.noNetwork] offline.
final class CheckSectorTaken {
  const CheckSectorTaken(this._directory);

  final SectorDirectory _directory;

  Future<Result<bool, DirectoryFailure>> call(
    RescueCentre centre,
    SectorNumber number,
  ) => _directory.isTaken(centre, number);
}

/// Why « Créer » made no secteur.
enum CreateSectorFailure {
  /// The number is already taken in that centre de secours, perhaps by
  /// someone who created it at the same second: ask its creator for the
  /// code.
  alreadyExists,

  /// The phone could not reach the server, for the sign-in or the
  /// creation.
  noNetwork,

  /// The member may not create a secteur in that centre de secours (PLAN
  /// §5.23): no « Secteurs » in it, or a new CS without the global
  /// « centres ». Said by the grants the phone knows, before the server
  /// is asked, or by the server, which refuses it too: the grants changed
  /// while the phone still showed the centre (« Vous n'êtes plus
  /// administrateur. »).
  notAdmin,
}

/// « Créer »: signs in when the phone has no account yet, checks the
/// member may create a secteur in the centre de secours (PLAN §5.23,
/// `AdminGrants.mayCreateSectorIn`), then stores a new secteur whose only
/// member is the creator, covering the communes picked, with a join code
/// drawn from the secure source, and opens it on the phone (« Mes
/// secteurs », PLAN §5.3). In a CS whose year is ended (`campaignEnded`,
/// told by [ReadCentreYear]), its first campaign is ended too (PLAN §5.22). Returns the secteur as stored: the server may
/// have replaced a code another secteur held.
final class CreateSector {
  const CreateSector(
    this._sectors,
    this._directory,
    this._account,
    this._admins,
    this._mySectors,
    this._clock,
    this._ids,
    this._random,
  );

  final SectorRepository _sectors;
  final SectorDirectory _directory;
  final MemberAccount _account;
  final AdminStatus _admins;
  final MySectorsStore _mySectors;
  final Clock _clock;
  final IdGenerator _ids;

  /// `Random.secure()` in the app: a code drawn from the plain `Random()`
  /// could be predicted (PLAN §5.2).
  final Random _random;

  Future<Result<Sector, CreateSectorFailure>> call({
    required RescueCentre centre,
    required SectorNumber number,
    required CampaignYear campaign,
    required MemberName creatorName,
    required List<SectorCommune> communes,
    bool campaignEnded = false,
  }) async {
    // The server lets in the account's uid only (PLAN §8.2): the phone's
    // own id cannot stand in for it here.
    final MemberId creator;
    switch (await _account.signInIfNeeded()) {
      case Ok(:final value):
        creator = value;
      case Err(:final failure):
        return Err(switch (failure) {
          SignInFailure.noNetwork => CreateSectorFailure.noNetwork,
        });
    }
    if (await _refusal(centre) case final refusal?) return Err(refusal);
    final sector = Sector.createdBy(
      id: SectorId(_ids.newId()),
      number: number,
      centre: centre,
      campaign: campaign,
      joinCode: JoinCode.generate(_random),
      creator: creator,
      creatorName: creatorName,
      at: _clock.now(),
      communes: communes,
    );
    switch (await _sectors.add(sector, campaignEnded: campaignEnded)) {
      case Err(:final failure):
        return Err(switch (failure) {
          AddSectorFailure.alreadyExists => CreateSectorFailure.alreadyExists,
          AddSectorFailure.noNetwork => CreateSectorFailure.noNetwork,
          AddSectorFailure.notAdmin => CreateSectorFailure.notAdmin,
        });
      case Ok(value: final stored):
        await _open(stored);
        return Ok(stored);
    }
  }

  /// Why the member may not create a secteur in [centre], or null when
  /// they may. Whether the CS exists is asked of the server only when the
  /// answer depends on it: with « Secteurs » there and the global
  /// « centres », or with neither, it does not.
  Future<CreateSectorFailure?> _refusal(RescueCentre centre) async {
    final grants = await grantsOf(_admins);
    final inExisting = grants.mayCreateSectorIn(centre.key, centreExists: true);
    final inNew = grants.mayCreateSectorIn(centre.key, centreExists: false);
    if (inExisting == inNew) {
      return inExisting ? null : CreateSectorFailure.notAdmin;
    }
    switch (await _directory.rescueCentres()) {
      // The list fails only offline (`SectorDirectory.rescueCentres`).
      case Err():
        return CreateSectorFailure.noNetwork;
      case Ok(value: final known):
        final exists = known.any(centre.isSameStationAs);
        return grants.mayCreateSectorIn(centre.key, centreExists: exists)
            ? null
            : CreateSectorFailure.notAdmin;
    }
  }

  /// Keeps [sector] among the member's and opens it: the app shows it now
  /// and at the next launch.
  Future<void> _open(Sector sector) async {
    var mine = _mySectors.mySectors.remember(
      SectorSummary(
        id: sector.id,
        number: sector.number,
        centre: sector.centre,
        campaign: sector.currentCampaign,
        status: MemberStatus.active,
        // The creator goes by the name the secteur was created with.
        memberName: sector.memberOf(sector.createdBy)?.name,
      ),
    );
    // Always opens: the creator is an active member of what they created.
    if (mine.open(sector.id) case Ok(:final value)) mine = value;
    await _mySectors.save(mine);
  }
}
