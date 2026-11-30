import 'package:tournee_calendriers/application/ports/address_directory.dart';
import 'package:tournee_calendriers/application/ports/campaign_store.dart';
import 'package:tournee_calendriers/application/ports/clock.dart';
import 'package:tournee_calendriers/application/ports/member_account.dart';
import 'package:tournee_calendriers/application/ports/outside_streets.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/application/services/centre_sectors.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/commune.dart';
import 'package:tournee_calendriers/domain/shared/insee_code.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/shared/same_items.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';

// The Couverture of a centre de secours (PLAN §5.22): read on demand
// ([ReadCoverage]), a gap set aside « Hors CS » ([SetStreetOutside]) and
// put back ([RestoreOutsideStreet]). Everything needs the network.

/// Why the Couverture could not be read.
enum CoverageFailure {
  /// The phone could not reach the server or the BAN.
  noNetwork,

  /// The BAN answered with an error, or something unreadable: trying
  /// again later may work.
  serviceUnavailable,

  /// The server refused: the Couverture is for an admin holding « Rues »
  /// in the CS, and the phone no longer holds it.
  notAllowed,
}

/// The Couverture read, the admin who read it (« par vous » in the « Hors
/// CS » list), and the CS's secteurs by number, which a gap is added to and
/// a street moved to (#178).
final class CoverageRead {
  CoverageRead({
    required this.coverage,
    required this.admin,
    List<SectorOverview> sectors = const [],
  }) : sectors = List.unmodifiable(sectors);

  final CentreCoverage coverage;
  final MemberId admin;

  /// Read-only.
  final List<SectorOverview> sectors;

  @override
  bool operator ==(Object other) =>
      other is CoverageRead &&
      other.coverage == coverage &&
      other.admin == admin &&
      sameItems(other.sectors, sectors);

  @override
  int get hashCode => Object.hash(coverage, admin, Object.hashAll(sectors));

  @override
  String toString() =>
      'CoverageRead($coverage, ${admin.value}, '
      '${sectors.map((sector) => sector.number.value).join(' ')})';
}

/// The Couverture of a centre de secours (PLAN §5.22): every BAN street of
/// the communes its secteurs use (those picked for a secteur and those of
/// its streets), compared with what each secteur holds in the year it
/// works on, the streets « Hors CS » left out of the gaps.
///
/// The secteurs, their streets and the streets set aside come from the
/// server, the streets of each commune from the BAN, and the numbers only
/// of the streets held in part or by two secteurs
/// ([CentreCoverage.needsNumbers]): a few requests, not one per street. A
/// street typed in by hand has no BAN id, so it is not compared; one in
/// the Corbeille holds nothing. A commune or a street the BAN no longer
/// knows is left out.
final class ReadCoverage {
  const ReadCoverage(
    this._directory,
    this._account,
    this._campaigns,
    this._addresses,
    this._outside,
  );

  final SectorDirectory _directory;
  final MemberAccount _account;
  final CampaignStore _campaigns;
  final AddressDirectory _addresses;
  final OutsideStreets _outside;

  Future<Result<CoverageRead, CoverageFailure>> call(
    RescueCentre centre,
  ) async {
    final MemberId admin;
    final List<SectorOverview> sectors;
    switch (await centreSectorsOf(_directory, _account, centre)) {
      case Ok(value: (final me, final value)):
        admin = me;
        sectors = value;
      case Err(failure: DirectoryFailure.noNetwork):
        return const Err(CoverageFailure.noNetwork);
      case Err(failure: DirectoryFailure.notAdmin):
        return const Err(CoverageFailure.notAllowed);
    }
    // Every secteur's streets, and the streets set aside, asked at once.
    final (streets, outside) = await (
      Future.wait([
        for (final sector in sectors)
          _campaigns.streetsOf(sector.id, sector.campaign),
      ]),
      _outside.of(centre.key),
    ).wait;
    final holdings = <BanStreetId, List<SectorHolding>>{};
    final held = <HeldStreet>[];
    final communes = <InseeCode, Commune>{
      for (final sector in sectors)
        for (final commune in sector.communes) commune.inseeCode: commune,
    };
    for (final (index, answer) in streets.indexed) {
      switch (answer) {
        case Err(failure: CampaignFailure.noNetwork):
          return const Err(CoverageFailure.noNetwork);
        case Err(failure: CampaignFailure.notAdmin):
          return const Err(CoverageFailure.notAllowed);
        case Ok(:final value):
          for (final street in value) {
            if (!street.isDeleted) {
              held.add(
                HeldStreet(
                  sector: sectors[index].number,
                  street: street.id,
                  name: street.name,
                  banId: street.banId,
                  part: street.part,
                  numberCount: street.houses.length,
                ),
              );
            }
            if (_banIdHeld(street) case final banId?) {
              holdings
                  .putIfAbsent(banId, () => [])
                  .add(
                    SectorHolding(
                      sector: sectors[index].number,
                      part: street.part,
                    ),
                  );
              communes.putIfAbsent(
                street.commune.inseeCode,
                () => street.commune,
              );
            }
          }
      }
    }
    final List<OutsideStreet> setAside;
    switch (outside) {
      case Ok(:final value):
        setAside = value;
      case Err(failure: OutsideFailure.noNetwork):
        return const Err(CoverageFailure.noNetwork);
      case Err(failure: OutsideFailure.notAllowed):
        return const Err(CoverageFailure.notAllowed);
    }
    final List<CommuneStreetList> lists;
    switch (await _communeStreets(communes.values)) {
      case Ok(:final value):
        lists = value;
      case Err(:final failure):
        return Err(failure);
    }
    final Map<BanStreetId, List<HouseNumber>> numbers;
    switch (await _numbersOf([
      for (final list in lists)
        for (final street in list.streets)
          if (CentreCoverage.needsNumbers(holdings[street.id] ?? const []))
            street.id,
    ])) {
      case Ok(:final value):
        numbers = value;
      case Err(:final failure):
        return Err(failure);
    }
    return Ok(
      CoverageRead(
        coverage: CentreCoverage(
          communes: lists,
          holdings: holdings,
          numbers: numbers,
          outside: setAside,
          held: held,
        ),
        admin: admin,
        sectors: [...sectors]
          ..sort((a, b) => a.number.value.compareTo(b.number.value)),
      ),
    );
  }

  /// The BAN id of [street] when it holds some of it: out of the
  /// Corbeille, and not typed in by hand.
  BanStreetId? _banIdHeld(Street street) =>
      street.isDeleted ? null : street.banId;

  /// The BAN streets of each of [communes], asked at once, those the BAN
  /// does not know left out.
  Future<Result<List<CommuneStreetList>, CoverageFailure>> _communeStreets(
    Iterable<Commune> communes,
  ) async {
    final answers = await Future.wait([
      for (final commune in communes) _addresses.streetsOf(commune.inseeCode),
    ]);
    final lists = <CommuneStreetList>[];
    for (final answer in answers) {
      switch (answer) {
        case Ok(:final value):
          lists.add(
            CommuneStreetList(
              commune: value.commune,
              streets: [
                for (final street in value.streets)
                  BanStreet(
                    id: street.id,
                    name: street.name,
                    numberCount: street.numberCount,
                  ),
              ],
            ),
          );
        case Err(failure: AddressDirectoryFailure.notFound):
          break;
        case Err(:final failure):
          return Err(_coverageFailure(failure));
      }
    }
    return Ok(lists);
  }

  /// The BAN numbers of each of [streets], asked at once; none for a
  /// street the BAN does not know.
  Future<Result<Map<BanStreetId, List<HouseNumber>>, CoverageFailure>>
  _numbersOf(List<BanStreetId> streets) async {
    final answers = await Future.wait([
      for (final street in streets) _addresses.numbersOf(street),
    ]);
    final numbers = <BanStreetId, List<HouseNumber>>{};
    for (final (index, answer) in answers.indexed) {
      switch (answer) {
        case Ok(:final value):
          numbers[streets[index]] = [
            for (final number in value.numbers) number.number,
          ];
        case Err(failure: AddressDirectoryFailure.notFound):
          numbers[streets[index]] = const [];
        case Err(:final failure):
          return Err(_coverageFailure(failure));
      }
    }
    return Ok(numbers);
  }
}

/// [failure] of the BAN, but « not found », as the Couverture says it.
CoverageFailure _coverageFailure(AddressDirectoryFailure failure) =>
    switch (failure) {
      AddressDirectoryFailure.noNetwork => CoverageFailure.noNetwork,
      AddressDirectoryFailure.notFound ||
      AddressDirectoryFailure.serviceError =>
        CoverageFailure.serviceUnavailable,
    };

/// « Hors CS » on a gap (PLAN §5.22): the street [CoverageGap] names is set
/// aside for the centre, so the Couverture no longer counts it « sans
/// secteur ». Gives the entry as the « Hors CS » list shows it at once:
/// set aside by the admin on the phone, now (the server keeps its own
/// time).
final class SetStreetOutside {
  const SetStreetOutside(this._account, this._outside, this._clock);

  final MemberAccount _account;
  final OutsideStreets _outside;
  final Clock _clock;

  Future<Result<OutsideStreet, OutsideFailure>> call(
    RescueCentre centre,
    CoverageGap gap,
  ) async {
    final MemberId admin;
    switch (await _account.signInIfNeeded()) {
      case Ok(:final value):
        admin = value;
      case Err():
        return const Err(OutsideFailure.noNetwork);
    }
    final written = await _outside.setAside(
      centre.key,
      street: gap.street,
      name: gap.name,
      commune: gap.commune.name,
      by: admin,
    );
    return switch (written) {
      Ok() => Ok(
        OutsideStreet(
          id: gap.street,
          name: gap.name,
          commune: gap.commune.name,
          setBy: admin,
          setAt: _clock.now(),
        ),
      ),
      Err(:final failure) => Err(failure),
    };
  }
}

/// « Rétablir » in the « Hors CS » list (PLAN §5.22): the street is no
/// longer set aside for the centre, a gap again if no secteur holds it.
final class RestoreOutsideStreet {
  const RestoreOutsideStreet(this._outside);

  final OutsideStreets _outside;

  Future<Result<void, OutsideFailure>> call(
    RescueCentre centre,
    BanStreetId street,
  ) => _outside.restore(centre.key, street);
}
