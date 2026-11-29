// The setup a campaign holds (PLAN §5.10, §5.22): what « Démarrer 2027 ? »
// says it carries over, and what the CS page counts per secteur.
import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/shared/change_stamp.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/removed_house.dart';
import 'package:tournee_calendriers/domain/street/setup_tally.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/visit_status.dart';

import '../../support/building_fixtures.dart';
import '../../support/results.dart';
import '../../support/street_fixtures.dart';

/// A street of [houses], in the Corbeille when [deleted], with [removed]
/// numbers in the Corbeille.
Street _street(
  String id,
  List<House> houses, {
  bool deleted = false,
  List<House> removed = const [],
}) => valueOf(
  Street.create(
    id: StreetId(id),
    name: 'Rue $id',
    commune: villefranche,
    houses: houses,
    removedHouses: [
      for (final house in removed)
        RemovedHouse(house: house, removal: leaAtTwo),
    ],
    deletion: deleted ? ChangeStamp(by: paul, at: threePm) : null,
  ),
);

final _lilas = _street(
  'lilas',
  [
    House(number: n('1'), status: VisitStatus.done),
    House(number: n('3')),
    House(number: n('8'), building: building(topFloor: 0, doors: 2)),
  ],
  removed: [House(number: n('5'))],
);
final _pasteur = _street('pasteur', [
  House(number: n('2'), building: building(topFloor: 1, doors: 2)),
  House(number: n('4'), building: building(topFloor: 0, doors: 3)),
]);
final _gambetta = _street('gambetta', [
  House(number: n('7')),
  House(number: n('9'), building: building(topFloor: 0, doors: 2)),
], deleted: true);

void main() {
  test('should count the streets, their numbers and the buildings among '
      'them', () {
    final tally = SetupTally.of([_lilas, _pasteur]);

    expect(tally.streets, 2);
    expect(tally.numbers, 5);
    expect(tally.buildings, 3);
  });

  test('should leave out a street in the Corbeille, with its numbers and '
      'buildings', () {
    expect(
      SetupTally.of([_lilas, _gambetta]),
      const SetupTally(streets: 1, numbers: 3, buildings: 1),
    );
  });

  test('should leave out a number in the Corbeille', () {
    expect(SetupTally.of([_lilas]).numbers, 3);
  });

  test('should count nothing without a street', () {
    expect(SetupTally.of(const []), SetupTally.none);
    expect(SetupTally.none.streets, 0);
    expect(SetupTally.none.numbers, 0);
    expect(SetupTally.none.buildings, 0);
  });

  test('should add two tallies count by count', () {
    final sum =
        const SetupTally(streets: 1, numbers: 3, buildings: 1) +
        const SetupTally(streets: 2, numbers: 20, buildings: 4);

    expect(sum, const SetupTally(streets: 3, numbers: 23, buildings: 5));
  });

  test('should equal another with the same counts only', () {
    const tally = SetupTally(streets: 2, numbers: 5, buildings: 3);

    expect(tally, const SetupTally(streets: 2, numbers: 5, buildings: 3));
    expect(
      tally.hashCode,
      const SetupTally(streets: 2, numbers: 5, buildings: 3).hashCode,
    );
    expect(
      tally,
      isNot(const SetupTally(streets: 1, numbers: 5, buildings: 3)),
    );
    expect(
      tally,
      isNot(const SetupTally(streets: 2, numbers: 4, buildings: 3)),
    );
    expect(
      tally,
      isNot(const SetupTally(streets: 2, numbers: 5, buildings: 2)),
    );
  });

  test('should tell its counts', () {
    expect(
      const SetupTally(streets: 2, numbers: 5, buildings: 3).toString(),
      'SetupTally(2 streets, 5 numbers, 3 buildings)',
    );
  });
}
