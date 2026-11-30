// A street of another secteur joined into the one a secteur holds already
// (#178, PLAN §5.22): moved there, its houses and their marks come along,
// the part held is the two parts as one.
import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/shared/change_stamp.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/removed_house.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street/street_shape.dart';
import 'package:tournee_calendriers/domain/street/visit_status.dart';

import '../../support/results.dart';
import '../../support/street_fixtures.dart';

final _road = valueOf(StreetShape.decode(['_p~iF~ps|U_ulLnnqC']));

final _odd1to5 = part(odd: range(1, 5), even: SidePart.none);
final _odd7to11 = part(odd: range(7, 11), even: SidePart.none);
final _odd1to11 = part(odd: range(1, 11), even: SidePart.none);

/// Rue Nationale as the secteur [id] holds it.
Street _street(
  String id,
  List<House> houses, {
  List<RemovedHouse> removed = const [],
  StreetPart held = StreetPart.whole,
  StreetShape shape = StreetShape.none,
  ChangeStamp? deletion,
  String name = 'Rue Nationale',
}) => valueOf(
  Street.create(
    id: StreetId(id),
    name: name,
    commune: villefranche,
    banId: BanStreetId('69264_1100'),
    shape: shape,
    part: held,
    houses: houses,
    removedHouses: removed,
    deletion: deletion,
  ),
);

House _house(String label) => House(number: n(label));

House _marked(String label, VisitStatus status, ChangeStamp stamp) =>
    House(number: n(label), status: status, lastChange: stamp);

List<String> _labels(Iterable<House> houses) => [
  for (final house in houses) house.number.label,
];

void main() {
  test('should keep its own id, name, commune, BAN id and shape', () {
    final held = _street('held', [_house('1')], held: _odd1to5, shape: _road);
    final moved = _street(
      'moved',
      [_house('7')],
      held: _odd7to11,
      name: 'Rue nationale',
    );

    final joined = held.absorb(moved, part: _odd1to11);

    expect(joined.id, StreetId('held'));
    expect(joined.name.text, 'Rue Nationale');
    expect(joined.commune, villefranche);
    expect(joined.banId, BanStreetId('69264_1100'));
    expect(joined.shape, _road);
  });

  test('should hold the part given', () {
    final held = _street('held', [_house('1')], held: _odd1to5);
    final moved = _street('moved', [_house('7')], held: _odd7to11);

    expect(held.absorb(moved, part: _odd1to11).part, _odd1to11);
  });

  test('should take the houses of both, in street order, with their '
      'marks', () {
    final held = _street('held', [
      _marked('3', VisitStatus.done, leaAtTwo),
    ], held: _odd1to5);
    final moved = _street('moved', [
      _house('7'),
      _marked('9', VisitStatus.nobodyHome, paulAtThree),
    ], held: _odd7to11);

    final joined = held.absorb(moved, part: _odd1to11);

    expect(_labels(joined.houses), ['3', '7', '9']);
    expect(joined.houseAt(n('3'))!.status, VisitStatus.done);
    expect(joined.houseAt(n('9'))!.status, VisitStatus.nobodyHome);
    expect(joined.houseAt(n('9'))!.lastChange, paulAtThree);
  });

  test('should keep its own house of a number both have when the other '
      'has no mark', () {
    final held = _street('held', [
      _marked('5', VisitStatus.done, leaAtTwo),
    ], held: _odd1to5);
    final moved = _street('moved', [_house('5')], held: _odd1to11);

    final joined = held.absorb(moved, part: _odd1to11);

    expect(joined.houseAt(n('5'))!.status, VisitStatus.done);
  });

  test('should take the other house of a number both have when only it '
      'has marks', () {
    final held = _street('held', [_house('5')], held: _odd1to5);
    final moved = _street('moved', [
      _marked('5', VisitStatus.refused, leaAtTwo),
    ], held: _odd1to11);

    final joined = held.absorb(moved, part: _odd1to11);

    expect(joined.houseAt(n('5'))!.status, VisitStatus.refused);
  });

  test('should take the house marked last of a number both have marked', () {
    final held = _street('held', [
      _marked('5', VisitStatus.nobodyHome, leaAtTwo),
    ], held: _odd1to5);
    final moved = _street('moved', [
      _marked('5', VisitStatus.done, paulAtThree),
    ], held: _odd1to11);

    expect(
      held.absorb(moved, part: _odd1to11).houseAt(n('5'))!.status,
      VisitStatus.done,
    );
    expect(
      moved.absorb(held, part: _odd1to11).houseAt(n('5'))!.status,
      VisitStatus.done,
    );
  });

  test('should keep its own house when both were marked at the same '
      'time', () {
    final held = _street('held', [
      _marked('5', VisitStatus.nobodyHome, leaAtTwo),
    ], held: _odd1to5);
    final moved = _street('moved', [
      _marked('5', VisitStatus.done, leaAtTwo),
    ], held: _odd1to11);

    expect(
      held.absorb(moved, part: _odd1to11).houseAt(n('5'))!.status,
      VisitStatus.nobodyHome,
    );
  });

  test('should keep its own house when the other has marks without a '
      'time and its own has some', () {
    final held = _street('held', [
      _marked('5', VisitStatus.nobodyHome, leaAtTwo),
    ], held: _odd1to5);
    final moved = _street('moved', [
      House(number: n('5'), status: VisitStatus.done),
    ], held: _odd1to11);

    expect(
      held.absorb(moved, part: _odd1to11).houseAt(n('5'))!.status,
      VisitStatus.nobodyHome,
    );
  });

  test('should take the other house marked with a time over its own marked '
      'without one', () {
    final held = _street('held', [
      House(number: n('5'), status: VisitStatus.nobodyHome),
    ], held: _odd1to5);
    final moved = _street('moved', [
      _marked('5', VisitStatus.done, leaAtTwo),
    ], held: _odd1to11);

    expect(
      held.absorb(moved, part: _odd1to11).houseAt(n('5'))!.status,
      VisitStatus.done,
    );
  });

  test('should show a number of its Corbeille the other shows, as the '
      'other has it', () {
    final held = _street(
      'held',
      [_house('1')],
      removed: [RemovedHouse(house: _house('3'), removal: leaAtTwo)],
      held: _odd1to5,
    );
    final moved = _street('moved', [
      _marked('3', VisitStatus.done, paulAtThree),
    ], held: _odd1to5);

    final joined = held.absorb(moved, part: _odd1to5);

    expect(_labels(joined.houses), ['1', '3']);
    expect(joined.houseAt(n('3'))!.status, VisitStatus.done);
    expect(joined.removedHouses, isEmpty);
  });

  test('should bring back from its Corbeille a number its part did not '
      'hold and the new one does', () {
    final held = _street(
      'held',
      [_house('1')],
      removed: [
        RemovedHouse(house: _house('9'), removal: leaAtTwo),
        RemovedHouse(house: _house('3'), removal: leaAtTwo),
      ],
      held: _odd1to5,
    );
    final moved = _street('moved', [_house('7')], held: _odd7to11);

    final joined = held.absorb(moved, part: _odd1to11);

    expect(_labels(joined.houses), ['1', '7', '9']);
    expect([for (final r in joined.removedHouses) r.number.label], ['3']);
  });

  test("should carry the other's Corbeille but the numbers it has", () {
    final held = _street('held', [_house('1')], held: _odd1to5);
    final moved = _street(
      'moved',
      [_house('7')],
      removed: [
        RemovedHouse(house: _house('9'), removal: paulAtThree),
        RemovedHouse(house: _house('1'), removal: paulAtThree),
      ],
      held: _odd7to11,
    );

    final joined = held.absorb(moved, part: _odd1to11);

    expect(_labels(joined.houses), ['1', '7']);
    expect(joined.removedHouses, [
      RemovedHouse(house: _house('9'), removal: paulAtThree),
    ]);
  });

  test("should keep its own Corbeille entry over the other's", () {
    final held = _street(
      'held',
      [_house('1')],
      removed: [RemovedHouse(house: _house('3'), removal: leaAtTwo)],
      held: _odd1to5,
    );
    final moved = _street(
      'moved',
      [_house('7')],
      removed: [RemovedHouse(house: _house('3'), removal: paulAtThree)],
      held: _odd1to5,
    );

    final joined = held.absorb(moved, part: _odd1to5);

    expect(joined.removedHouses, [
      RemovedHouse(house: _house('3'), removal: leaAtTwo),
    ]);
  });

  test('should come out of the Corbeille', () {
    final held = _street(
      'held',
      [_house('1')],
      held: _odd1to5,
      deletion: leaAtTwo,
    );
    final moved = _street('moved', [_house('7')], held: _odd7to11);

    expect(held.absorb(moved, part: _odd1to11).isDeleted, isFalse);
  });
}
