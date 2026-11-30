// « Déplacer Rue des Lilas » from edit mode (#178, PLAN §5.22): the other
// secteurs of the open secteur's CS read, then the street moved to one.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test/test.dart';
import 'package:tournee_calendriers/application/ports/centre_streets.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/my_sectors.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';
import 'package:tournee_calendriers/presentation/edit_street/move_street_notifier.dart';

import '../../domain/sector/my_sectors_fixtures.dart';
import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_address_directory.dart';
import '../../support/fakes/fake_centre_streets.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/results.dart';
import '../../support/street_fixtures.dart';

final _year = valueOf(CampaignYear.create(2026));

SectorNumber _number(int value) => valueOf(SectorNumber.create(value));

SectorOverview _overview(String id, int number) => SectorOverview(
  id: SectorId(id),
  number: _number(number),
  centre: csVillefranche,
  campaign: _year,
  activeMembers: 2,
  pendingRequests: 0,
  callerIsActive: true,
);

final _lilas = valueOf(
  Street.create(
    id: StreetId('lilas'),
    name: 'Rue des Lilas',
    commune: villefranche,
    houses: [House(number: HouseNumber.plain(1))],
  ),
);

void main() {
  late FakeSectorDirectory directory;
  late FakeCentreStreets streets;
  late FakeMySectorsStore store;

  setUp(() {
    directory = FakeSectorDirectory()
      ..overviews = [
        _overview('t51', 51),
        _overview('t49', 49),
        _overview('t50', 50),
      ];
    streets = FakeCentreStreets()..hold('t49', _lilas);
    store = FakeMySectorsStore(
      valueOf(MySectors.none.remember(sector49).open(sector49.id)),
    );
  });

  ProviderContainer open() {
    final container = ProviderContainer(
      overrides: [
        sectorDirectoryProvider.overrideWithValue(directory),
        memberAccountProvider.overrideWithValue(
          FakeMemberAccount(signedInMember: samId),
        ),
        mySectorsStoreProvider.overrideWithValue(store),
        centreStreetsProvider.overrideWithValue(streets),
        addressDirectoryProvider.overrideWithValue(FakeAddressDirectory()),
      ],
    );
    addTearDown(container.dispose);
    // Kept alive as the sheet keeps it while it shows.
    container.listen(moveStreetSheetProvider, (_, _) {});
    return container;
  }

  MoveStreetState stateOf(ProviderContainer container) =>
      container.read(moveStreetSheetProvider);

  MoveStreetNotifier notifierOf(ProviderContainer container) =>
      container.read(moveStreetSheetProvider.notifier);

  test('should be loading until the server answers', () {
    expect(stateOf(open()), const MoveTargetsLoading());
  });

  test('should list the other secteurs of the CS by number', () async {
    final container = open();
    await pumpEventQueue();

    expect(stateOf(container), MoveTargetsShown([_number(50), _number(51)]));
  });

  test('should say why the secteurs could not be read', () async {
    directory.offline = true;
    final container = open();
    await pumpEventQueue();

    expect(
      stateOf(container),
      const MoveTargetsFailed(OrganiseProblem.noNetwork),
    );
  });

  test('should say the secteur is gone when none is open', () async {
    store = FakeMySectorsStore();
    final container = open();
    await pumpEventQueue();

    expect(stateOf(container), const MoveTargetsFailed(OrganiseProblem.gone));
  });

  test('should move the street, showing which secteur meanwhile', () async {
    final container = open();
    await pumpEventQueue();
    streets.gate = Completer<void>();

    final moving = notifierOf(container).move(StreetId('lilas'), _number(50));
    await pumpEventQueue();

    expect(
      stateOf(container),
      MoveTargetsShown([_number(50), _number(51)], moving: _number(50)),
    );
    expect(
      await notifierOf(container).move(StreetId('lilas'), _number(51)),
      const OrganiseSkipped(),
    );
    streets.gate.complete();
    expect(await moving, const OrganiseDone());
    expect(streets.calls, ['move t49/lilas → t50 lilas']);
    expect(stateOf(container), MoveTargetsShown([_number(50), _number(51)]));
  });

  test('should say why the street did not move', () async {
    final container = open();
    await pumpEventQueue();
    streets.writeFailure = CentreStreetsFailure.notAllowed;

    expect(
      await notifierOf(container).move(StreetId('lilas'), _number(50)),
      const OrganiseRefused(OrganiseProblem.notAllowed),
    );
  });

  test(
    'should do nothing to a secteur not listed, or before the list',
    () async {
      final container = open();

      expect(
        await notifierOf(container).move(StreetId('lilas'), _number(50)),
        const OrganiseSkipped(),
      );
      await pumpEventQueue();
      expect(
        await notifierOf(container).move(StreetId('lilas'), _number(49)),
        const OrganiseSkipped(),
      );
      expect(streets.calls, isEmpty);
    },
  );

  test('should compare its states by value', () {
    expect(const MoveTargetsLoading(), const MoveTargetsLoading());
    expect(
      const MoveTargetsLoading().hashCode,
      const MoveTargetsLoading().hashCode,
    );
    expect(
      const MoveTargetsFailed(OrganiseProblem.gone),
      isNot(const MoveTargetsFailed(OrganiseProblem.noNetwork)),
    );
    expect(
      const MoveTargetsFailed(OrganiseProblem.gone).hashCode,
      const MoveTargetsFailed(OrganiseProblem.gone).hashCode,
    );
    expect(
      const MoveTargetsFailed(OrganiseProblem.gone).toString(),
      'MoveTargetsFailed(gone)',
    );
    expect(
      MoveTargetsShown([_number(50)]),
      isNot(MoveTargetsShown([_number(51)])),
    );
    expect(
      MoveTargetsShown([_number(50)]),
      isNot(MoveTargetsShown([_number(50)], moving: _number(50))),
    );
    expect(
      MoveTargetsShown([_number(50)]),
      isNot(MoveTargetsShown([_number(50), _number(51)])),
    );
    expect(
      MoveTargetsShown([_number(50)]).hashCode,
      MoveTargetsShown([_number(50)]).hashCode,
    );
    expect(MoveTargetsShown([_number(50)]).toString(), contains('moving'));
  });
}
