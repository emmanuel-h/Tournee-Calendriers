// Whether the phone may change the open secteur's street setup (PLAN
// §5.22): always while the year runs, only with « Rues » once it is ended;
// and the street shapes the app fills on its own follow it.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/sector/my_sectors.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/sector_summary.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_shape.dart';
import 'package:tournee_calendriers/presentation/admin/admin_notifier.dart';
import 'package:tournee_calendriers/presentation/campaign/street_setup_open.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';
import 'package:tournee_calendriers/presentation/home/missing_shapes.dart';

import '../../domain/sector/my_sectors_fixtures.dart';
import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_admin_status.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_ports.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/fakes/fake_street_repository.dart';
import '../../support/fakes/fake_street_shapes.dart';
import '../../support/geo_fixtures.dart';
import '../../support/results.dart';
import '../../support/street_fixtures.dart';

final _road = StreetShape([
  [at(45.98800, 4.72500), at(45.98900, 4.72500)],
]);

/// Rue Pierre Morin, one house on the map, no line yet.
final _morin = valueOf(
  Street.create(
    id: StreetId('morin'),
    name: 'Rue Pierre Morin',
    commune: villefranche,
    houses: [House(number: n('1'), position: at(45.98850, 4.72500))],
  ),
);

void main() {
  late FakeSectorDirectory directory;
  late FakeAdminStatus admins;
  late FakeStreetRepository streets;
  late FakeStreetShapes shapes;

  setUp(() {
    directory = FakeSectorDirectory();
    admins = FakeAdminStatus();
    streets = FakeStreetRepository([_morin]);
    shapes = FakeStreetShapes(Ok(_road));
  });

  /// Léa's phone, the secteur 49 open, its year's end told by [directory].
  ProviderContainer leasPhone() {
    final container = ProviderContainer(
      overrides: [
        sectorDirectoryProvider.overrideWithValue(directory),
        adminStatusProvider.overrideWithValue(admins),
        mySectorsStoreProvider.overrideWithValue(
          FakeMySectorsStore(
            valueOf(MySectors.none.remember(sector49).open(sector49.id)),
          ),
        ),
        streetRepositoryProvider.overrideWithValue(streets),
        streetShapesProvider.overrideWithValue(shapes),
        clockProvider.overrideWithValue(FakeClock(twoPm)),
      ],
    );
    addTearDown(container.dispose);
    // Followed, as the app's own listeners do.
    container.listen(adminProvider, (_, _) {});
    container.listen(streetSetupOpenProvider, (_, _) {});
    return container;
  }

  Future<void> hearEnded(bool ended) async {
    directory.hearCampaignEnded(sector49.id, campaign2026, ended);
    await pumpEventQueue();
  }

  group('canChangeStreetSetupProvider', () {
    /// A phone with [open] as the secteur shown.
    ProviderContainer phoneWith(SectorSummary open) {
      final container = ProviderContainer(
        overrides: [
          sectorDirectoryProvider.overrideWithValue(directory),
          adminStatusProvider.overrideWithValue(admins),
          mySectorsStoreProvider.overrideWithValue(
            FakeMySectorsStore(
              valueOf(MySectors.none.remember(open).open(open.id)),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(adminProvider, (_, _) {});
      container.listen(canChangeStreetSetupProvider, (_, _) {});
      return container;
    }

    test('should offer the setup to a member while the year runs', () async {
      final container = phoneWith(sector49);
      await pumpEventQueue();
      await hearEnded(false);

      expect(container.read(canChangeStreetSetupProvider), isTrue);
    });

    test('should hide the setup from a member once the year is '
        'ended', () async {
      final container = phoneWith(sector49);
      await pumpEventQueue();
      await hearEnded(true);

      expect(container.read(canChangeStreetSetupProvider), isFalse);
    });

    test('should offer the setup to a member holding « Rues » once the year '
        'is ended', () async {
      admins = FakeAdminStatus(
        phoneGrants: grantsInVillefranche({Permission.streets}),
      );
      final container = phoneWith(sector49);
      await pumpEventQueue();
      await hearEnded(true);

      expect(container.read(canChangeStreetSetupProvider), isTrue);
    });

    test('should hide the setup from a visitor without « Rues », the year '
        'running', () async {
      admins = FakeAdminStatus(
        phoneGrants: grantsInVillefranche({Permission.teams}),
      );
      final container = phoneWith(sector12Visited);
      await pumpEventQueue();

      expect(container.read(canChangeStreetSetupProvider), isFalse);
    });
  });

  group('streetSetupOpenProvider', () {
    test('should be open while the end of the year is not known', () {
      expect(leasPhone().read(streetSetupOpenProvider), isTrue);
    });

    test('should be open while the year runs', () async {
      final container = leasPhone();
      await pumpEventQueue();
      await hearEnded(false);

      expect(container.read(streetSetupOpenProvider), isTrue);
    });

    test('should close to a member once the year is ended', () async {
      final container = leasPhone();
      await pumpEventQueue();
      await hearEnded(true);

      expect(container.read(streetSetupOpenProvider), isFalse);
    });

    test('should close to an admin of the CS without « Rues »', () async {
      admins = FakeAdminStatus(
        phoneGrants: grantsInVillefranche({
          Permission.campaign,
          Permission.sectors,
          Permission.teams,
        }),
      );
      final container = leasPhone();
      await pumpEventQueue();
      await hearEnded(true);

      expect(container.read(streetSetupOpenProvider), isFalse);
    });

    test('should stay open to an admin with « Rues » in the CS', () async {
      admins = FakeAdminStatus(
        phoneGrants: grantsInVillefranche({Permission.streets}),
      );
      final container = leasPhone();
      await pumpEventQueue();
      await hearEnded(true);

      expect(container.read(streetSetupOpenProvider), isTrue);
    });

    test('should open again once the year is reopened', () async {
      final container = leasPhone();
      await pumpEventQueue();
      await hearEnded(true);
      await hearEnded(false);

      expect(container.read(streetSetupOpenProvider), isTrue);
    });
  });

  group('missingShapesProvider', () {
    test('should fill a missing shape while the year runs', () async {
      final container = leasPhone();
      await pumpEventQueue();
      await hearEnded(false);

      await container.read(missingShapesProvider).fillAmong([_morin]);

      expect(shapes.askedNames, ['Rue Pierre Morin']);
      expect(streets[_morin.id]!.shape, _road);
    });

    test('should ask for no shape once a member\'s year is ended, and fill '
        'it once reopened', () async {
      final container = leasPhone();
      final missing = container.read(missingShapesProvider);
      await pumpEventQueue();
      await hearEnded(true);

      await missing.fillAmong([_morin]);
      expect(shapes.askedNames, isEmpty);

      await hearEnded(false);
      await container.read(missingShapesProvider).fillAmong([_morin]);
      expect(shapes.askedNames, ['Rue Pierre Morin']);
      expect(streets[_morin.id]!.shape, _road);
    });
  });
}
