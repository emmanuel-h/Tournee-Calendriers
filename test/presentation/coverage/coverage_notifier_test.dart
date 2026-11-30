// The Couverture of a CS (PLAN §5.22): read from the server and the BAN, a
// gap set aside « Hors CS », a street put back with « Rétablir ».
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test/test.dart';
import 'package:tournee_calendriers/application/ports/address_directory.dart';
import 'package:tournee_calendriers/application/ports/campaign_store.dart';
import 'package:tournee_calendriers/application/ports/outside_streets.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_notifier.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_address_directory.dart';
import '../../support/fakes/fake_campaign_store.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_outside_streets.dart';
import '../../support/fakes/fake_ports.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/results.dart';

final _year = valueOf(CampaignYear.create(2026));
final _villefranche = villefrancheCommune.commune;
final _pasteur = BanStreetId('69264_0100');
final _nationale = BanStreetId('69264_0300');
final _tilleuls = BanStreetId('69264_0400');
final _now = DateTime.utc(2026, 12, 12, 9);
StreetName _name(String text) => valueOf(StreetName.create(text));

DirectoryStreet _ban(BanStreetId id, String name, int count) =>
    DirectoryStreet(id: id, name: _name(name), numberCount: count);

OutsideStreet _outside(BanStreetId id, String name, {String by = 'uid-lea'}) =>
    OutsideStreet(
      id: id,
      name: _name(name),
      commune: 'Villefranche-sur-Saône',
      setBy: MemberId(by),
      setAt: DateTime.utc(2026, 12, 3, 9),
      setByName: by == 'uid-lea' ? nameOf('Léa') : null,
    );

void main() {
  late FakeSectorDirectory directory;
  late FakeCampaignStore campaigns;
  late FakeAddressDirectory addresses;
  late FakeOutsideStreets outside;

  setUp(() {
    directory = FakeSectorDirectory()
      ..overviews = [
        SectorOverview(
          id: SectorId('t49'),
          number: valueOf(SectorNumber.create(49)),
          centre: csVillefranche,
          campaign: _year,
          activeMembers: 2,
          pendingRequests: 0,
          callerIsActive: false,
          communes: [_villefranche],
        ),
      ];
    campaigns = FakeCampaignStore()
      ..streets[(SectorId('t49'), _year)] = [
        valueOf(
          Street.create(
            id: StreetId('nationale'),
            name: 'Rue Nationale',
            commune: _villefranche,
            banId: _nationale,
            houses: [House(number: HouseNumber.plain(1))],
          ),
        ),
      ];
    addresses = FakeAddressDirectory(
      communes: {
        '69264': Ok(
          CommuneStreets(
            commune: _villefranche,
            streets: [
              _ban(_pasteur, 'Rue Pasteur', 22),
              _ban(_nationale, 'Rue Nationale', 40),
              _ban(_tilleuls, 'Impasse des Tilleuls', 6),
            ],
            skippedStreets: 0,
          ),
        ),
      },
    );
    outside = FakeOutsideStreets()
      ..stored[csVillefranche.key] = [
        _outside(_tilleuls, 'Impasse des Tilleuls'),
      ];
  });

  ProviderContainer open() {
    final container = ProviderContainer(
      overrides: [
        sectorDirectoryProvider.overrideWithValue(directory),
        memberAccountProvider.overrideWithValue(
          FakeMemberAccount(signedInMember: samId),
        ),
        campaignStoreProvider.overrideWithValue(campaigns),
        addressDirectoryProvider.overrideWithValue(addresses),
        outsideStreetsProvider.overrideWithValue(outside),
        clockProvider.overrideWithValue(FakeClock(_now)),
      ],
    );
    addTearDown(container.dispose);
    // Kept alive as the CS page keeps it while it shows.
    container.listen(coverageProvider(csVillefranche), (_, _) {});
    return container;
  }

  CoverageState stateOf(ProviderContainer container) =>
      container.read(coverageProvider(csVillefranche));

  CoverageShown shownOf(ProviderContainer container) =>
      stateOf(container) as CoverageShown;

  CoverageNotifier notifierOf(ProviderContainer container) =>
      container.read(coverageProvider(csVillefranche).notifier);

  Future<ProviderContainer> shown() async {
    final container = open();
    await pumpEventQueue();
    return container;
  }

  test('should be loading until the server and the BAN answer', () {
    expect(stateOf(open()), const CoverageLoading());
  });

  test('should show the Couverture, its totals and the streets set '
      'aside', () async {
    final page = shownOf(await shown());

    expect(page.admin, samId);
    expect(page.streets, 3);
    expect(page.inSector, 1);
    expect(page.communeNames, ['Villefranche-sur-Saône']);
    expect(page.namesCommunes, isFalse);
    expect(page.allCovered, isFalse);
    expect(page.busy, isEmpty);
    expect(page.coverage.gaps.map((gap) => gap.street), [_pasteur]);
    expect(page.outside, [
      OutsideRow(
        street: _tilleuls,
        name: 'Impasse des Tilleuls',
        commune: 'Villefranche-sur-Saône',
        byMe: false,
        byName: 'Léa',
        setAt: DateTime.utc(2026, 12, 3, 9).toLocal(),
      ),
    ]);
  });

  test('should say everything is covered with no gap and no overlap', () async {
    outside.stored[csVillefranche.key] = [
      _outside(_pasteur, 'Rue Pasteur'),
      _outside(_tilleuls, 'Impasse des Tilleuls'),
    ];

    expect(shownOf(await shown()).allCovered, isTrue);
  });

  test('should not say everything is covered with an overlap alone', () async {
    outside.stored[csVillefranche.key] = [
      _outside(_pasteur, 'Rue Pasteur'),
      _outside(_tilleuls, 'Impasse des Tilleuls'),
    ];
    campaigns.streets[(SectorId('t50'), _year)] =
        campaigns.streets[(SectorId('t49'), _year)]!;
    directory.overviews = [
      ...directory.overviews,
      SectorOverview(
        id: SectorId('t50'),
        number: valueOf(SectorNumber.create(50)),
        centre: csVillefranche,
        campaign: _year,
        activeMembers: 2,
        pendingRequests: 0,
        callerIsActive: false,
      ),
    ];
    addresses = FakeAddressDirectory(
      communes: addresses.communes,
      streets: {
        _nationale: Ok(
          StreetNumbers(
            id: _nationale,
            name: _name('Rue Nationale'),
            commune: _villefranche,
            numbers: [DirectoryNumber(number: HouseNumber.plain(1))],
            invalidNumbers: 0,
            duplicateNumbers: 0,
          ),
        ),
      },
    );

    final page = shownOf(await shown());

    expect(page.coverage.gaps, isEmpty);
    expect(page.allCovered, isFalse);
  });

  test('should name the communes of the gaps when there are several', () async {
    addresses = FakeAddressDirectory(
      communes: {
        ...addresses.communes,
        '69092': Ok(
          CommuneStreets(
            commune: gleizeCommune.commune,
            streets: [_ban(BanStreetId('69092_0100'), 'Allée Verte', 4)],
            skippedStreets: 0,
          ),
        ),
      },
    );
    directory.overviews = [
      SectorOverview(
        id: SectorId('t49'),
        number: valueOf(SectorNumber.create(49)),
        centre: csVillefranche,
        campaign: _year,
        activeMembers: 2,
        pendingRequests: 0,
        callerIsActive: false,
        communes: [_villefranche, gleizeCommune.commune],
      ),
    ];

    final page = shownOf(await shown());

    expect(page.namesCommunes, isTrue);
    expect(page.communeNames, ['Gleizé', 'Villefranche-sur-Saône']);
    expect(page.streets, 4);
  });

  test('should say « par vous » for a street the admin set aside', () async {
    outside.stored[csVillefranche.key] = [
      _outside(_tilleuls, 'Impasse des Tilleuls', by: 'uid-sam'),
    ];

    final row = shownOf(await shown()).outside.single;

    expect(row.byMe, isTrue);
    expect(row.byName, isNull);
  });

  for (final (failure, problem) in [
    (AddressDirectoryFailure.noNetwork, CoverageProblem.noNetwork),
    (AddressDirectoryFailure.serviceError, CoverageProblem.serviceUnavailable),
  ]) {
    test('should tell $problem when the BAN fails with $failure', () async {
      addresses = FakeAddressDirectory(communes: {'69264': Err(failure)});

      expect(stateOf(await shown()), CoverageFailed(problem));
    });
  }

  test('should tell a refusal of the server', () async {
    outside.readFailure = OutsideFailure.notAllowed;

    expect(
      stateOf(await shown()),
      const CoverageFailed(CoverageProblem.notAllowed),
    );
  });

  test('should read again on « Réessayer »', () async {
    campaigns.failures['streetsOf t49 2026'] = CampaignFailure.noNetwork;
    final container = await shown();
    expect(stateOf(container), const CoverageFailed(CoverageProblem.noNetwork));
    campaigns.failures.clear();

    final retried = notifierOf(container).retry();
    expect(stateOf(container), const CoverageLoading());
    await retried;

    expect(stateOf(container), isA<CoverageShown>());
  });

  group('setAside', () {
    test('should set the gap aside, the street busy meanwhile, then take it '
        'out of the gaps', () async {
      final container = await shown();
      outside.gate = Completer();

      final done = notifierOf(container).setAside(_pasteur);
      await pumpEventQueue();
      expect(shownOf(container).busy, {_pasteur});

      outside.gate.complete();
      expect(await done, isNull);

      final page = shownOf(container);
      expect(page.busy, isEmpty);
      expect(page.coverage.gaps, isEmpty);
      expect(page.outside.first.street, _pasteur);
      expect(page.outside.first.byMe, isTrue);
      expect(page.outside.first.setAt, _now.toLocal());
      expect(
        outside.calls.last,
        'setAside villefranche 69264_0100 Rue Pasteur '
        'Villefranche-sur-Saône by uid-sam',
      );
    });

    test('should do nothing for a street that is not a gap', () async {
      final container = await shown();
      final before = shownOf(container);

      expect(await notifierOf(container).setAside(_nationale), isNull);

      expect(shownOf(container), before);
      expect(outside.calls, ['of villefranche']);
    });

    test('should not ask twice while the street is busy', () async {
      final container = await shown();
      outside.gate = Completer();
      final first = notifierOf(container).setAside(_pasteur);
      await pumpEventQueue();

      expect(await notifierOf(container).setAside(_pasteur), isNull);
      outside.gate.complete();
      await first;

      expect(
        outside.calls.where((call) => call.startsWith('setAside')),
        hasLength(1),
      );
    });

    test('should do nothing while the Couverture is not shown', () async {
      final container = open();

      expect(await notifierOf(container).setAside(_pasteur), isNull);
      expect(
        outside.calls.where((call) => call.startsWith('setAside')),
        isEmpty,
      );
    });

    for (final (failure, said) in [
      (OutsideFailure.noNetwork, OutsideActionFailure.noNetwork),
      (OutsideFailure.notAllowed, OutsideActionFailure.notAllowed),
    ]) {
      test('should keep the gap and say $said when the server fails with '
          '$failure', () async {
        final container = await shown();
        outside.writeFailure = failure;

        expect(await notifierOf(container).setAside(_pasteur), said);

        final page = shownOf(container);
        expect(page.busy, isEmpty);
        expect(page.coverage.gaps.single.street, _pasteur);
      });
    }

    test('should end quietly when the Couverture is gone meanwhile', () async {
      final container = await shown();
      outside.gate = Completer();
      final done = notifierOf(container).setAside(_pasteur);
      await pumpEventQueue();

      container.dispose();
      outside.gate.complete();

      expect(await done, isNull);
    });

    test('should end quietly when the Couverture is read again '
        'meanwhile', () async {
      final container = await shown();
      outside.gate = Completer();
      final done = notifierOf(container).setAside(_pasteur);
      await pumpEventQueue();
      addresses.holdCommune('69264');
      unawaited(notifierOf(container).retry());

      outside.gate.complete();

      expect(await done, isNull);
      expect(stateOf(container), const CoverageLoading());
      addresses.releaseCommune('69264');
    });
  });

  group('restore', () {
    test('should put the street back among the gaps', () async {
      final container = await shown();

      expect(await notifierOf(container).restore(_tilleuls), isNull);

      final page = shownOf(container);
      expect(page.outside, isEmpty);
      expect(page.coverage.gaps.map((gap) => gap.street), [
        _tilleuls,
        _pasteur,
      ]);
      expect(outside.calls.last, 'restore villefranche 69264_0400');
    });

    test('should do nothing for a street not set aside', () async {
      final container = await shown();

      expect(await notifierOf(container).restore(_pasteur), isNull);
      expect(outside.calls, ['of villefranche']);
    });

    test('should keep the street aside and say why it failed', () async {
      final container = await shown();
      outside.writeFailure = OutsideFailure.noNetwork;

      expect(
        await notifierOf(container).restore(_tilleuls),
        OutsideActionFailure.noNetwork,
      );
      expect(shownOf(container).outside.single.street, _tilleuls);
    });
  });

  group('values', () {
    test('should compare the states by value', () {
      expect(const CoverageLoading(), const CoverageLoading());
      expect(
        const CoverageLoading().hashCode,
        const CoverageLoading().hashCode,
      );
      expect(
        const CoverageFailed(CoverageProblem.noNetwork),
        const CoverageFailed(CoverageProblem.noNetwork),
      );
      expect(
        const CoverageFailed(CoverageProblem.noNetwork).hashCode,
        const CoverageFailed(CoverageProblem.noNetwork).hashCode,
      );
      expect(
        const CoverageFailed(CoverageProblem.noNetwork),
        isNot(const CoverageFailed(CoverageProblem.notAllowed)),
      );
    });

    test('should compare a shown Couverture by coverage, admin and busy '
        'streets', () {
      CentreCoverage coverage(int count) => CentreCoverage(
        communes: [
          CommuneStreetList(
            commune: _villefranche,
            streets: [
              BanStreet(
                id: _pasteur,
                name: _name('Rue Pasteur'),
                numberCount: count,
              ),
            ],
          ),
        ],
        holdings: const {},
        numbers: const {},
        outside: const [],
      );
      final shown = CoverageShown(coverage: coverage(2), admin: samId);

      expect(shown, CoverageShown(coverage: coverage(2), admin: samId));
      expect(
        shown.hashCode,
        CoverageShown(coverage: coverage(2), admin: samId).hashCode,
      );
      expect(shown, isNot(CoverageShown(coverage: coverage(3), admin: samId)));
      expect(shown, isNot(CoverageShown(coverage: coverage(2), admin: leaId)));
      expect(shown, isNot(shown.copyWith(busy: {_pasteur})));
      expect(
        shown.copyWith(busy: {_pasteur}),
        isNot(shown.copyWith(busy: {_tilleuls})),
      );
      expect(
        shown.copyWith(busy: {_pasteur}).copyWith(coverage: coverage(3)),
        CoverageShown(coverage: coverage(3), admin: samId, busy: {_pasteur}),
      );
      expect(shown.toString(), contains('uid-sam'));
    });

    test('should compare a row of « Hors CS » by each field', () {
      OutsideRow row({
        BanStreetId? street,
        String name = 'Rue Pasteur',
        String commune = 'Villefranche-sur-Saône',
        bool byMe = false,
        String? byName = 'Léa',
        int day = 12,
      }) => OutsideRow(
        street: street ?? _pasteur,
        name: name,
        commune: commune,
        byMe: byMe,
        byName: byName,
        setAt: DateTime(2026, 12, day),
      );

      expect(row(), row());
      expect(row().hashCode, row().hashCode);
      expect(row(), isNot(row(street: _tilleuls)));
      expect(row(), isNot(row(name: 'Rue Gambetta')));
      expect(row(), isNot(row(commune: 'Gleizé')));
      expect(row(), isNot(row(byMe: true)));
      expect(row(), isNot(row(byName: null)));
      expect(row(), isNot(row(day: 13)));
      expect(row().toString(), contains('Léa'));
      expect(row(byMe: true).toString(), contains('me'));
      expect(row(byName: null).toString(), contains('-'));
    });
  });
}
