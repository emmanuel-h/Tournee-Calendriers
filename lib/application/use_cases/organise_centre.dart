import 'package:tournee_calendriers/application/ports/address_directory.dart';
import 'package:tournee_calendriers/application/ports/centre_streets.dart';
import 'package:tournee_calendriers/application/ports/clock.dart';
import 'package:tournee_calendriers/application/ports/id_generator.dart';
import 'package:tournee_calendriers/application/ports/member_account.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/application/ports/street_shapes.dart';
import 'package:tournee_calendriers/application/services/centre_sectors.dart';
import 'package:tournee_calendriers/application/services/street_road.dart';
import 'package:tournee_calendriers/application/use_cases/read_other_sector_parts.dart';
import 'package:tournee_calendriers/application/use_cases/read_street_part_choice.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/sector_part.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_change.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street/street_part_choice.dart';
import 'package:tournee_calendriers/domain/street/street_shape.dart';

// Organising a centre de secours (PLAN §5.22, #178): an admin holding
// « Rues » in the CS adds a gap of the Couverture to a secteur
// ([AddStreetToSector]), moves a street to another secteur ([MoveStreet]),
// changes its part ([ReadSectorStreetPartChoice], [ChangeSectorStreetPart])
// or removes it from its secteur ([RemoveStreetFromSector]). Everything
// reads the server and the BAN, and needs the network, but the hint of what
// the other secteurs hold ([ReadSectorOtherParts]).

/// Why an action organising a CS changed nothing.
enum OrganiseFailure {
  /// The phone could not reach the server or the BAN: « Pas de réseau.
  /// Réessayez une fois connecté. »
  noNetwork,

  /// The server refused: the phone no longer holds « Rues » in the CS.
  notAllowed,

  /// The BAN answered with an error: trying again later may work.
  serviceUnavailable,

  /// The street is no longer in that secteur (moved, removed or purged
  /// meanwhile): the Couverture is read again.
  gone,

  /// The secteur holds another part of the street already, and the two do
  /// not make one part (`StreetPart.joinedWith`): « Le secteur 50 a déjà
  /// cette rue : modifiez sa partie. »
  alreadyHeld,
}

/// The secteur a street of the open secteur may move to, from its edit mode
/// (« Déplacer vers un autre secteur… », #178): the open secteur as the
/// server has it, and the other secteurs of its CS, by number.
final class MoveTargets {
  MoveTargets({required this.from, required List<SectorOverview> to})
    : to = List.unmodifiable(to);

  final SectorOverview from;

  /// Read-only; may be empty (a CS of one secteur).
  final List<SectorOverview> to;
}

/// « Déplacer vers un autre secteur… » in edit mode (#178): the open secteur
/// [sector] and the other secteurs of its CS [centre], read from the server.
/// [OrganiseFailure.gone] when the server no longer lists the open secteur
/// in that CS.
final class ListMoveTargets {
  const ListMoveTargets(this._directory, this._account);

  final SectorDirectory _directory;
  final MemberAccount _account;

  Future<Result<MoveTargets, OrganiseFailure>> call(
    SectorId sector,
    RescueCentre centre,
  ) async {
    switch (await centreSectorsOf(_directory, _account, centre)) {
      case Err(failure: DirectoryFailure.noNetwork):
        return const Err(OrganiseFailure.noNetwork);
      case Err(failure: DirectoryFailure.notAdmin):
        return const Err(OrganiseFailure.notAllowed);
      case Ok(value: (_, final sectors)):
        final from = [
          for (final each in sectors)
            if (each.id == sector) each,
        ];
        if (from.isEmpty) return const Err(OrganiseFailure.gone);
        return Ok(
          MoveTargets(
            from: from.single,
            to: [
              for (final each in sectors)
                if (each.id != sector) each,
            ]..sort((a, b) => a.number.value.compareTo(b.number.value)),
          ),
        );
    }
  }
}

/// « + Ajouter au secteur 49 » on a gap of the Couverture, or « Ajouter une
/// partie… » once its part is chosen (#178, PLAN §5.22): the BAN street
/// goes to the secteur with the numbers of [part], read from the BAN, as
/// « Ajouter des rues » adds it (`AddStreetFromMap`).
///
/// Its line on the map comes with it, in the same write (#196, PLAN §5.18):
/// the road of its BAN id, else the map's roads of its name, around all
/// its BAN numbers (the whole road, whatever the part), simplified
/// (`streetRoad`). Looked for while the secteur's streets are read, and
/// waited for [shapeWait] at most: a bonus, never a reason to fail or to
/// wait long. Without one (no road found, the service down or slow, no
/// number with a position) the street is added without a line, and a
/// phone of the secteur fills it later (`FillStreetShape`, PLAN §5.3).
///
/// When the secteur holds the street already (another part, or in its
/// Corbeille), it is not added twice: the street held comes out of the
/// Corbeille and its part grows to hold [part] too, the numbers brought in
/// read from the BAN (`Street.changePart`); when the two parts do not make
/// one, nothing changes ([OrganiseFailure.alreadyHeld]). A street held
/// without a line gets the road in the same save; one with a line keeps
/// it.
final class AddStreetToSector {
  const AddStreetToSector(
    this._addresses,
    this._streets,
    this._shapes,
    this._ids,
    this._account,
    this._clock, {
    this.shapeWait = defaultShapeWait,
  });

  /// How long the road is waited for once the rest is read: IGN BD TOPO
  /// answers within a box in well under a second (PLAN §5.18), while its
  /// adapter gives up after 15 s and the map's after 10 s more.
  static const defaultShapeWait = Duration(seconds: 5);

  final AddressDirectory _addresses;
  final CentreStreets _streets;
  final StreetShapes _shapes;
  final IdGenerator _ids;
  final MemberAccount _account;
  final Clock _clock;

  /// How long the road is waited for at most ([defaultShapeWait]).
  final Duration shapeWait;

  Future<Result<void, OrganiseFailure>> call(
    BanStreetId street, {
    required SectorOverview to,
    required StreetPart part,
  }) async {
    final MemberId admin;
    switch (await _account.signInIfNeeded()) {
      case Ok(:final value):
        admin = value;
      case Err():
        return const Err(OrganiseFailure.noNetwork);
    }
    final StreetNumbers numbers;
    switch (await _addresses.numbersOf(street)) {
      case Ok(:final value):
        numbers = value;
      case Err(:final failure):
        return Err(_failureOfDirectory(failure));
    }
    // Started now, not awaited: the road is looked for while the secteur's
    // streets are read, and waited for only when it is needed.
    final road = _roadOf(numbers);
    final Street? held;
    switch (await _streets.findByBanId(to, street)) {
      case Ok(:final value):
        held = value;
      case Err(:final failure):
        return Err(_failureOf(failure));
    }
    if (held == null) {
      return _addNew(numbers, to: to, part: part, road: await road);
    }

    final joined = held.part.joinedWith(
      part,
      numbers: [
        for (final number in numbers.numbers) number.number,
        ..._numbersOf(held),
      ],
    );
    if (joined == null) return const Err(OrganiseFailure.alreadyHeld);
    var changed = held;
    final changes = <StreetChange>[];
    if (changed.isDeleted) {
      final (restored, change) = changed.restore();
      changed = restored;
      changes.add(change);
    }
    if (changed.changePart(
          joined,
          fromDirectory: [
            for (final number in numbers.numbers)
              House(number: number.number, position: number.position),
          ],
          by: admin,
          at: _clock.now(),
        )
        case Ok(value: (final widened, final change))) {
      changed = widened;
      changes.add(change);
    }
    // A line set once (`fillShape` refuses to replace one): asked for only
    // while the street held has none.
    if (changed.shape.isEmpty) {
      if (changed.fillShape(await road) case Ok(
        value: (final shaped, final change),
      )) {
        changed = shaped;
        changes.add(change);
      }
    }
    // Holding it all already (a teammate added it meanwhile): done.
    if (changes.isEmpty) return const Ok(null);
    return _written(await _streets.save(to, changed, changes));
  }

  /// The road of the street of [numbers], around all of them; none when it
  /// is not found, the service fails, or it takes longer than [shapeWait].
  Future<StreetShape> _roadOf(StreetNumbers numbers) async {
    final found =
        await streetRoad(
          _shapes,
          banId: numbers.id,
          name: numbers.name,
          around: [for (final number in numbers.numbers) ?number.position],
        ).timeout(
          shapeWait,
          // The lookup goes on unheard; its answer is dropped.
          onTimeout: () => const Ok(StreetShape.none),
        );
    return switch (found) {
      Ok(:final value) => value,
      Err() => StreetShape.none,
    };
  }

  Future<Result<void, OrganiseFailure>> _addNew(
    StreetNumbers numbers, {
    required SectorOverview to,
    required StreetPart part,
    required StreetShape road,
  }) async {
    switch (Street.create(
      id: StreetId(_ids.newId()),
      name: numbers.name.text,
      commune: numbers.commune,
      banId: numbers.id,
      shape: road,
      part: part,
      houses: [
        for (final number in numbers.heldBy(part))
          House(number: number.number, position: number.position),
      ],
    )) {
      // The BAN gave numbers that break a rule of the street.
      case Err():
        return const Err(OrganiseFailure.serviceUnavailable);
      case Ok(value: final street):
        return _written(await _streets.add(to, street));
    }
  }
}

/// « Déplacer vers le secteur 50 » (#178, PLAN §5.22), from the Couverture
/// or from the street's edit mode: the street goes from one secteur of the
/// CS to another with its setup (numbers, buildings, part) and this year's
/// marks, its id kept. When the other secteur holds the same BAN street
/// already (an overlap, or in its Corbeille), the two are joined into the
/// one it holds (`Street.absorb`), its part the two as one; when they do
/// not make one part, nothing changes ([OrganiseFailure.alreadyHeld]).
///
/// The street is read from the server, so a mark a member sent after it,
/// or one still waiting on a member's phone, is lost: accepted (PLAN
/// §5.22).
final class MoveStreet {
  const MoveStreet(this._addresses, this._streets);

  final AddressDirectory _addresses;
  final CentreStreets _streets;

  Future<Result<void, OrganiseFailure>> call(
    StreetId street, {
    required SectorOverview from,
    required SectorOverview to,
  }) async {
    if (from.id == to.id) return const Ok(null);
    final Street source;
    switch (await _streets.find(from, street)) {
      case Ok(:final value?) when !value.isDeleted:
        source = value;
      case Ok():
        return const Err(OrganiseFailure.gone);
      case Err(:final failure):
        return Err(_failureOf(failure));
    }
    final Street moved;
    switch (await _movedAs(source, to)) {
      case Ok(:final value):
        moved = value;
      case Err(:final failure):
        return Err(failure);
    }
    return _written(
      await _streets.move(moved, from: from, source: street, to: to),
    );
  }

  /// [source] as [to] will hold it: itself, or joined into the street of
  /// the same BAN street [to] holds.
  Future<Result<Street, OrganiseFailure>> _movedAs(
    Street source,
    SectorOverview to,
  ) async {
    final banId = source.banId;
    if (banId == null) return Ok(source);
    final Street? held;
    switch (await _streets.findByBanId(to, banId)) {
      case Ok(:final value):
        held = value;
      case Err(:final failure):
        return Err(_failureOf(failure));
    }
    if (held == null) return Ok(source);
    final List<HouseNumber> directory;
    switch (await _addresses.numbersOf(banId)) {
      case Ok(:final value):
        directory = [for (final number in value.numbers) number.number];
      // The BAN no longer knows it: the numbers of both streets are all
      // there is.
      case Err(failure: AddressDirectoryFailure.notFound):
        directory = const [];
      case Err(:final failure):
        return Err(_failureOfDirectory(failure));
    }
    final joined = held.part.joinedWith(
      source.part,
      numbers: [...directory, ..._numbersOf(held), ..._numbersOf(source)],
    );
    if (joined == null) return const Err(OrganiseFailure.alreadyHeld);
    return Ok(held.absorb(source, part: joined));
  }
}

/// « Retirer du secteur 49 » (#178, PLAN §5.22): the street goes to that
/// secteur's Corbeille, as « Supprimer la rue » sends it (30 days,
/// restored with its marks), and is « sans secteur » again in the
/// Couverture.
final class RemoveStreetFromSector {
  const RemoveStreetFromSector(this._streets, this._account, this._clock);

  final CentreStreets _streets;
  final MemberAccount _account;
  final Clock _clock;

  Future<Result<void, OrganiseFailure>> call(
    StreetId street, {
    required SectorOverview from,
  }) async {
    final MemberId admin;
    switch (await _account.signInIfNeeded()) {
      case Ok(:final value):
        admin = value;
      case Err():
        return const Err(OrganiseFailure.noNetwork);
    }
    switch (await _streets.find(from, street)) {
      case Err(:final failure):
        return Err(_failureOf(failure));
      case Ok(:final value?) when !value.isDeleted:
        final (deleted, change) = value.delete(by: admin, at: _clock.now());
        return _written(await _streets.save(from, deleted, [change]));
      case Ok():
        return const Err(OrganiseFailure.gone);
    }
  }
}

/// « Modifier la partie › » from the Couverture (#178): what the part of a
/// street of another secteur is chosen among, as edit mode reads it
/// (`partChoiceOf`): the street from the server, its numbers from the BAN.
final class ReadSectorStreetPartChoice {
  const ReadSectorStreetPartChoice(this._streets, this._addresses);

  final CentreStreets _streets;
  final AddressDirectory _addresses;

  Future<Result<(Street, StreetPartChoice), OrganiseFailure>> call(
    StreetId street, {
    required SectorOverview of,
  }) async {
    final Street found;
    switch (await _streets.find(of, street)) {
      case Ok(:final value?) when !value.isDeleted:
        found = value;
      case Ok():
        return const Err(OrganiseFailure.gone);
      case Err(:final failure):
        return Err(_failureOf(failure));
    }
    var directory = const <DirectoryNumber>[];
    if (found.banId case final banId?) {
      switch (await _addresses.numbersOf(banId)) {
        case Ok(:final value):
          directory = value.numbers;
        case Err(failure: AddressDirectoryFailure.notFound):
          break;
        case Err(:final failure):
          return Err(_failureOfDirectory(failure));
      }
    }
    return Ok((found, partChoiceOf(found, directory)));
  }
}

/// What the other secteurs hold of a BAN street, for « Partie de la rue »
/// opened from the CS page (#195, PLAN §5.15 « Other secteurs »): the
/// hatching and the warning, as `ReadOtherSectorParts` gives them to the
/// open secteur, but relative to the secteur organised, which need not be
/// the one the phone has open (there may be none).
///
/// Only a hint, read in the background: none when it cannot be read, and
/// nothing ever waits for it.
final class ReadSectorOtherParts {
  const ReadSectorOtherParts(this._streets);

  final CentreStreets _streets;

  /// What the secteurs hold of [street], [besides] left out (the secteur
  /// whose part is changed); every secteur's when it is null (a gap, whose
  /// secteur is chosen once its part is). By secteur number, then centre.
  Future<List<SectorPart>> call(
    BanStreetId street, {
    SectorId? besides,
  }) async => bySector(await _streets.partsOf(street, besides: besides));
}

/// Why [ChangeSectorStreetPart] changed nothing. `sealed`: the screen
/// handles each case.
sealed class SectorPartRefusal {
  const SectorPartRefusal();
}

/// The new part leaves out [count] numbers with marks: the screen asks as
/// edit mode does, then calls again with `marksConfirmed: true`.
final class SectorPartMarksLeaving extends SectorPartRefusal {
  const SectorPartMarksLeaving(this.count);

  final int count;

  @override
  bool operator ==(Object other) =>
      other is SectorPartMarksLeaving && other.count == count;

  @override
  int get hashCode => count.hashCode;

  @override
  String toString() => 'SectorPartMarksLeaving($count)';
}

/// Nothing was written, for [failure].
final class SectorPartFailed extends SectorPartRefusal {
  const SectorPartFailed(this.failure);

  final OrganiseFailure failure;

  @override
  bool operator ==(Object other) =>
      other is SectorPartFailed && other.failure == failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'SectorPartFailed(${failure.name})';
}

/// « Valider » on « Partie de la rue » opened from the Couverture (#178): the
/// street of another secteur gets [part], as edit mode's `ChangeStreetPart`
/// gives it (the numbers left out to the Corbeille, asking first when some
/// have marks; those brought in from the Corbeille or the BAN), read from
/// the server and written there. The same part again changes nothing.
final class ChangeSectorStreetPart {
  const ChangeSectorStreetPart(
    this._streets,
    this._addresses,
    this._account,
    this._clock,
  );

  final CentreStreets _streets;
  final AddressDirectory _addresses;
  final MemberAccount _account;
  final Clock _clock;

  Future<Result<void, SectorPartRefusal>> call(
    StreetId street,
    StreetPart part, {
    required SectorOverview of,
    bool marksConfirmed = false,
  }) async {
    final MemberId admin;
    switch (await _account.signInIfNeeded()) {
      case Ok(:final value):
        admin = value;
      case Err():
        return const Err(SectorPartFailed(OrganiseFailure.noNetwork));
    }
    final Street found;
    switch (await _streets.find(of, street)) {
      case Ok(:final value?) when !value.isDeleted:
        found = value;
      case Ok():
        return const Err(SectorPartFailed(OrganiseFailure.gone));
      case Err(:final failure):
        return Err(SectorPartFailed(_failureOf(failure)));
    }
    if (found.part == part) return const Ok(null);
    if (!marksConfirmed) {
      final marked = found
          .housesLeftOutBy(part)
          .where((house) => house.hasMarks)
          .length;
      if (marked > 0) return Err(SectorPartMarksLeaving(marked));
    }
    var directory = const <House>[];
    final banId = found.banId;
    if (!part.isWithin(found.part) && banId != null) {
      switch (await _addresses.numbersOf(banId)) {
        case Ok(:final value):
          directory = [
            for (final number in value.numbers)
              House(number: number.number, position: number.position),
          ];
        case Err(:final failure):
          return Err(SectorPartFailed(_failureOfDirectory(failure)));
      }
    }
    switch (found.changePart(
      part,
      fromDirectory: directory,
      by: admin,
      at: _clock.now(),
    )) {
      // The same part: checked above.
      case Err():
        return const Ok(null);
      case Ok(value: (final changed, final change)):
        return switch (await _streets.save(of, changed, [change])) {
          Ok() => const Ok(null),
          Err(:final failure) => Err(SectorPartFailed(_failureOf(failure))),
        };
    }
  }
}

/// Every number [street] has, shown or in its Corbeille.
Iterable<HouseNumber> _numbersOf(Street street) => [
  for (final house in street.houses) house.number,
  for (final removed in street.removedHouses) removed.number,
];

/// [written] as the use cases say it.
Result<void, OrganiseFailure> _written(
  Result<void, CentreStreetsFailure> written,
) => switch (written) {
  Ok() => const Ok(null),
  Err(:final failure) => Err(_failureOf(failure)),
};

OrganiseFailure _failureOf(CentreStreetsFailure failure) => switch (failure) {
  CentreStreetsFailure.noNetwork => OrganiseFailure.noNetwork,
  CentreStreetsFailure.notAllowed => OrganiseFailure.notAllowed,
};

OrganiseFailure _failureOfDirectory(AddressDirectoryFailure failure) =>
    switch (failure) {
      AddressDirectoryFailure.noNetwork => OrganiseFailure.noNetwork,
      AddressDirectoryFailure.notFound ||
      AddressDirectoryFailure.serviceError =>
        OrganiseFailure.serviceUnavailable,
    };
