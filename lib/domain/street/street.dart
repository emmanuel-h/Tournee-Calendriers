import 'package:tournee_calendriers/domain/shared/change_stamp.dart';
import 'package:tournee_calendriers/domain/shared/commune.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/building/building.dart';
import 'package:tournee_calendriers/domain/street/building/building_plan.dart';
import 'package:tournee_calendriers/domain/street/building/building_status.dart';
import 'package:tournee_calendriers/domain/street/building/dwelling.dart';
import 'package:tournee_calendriers/domain/street/building/dwelling_label.dart';
import 'package:tournee_calendriers/domain/street/building/staircase_name.dart';
import 'package:tournee_calendriers/domain/street/calendars.dart';
import 'package:tournee_calendriers/domain/street/come_back.dart';
// A prefix: the street's own `isPastRetention` would hide the function.
import 'package:tournee_calendriers/domain/street/corbeille_retention.dart'
    as retention;
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/nobody_home_tries.dart';
import 'package:tournee_calendriers/domain/street/progress.dart';
import 'package:tournee_calendriers/domain/street/removed_house.dart';
import 'package:tournee_calendriers/domain/street/street_change.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street/street_shape.dart';
import 'package:tournee_calendriers/domain/street/visit_status.dart';

/// Why a list of houses cannot make a [Street].
enum NewStreetFailure {
  /// Two houses have the same number (`12bis` and `12 BIS` included),
  /// whether shown or removed.
  duplicateHouseNumber,

  /// The name is not a valid [StreetName] (blank or too long).
  invalidName,
}

/// Why a command on one house of a [Street] was refused.
enum HouseChangeFailure {
  /// The street has no house with that number.
  unknownHouse,

  /// A « repasser » time was given to (or taken from) a single house that
  /// is not « repasser »: its « repasser » is its status, set with
  /// `markHouse`.
  notComeBack,

  /// A building was to be marked as a whole: its doors are marked one by
  /// one, and its status follows from them.
  houseIsBuilding,

  /// « De nouveau personne » on a house that is neither
  /// « personne » nor « repasser »: nobody was to come back to it.
  notToVisitAgain,
}

/// Why a change to the numbers of a [Street] (edit mode, PLAN §5.5) was
/// refused.
enum NumberChangeFailure {
  /// The street shows no house with that number.
  unknownHouse,

  /// No house with that number is in the Corbeille.
  notRemoved,

  /// The new number is the number the house already has.
  sameNumber,

  /// Another house of the street shows the new number.
  numberTaken,

  /// A house in the Corbeille has the new number: restore it, or choose
  /// another number.
  numberRemoved,

  /// Every number to add is already shown (or none was given): nothing
  /// would change.
  nothingNew,
}

/// Why a command on one door of a building was refused.
enum DwellingChangeFailure {
  /// The street has no house with that number.
  unknownHouse,

  /// The house is a single house, not a building.
  notABuilding,

  /// The building has no door with that staircase, floor and label.
  unknownDwelling,

  /// A « repasser » time was given to (or taken from) a door that is not
  /// « repasser »: its « repasser » is its status, set with `markDwelling`.
  notComeBack,

  /// « De nouveau personne » on a door that is neither « personne »
  /// nor « repasser ».
  notToVisitAgain,
}

/// Why the calendars of a house or a door could not be counted
/// ([Street.addCalendar], [Street.removeCalendar], #114).
enum CalendarChangeFailure {
  /// The street has no house with that number.
  unknownHouse,

  /// A building was named without a door: its doors take the calendars.
  houseIsBuilding,

  /// A door was named in a single house.
  notABuilding,

  /// The building has no door with that staircase, floor and label.
  unknownDwelling,

  /// The house or door is not done (a teammate changed it meanwhile): only
  /// a ✓ takes calendars.
  notDone,

  /// « − » on the last calendar: a ✓ took at least one, take it back by
  /// giving another status.
  lastCalendar,

  /// One more calendar than [Calendars.max].
  tooMany,
}

/// Why a forgotten house or door could not be marked ✓ ([Street.markForgotten],
/// PLAN §5.20).
enum ForgottenMarkFailure {
  /// The street has no such house, or the building no such door (changed
  /// meanwhile); a building itself is never marked, its doors are.
  notFound,

  /// The house or door is ✓ or ⊘ already: it was not the forgotten one
  /// (« N° 9 : déjà marquée ✓. »).
  alreadyVisited,
}

/// Why a street could not be given its line on the map ([Street.fillShape]).
enum ShapeFillFailure {
  /// The street has a shape already: a shape is set once, never replaced.
  alreadyShaped,

  /// The shape given has no line: there is nothing to set.
  noLine,
}

/// Why the part of a street could not be changed ([Street.changePart]).
enum PartChangeFailure {
  /// The part given is the street's already: nothing would change.
  samePart,
}

/// Why a change could not be undone (« Annuler » of the snackbar).
enum UndoFailure {
  /// The change was made on another street.
  otherStreet,

  /// The house, number or door the change touched is no longer there (it
  /// was removed, renumbered or laid out again since).
  gone,

  /// Undoing would give a house a number another house, shown or in the
  /// Corbeille, has taken since.
  numberTaken,

  /// The screens offer no undo for this change: added numbers are removed
  /// with ✕, a street brought back from the Corbeille is deleted again, a
  /// line found for the map stays, a part is chosen again on its screen.
  notUndoable,
}

/// A street of the secteur and its houses: the aggregate root that guards
/// every change to them (PLAN §6.1).
///
/// Invariants, true of every `Street`:
/// - its name is a valid [StreetName];
/// - each house number appears once, among the [houses] and the
///   [removedHouses] together (the number is the key in storage);
/// - [houses] and [removedHouses] are sorted by [HouseNumber]
///   (`3 < 3bis < 3A < 4`);
/// - a single house or a door has a « repasser » exactly when its
///   status is « repasser » (see [House], [Dwelling]);
/// - a single house or a door has no tries with nobody home when it is to
///   do, and at least one when nobody is home (see [NobodyHomeTries]);
/// - a single house or a door has calendars exactly when it is done, at
///   least one (see [Calendars]);
/// - a building is to do itself, its doors carry the statuses (see [House]);
/// - the invariants of each [Building].
///
/// A `Street` is immutable. Each command returns a new street together with
/// the [StreetChange] it made, as a Dart record `(Street, Change)`; storage
/// writes only that change (PLAN §6.2). A command that can be refused
/// returns a [Result] instead of throwing.
final class Street {
  const Street._({
    required this.id,
    required this.name,
    required this.commune,
    required this.banId,
    required this.shape,
    required this.part,
    required this.houses,
    required this.removedHouses,
    required this.deletion,
  });

  /// Builds a street from its identity and its [houses], given in any order
  /// (from the BAN, or from storage with its [removedHouses]), with its
  /// [shape] on the map when it has one, and the [part] of it the secteur
  /// holds.
  ///
  /// The [name] is cleaned like a typed [StreetName]. Fails with
  /// [NewStreetFailure.invalidName] when it is not one, and with
  /// [NewStreetFailure.duplicateHouseNumber] when two houses, shown or
  /// removed, share a number. A street created with a [deletion] is in the
  /// Corbeille.
  static Result<Street, NewStreetFailure> create({
    required StreetId id,
    required String name,
    required Commune commune,
    BanStreetId? banId,
    StreetShape shape = StreetShape.none,
    StreetPart part = StreetPart.whole,
    Iterable<House> houses = const [],
    Iterable<RemovedHouse> removedHouses = const [],
    ChangeStamp? deletion,
  }) {
    final StreetName streetName;
    switch (StreetName.create(name)) {
      case Ok(:final value):
        streetName = value;
      case Err():
        return const Err(NewStreetFailure.invalidName);
    }
    // `..sort()` is a cascade: it sorts the new list and the expression
    // still evaluates to the list, not to the `void` that `sort` returns.
    final numbers = [
      for (final house in houses) house.number,
      for (final removed in removedHouses) removed.number,
    ]..sort();
    // Once sorted, equal numbers sit next to each other.
    for (var i = 1; i < numbers.length; i++) {
      if (numbers[i] == numbers[i - 1]) {
        return const Err(NewStreetFailure.duplicateHouseNumber);
      }
    }
    return Ok(
      Street._(
        id: id,
        name: streetName,
        commune: commune,
        banId: banId,
        shape: shape,
        part: part,
        houses: _sortedHouses(houses),
        removedHouses: _sortedRemoved(removedHouses),
        deletion: deletion,
      ),
    );
  }

  /// A street typed in by hand (« Rue à la main », PLAN §5.5): no BAN id,
  /// no shape on the map, and a new house, to do, for each of the [numbers]
  /// (each once, whatever the order; usually from `manualStreetNumbers`).
  /// It cannot fail: the [name] is already valid and repeated numbers are
  /// merged.
  factory Street.manual({
    required StreetId id,
    required StreetName name,
    required Commune commune,
    required Iterable<HouseNumber> numbers,
  }) => Street._(
    id: id,
    name: name,
    commune: commune,
    banId: null,
    shape: StreetShape.none,
    part: StreetPart.whole,
    houses: _sortedHouses([
      for (final number in numbers.toSet()) House(number: number),
    ]),
    removedHouses: const [],
    deletion: null,
  );

  final StreetId id;

  /// The name as the BAN writes it (« Rue des Lilas ») or as typed, cleaned
  /// (see [StreetName]).
  final StreetName name;

  final Commune commune;

  /// The street in the BAN; null for a street typed in by hand.
  final BanStreetId? banId;

  /// Where the street runs on the map; [StreetShape.none] for a street typed
  /// in by hand, one OpenStreetMap does not know, or one whose shape has
  /// not been found yet. Only [fillShape] changes it, and only while it is
  /// none.
  final StreetShape shape;

  /// What the secteur holds of the street, side by side (PLAN §5.15):
  /// [StreetPart.whole] unless it was cut. Only [changePart] changes it.
  ///
  /// The houses are the numbers held: those outside the part were never
  /// stored, or went to the Corbeille when the part shrank. A number
  /// « + numéros » added outside it is kept all the same (the user knows
  /// the street), and the part stays as it is.
  final StreetPart part;

  /// Every house, sorted by number. The list cannot be modified (it throws
  /// an `UnsupportedError`): houses change only through the commands below.
  final List<House> houses;

  /// The houses whose number was removed in edit mode, sorted by number:
  /// in the Corbeille with their marks, out of the sides and the progress,
  /// until restored (PLAN §5.11). The list cannot be modified.
  final List<RemovedHouse> removedHouses;

  /// Who sent the street to the Corbeille and when; null when it is not
  /// deleted.
  final ChangeStamp? deletion;

  /// Whether the street is in the Corbeille.
  bool get isDeleted => deletion != null;

  /// Whether the street still waits for its line on the map, and could get
  /// one (PLAN §5.3): it has no shape, it is out of the Corbeille, and a
  /// house has a position, which tells where to look for its road. A street
  /// typed in by hand has no position: it keeps no line.
  bool get needsShape =>
      shape.isEmpty &&
      !isDeleted &&
      houses.any((house) => house.position != null);

  /// The odd side of the street (left column of PLAN §5.6), in order.
  List<House> get oddHouses =>
      List.unmodifiable(houses.where((house) => house.number.isOdd));

  /// The even side of the street (right column), 0 included, in order.
  List<House> get evenHouses =>
      List.unmodifiable(houses.where((house) => house.number.isEven));

  /// The house shown at [number], or null when the street shows none (it may
  /// be in the Corbeille, see [removedHouses]).
  House? houseAt(HouseNumber number) {
    final index = _indexOf(number);
    return index < 0 ? null : houses[index];
  }

  /// The progress of the whole street: the sum of its houses' progress (a
  /// building counts its doors).
  Progress get progress =>
      houses.fold(Progress.empty, (sum, house) => sum + house.progress);

  /// Gives the house at [number] the [status], as [by] at [at].
  ///
  /// The time of a « repasser » goes with that status: leaving « repasser »
  /// drops it, coming to « repasser » starts without one (the sheet's day
  /// and hour then give it), see [HouseMarked.comeBack]. So do its tries with nobody
  /// home: back to none when to do, the first one when it becomes
  /// « personne » without any, kept otherwise ([NobodyHomeTries.keptBy]).
  /// Only [markNobodyHomeAgain] adds a try to a house that already has one.
  ///
  /// Refused with [HouseChangeFailure.houseIsBuilding] on a building: mark
  /// its doors with [markDwelling].
  Result<(Street, HouseMarked), HouseChangeFailure> markHouse(
    HouseNumber number,
    VisitStatus status, {
    required MemberId by,
    required DateTime at,
  }) {
    final index = _indexOf(number);
    if (index < 0) return const Err(HouseChangeFailure.unknownHouse);
    final before = houses[index];
    if (before.isBuilding) return const Err(HouseChangeFailure.houseIsBuilding);
    return Ok(_markHouseAt(index, status, ChangeStamp(by: by, at: at)));
  }

  /// The house at [index] given [status], stamped with [stamp]: the steps
  /// [markHouse] and [markForgotten] share.
  (Street, HouseMarked) _markHouseAt(
    int index,
    VisitStatus status,
    ChangeStamp stamp,
  ) {
    final before = houses[index];
    // The House factory keeps the come-back only for « repasser », and the
    // tries the new status allows.
    final after = House(
      number: before.number,
      status: status,
      comeBack: before.comeBack,
      lastChange: stamp,
      position: before.position,
      tries: before.tries,
      calendars: before.calendars,
    );
    return (
      _withHouseAt(index, after),
      HouseMarked(streetId: id, before: before, stamp: stamp, status: status),
    );
  }

  /// Sets the « repasser » of the house at [number] to [comeBack], as [by]
  /// at [at] (« Quand repasser ? » on its sheet).
  ///
  /// On a building, it is the building's own « repasser » (its doors keep
  /// theirs), removed when [comeBack] is null. On a single house only the
  /// time changes: « repasser » is its status, given with [markHouse] and
  /// left by giving another. So it is refused with
  /// [HouseChangeFailure.notComeBack] when the single house is not
  /// « repasser », or when [comeBack] is null: dropping the request
  /// silently would hide that from the user.
  Result<(Street, ComeBackSet), HouseChangeFailure> setComeBack(
    HouseNumber number,
    ComeBack? comeBack, {
    required MemberId by,
    required DateTime at,
  }) {
    final index = _indexOf(number);
    if (index < 0) return const Err(HouseChangeFailure.unknownHouse);
    final before = houses[index];
    if (!before.isBuilding &&
        (comeBack == null || before.status != VisitStatus.comeBack)) {
      return const Err(HouseChangeFailure.notComeBack);
    }
    final stamp = ChangeStamp(by: by, at: at);
    final after = House(
      number: number,
      status: before.status,
      comeBack: comeBack,
      lastChange: stamp,
      building: before.building,
      position: before.position,
      tries: before.tries,
      calendars: before.calendars,
    );
    return Ok((
      _withHouseAt(index, after),
      ComeBackSet(
        streetId: id,
        before: before,
        stamp: stamp,
        comeBack: comeBack,
      ),
    ));
  }

  /// « De nouveau personne » on the house at [number], as [by] at
  /// [at] (its sheet, #80): it is « personne » with one more try
  /// ([NobodyHomeTries.next]); a « repasser » loses its time, as any other
  /// status but « repasser » does.
  ///
  /// Refused with [HouseChangeFailure.notToVisitAgain] unless the house is
  /// « personne » or « repasser » (the sheet shows the button only then),
  /// and with [HouseChangeFailure.houseIsBuilding] on a building: its doors
  /// count their own ([markDwellingNobodyHomeAgain]).
  Result<(Street, HouseNobodyHomeAgain), HouseChangeFailure>
  markNobodyHomeAgain(
    HouseNumber number, {
    required MemberId by,
    required DateTime at,
  }) {
    final index = _indexOf(number);
    if (index < 0) return const Err(HouseChangeFailure.unknownHouse);
    final before = houses[index];
    if (before.isBuilding) return const Err(HouseChangeFailure.houseIsBuilding);
    if (!_isToVisitAgain(before.status)) {
      return const Err(HouseChangeFailure.notToVisitAgain);
    }
    final stamp = ChangeStamp(by: by, at: at);
    final tries = before.tries.next;
    final after = House(
      number: number,
      status: VisitStatus.nobodyHome,
      lastChange: stamp,
      position: before.position,
      tries: tries,
    );
    return Ok((
      _withHouseAt(index, after),
      HouseNobodyHomeAgain(
        streetId: id,
        before: before,
        stamp: stamp,
        tries: tries,
      ),
    ));
  }

  /// Makes the house at [number] the building [plan] lays out, as [by] at
  /// [at] (« Transformer en immeuble… », PLAN §5.7).
  ///
  /// On a house that is already a building (« Modifier les étages »), the
  /// doors whose label still exists on the same floor of the same staircase
  /// keep their
  /// marks; the others are dropped (the screen asks first). Either way the
  /// house keeps its own « repasser », and its own status becomes
  /// to do: its doors carry the statuses now.
  ///
  /// Fails with [BuildingChangeFailure.unknownHouse], like the other layout
  /// commands, so the « Modifier les étages » sheet handles one failure type.
  Result<(Street, BuildingLaidOut), BuildingChangeFailure> describeBuilding(
    HouseNumber number,
    BuildingPlan plan, {
    required MemberId by,
    required DateTime at,
  }) {
    final index = _indexOf(number);
    if (index < 0) return const Err(BuildingChangeFailure.unknownHouse);
    final building = Building.laidOut(plan, keeping: houses[index].building);
    return Ok(_laidOut(index, building, ChangeStamp(by: by, at: at)));
  }

  /// Adds a door at the end of the floor at [level] (null for the
  /// « Logements » row of unknown floors) of [staircase] in the building at
  /// [number], as [by] at [at]. See `Building.withDoorAdded` for its label.
  Result<(Street, BuildingLaidOut), BuildingChangeFailure> addDoor(
    HouseNumber number,
    StaircaseName staircase,
    int? level, {
    required MemberId by,
    required DateTime at,
  }) => _changeLayout(
    number,
    (building) => building.withDoorAdded(staircase, level),
    ChangeStamp(by: by, at: at),
  );

  /// Removes the door at [key] of the building at [number], as [by] at
  /// [at]. The last door of a building cannot be removed.
  Result<(Street, BuildingLaidOut), BuildingChangeFailure> removeDoor(
    HouseNumber number,
    DwellingKey key, {
    required MemberId by,
    required DateTime at,
  }) => _changeLayout(
    number,
    (building) => building.withoutDoor(key),
    ChangeStamp(by: by, at: at),
  );

  /// Gives the door at [key] of the building at [number] the [label], its
  /// marks kept, as [by] at [at]. Refused when another door of the
  /// floor has that label.
  Result<(Street, BuildingLaidOut), BuildingChangeFailure> renameDoor(
    HouseNumber number,
    DwellingKey key,
    DwellingLabel label, {
    required MemberId by,
    required DateTime at,
  }) => _changeLayout(
    number,
    (building) => building.withDoorRenamed(key, label),
    ChangeStamp(by: by, at: at),
  );

  /// Turns the building at [number] back into a single house, as [by] at
  /// [at] (« or back to a single house », PLAN §5.5). Its doors are
  /// dropped (the screen asks first); the house is refused when every door
  /// was refused, done when every door was visited (done or refused);
  /// otherwise it is « repasser », with its time, when the building had its
  /// own « repasser », and to do when not.
  Result<(Street, BuildingRemoved), BuildingChangeFailure> removeBuilding(
    HouseNumber number, {
    required MemberId by,
    required DateTime at,
  }) {
    switch (_buildingAt(number)) {
      case Err(:final failure):
        return Err(failure);
      // A record pattern inside an object pattern: it takes the (position,
      // building) pair out of the `Ok` in one step.
      case Ok(value: (final index, final building)):
        final before = houses[index];
        final progress = building.progress;
        final status = switch (building.status) {
          BuildingStatus.done when progress.refused == progress.total =>
            VisitStatus.refused,
          BuildingStatus.done => VisitStatus.done,
          BuildingStatus.partial || BuildingStatus.toDo =>
            before.comeBack == null ? VisitStatus.toDo : VisitStatus.comeBack,
        };
        final stamp = ChangeStamp(by: by, at: at);
        final after = House(
          number: number,
          status: status,
          comeBack: before.comeBack,
          lastChange: stamp,
          position: before.position,
        );
        return Ok((
          _withHouseAt(index, after),
          BuildingRemoved(
            streetId: id,
            before: before,
            stamp: stamp,
            status: status,
          ),
        ));
    }
  }

  /// Gives the door at [key] of the building at [number] the [status], as
  /// [by] at [at] (its status picker). The time of a « repasser » goes with
  /// that status, as a house's.
  ///
  /// The house itself is untouched (its last change included): the door
  /// keeps its own.
  Result<(Street, DwellingMarked), DwellingChangeFailure> markDwelling(
    HouseNumber number,
    DwellingKey key,
    VisitStatus status, {
    required MemberId by,
    required DateTime at,
  }) {
    return _dwellingAt(number, key).map(
      (found) => _markDwellingAt(
        found,
        number,
        key,
        status,
        ChangeStamp(by: by, at: at),
      ),
    );
  }

  /// The door [key] of the building at [number], [found] at its index,
  /// given [status], stamped with [stamp]: the steps [markDwelling] and
  /// [markForgotten] share.
  (Street, DwellingMarked) _markDwellingAt(
    (int, Dwelling) found,
    HouseNumber number,
    DwellingKey key,
    VisitStatus status,
    ChangeStamp stamp,
  ) {
    final (index, before) = found;
    final after = Dwelling(
      label: before.label,
      status: status,
      comeBack: before.comeBack,
      lastChange: stamp,
      tries: before.tries,
      calendars: before.calendars,
    );
    return (
      _withDwellingAt(index, key, after),
      DwellingMarked(
        streetId: id,
        number: number,
        staircase: key.staircase,
        level: key.level,
        before: before,
        stamp: stamp,
        status: status,
      ),
    );
  }

  /// Marks ✓ the house at [number], or its door [door] when it is a
  /// building, as [by] at [at]: a house visited during a validated tournée
  /// that nobody marked (« Touchez la maison oubliée », PLAN §5.20). The
  /// only mark made with no tournée on.
  ///
  /// Refused with [ForgottenMarkFailure.alreadyVisited] on a house or door
  /// ✓ or ⊘ already, and [ForgottenMarkFailure.notFound] when there is
  /// none (a building named without a door included).
  Result<(Street, StreetChange), ForgottenMarkFailure> markForgotten(
    HouseNumber number, {
    DwellingKey? door,
    required MemberId by,
    required DateTime at,
  }) {
    final stamp = ChangeStamp(by: by, at: at);
    if (door != null) {
      return switch (_dwellingAt(number, door)) {
        Err() => const Err(ForgottenMarkFailure.notFound),
        Ok(value: (_, final before)) when before.status.isVisited => const Err(
          ForgottenMarkFailure.alreadyVisited,
        ),
        Ok(value: final found) => Ok(
          _markDwellingAt(found, number, door, VisitStatus.done, stamp),
        ),
      };
    }
    final index = _indexOf(number);
    if (index < 0 || houses[index].isBuilding) {
      return const Err(ForgottenMarkFailure.notFound);
    }
    if (houses[index].status.isVisited) {
      return const Err(ForgottenMarkFailure.alreadyVisited);
    }
    return Ok(_markHouseAt(index, VisitStatus.done, stamp));
  }

  /// Sets the time of the « repasser » of the door at [key] of the building
  /// at [number] to [comeBack], as [by] at [at]. Refused with
  /// [DwellingChangeFailure.notComeBack] when the door is not « repasser »
  /// or [comeBack] is null, for the reason given in [setComeBack].
  Result<(Street, DwellingComeBackSet), DwellingChangeFailure>
  setDwellingComeBack(
    HouseNumber number,
    DwellingKey key,
    ComeBack? comeBack, {
    required MemberId by,
    required DateTime at,
  }) {
    switch (_dwellingAt(number, key)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: (final index, final before)):
        if (comeBack == null || before.status != VisitStatus.comeBack) {
          return const Err(DwellingChangeFailure.notComeBack);
        }
        final stamp = ChangeStamp(by: by, at: at);
        final after = Dwelling(
          label: before.label,
          status: before.status,
          comeBack: comeBack,
          lastChange: stamp,
          tries: before.tries,
          calendars: before.calendars,
        );
        return Ok((
          _withDwellingAt(index, key, after),
          DwellingComeBackSet(
            streetId: id,
            number: number,
            staircase: key.staircase,
            level: key.level,
            before: before,
            stamp: stamp,
            comeBack: comeBack,
          ),
        ));
    }
  }

  /// « De nouveau personne » on the door at [key] of the building at
  /// [number], as [by] at [at] (its sheet): as [markNobodyHomeAgain] on a
  /// house, only that door stamped. Refused with
  /// [DwellingChangeFailure.notToVisitAgain] unless the door is
  /// « personne » or « repasser ».
  Result<(Street, DwellingNobodyHomeAgain), DwellingChangeFailure>
  markDwellingNobodyHomeAgain(
    HouseNumber number,
    DwellingKey key, {
    required MemberId by,
    required DateTime at,
  }) {
    switch (_dwellingAt(number, key)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: (final index, final before)):
        if (!_isToVisitAgain(before.status)) {
          return const Err(DwellingChangeFailure.notToVisitAgain);
        }
        final stamp = ChangeStamp(by: by, at: at);
        final tries = before.tries.next;
        final after = Dwelling(
          label: before.label,
          status: VisitStatus.nobodyHome,
          lastChange: stamp,
          tries: tries,
        );
        return Ok((
          _withDwellingAt(index, key, after),
          DwellingNobodyHomeAgain(
            streetId: id,
            number: number,
            staircase: key.staircase,
            level: key.level,
            before: before,
            stamp: stamp,
            tries: tries,
          ),
        ));
    }
  }

  /// One more calendar for the house at [number], or the door at [door] of
  /// that building, as [by] at [at] (« + Ajouter un don », #114).
  ///
  /// Refused with [CalendarChangeFailure.notDone] unless it is done, and
  /// [CalendarChangeFailure.tooMany] past [Calendars.max].
  Result<(Street, StreetChange), CalendarChangeFailure> addCalendar(
    HouseNumber number, {
    DwellingKey? door,
    required MemberId by,
    required DateTime at,
  }) => _countCalendars(
    number,
    door,
    (calendars) => switch (calendars.more) {
      final more? => Ok(more),
      null => const Err(CalendarChangeFailure.tooMany),
    },
    ChangeStamp(by: by, at: at),
  );

  /// One calendar less for the house at [number], or the door at [door] of
  /// that building, as [by] at [at] (« − » in its status picker, #114).
  ///
  /// Refused with [CalendarChangeFailure.notDone] unless it is done, and
  /// [CalendarChangeFailure.lastCalendar] at one: a ✓ took a calendar.
  Result<(Street, StreetChange), CalendarChangeFailure> removeCalendar(
    HouseNumber number, {
    DwellingKey? door,
    required MemberId by,
    required DateTime at,
  }) => _countCalendars(
    number,
    door,
    (calendars) => switch (calendars.fewer) {
      final fewer? => Ok(fewer),
      null => const Err(CalendarChangeFailure.lastCalendar),
    },
    ChangeStamp(by: by, at: at),
  );

  /// The steps [addCalendar] and [removeCalendar] share: find the done
  /// house (or door), give it the calendars [count] makes of its own, and
  /// stamp it with [stamp].
  Result<(Street, StreetChange), CalendarChangeFailure> _countCalendars(
    HouseNumber number,
    DwellingKey? door,
    Result<Calendars, CalendarChangeFailure> Function(Calendars) count,
    ChangeStamp stamp,
  ) {
    final index = _indexOf(number);
    if (index < 0) return const Err(CalendarChangeFailure.unknownHouse);
    final house = houses[index];
    if (door == null) {
      if (house.isBuilding) {
        return const Err(CalendarChangeFailure.houseIsBuilding);
      }
      if (house.status != VisitStatus.done) {
        return const Err(CalendarChangeFailure.notDone);
      }
      return count(house.calendars).map(
        (calendars) => (
          _withHouseAt(
            index,
            House(
              number: number,
              status: house.status,
              lastChange: stamp,
              position: house.position,
              tries: house.tries,
              calendars: calendars,
            ),
          ),
          HouseCalendarsCounted(
            streetId: id,
            before: house,
            stamp: stamp,
            calendars: calendars,
          ),
        ),
      );
    }
    final building = house.building;
    if (building == null) return const Err(CalendarChangeFailure.notABuilding);
    final before = building.dwellingAt(door);
    if (before == null) return const Err(CalendarChangeFailure.unknownDwelling);
    if (before.status != VisitStatus.done) {
      return const Err(CalendarChangeFailure.notDone);
    }
    return count(before.calendars).map(
      (calendars) => (
        _withDwellingAt(
          index,
          door,
          Dwelling(
            label: before.label,
            status: before.status,
            lastChange: stamp,
            tries: before.tries,
            calendars: calendars,
          ),
        ),
        DwellingCalendarsCounted(
          streetId: id,
          number: number,
          staircase: door.staircase,
          level: door.level,
          before: before,
          stamp: stamp,
          calendars: calendars,
        ),
      ),
    );
  }

  /// Adds [numbers] to the street (« Ajouter des numéros », PLAN §5.5;
  /// usually from `parseHouseNumbers`). Each lands in its place and on its
  /// side by its number.
  ///
  /// A number the street already shows is left as it is; one in the
  /// Corbeille comes back with its marks, as « Restaurer » would bring it
  /// (re-adding a number removed by mistake must not lose its status). The
  /// change lists the three groups. Fails with
  /// [NumberChangeFailure.nothingNew] when nothing would change.
  Result<(Street, NumbersAdded), NumberChangeFailure> addNumbers(
    Iterable<HouseNumber> numbers,
  ) {
    final added = <House>[];
    final restored = <RemovedHouse>[];
    final alreadyThere = <HouseNumber>[];
    for (final number in numbers.toSet().toList()..sort()) {
      final removed = _removedAt(number);
      if (_indexOf(number) >= 0) {
        alreadyThere.add(number);
      } else if (removed != null) {
        restored.add(removed);
      } else {
        added.add(House(number: number));
      }
    }
    if (added.isEmpty && restored.isEmpty) {
      return const Err(NumberChangeFailure.nothingNew);
    }
    return Ok((
      _copy(
        name: name,
        houses: _sortedHouses([
          ...houses,
          ...added,
          for (final removed in restored) removed.house,
        ]),
        removedHouses: List.unmodifiable(
          removedHouses.where((removed) => !restored.contains(removed)),
        ),
        deletion: deletion,
      ),
      NumbersAdded(
        streetId: id,
        added: added,
        restored: restored,
        alreadyThere: alreadyThere,
      ),
    ));
  }

  /// Removes the number [number] from the street (✕ in edit mode), as [by]
  /// at [at]: the house goes to the Corbeille with its status, « repasser »
  /// and building, hidden from the sides and the progress, until
  /// [restoreNumber] (PLAN §5.11).
  ///
  /// It is allowed even when the house has marks; the screen asks first
  /// (check `House.hasMarks` before calling) and the change says
  /// [NumberRemoved.hadMarks].
  Result<(Street, NumberRemoved), NumberChangeFailure> removeNumber(
    HouseNumber number, {
    required MemberId by,
    required DateTime at,
  }) {
    final index = _indexOf(number);
    if (index < 0) return const Err(NumberChangeFailure.unknownHouse);
    final removed = RemovedHouse(
      house: houses[index],
      removal: ChangeStamp(by: by, at: at),
    );
    return Ok((
      _copy(
        name: name,
        houses: List.unmodifiable(houses.toList()..removeAt(index)),
        removedHouses: _sortedRemoved([...removedHouses, removed]),
        deletion: deletion,
      ),
      NumberRemoved(streetId: id, removed: removed),
    ));
  }

  /// Brings the house at [number] back from the Corbeille, exactly as it
  /// was removed (« Restaurer », or the undo of ✕).
  Result<(Street, NumberRestored), NumberChangeFailure> restoreNumber(
    HouseNumber number,
  ) {
    final removed = _removedAt(number);
    if (removed == null) return const Err(NumberChangeFailure.notRemoved);
    return Ok((
      _copy(
        name: name,
        houses: _sortedHouses([...houses, removed.house]),
        removedHouses: List.unmodifiable(
          removedHouses.where((other) => other != removed),
        ),
        deletion: deletion,
      ),
      NumberRestored(streetId: id, removed: removed),
    ));
  }

  /// Gives the house at [number] the number [newNumber] (`3` → `3bis`, a tap
  /// on a tile in edit mode), as [by] at [at]. It keeps its status,
  /// « repasser » and building, and moves to its new place and side.
  ///
  /// Refused when [newNumber] is the same, is shown by another house
  /// ([NumberChangeFailure.numberTaken]) or belongs to a house in the
  /// Corbeille ([NumberChangeFailure.numberRemoved]): numbers stay unique,
  /// and merging two houses' marks has no right answer.
  Result<(Street, NumberRenamed), NumberChangeFailure> renameNumber(
    HouseNumber number,
    HouseNumber newNumber, {
    required MemberId by,
    required DateTime at,
  }) {
    final index = _indexOf(number);
    if (index < 0) return const Err(NumberChangeFailure.unknownHouse);
    if (newNumber == number) return const Err(NumberChangeFailure.sameNumber);
    if (_indexOf(newNumber) >= 0) {
      return const Err(NumberChangeFailure.numberTaken);
    }
    if (_removedAt(newNumber) != null) {
      return const Err(NumberChangeFailure.numberRemoved);
    }
    final change = NumberRenamed(
      streetId: id,
      before: houses[index],
      stamp: ChangeStamp(by: by, at: at),
      newNumber: newNumber,
    );
    return Ok((
      _copy(
        name: name,
        houses: _sortedHouses(houses.toList()..[index] = change.after),
        removedHouses: removedHouses,
        deletion: deletion,
      ),
      change,
    ));
  }

  /// Gives the street the [name] typed in the name field of the edit mode,
  /// for the whole team (PLAN §5.5).
  (Street, StreetRenamed) renameStreet(StreetName name) => (
    _copy(
      name: name,
      houses: houses,
      removedHouses: removedHouses,
      deletion: deletion,
    ),
    StreetRenamed(streetId: id, before: this.name, name: name),
  );

  /// Gives the street the line [shape] on the map, found after the street
  /// was added (the road was slow to come, or the street was imported from
  /// a list, PLAN §5.3).
  ///
  /// Set once: refused with [ShapeFillFailure.alreadyShaped] when the
  /// street has a shape (a teammate's phone found it first), and with
  /// [ShapeFillFailure.noLine] when [shape] has no line. Nothing else
  /// changes.
  Result<(Street, StreetShapeFilled), ShapeFillFailure> fillShape(
    StreetShape shape,
  ) {
    if (!this.shape.isEmpty) return const Err(ShapeFillFailure.alreadyShaped);
    if (shape.isEmpty) return const Err(ShapeFillFailure.noLine);
    return Ok((
      Street._(
        id: id,
        name: name,
        commune: commune,
        banId: banId,
        shape: shape,
        part: part,
        houses: houses,
        removedHouses: removedHouses,
        deletion: deletion,
      ),
      StreetShapeFilled(streetId: id, shape: shape),
    ));
  }

  /// The houses shown that changing the part to [part] would send to the
  /// Corbeille: those the street's part holds and [part] does not, in
  /// street order. The screen asks first when one of them has marks
  /// (`House.hasMarks`, PLAN §5.15).
  List<House> housesLeftOutBy(StreetPart part) => List.unmodifiable(
    houses.where(
      (house) => this.part.holds(house.number) && !part.holds(house.number),
    ),
  );

  /// Gives the street the part [part], as [by] at [at] (« Partie de la
  /// rue » in edit mode, PLAN §5.15). Only the numbers whose place changes
  /// move, each with its marks:
  ///
  /// - **Left out**: each house shown that the old part held and [part]
  ///   does not goes to the Corbeille, as ✕ would send it
  ///   ([removeNumber]); see [housesLeftOutBy].
  /// - **Brought in**: each number of the Corbeille the old part did not
  ///   hold and [part] does comes back as it was there ([restoreNumber]);
  ///   each of [fromDirectory] (the street's numbers read from the BAN)
  ///   that the old part did not hold and [part] does, and the street has
  ///   neither shown nor in the Corbeille, is added, to do.
  ///
  /// A number « + numéros » added outside the old part is left alone, and
  /// so is a number of the old part removed with ✕: the user chose those
  /// one by one. Refused with [PartChangeFailure.samePart] when [part] is
  /// the street's already.
  Result<(Street, StreetPartChanged), PartChangeFailure> changePart(
    StreetPart part, {
    Iterable<House> fromDirectory = const [],
    required MemberId by,
    required DateTime at,
  }) {
    if (part == this.part) return const Err(PartChangeFailure.samePart);
    bool comesIn(HouseNumber number) =>
        !this.part.holds(number) && part.holds(number);
    final stamp = ChangeStamp(by: by, at: at);
    final leaving = housesLeftOutBy(part);
    final removed = [
      for (final house in leaving) RemovedHouse(house: house, removal: stamp),
    ];
    final restored = [
      for (final back in removedHouses)
        if (comesIn(back.number)) back,
    ];
    final known = {
      for (final house in houses) house.number,
      for (final back in removedHouses) back.number,
    };
    final added = <House>[];
    for (final house in fromDirectory) {
      // `add` on a set says whether the number was new, so a number the
      // directory gives twice is added once.
      if (comesIn(house.number) && known.add(house.number)) {
        added.add(House(number: house.number, position: house.position));
      }
    }
    final changed = Street._(
      id: id,
      name: name,
      commune: commune,
      banId: banId,
      shape: shape,
      part: part,
      houses: _sortedHouses([
        ...houses.where((house) => !leaving.contains(house)),
        for (final back in restored) back.house,
        ...added,
      ]),
      removedHouses: _sortedRemoved([
        ...removedHouses.where((back) => !restored.contains(back)),
        ...removed,
      ]),
      deletion: deletion,
    );
    return Ok((
      changed,
      StreetPartChanged(
        streetId: id,
        before: this.part,
        part: part,
        removed: removed,
        restored: restored,
        added: _sortedHouses(added),
      ),
    ));
  }

  /// Sends the street to the Corbeille, as [by] at [at]: it is hidden but
  /// keeps its houses and their marks (PLAN §5.11). Deleting a street
  /// already in the Corbeille records the latest deletion.
  (Street, StreetDeleted) delete({required MemberId by, required DateTime at}) {
    final deletion = ChangeStamp(by: by, at: at);
    return (
      _copy(
        name: name,
        houses: houses,
        removedHouses: removedHouses,
        deletion: deletion,
      ),
      StreetDeleted(streetId: id, deletion: deletion),
    );
  }

  /// This street with [other], the same street of another secteur moved
  /// here, joined into it, holding [part] (#178, PLAN §5.22): the two
  /// parts as one (`StreetPart.joinedWith`). It keeps its own id, name,
  /// commune, BAN id and shape, and comes out of the Corbeille.
  ///
  /// - The numbers of its own Corbeille that its part did not hold and
  ///   [part] does come back, as [changePart] would bring them.
  /// - Each house of [other] comes with its marks. A number both show
  ///   keeps one house: the one with marks, or, both marked, the one
  ///   changed last (its own when it cannot be told).
  /// - A number [other] shows that this street has in its Corbeille is
  ///   shown, as [other] has it. The numbers of [other]'s Corbeille come
  ///   too, but those this street has already.
  ///
  /// Written whole, it makes no [StreetChange]: the move writes the
  /// street's document at once (`CentreStreets.move`).
  Street absorb(Street other, {required StreetPart part}) {
    final shown = <HouseNumber, House>{
      for (final house in houses) house.number: house,
    };
    final removed = <HouseNumber, RemovedHouse>{};
    for (final back in removedHouses) {
      if (!this.part.holds(back.number) && part.holds(back.number)) {
        shown[back.number] = back.house;
      } else {
        removed[back.number] = back;
      }
    }
    for (final house in other.houses) {
      final mine = shown[house.number];
      if (mine == null) {
        removed.remove(house.number);
        shown[house.number] = house;
      } else if (_isMarkedLater(house, than: mine)) {
        shown[house.number] = house;
      }
    }
    for (final back in other.removedHouses) {
      if (!shown.containsKey(back.number)) {
        removed.putIfAbsent(back.number, () => back);
      }
    }
    return Street._(
      id: id,
      name: name,
      commune: commune,
      banId: banId,
      shape: shape,
      part: part,
      houses: _sortedHouses(shown.values),
      removedHouses: _sortedRemoved(removed.values),
      deletion: null,
    );
  }

  /// Whether [theirs] wins over [mine], both of one number: it has marks
  /// and [mine] none, or both have and [theirs] was changed after.
  static bool _isMarkedLater(House theirs, {required House than}) {
    if (!theirs.hasMarks) return false;
    if (!than.hasMarks) return true;
    final theirTime = theirs.lastChange?.at;
    final myTime = than.lastChange?.at;
    if (theirTime == null) return false;
    return myTime == null || theirTime.isAfter(myTime);
  }

  /// This street as the next campaign starts it (PLAN §5.10), or null
  /// when it is in the Corbeille: a deleted street is not carried over.
  ///
  /// The setup is kept, what an admin would otherwise lay out again: the
  /// id, name, commune, BAN id, shape, part, and each shown number with
  /// its position and building. Everything marked starts again (see
  /// [House.unmarked]). The numbers in the Corbeille stay behind with the
  /// old campaign.
  Street? forNextCampaign() => isDeleted
      ? null
      : _copy(
          name: name,
          // Already sorted: a house keeps its number.
          houses: List.unmodifiable([
            for (final house in houses) house.unmarked,
          ]),
          removedHouses: const [],
          deletion: null,
        );

  /// Whether the street has been in the Corbeille more than 30 days at
  /// [now] (see `isPastRetention`): it may then be removed for good, with
  /// its houses and their marks (`StreetRepository.purge`, PLAN §5.11).
  bool isPastRetention({required DateTime now}) => switch (deletion) {
    final deletion? => retention.isPastRetention(deletion, now: now),
    null => false,
  };

  /// Drops for good the numbers removed more than 30 days before [now],
  /// with their marks (PLAN §5.11); those removed since stay in the
  /// Corbeille. Null when there is none to drop.
  ///
  /// Whether the street itself is in the Corbeille does not matter: each
  /// number is kept 30 days from its own removal.
  (Street, NumbersPurged)? purgeNumbers({required DateTime now}) {
    final purged = [
      for (final removed in removedHouses)
        if (retention.isPastRetention(removed.removal, now: now)) removed,
    ];
    if (purged.isEmpty) return null;
    return (
      _copy(
        name: name,
        houses: houses,
        // Still sorted: the numbers kept keep their order.
        removedHouses: List.unmodifiable(
          removedHouses.where((removed) => !purged.contains(removed)),
        ),
        deletion: deletion,
      ),
      NumbersPurged(streetId: id, purged: purged),
    );
  }

  /// Brings the street back from the Corbeille, houses untouched.
  (Street, StreetRestored) restore() => (
    _copy(
      name: name,
      houses: houses,
      removedHouses: removedHouses,
      deletion: null,
    ),
    StreetRestored(streetId: id),
  );

  /// Undoes [change], made on this street a moment ago: puts back exactly
  /// what was there before it (PLAN §7: undo is a normal write of the
  /// previous value, not a rollback), and returns the change the undo
  /// makes, which can itself be undone.
  ///
  /// - A house change puts the whole house back as it was, status,
  ///   « repasser », building, last change and number included
  ///   ([HouseReverted]); a door change puts that door back
  ///   ([DwellingReverted]). Whatever changed on that house or door since
  ///   is overwritten, as a teammate's later write would be.
  /// - A removed number comes back from the Corbeille, a restored one goes
  ///   back there with its old removal, a renamed street gets its old name,
  ///   a deleted street comes back.
  ///
  /// The house or door put back is to be stored with [by] and [at], who
  /// undoes and when ([HouseReverted.stamp]); the street itself keeps its
  /// old last change.
  ///
  /// Refused with an [UndoFailure] when the change is not this street's,
  /// when what it touched is gone, when the old number is taken again, or
  /// for changes the screens never undo.
  Result<(Street, StreetChange), UndoFailure> undo(
    StreetChange change, {
    required MemberId by,
    required DateTime at,
  }) {
    if (change.streetId != id) return const Err(UndoFailure.otherStreet);
    final stamp = ChangeStamp(by: by, at: at);
    return switch (change) {
      // Before the general house case: a renamed house is now under its
      // new number. A `switch` takes the first case that matches.
      NumberRenamed(:final newNumber, :final before) => _revertHouse(
        newNumber,
        before,
        stamp,
      ),
      HouseChange(:final number, :final before) => _revertHouse(
        number,
        before,
        stamp,
      ),
      HouseReverted(:final house, :final replaced) => _revertHouse(
        house.number,
        replaced,
        stamp,
      ),
      DwellingChange(:final number, :final key, :final before) =>
        _revertDwelling(number, key, before, stamp),
      DwellingReverted(:final number, :final key, :final replaced) =>
        _revertDwelling(number, key, replaced, stamp),
      NumberRemoved(:final number) => restoreNumber(
        number,
      ).mapFailure((_) => UndoFailure.gone),
      NumberRestored(:final removed) => removeNumber(
        removed.number,
        by: removed.removal.by,
        at: removed.removal.at,
      ).mapFailure((_) => UndoFailure.gone),
      StreetRenamed(:final before) => Ok((
        _copy(
          name: before,
          houses: houses,
          removedHouses: removedHouses,
          deletion: deletion,
        ),
        StreetRenamed(streetId: id, before: name, name: before),
      )),
      StreetDeleted() => Ok(restore()),
      NumbersAdded() ||
      StreetRestored() ||
      NumbersPurged() ||
      StreetShapeFilled() ||
      StreetPartChanged() => const Err(UndoFailure.notUndoable),
    };
  }

  /// This street with [back] in place of the house now numbered [now], and
  /// the [HouseReverted] saying so. When [back] has another number (a
  /// renumbering undone), that number must be free again.
  Result<(Street, StreetChange), UndoFailure> _revertHouse(
    HouseNumber now,
    House back,
    ChangeStamp stamp,
  ) {
    final index = _indexOf(now);
    if (index < 0) return const Err(UndoFailure.gone);
    if (back.number != now &&
        (_indexOf(back.number) >= 0 || _removedAt(back.number) != null)) {
      return const Err(UndoFailure.numberTaken);
    }
    return Ok((
      _copy(
        name: name,
        houses: _sortedHouses(houses.toList()..[index] = back),
        removedHouses: removedHouses,
        deletion: deletion,
      ),
      HouseReverted(
        streetId: id,
        replaced: houses[index],
        house: back,
        stamp: stamp,
      ),
    ));
  }

  /// This street with [back] in place of the door at [key] of the building
  /// at [number], and the [DwellingReverted] saying so.
  Result<(Street, StreetChange), UndoFailure> _revertDwelling(
    HouseNumber number,
    DwellingKey key,
    Dwelling back,
    ChangeStamp stamp,
  ) => switch (_dwellingAt(number, key)) {
    Err() => const Err(UndoFailure.gone),
    Ok(value: (final index, final now)) => Ok((
      _withDwellingAt(index, key, back),
      DwellingReverted(
        streetId: id,
        number: number,
        staircase: key.staircase,
        level: key.level,
        replaced: now,
        dwelling: back,
        stamp: stamp,
      ),
    )),
  };

  /// Whether a house or door with [status] is one to come back to:
  /// « personne » or « repasser ».
  static bool _isToVisitAgain(VisitStatus status) =>
      status == VisitStatus.nobodyHome || status == VisitStatus.comeBack;

  /// The position of [number] in [houses], or -1 when the street has none.
  int _indexOf(HouseNumber number) =>
      houses.indexWhere((house) => house.number == number);

  /// The house at [number] in the Corbeille, or null when there is none.
  RemovedHouse? _removedAt(HouseNumber number) {
    for (final removed in removedHouses) {
      if (removed.number == number) return removed;
    }
    return null;
  }

  /// The position of the building at [number] and the building, or why
  /// there is none.
  Result<(int, Building), BuildingChangeFailure> _buildingAt(
    HouseNumber number,
  ) {
    final index = _indexOf(number);
    if (index < 0) return const Err(BuildingChangeFailure.unknownHouse);
    final building = houses[index].building;
    if (building == null) return const Err(BuildingChangeFailure.notABuilding);
    return Ok((index, building));
  }

  /// The position of the building at [number] and its door at [key], or why
  /// there is none.
  Result<(int, Dwelling), DwellingChangeFailure> _dwellingAt(
    HouseNumber number,
    DwellingKey key,
  ) {
    final index = _indexOf(number);
    if (index < 0) return const Err(DwellingChangeFailure.unknownHouse);
    final building = houses[index].building;
    if (building == null) return const Err(DwellingChangeFailure.notABuilding);
    final dwelling = building.dwellingAt(key);
    if (dwelling == null) {
      return const Err(DwellingChangeFailure.unknownDwelling);
    }
    return Ok((index, dwelling));
  }

  /// Runs [change] on the building at [number] and, when the building
  /// accepts it, stores the new layout stamped with [stamp].
  ///
  /// [change] is a function given by the caller (`addDoor` passes one that
  /// adds a door): the lookup and the storing are written once for the
  /// three per-floor adjustments.
  Result<(Street, BuildingLaidOut), BuildingChangeFailure> _changeLayout(
    HouseNumber number,
    Result<Building, BuildingChangeFailure> Function(Building) change,
    ChangeStamp stamp,
  ) {
    switch (_buildingAt(number)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: (final index, final building)):
        switch (change(building)) {
          case Err(:final failure):
            return Err(failure);
          case Ok(value: final changed):
            return Ok(_laidOut(index, changed, stamp));
        }
    }
  }

  /// This street with the house at [index] holding [building], stamped
  /// with [stamp], and the change saying so. The house keeps its own
  /// « repasser »; the `House` factory makes it to do.
  (Street, BuildingLaidOut) _laidOut(
    int index,
    Building building,
    ChangeStamp stamp,
  ) {
    final before = houses[index];
    final after = House(
      number: before.number,
      comeBack: before.comeBack,
      lastChange: stamp,
      building: building,
      position: before.position,
    );
    return (
      _withHouseAt(index, after),
      BuildingLaidOut(
        streetId: id,
        before: before,
        stamp: stamp,
        building: building,
      ),
    );
  }

  /// This street with [dwelling] in place of the door at [key] of the
  /// building at [index]. The house is otherwise untouched, its last change
  /// included.
  Street _withDwellingAt(int index, DwellingKey key, Dwelling dwelling) {
    final house = houses[index];
    return _withHouseAt(
      index,
      House(
        number: house.number,
        comeBack: house.comeBack,
        lastChange: house.lastChange,
        // `!`: only called once `_dwellingAt` found the door in a building.
        building: house.building!.withDwelling(
          key.staircase,
          key.level,
          dwelling,
        ),
        position: house.position,
      ),
    );
  }

  /// This street with [house] in place of the house at [index]. The number
  /// does not change, so the order still holds.
  Street _withHouseAt(int index, House house) {
    final changed = houses.toList()..[index] = house;
    return _copy(
      name: name,
      houses: List.unmodifiable(changed),
      removedHouses: removedHouses,
      deletion: deletion,
    );
  }

  /// This street, same id, commune, BAN id, shape and part, with the
  /// other fields given.
  /// They are all required so no call can forget one (null is a real value
  /// of [deletion]: not in the Corbeille). The lists must already be sorted
  /// and unmodifiable.
  Street _copy({
    required StreetName name,
    required List<House> houses,
    required List<RemovedHouse> removedHouses,
    required ChangeStamp? deletion,
  }) => Street._(
    id: id,
    name: name,
    commune: commune,
    banId: banId,
    shape: shape,
    part: part,
    houses: houses,
    removedHouses: removedHouses,
    deletion: deletion,
  );

  /// [houses] sorted by number, in a list nobody can modify.
  static List<House> _sortedHouses(Iterable<House> houses) => List.unmodifiable(
    houses.toList()..sort((a, b) => a.number.compareTo(b.number)),
  );

  /// [removed] sorted by number, in a list nobody can modify.
  static List<RemovedHouse> _sortedRemoved(Iterable<RemovedHouse> removed) =>
      List.unmodifiable(
        removed.toList()..sort((a, b) => a.number.compareTo(b.number)),
      );
}
