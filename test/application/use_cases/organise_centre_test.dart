// Organising a centre de secours (PLAN §5.22, #178): a gap added to a
// secteur, a street moved, its part changed, removed from its secteur.
import 'dart:async';

import 'package:test/test.dart';
import 'package:tournee_calendriers/application/ports/address_directory.dart';
import 'package:tournee_calendriers/application/ports/centre_streets.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/application/ports/street_shapes.dart';
import 'package:tournee_calendriers/application/use_cases/organise_centre.dart';
import 'package:tournee_calendriers/domain/map/sector_area.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/change_stamp.dart';
import 'package:tournee_calendriers/domain/shared/geo_point.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/removed_house.dart';
import 'package:tournee_calendriers/domain/street/sector_part.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_change.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street/street_shape.dart';
import 'package:tournee_calendriers/domain/street/visit_status.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_address_directory.dart';
import '../../support/fakes/fake_centre_streets.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_ports.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/fakes/fake_street_shapes.dart';
import '../../support/geo_fixtures.dart';
import '../../support/results.dart';
import '../../support/street_fixtures.dart';

final _year = valueOf(CampaignYear.create(2026));
final _now = DateTime.utc(2026, 11, 30, 9);
final _csGleize = valueOf(RescueCentre.create('CS Gleizé'));

final _nationale = BanStreetId('69264_1100');
final _here = valueOf(GeoPoint.create(latitude: 45.99, longitude: 4.72));

SectorOverview _overview(String id, int number, {RescueCentre? centre}) =>
    SectorOverview(
      id: SectorId(id),
      number: valueOf(SectorNumber.create(number)),
      centre: centre ?? csVillefranche,
      campaign: _year,
      activeMembers: 2,
      pendingRequests: 0,
      callerIsActive: false,
    );

final _s49 = _overview('t49', 49);
final _s50 = _overview('t50', 50);

final _odd1to5 = part(odd: range(1, 5), even: SidePart.none);
final _odd7to9 = part(odd: range(7, 9), even: SidePart.none);
final _odd1to9 = part(odd: range(1, 9), even: SidePart.none);

/// Rue Nationale (BAN 1 to 9 odd, 2 even), as the BAN gives it.
Result<StreetNumbers, AddressDirectoryFailure> _ban() => Ok(
  StreetNumbers(
    id: _nationale,
    name: streetName('Rue Nationale'),
    commune: villefranche,
    numbers: [
      for (final label in ['1', '3', '5', '7', '9', '2'])
        DirectoryNumber(number: n(label), position: _here),
    ],
    invalidNumbers: 0,
    duplicateNumbers: 0,
  ),
);

/// Rue Nationale as a secteur holds it.
Street _street(
  String id,
  List<String> labels, {
  StreetPart held = StreetPart.whole,
  BanStreetId? banId,
  bool noBanId = false,
  ChangeStamp? deletion,
  List<RemovedHouse> removed = const [],
}) => valueOf(
  Street.create(
    id: StreetId(id),
    name: 'Rue Nationale',
    commune: villefranche,
    banId: noBanId ? null : banId ?? _nationale,
    part: held,
    houses: [for (final label in labels) House(number: n(label))],
    removedHouses: removed,
    deletion: deletion,
  ),
);

List<String> _labels(Street street) => [
  for (final house in street.houses) house.number.label,
];

void main() {
  late FakeAddressDirectory addresses;
  late FakeCentreStreets streets;
  late FakeMemberAccount account;

  setUp(() {
    addresses = FakeAddressDirectory(streets: {_nationale: _ban()});
    streets = FakeCentreStreets();
    account = FakeMemberAccount(signedInMember: samId);
  });

  group('AddStreetToSector', () {
    late FakeStreetShapes shapes;
    setUp(() => shapes = FakeStreetShapes());

    Future<Result<void, OrganiseFailure>> add({
      StreetPart part = StreetPart.whole,
      Duration shapeWait = AddStreetToSector.defaultShapeWait,
    }) => AddStreetToSector(
      addresses,
      streets,
      shapes,
      FakeIdGenerator('street'),
      account,
      FakeClock(_now),
      shapeWait: shapeWait,
    )(_nationale, to: _s49, part: part);

    test('should add the BAN street with the numbers of its part', () async {
      valueOf(await add(part: _odd7to9));

      expect(streets.calls, ['add t49 street-1']);
      final added = streets.streetOf('t49', 'street-1')!;
      expect(added.name.text, 'Rue Nationale');
      expect(added.commune, villefranche);
      expect(added.banId, _nationale);
      expect(added.part, _odd7to9);
      expect(_labels(added), ['7', '9']);
      expect(added.houseAt(n('7'))!.position, _here);
    });

    test('should add every number of a whole street', () async {
      valueOf(await add());

      expect(_labels(streets.streetOf('t49', 'street-1')!), [
        '1',
        '2',
        '3',
        '5',
        '7',
        '9',
      ]);
    });

    group('its line (#196)', () {
      // Rue Nationale running east, the middle point a metre off the line:
      // simplified, it is dropped.
      final road = StreetShape([
        [at(45.99, 4.719), at(45.99001, 4.72), at(45.99, 4.721)],
      ]);
      final west = at(45.99, 4.7192);
      final east = at(45.99, 4.7208);

      setUp(() {
        shapes.answer = Ok(road);
        // The 1 at the west end, the 9 at the east end: an area around
        // the numbers of the part alone (7–9) would not hold the 1.
        addresses = FakeAddressDirectory(
          streets: {
            _nationale: Ok(
              StreetNumbers(
                id: _nationale,
                name: streetName('Rue Nationale'),
                commune: villefranche,
                numbers: [
                  DirectoryNumber(number: n('1'), position: west),
                  DirectoryNumber(number: n('7'), position: _here),
                  DirectoryNumber(number: n('9'), position: east),
                ],
                invalidNumbers: 0,
                duplicateNumbers: 0,
              ),
            ),
          },
        );
      });

      test('should add the street with its road, simplified, in the same '
          'write, looked for by its BAN id around all its numbers', () async {
        valueOf(await add(part: _odd7to9));

        expect(streets.calls, ['add t49 street-1']);
        final added = streets.streetOf('t49', 'street-1')!;
        expect(added.shape, road.simplified());
        expect(added.shape, isNot(road));
        expect(shapes.idsAsked, [_nationale]);
        expect(shapes.askedNames, ['Rue Nationale']);
        expect(shapes.asked.single.$2, shapeSearchArea([west, _here, east]));
      });

      test(
        'should add the street without a line when no road is found',
        () async {
          shapes.answer = const Ok(StreetShape.none);

          valueOf(await add());

          expect(streets.calls, ['add t49 street-1']);
          expect(streets.streetOf('t49', 'street-1')!.shape.isEmpty, isTrue);
        },
      );

      test('should add the street without a line when the map\'s service '
          'fails', () async {
        shapes.answer = const Err(StreetShapesFailure.noNetwork);

        valueOf(await add());

        expect(streets.calls, ['add t49 street-1']);
        expect(streets.streetOf('t49', 'street-1')!.shape.isEmpty, isTrue);
      });

      test('should not wait for a service slower than the bound', () async {
        // Never answers.
        shapes.whileAsked = () => Completer<void>().future;

        valueOf(await add(shapeWait: Duration.zero));

        expect(shapes.askedNames, ['Rue Nationale']);
        expect(streets.calls, ['add t49 street-1']);
        expect(streets.streetOf('t49', 'street-1')!.shape.isEmpty, isTrue);
      });

      test('should wait a few seconds at most by default', () {
        expect(AddStreetToSector.defaultShapeWait, const Duration(seconds: 5));
      });

      test('should add a street whose numbers have no position without '
          'asking for its road', () async {
        addresses = FakeAddressDirectory(
          streets: {
            _nationale: Ok(
              StreetNumbers(
                id: _nationale,
                name: streetName('Rue Nationale'),
                commune: villefranche,
                numbers: [DirectoryNumber(number: n('1'))],
                invalidNumbers: 0,
                duplicateNumbers: 0,
              ),
            ),
          },
        );

        valueOf(await add());

        expect(shapes.asked, isEmpty);
        expect(_labels(streets.streetOf('t49', 'street-1')!), ['1']);
      });

      test('should give the street held without a line its road, in the same '
          'save', () async {
        streets.hold('t49', _street('held', ['1'], held: _odd1to5));

        valueOf(await add(part: _odd7to9));

        expect(streets.calls, [
          'save t49 held StreetPartChanged StreetShapeFilled',
        ]);
        expect(streets.streetOf('t49', 'held')!.shape, road.simplified());
      });

      test('should give its road to a street held whole already', () async {
        streets.hold('t49', _street('held', ['1', '7', '9']));

        valueOf(await add(part: _odd7to9));

        expect(streets.calls, ['save t49 held StreetShapeFilled']);
      });

      test('should keep the line of the street held', () async {
        final own = StreetShape([
          [west, east],
        ]);
        streets.hold(
          't49',
          valueOf(_street('held', ['1'], held: _odd1to5).fillShape(own)).$1,
        );

        valueOf(await add(part: _odd7to9));

        expect(streets.calls, ['save t49 held StreetPartChanged']);
        expect(streets.streetOf('t49', 'held')!.shape, own);
      });

      test(
        'should not wait for the road of a street held with a line',
        () async {
          // Never answers, and the bound is far: waiting for it would time
          // the test out.
          shapes.whileAsked = () => Completer<void>().future;
          streets.hold(
            't49',
            valueOf(
              _street('held', ['1'], held: _odd1to5).fillShape(
                StreetShape([
                  [west, east],
                ]),
              ),
            ).$1,
          );

          valueOf(
            await add(part: _odd7to9, shapeWait: const Duration(hours: 1)),
          );

          expect(streets.calls, ['save t49 held StreetPartChanged']);
        },
      );

      test('should change nothing on a street held whole when no road is '
          'found', () async {
        shapes.answer = const Ok(StreetShape.none);
        streets.hold('t49', _street('held', ['1', '7', '9']));

        valueOf(await add(part: _odd7to9));

        expect(streets.calls, isEmpty);
      });
    });

    test('should widen the part of the street the secteur holds', () async {
      streets.hold('t49', _street('held', ['1', '3', '5'], held: _odd1to5));

      valueOf(await add(part: _odd7to9));

      expect(streets.calls, ['save t49 held StreetPartChanged']);
      final widened = streets.streetOf('t49', 'held')!;
      expect(widened.part, _odd1to9);
      expect(_labels(widened), ['1', '3', '5', '7', '9']);
      final change = streets.saved.single.single as StreetPartChanged;
      expect(change.before, _odd1to5);
      expect(
        [for (final house in change.added) house.number.label],
        ['7', '9'],
      );
    });

    test(
      'should bring the numbers in to do, with their BAN position',
      () async {
        streets.hold('t49', _street('held', ['1'], held: _odd1to5));

        valueOf(await add(part: _odd7to9));

        final widened = streets.streetOf('t49', 'held')!;
        expect(widened.houseAt(n('7'))!.status, VisitStatus.toDo);
        expect(widened.houseAt(n('7'))!.lastChange, isNull);
        expect(widened.houseAt(n('7'))!.position, _here);
      },
    );

    test('should bring the street held back from the Corbeille, then widen '
        'it', () async {
      streets.hold(
        't49',
        _street(
          'held',
          ['1', '3', '5'],
          held: _odd1to5,
          deletion: ChangeStamp(by: leaId, at: _now),
        ),
      );

      valueOf(await add(part: _odd7to9));

      expect(streets.calls, ['save t49 held StreetRestored StreetPartChanged']);
      expect(streets.streetOf('t49', 'held')!.isDeleted, isFalse);
    });

    test('should only bring back from the Corbeille a street holding the '
        'part already', () async {
      streets.hold(
        't49',
        _street('held', [
          '1',
          '3',
          '5',
          '7',
          '9',
          '2',
        ], deletion: ChangeStamp(by: leaId, at: _now)),
      );

      valueOf(await add(part: _odd7to9));

      expect(streets.calls, ['save t49 held StreetRestored']);
    });

    test(
      'should change nothing when the secteur holds the part already',
      () async {
        streets.hold('t49', _street('held', ['1', '3', '5', '7', '9', '2']));

        valueOf(await add(part: _odd7to9));

        expect(streets.calls, isEmpty);
      },
    );

    test('should refuse when the two parts do not make one', () async {
      streets.hold(
        't49',
        _street('held', [
          '1',
        ], held: part(odd: range(1, 1), even: SidePart.none)),
      );

      expect(failureOf(await add(part: _odd7to9)), OrganiseFailure.alreadyHeld);
      expect(streets.calls, isEmpty);
    });

    test('should count the numbers of the street held as the street\'s when '
        'joining', () async {
      // 11 is the street's, not the BAN's: between 1–9 and 13–13 it is
      // held by neither.
      streets.hold(
        't49',
        _street(
          'held',
          ['13'],
          held: part(odd: range(13, 13), even: SidePart.none),
          removed: [
            RemovedHouse(
              house: House(number: n('11')),
              removal: leaAtTwo,
            ),
          ],
        ),
      );

      expect(failureOf(await add(part: _odd1to9)), OrganiseFailure.alreadyHeld);
    });

    test('should fail without network when the phone cannot sign in', () async {
      account = FakeMemberAccount();

      expect(failureOf(await add()), OrganiseFailure.noNetwork);
      expect(addresses.streetsAsked, isEmpty);
    });

    for (final (failure, expected) in [
      (AddressDirectoryFailure.noNetwork, OrganiseFailure.noNetwork),
      (
        AddressDirectoryFailure.serviceError,
        OrganiseFailure.serviceUnavailable,
      ),
      (AddressDirectoryFailure.notFound, OrganiseFailure.serviceUnavailable),
    ]) {
      test('should fail with ${expected.name} when the BAN fails with '
          '${failure.name}', () async {
        addresses = FakeAddressDirectory(streets: {_nationale: Err(failure)});

        expect(failureOf(await add()), expected);
        expect(streets.calls, isEmpty);
      });
    }

    for (final failure in CentreStreetsFailure.values) {
      test(
        'should fail when the server fails to read with ${failure.name}',
        () async {
          streets.readFailure = failure;

          expect(
            failureOf(await add()),
            OrganiseFailure.values.byName(failure.name),
          );
          expect(streets.calls, isEmpty);
        },
      );

      test('should fail when the server fails to write with '
          '${failure.name}', () async {
        streets.writeFailure = failure;

        expect(
          failureOf(await add()),
          OrganiseFailure.values.byName(failure.name),
        );
      });
    }

    test('should fail to save a widening the server refuses', () async {
      streets
        ..hold('t49', _street('held', ['1'], held: _odd1to5))
        ..writeFailure = CentreStreetsFailure.notAllowed;

      expect(failureOf(await add(part: _odd7to9)), OrganiseFailure.notAllowed);
    });

    test('should refuse BAN numbers that break the street', () async {
      addresses = FakeAddressDirectory(
        streets: {
          _nationale: Ok(
            StreetNumbers(
              id: _nationale,
              name: streetName('Rue Nationale'),
              commune: villefranche,
              numbers: [
                DirectoryNumber(number: n('1')),
                DirectoryNumber(number: n('1')),
              ],
              invalidNumbers: 0,
              duplicateNumbers: 0,
            ),
          ),
        },
      );

      expect(failureOf(await add()), OrganiseFailure.serviceUnavailable);
    });
  });

  group('MoveStreet', () {
    Future<Result<void, OrganiseFailure>> move({
      String street = 'lilas',
      SectorOverview? to,
    }) => MoveStreet(addresses, streets)(
      StreetId(street),
      from: _s49,
      to: to ?? _s50,
    );

    test('should move the street with its marks, its id kept', () async {
      final marked = valueOf(
        _street('lilas', [
          '1',
          '3',
        ]).markHouse(n('3'), VisitStatus.done, by: leaId, at: _now),
      ).$1;
      streets.hold('t49', marked);

      valueOf(await move());

      expect(streets.calls, ['move t49/lilas → t50 lilas']);
      expect(streets.streetOf('t49', 'lilas'), isNull);
      expect(streets.streetOf('t50', 'lilas'), marked);
      expect(addresses.streetsAsked, isEmpty);
    });

    test('should move a street typed by hand as it is', () async {
      streets
        ..hold('t49', _street('lilas', ['1'], noBanId: true))
        ..hold('t50', _street('other', ['1'], noBanId: true));

      valueOf(await move());

      expect(streets.calls, ['move t49/lilas → t50 lilas']);
    });

    test('should join it into the street the other secteur holds', () async {
      streets
        ..hold('t49', _street('lilas', ['7', '9'], held: _odd7to9))
        ..hold('t50', _street('nationale-50', ['1', '3', '5'], held: _odd1to5));

      valueOf(await move());

      expect(streets.calls, ['move t49/lilas → t50 nationale-50']);
      final joined = streets.streetOf('t50', 'nationale-50')!;
      expect(joined.part, _odd1to9);
      expect(_labels(joined), ['1', '3', '5', '7', '9']);
      expect(addresses.streetsAsked, [_nationale]);
    });

    test('should refuse when the two parts do not make one', () async {
      streets
        ..hold(
          't49',
          _street('lilas', [
            '9',
          ], held: part(odd: range(9, 9), even: SidePart.none)),
        )
        ..hold(
          't50',
          _street('nationale-50', [
            '1',
          ], held: part(odd: range(1, 1), even: SidePart.none)),
        );

      expect(failureOf(await move()), OrganiseFailure.alreadyHeld);
      expect(streets.calls, isEmpty);
    });

    test('should join on the numbers of both streets when the BAN no longer '
        'knows it', () async {
      addresses = FakeAddressDirectory();
      streets
        ..hold('t49', _street('lilas', ['7', '9'], held: _odd7to9))
        ..hold('t50', _street('nationale-50', ['1', '3', '5'], held: _odd1to5));

      valueOf(await move());

      expect(streets.streetOf('t50', 'nationale-50')!.part, _odd1to9);
    });

    for (final (failure, expected) in [
      (AddressDirectoryFailure.noNetwork, OrganiseFailure.noNetwork),
      (
        AddressDirectoryFailure.serviceError,
        OrganiseFailure.serviceUnavailable,
      ),
    ]) {
      test('should fail with ${expected.name} when the BAN fails with '
          '${failure.name} for a join', () async {
        addresses = FakeAddressDirectory(streets: {_nationale: Err(failure)});
        streets
          ..hold('t49', _street('lilas', ['7'], held: _odd7to9))
          ..hold('t50', _street('nationale-50', ['1'], held: _odd1to5));

        expect(failureOf(await move()), expected);
        expect(streets.calls, isEmpty);
      });
    }

    test('should do nothing to the secteur it is in already', () async {
      streets.hold('t49', _street('lilas', ['1']));

      valueOf(await move(to: _s49));

      expect(streets.calls, isEmpty);
    });

    test('should say the street is gone when the secteur no longer has '
        'it', () async {
      expect(failureOf(await move()), OrganiseFailure.gone);
    });

    test('should say the street is gone when it is in the Corbeille', () async {
      streets.hold(
        't49',
        _street('lilas', ['1'], deletion: ChangeStamp(by: leaId, at: _now)),
      );

      expect(failureOf(await move()), OrganiseFailure.gone);
    });

    for (final failure in CentreStreetsFailure.values) {
      test(
        'should fail when the server fails to read with ${failure.name}',
        () async {
          streets.readFailure = failure;

          expect(
            failureOf(await move()),
            OrganiseFailure.values.byName(failure.name),
          );
        },
      );

      test('should fail when the server fails to move with '
          '${failure.name}', () async {
        streets
          ..hold('t49', _street('lilas', ['1']))
          ..writeFailure = failure;

        expect(
          failureOf(await move()),
          OrganiseFailure.values.byName(failure.name),
        );
      });
    }

    test(
      'should fail when the server fails to read the other secteur',
      () async {
        final reads = _FailingSecondRead(streets);
        streets.hold('t49', _street('lilas', ['1']));

        expect(
          failureOf(
            await MoveStreet(addresses, reads)(
              StreetId('lilas'),
              from: _s49,
              to: _s50,
            ),
          ),
          OrganiseFailure.noNetwork,
        );
      },
    );
  });

  group('RemoveStreetFromSector', () {
    Future<Result<void, OrganiseFailure>> remove() => RemoveStreetFromSector(
      streets,
      account,
      FakeClock(_now),
    )(StreetId('lilas'), from: _s49);

    test('should send the street to the Corbeille as the admin, now', () async {
      streets.hold('t49', _street('lilas', ['1']));

      valueOf(await remove());

      expect(streets.calls, ['save t49 lilas StreetDeleted']);
      expect(
        streets.streetOf('t49', 'lilas')!.deletion,
        ChangeStamp(by: samId, at: _now),
      );
    });

    test('should say the street is gone when it is not there', () async {
      expect(failureOf(await remove()), OrganiseFailure.gone);
    });

    test('should say the street is gone when it is in the Corbeille', () async {
      streets.hold(
        't49',
        _street('lilas', ['1'], deletion: ChangeStamp(by: leaId, at: _now)),
      );

      expect(failureOf(await remove()), OrganiseFailure.gone);
    });

    test('should fail without network when the phone cannot sign in', () async {
      account = FakeMemberAccount();

      expect(failureOf(await remove()), OrganiseFailure.noNetwork);
    });

    test('should fail when the server cannot be read', () async {
      streets.readFailure = CentreStreetsFailure.noNetwork;

      expect(failureOf(await remove()), OrganiseFailure.noNetwork);
    });

    test('should fail when the server refuses the write', () async {
      streets
        ..hold('t49', _street('lilas', ['1']))
        ..writeFailure = CentreStreetsFailure.notAllowed;

      expect(failureOf(await remove()), OrganiseFailure.notAllowed);
    });
  });

  group('ReadSectorStreetPartChoice', () {
    Future<Result<(Street, Object), OrganiseFailure>> read() async =>
        switch (await ReadSectorStreetPartChoice(streets, addresses)(
          StreetId('lilas'),
          of: _s49,
        )) {
          Ok(value: (final street, final choice)) => Ok((street, choice)),
          Err(:final failure) => Err(failure),
        };

    test('should choose among the BAN numbers and the street\'s', () async {
      final held = _street('lilas', ['1', '11'], held: _odd1to5);
      streets.hold('t49', held);

      final (street, choice) = valueOf(
        await ReadSectorStreetPartChoice(streets, addresses)(
          StreetId('lilas'),
          of: _s49,
        ),
      );

      expect(street, held);
      expect(choice.part, _odd1to5);
      expect(choice.numbers.length, 7);
    });

    test('should choose among its own numbers when the BAN no longer knows '
        'it', () async {
      addresses = FakeAddressDirectory();
      streets.hold('t49', _street('lilas', ['1', '3']));

      final (_, choice) = valueOf(
        await ReadSectorStreetPartChoice(streets, addresses)(
          StreetId('lilas'),
          of: _s49,
        ),
      );

      expect(choice.numbers.length, 2);
    });

    test('should not ask the BAN for a street typed by hand', () async {
      streets.hold('t49', _street('lilas', ['1'], noBanId: true));

      valueOf(await read());

      expect(addresses.streetsAsked, isEmpty);
    });

    test('should say the street is gone when it is not there or in the '
        'Corbeille', () async {
      expect(failureOf(await read()), OrganiseFailure.gone);

      streets.hold(
        't49',
        _street('lilas', ['1'], deletion: ChangeStamp(by: leaId, at: _now)),
      );
      expect(failureOf(await read()), OrganiseFailure.gone);
    });

    test('should fail when the server cannot be read', () async {
      streets.readFailure = CentreStreetsFailure.notAllowed;

      expect(failureOf(await read()), OrganiseFailure.notAllowed);
    });

    test('should fail when the BAN cannot be read', () async {
      addresses = FakeAddressDirectory(
        streets: {_nationale: const Err(AddressDirectoryFailure.noNetwork)},
      );
      streets.hold('t49', _street('lilas', ['1']));

      expect(failureOf(await read()), OrganiseFailure.noNetwork);
    });
  });

  group('ReadSectorOtherParts', () {
    SectorPart held(int sector) => SectorPart(
      sector: valueOf(SectorNumber.create(sector)),
      centre: csVillefranche,
      part: _odd1to5,
    );

    setUp(() {
      streets.parts[_nationale] = {
        SectorId('t50'): held(50),
        SectorId('t49'): held(49),
        SectorId('t12'): held(12),
      };
    });

    test('should give what the secteurs besides the one organised hold, by '
        'number (#195)', () async {
      final others = await ReadSectorOtherParts(streets)(
        _nationale,
        besides: _s49.id,
      );

      expect(others, [held(12), held(50)]);
      expect(streets.partsAsked, [(_nationale, _s49.id)]);
    });

    test('should give every secteur\'s part when none is left out: a gap, '
        'whose secteur is chosen afterwards', () async {
      final all = await ReadSectorOtherParts(streets)(_nationale);

      expect(all, [held(12), held(49), held(50)]);
      expect(streets.partsAsked, [(_nationale, null)]);
    });
  });

  group('ChangeSectorStreetPart', () {
    Future<Result<void, SectorPartRefusal>> change(
      StreetPart part, {
      bool confirmed = false,
    }) => ChangeSectorStreetPart(streets, addresses, account, FakeClock(_now))(
      StreetId('lilas'),
      part,
      of: _s49,
      marksConfirmed: confirmed,
    );

    Street marked() => valueOf(
      _street('lilas', [
        '1',
        '3',
        '5',
      ]).markHouse(n('5'), VisitStatus.done, by: leaId, at: _now),
    ).$1;

    test('should widen the part, the numbers brought in read from the '
        'BAN', () async {
      streets.hold('t49', _street('lilas', ['1', '3', '5'], held: _odd1to5));

      valueOf(await change(_odd1to9));

      expect(streets.calls, ['save t49 lilas StreetPartChanged']);
      expect(_labels(streets.streetOf('t49', 'lilas')!), [
        '1',
        '3',
        '5',
        '7',
        '9',
      ]);
      expect(addresses.streetsAsked, [_nationale]);
    });

    test('should shrink the part without the BAN, the numbers left out '
        'stamped by the admin', () async {
      streets.hold(
        't49',
        _street('lilas', ['1', '3', '5', '7'], held: _odd1to9),
      );

      valueOf(await change(_odd1to5));

      expect(addresses.streetsAsked, isEmpty);
      final removed = streets.streetOf('t49', 'lilas')!.removedHouses.single;
      expect(removed.number, n('7'));
      expect(removed.removal, ChangeStamp(by: samId, at: _now));
    });

    test('should ask first when numbers with marks leave', () async {
      streets.hold('t49', marked());

      expect(
        failureOf(await change(part(odd: range(1, 3), even: SidePart.all))),
        const SectorPartMarksLeaving(1),
      );
      expect(streets.calls, isEmpty);
    });

    test(
      'should change the part once the marks leaving are confirmed',
      () async {
        streets.hold('t49', marked());

        valueOf(
          await change(
            part(odd: range(1, 3), even: SidePart.all),
            confirmed: true,
          ),
        );

        expect(streets.calls, ['save t49 lilas StreetPartChanged']);
      },
    );

    test('should leave without a question numbers without marks', () async {
      streets.hold('t49', marked());

      valueOf(await change(part(odd: range(1, 5), even: SidePart.none)));

      expect(streets.calls, ['save t49 lilas StreetPartChanged']);
    });

    test('should change nothing for the same part', () async {
      streets.hold('t49', _street('lilas', ['1'], held: _odd1to5));

      valueOf(await change(_odd1to5));

      expect(streets.calls, isEmpty);
    });

    test('should say the street is gone', () async {
      expect(
        failureOf(await change(_odd1to5)),
        const SectorPartFailed(OrganiseFailure.gone),
      );
      streets.hold(
        't49',
        _street('lilas', ['1'], deletion: ChangeStamp(by: leaId, at: _now)),
      );
      expect(
        failureOf(await change(_odd1to5)),
        const SectorPartFailed(OrganiseFailure.gone),
      );
    });

    test('should fail without network when the phone cannot sign in', () async {
      account = FakeMemberAccount();

      expect(
        failureOf(await change(_odd1to5)),
        const SectorPartFailed(OrganiseFailure.noNetwork),
      );
    });

    test('should fail when the server cannot be read', () async {
      streets.readFailure = CentreStreetsFailure.noNetwork;

      expect(
        failureOf(await change(_odd1to5)),
        const SectorPartFailed(OrganiseFailure.noNetwork),
      );
    });

    test(
      'should fail when the BAN cannot give the numbers brought in',
      () async {
        addresses = FakeAddressDirectory(
          streets: {
            _nationale: const Err(AddressDirectoryFailure.serviceError),
          },
        );
        streets.hold('t49', _street('lilas', ['1'], held: _odd1to5));

        expect(
          failureOf(await change(_odd1to9)),
          const SectorPartFailed(OrganiseFailure.serviceUnavailable),
        );
      },
    );

    test('should widen a street typed by hand without the BAN', () async {
      streets.hold(
        't49',
        _street('lilas', ['1'], held: _odd1to5, noBanId: true),
      );

      valueOf(await change(_odd1to9));

      expect(addresses.streetsAsked, isEmpty);
    });

    test('should fail when the server refuses the write', () async {
      streets
        ..hold('t49', _street('lilas', ['1'], held: _odd1to5))
        ..writeFailure = CentreStreetsFailure.notAllowed;

      expect(
        failureOf(await change(part(odd: range(1, 3), even: SidePart.none))),
        const SectorPartFailed(OrganiseFailure.notAllowed),
      );
    });

    test('should tell its refusals by value', () {
      expect(const SectorPartMarksLeaving(2), const SectorPartMarksLeaving(2));
      expect(
        const SectorPartMarksLeaving(2).hashCode,
        const SectorPartMarksLeaving(2).hashCode,
      );
      expect(
        const SectorPartMarksLeaving(2),
        isNot(const SectorPartMarksLeaving(3)),
      );
      expect(
        const SectorPartFailed(OrganiseFailure.gone).hashCode,
        const SectorPartFailed(OrganiseFailure.gone).hashCode,
      );
      expect(
        const SectorPartFailed(OrganiseFailure.gone),
        isNot(const SectorPartFailed(OrganiseFailure.noNetwork)),
      );
      expect(
        const SectorPartMarksLeaving(2).toString(),
        'SectorPartMarksLeaving(2)',
      );
      expect(
        const SectorPartFailed(OrganiseFailure.gone).toString(),
        'SectorPartFailed(gone)',
      );
    });
  });

  group('ListMoveTargets', () {
    late FakeSectorDirectory directory;

    setUp(() {
      directory = FakeSectorDirectory()
        ..overviews = [
          _overview('t51', 51),
          _s49,
          _s50,
          _overview('g3', 3, centre: _csGleize),
        ];
    });

    Future<Result<MoveTargets, OrganiseFailure>> list([String open = 't49']) =>
        ListMoveTargets(directory, account)(SectorId(open), csVillefranche);

    test('should give the open secteur and the others of its CS by '
        'number', () async {
      final targets = valueOf(await list());

      expect(targets.from, _s49);
      expect(
        [for (final sector in targets.to) sector.id.value],
        ['t50', 't51'],
      );
      expect(directory.allAsked, [samId]);
    });

    test('should say the open secteur is gone when the CS no longer lists '
        'it', () async {
      expect(failureOf(await list('t99')), OrganiseFailure.gone);
    });

    test('should fail without network', () async {
      directory.offline = true;

      expect(failureOf(await list()), OrganiseFailure.noNetwork);
    });

    test('should fail when the server no longer takes the phone for an '
        'admin of the CS', () async {
      directory.notAdmin = true;

      expect(failureOf(await list()), OrganiseFailure.notAllowed);
    });
  });
}

/// [streets], failing its second read: the other secteur's.
final class _FailingSecondRead implements CentreStreets {
  _FailingSecondRead(this._streets);

  final FakeCentreStreets _streets;

  @override
  Future<Result<Street?, CentreStreetsFailure>> find(
    SectorOverview sector,
    StreetId street,
  ) => _streets.find(sector, street);

  @override
  Future<Result<Street?, CentreStreetsFailure>> findByBanId(
    SectorOverview sector,
    BanStreetId banId,
  ) async => const Err(CentreStreetsFailure.noNetwork);

  @override
  Future<Result<void, CentreStreetsFailure>> add(
    SectorOverview sector,
    Street street,
  ) => _streets.add(sector, street);

  @override
  Future<Result<void, CentreStreetsFailure>> save(
    SectorOverview sector,
    Street street,
    List<StreetChange> changes,
  ) => _streets.save(sector, street, changes);

  @override
  Future<Result<void, CentreStreetsFailure>> move(
    Street moved, {
    required SectorOverview from,
    required StreetId source,
    required SectorOverview to,
  }) => _streets.move(moved, from: from, source: source, to: to);

  @override
  Future<List<SectorPart>> partsOf(BanStreetId street, {SectorId? besides}) =>
      _streets.partsOf(street, besides: besides);
}
