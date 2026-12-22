// Organising a CS from its Couverture (PLAN §5.22, #178): a gap added to a
// secteur, a street moved, its part changed, removed from its secteur; the
// Couverture read again once done.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test/test.dart';
import 'package:tournee_calendriers/application/ports/address_directory.dart';
import 'package:tournee_calendriers/application/ports/centre_streets.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/application/use_cases/organise_centre.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street/visit_status.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_notifier.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';
import 'package:tournee_calendriers/presentation/street_part/street_part_state.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_address_directory.dart';
import '../../support/fakes/fake_campaign_store.dart';
import '../../support/fakes/fake_centre_streets.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_outside_streets.dart';
import '../../support/fakes/fake_ports.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/fakes/fake_street_shapes.dart';
import '../../support/results.dart';
import '../../support/street_fixtures.dart';

final _year = valueOf(CampaignYear.create(2026));
final _villefranche = villefrancheCommune.commune;
final _pasteur = BanStreetId('69264_0100');
final _gambetta = BanStreetId('69264_0200');
final _nationale = BanStreetId('69264_0300');
final _now = DateTime.utc(2026, 12, 12, 9);

SectorNumber _number(int value) => valueOf(SectorNumber.create(value));

SectorOverview _overview(String id, int number) => SectorOverview(
  id: SectorId(id),
  number: _number(number),
  centre: csVillefranche,
  campaign: _year,
  activeMembers: 2,
  pendingRequests: 0,
  callerIsActive: false,
  communes: [_villefranche],
);

Street _street(
  String id,
  String name,
  BanStreetId banId, {
  StreetPart held = StreetPart.whole,
  List<int> numbers = const [1],
}) => valueOf(
  Street.create(
    id: StreetId(id),
    name: name,
    commune: _villefranche,
    banId: banId,
    part: held,
    houses: [for (final n in numbers) House(number: HouseNumber.plain(n))],
  ),
);

Result<StreetNumbers, AddressDirectoryFailure> _numbersOf(
  BanStreetId id,
  String name,
  List<int> numbers,
) => Ok(
  StreetNumbers(
    id: id,
    name: streetName(name),
    commune: _villefranche,
    numbers: [
      for (final n in numbers) DirectoryNumber(number: HouseNumber.plain(n)),
    ],
    invalidNumbers: 0,
    duplicateNumbers: 0,
  ),
);

final _gambettaOdd = part(odd: range(1, 3), even: SidePart.none);

void main() {
  late FakeSectorDirectory directory;
  late FakeCampaignStore campaigns;
  late FakeAddressDirectory addresses;
  late FakeCentreStreets streets;

  final nationale49 = _street('nationale-49', 'Rue Nationale', _nationale);
  final nationale50 = _street('nationale-50', 'Rue Nationale', _nationale);
  final gambetta49 = _street(
    'gambetta-49',
    'Rue Gambetta',
    _gambetta,
    held: _gambettaOdd,
    numbers: [1, 3],
  );

  setUp(() {
    directory = FakeSectorDirectory()
      ..overviews = [_overview('t50', 50), _overview('t49', 49)];
    campaigns = FakeCampaignStore()
      ..streets[(SectorId('t49'), _year)] = [nationale49, gambetta49]
      ..streets[(SectorId('t50'), _year)] = [nationale50];
    addresses = FakeAddressDirectory(
      communes: {
        '69264': Ok(
          CommuneStreets(
            commune: _villefranche,
            streets: [
              DirectoryStreet(
                id: _pasteur,
                name: streetName('Rue Pasteur'),
                numberCount: 2,
              ),
              DirectoryStreet(
                id: _gambetta,
                name: streetName('Rue Gambetta'),
                numberCount: 4,
              ),
              DirectoryStreet(
                id: _nationale,
                name: streetName('Rue Nationale'),
                numberCount: 1,
              ),
            ],
            skippedStreets: 0,
          ),
        ),
      },
      streets: {
        _pasteur: _numbersOf(_pasteur, 'Rue Pasteur', [1, 2]),
        _gambetta: _numbersOf(_gambetta, 'Rue Gambetta', [1, 3, 5, 7]),
        _nationale: _numbersOf(_nationale, 'Rue Nationale', [1]),
      },
    );
    streets = FakeCentreStreets()
      ..hold('t49', nationale49)
      ..hold('t49', gambetta49)
      ..hold('t50', nationale50);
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
        outsideStreetsProvider.overrideWithValue(FakeOutsideStreets()),
        centreStreetsProvider.overrideWithValue(streets),
        streetShapesProvider.overrideWithValue(FakeStreetShapes()),
        idGeneratorProvider.overrideWithValue(FakeIdGenerator('street')),
        clockProvider.overrideWithValue(FakeClock(_now)),
      ],
    );
    addTearDown(container.dispose);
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

  /// How many times the Couverture asked for the secteurs' streets.
  int reads() =>
      campaigns.steps.where((step) => step == 'streetsOf t49 2026').length;

  test('should give the secteurs of the CS by number', () async {
    expect(shownOf(await shown()).sectors, [_number(49), _number(50)]);
  });

  group('addGap', () {
    test('should add the whole street no secteur holds, then read the '
        'Couverture again', () async {
      final container = await shown();

      final outcome = await notifierOf(container).addGap(_pasteur, _number(50));

      expect(outcome, const OrganiseDone());
      expect(streets.calls, ['add t50 street-1']);
      expect(streets.streetOf('t50', 'street-1')!.part, StreetPart.whole);
      expect(reads(), 2);
      expect(shownOf(container).busy, isEmpty);
    });

    test('should add the numbers no secteur holds of a street held in '
        'part', () async {
      final container = await shown();

      await notifierOf(container).addGap(_gambetta, _number(50));

      expect(
        streets.streetOf('t50', 'street-1')!.part,
        part(odd: range(5, 7), even: SidePart.none),
      );
    });

    test('should add the part chosen', () async {
      final container = await shown();
      final chosen = part(odd: SidePart.none, even: SidePart.all);

      await notifierOf(container).addGap(_pasteur, _number(49), part: chosen);

      expect(streets.streetOf('t49', 'street-1')!.part, chosen);
    });

    test(
      'should keep the gap busy while it is added, and add it once',
      () async {
        final container = await shown();
        streets.gate = Completer<void>();

        final adding = notifierOf(container).addGap(_pasteur, _number(50));
        await pumpEventQueue();

        expect(shownOf(container).busy, {_pasteur});
        expect(
          await notifierOf(container).addGap(_pasteur, _number(50)),
          const OrganiseSkipped(),
        );
        streets.gate.complete();
        expect(await adding, const OrganiseDone());
        expect(streets.calls, ['add t50 street-1']);
      },
    );

    test('should say why it failed, the gap free again, without reading the '
        'Couverture again', () async {
      final container = await shown();
      streets.writeFailure = CentreStreetsFailure.notAllowed;

      expect(
        await notifierOf(container).addGap(_pasteur, _number(50)),
        const OrganiseRefused(OrganiseProblem.notAllowed),
      );
      expect(shownOf(container).busy, isEmpty);
      expect(reads(), 1);
    });

    test('should say the secteur holds a part of the street that does not '
        'join', () async {
      final container = await shown();
      streets.hold(
        't50',
        _street(
          'other',
          'Rue Gambetta',
          _gambetta,
          held: part(odd: range(1, 1), even: SidePart.none),
          numbers: [1],
        ),
      );

      expect(
        await notifierOf(container).addGap(_gambetta, _number(50)),
        const OrganiseRefused(OrganiseProblem.alreadyHeld),
      );
      expect(reads(), 1);
    });

    test('should do nothing for a gap or a secteur not shown', () async {
      final container = await shown();

      expect(
        await notifierOf(container).addGap(_nationale, _number(50)),
        const OrganiseSkipped(),
      );
      expect(
        await notifierOf(container).addGap(_pasteur, _number(51)),
        const OrganiseSkipped(),
      );
      expect(streets.calls, isEmpty);
      expect(shownOf(container).busy, isEmpty);
    });

    test('should do nothing while the Couverture is not shown', () async {
      final container = open();

      expect(
        await notifierOf(container).addGap(_pasteur, _number(50)),
        const OrganiseSkipped(),
      );
    });
  });

  group('readGapPart', () {
    test('should open « Partie de la rue » on the BAN numbers, from the part '
        'no secteur holds', () async {
      final container = await shown();

      final request = valueOf(
        (await notifierOf(container).readGapPart(_gambetta))!,
      );

      expect(request.streetName, 'Rue Gambetta');
      expect(request.choice.part, part(odd: range(5, 7), even: SidePart.none));
    });

    test('should hatch every secteur holding some of the street, the one it '
        'goes to being chosen afterwards (#195)', () async {
      final container = await shown();

      final request = valueOf(
        (await notifierOf(container).readGapPart(_gambetta))!,
      );

      expect(request.banId, _gambetta);
      final others = request.othersOf as OthersOfCentreSector;
      expect(others.centre, csVillefranche);
      expect(others.sector, isNull);
    });

    for (final (failure, problem) in [
      (AddressDirectoryFailure.noNetwork, OrganiseProblem.noNetwork),
      (
        AddressDirectoryFailure.serviceError,
        OrganiseProblem.serviceUnavailable,
      ),
    ]) {
      test('should say ${problem.name} when the BAN fails with '
          '${failure.name}', () async {
        addresses = FakeAddressDirectory(
          communes: addresses.communes,
          streets: {...addresses.streets, _pasteur: Err(failure)},
        );
        final container = await shown();

        expect(
          failureOf((await notifierOf(container).readGapPart(_pasteur))!),
          problem,
        );
      });
    }

    test('should open nothing for a gap not shown', () async {
      final container = await shown();

      expect(await notifierOf(container).readGapPart(_nationale), isNull);
    });

    test('should open nothing while the Couverture is not shown', () async {
      expect(await notifierOf(open()).readGapPart(_pasteur), isNull);
    });
  });

  group('move', () {
    test('should move the street, then read the Couverture again', () async {
      final container = await shown();

      final outcome = await notifierOf(container)
          .move(StreetId('gambetta-49'), from: _number(49), to: _number(50));

      expect(outcome, const OrganiseDone());
      expect(streets.calls, ['move t49/gambetta-49 → t50 gambetta-49']);
      expect(reads(), 2);
    });

    test('should keep the street busy while it moves', () async {
      final container = await shown();
      streets.gate = Completer<void>();

      final moving = notifierOf(container)
          .move(StreetId('gambetta-49'), from: _number(49), to: _number(50));
      await pumpEventQueue();

      expect(shownOf(container).busyStreets, {StreetId('gambetta-49')});
      expect(
        await notifierOf(container)
            .remove(StreetId('gambetta-49'), from: _number(49)),
        const OrganiseSkipped(),
      );
      streets.gate.complete();
      await moving;
    });

    test(
      'should say the street is gone and read the Couverture again',
      () async {
        final container = await shown();

        expect(
          await notifierOf(container)
              .move(StreetId('pasteur'), from: _number(49), to: _number(50)),
          const OrganiseRefused(OrganiseProblem.gone),
        );
        await pumpEventQueue();
        expect(reads(), 2);
        expect(shownOf(container).busyStreets, isEmpty);
      },
    );

    test('should do nothing for a secteur not of the CS', () async {
      final container = await shown();

      expect(
        await notifierOf(container)
            .move(StreetId('gambetta-49'), from: _number(49), to: _number(51)),
        const OrganiseSkipped(),
      );
      expect(shownOf(container).busyStreets, isEmpty);
    });

    test('should do nothing while the Couverture is not shown', () async {
      expect(
        await notifierOf(open())
            .move(StreetId('gambetta-49'), from: _number(49), to: _number(50)),
        const OrganiseSkipped(),
      );
    });
  });

  group('remove', () {
    test('should send the street to its secteur\'s Corbeille', () async {
      final container = await shown();

      expect(
        await notifierOf(container)
            .remove(StreetId('gambetta-49'), from: _number(49)),
        const OrganiseDone(),
      );
      expect(streets.calls, ['save t49 gambetta-49 StreetDeleted']);
    });

    test('should do nothing for a secteur not of the CS', () async {
      final container = await shown();

      expect(
        await notifierOf(container)
            .remove(StreetId('gambetta-49'), from: _number(51)),
        const OrganiseSkipped(),
      );
    });
  });

  group('readPart', () {
    test(
      'should open « Partie de la rue » on the street and the BAN',
      () async {
        final container = await shown();

        final request = valueOf(
          (await notifierOf(container)
              .readPart(StreetId('gambetta-49'), of: _number(49)))!,
        );

        expect(request.streetName, 'Rue Gambetta');
        expect(request.choice.part, _gambettaOdd);
      },
    );

    test('should hatch the secteurs besides the one whose street it is, '
        'not the open one\'s (#195)', () async {
      final container = await shown();

      final request = valueOf(
        (await notifierOf(container)
            .readPart(StreetId('gambetta-49'), of: _number(49)))!,
      );

      expect(request.banId, _gambetta);
      final others = request.othersOf as OthersOfCentreSector;
      expect(others.centre, csVillefranche);
      expect(others.sector, SectorId('t49'));
    });

    test('should read no other secteur for a street typed by hand', () async {
      streets.hold(
        't49',
        valueOf(
          Street.create(
            id: StreetId('typed-49'),
            name: 'Impasse du Lavoir',
            commune: villefranche,
            houses: [House(number: HouseNumber.plain(1))],
          ),
        ),
      );
      final container = await shown();

      final request = valueOf(
        (await notifierOf(container)
            .readPart(StreetId('typed-49'), of: _number(49)))!,
      );

      expect(request.banId, isNull);
      expect(request.othersOf, isA<OthersOfCentreSector>());
    });

    test('should say why it could not be read', () async {
      final container = await shown();
      streets.readFailure = CentreStreetsFailure.noNetwork;

      expect(
        failureOf(
          (await notifierOf(container)
              .readPart(StreetId('gambetta-49'), of: _number(49)))!,
        ),
        OrganiseProblem.noNetwork,
      );
    });

    test('should open nothing for a secteur not of the CS', () async {
      final container = await shown();

      expect(
        await notifierOf(container)
            .readPart(StreetId('gambetta-49'), of: _number(51)),
        isNull,
      );
    });
  });

  group('changePart', () {
    final wider = part(odd: range(1, 7), even: SidePart.none);
    final narrower = part(odd: range(1, 1), even: SidePart.none);

    test('should give the street its new part, then read the Couverture '
        'again', () async {
      final container = await shown();

      expect(
        await notifierOf(container)
            .changePart(StreetId('gambetta-49'), wider, of: _number(49)),
        const OrganiseDone(),
      );
      expect(streets.streetOf('t49', 'gambetta-49')!.part, wider);
      expect(reads(), 2);
    });

    test('should ask first when numbers with marks leave, then change it '
        'confirmed', () async {
      final container = await shown();
      streets.hold(
        't49',
        valueOf(
          gambetta49.markHouse(
            HouseNumber.plain(3),
            VisitStatus.done,
            by: leaId,
            at: _now,
          ),
        ).$1,
      );

      expect(
        await notifierOf(container)
            .changePart(StreetId('gambetta-49'), narrower, of: _number(49)),
        const OrganiseNeedsConfirmation(1),
      );
      expect(shownOf(container).busyStreets, isEmpty);
      expect(
        await notifierOf(container).changePart(
          StreetId('gambetta-49'),
          narrower,
          of: _number(49),
          confirmed: true,
        ),
        const OrganiseDone(),
      );
    });

    test('should say why it failed', () async {
      final container = await shown();
      streets.writeFailure = CentreStreetsFailure.notAllowed;

      expect(
        await notifierOf(container)
            .changePart(StreetId('gambetta-49'), wider, of: _number(49)),
        const OrganiseRefused(OrganiseProblem.notAllowed),
      );
      expect(shownOf(container).busyStreets, isEmpty);
    });

    test('should do nothing while busy, for a secteur not of the CS, or '
        'without a Couverture', () async {
      final container = await shown();
      streets.gate = Completer<void>();
      final changing = notifierOf(container)
          .changePart(StreetId('gambetta-49'), wider, of: _number(49));
      await pumpEventQueue();

      expect(
        await notifierOf(container)
            .changePart(StreetId('gambetta-49'), wider, of: _number(49)),
        const OrganiseSkipped(),
      );
      expect(
        await notifierOf(container)
            .changePart(StreetId('gambetta-49'), wider, of: _number(51)),
        const OrganiseSkipped(),
      );
      expect(
        await notifierOf(open())
            .changePart(StreetId('gambetta-49'), wider, of: _number(49)),
        const OrganiseSkipped(),
      );
      streets.gate.complete();
      await changing;
    });
  });

  group('the view', () {
    test('should group the streets held by secteur, filtered by name', () async {
      final page = shownOf(await shown());

      expect(
        [
          for (final group in page.heldGroups())
            '${group.sector.value}: '
                '${group.streets.map((street) => street.street.value).join(' ')}',
        ],
        ['49: gambetta-49 nationale-49', '50: nationale-50'],
      );
      expect(
        [for (final group in page.heldGroups('gàmb')) group.sector.value],
        [49],
      );
      expect(page.heldGroups('  '), hasLength(2));
      expect(page.heldGroups('pasteur'), isEmpty);
    });

    test('should give the other secteurs of a street', () async {
      expect(shownOf(await shown()).sectorsBut(_number(49)), [_number(50)]);
    });

    test('should compare a shown Couverture by its secteurs and its busy '
        'streets too', () async {
      final page = shownOf(await shown());

      expect(page.copyWith(), page);
      expect(page.copyWith().hashCode, page.hashCode);
      expect(page.copyWith(busyStreets: {StreetId('a')}), isNot(page));
      expect(
        CoverageShown(
          coverage: page.coverage,
          admin: page.admin,
          sectors: [_number(49)],
        ),
        isNot(page),
      );
      expect(page.toString(), contains('SectorNumber'));
    });

    test('should compare its groups and outcomes by value', () {
      final street = HeldStreet(
        sector: _number(49),
        street: StreetId('a'),
        name: streetName('Rue des Lilas'),
        part: StreetPart.whole,
        numberCount: 3,
      );
      final group = HeldGroup(sector: _number(49), streets: [street]);

      expect(group, HeldGroup(sector: _number(49), streets: [street]));
      expect(
        group.hashCode,
        HeldGroup(sector: _number(49), streets: [street]).hashCode,
      );
      expect(group, isNot(HeldGroup(sector: _number(50), streets: [street])));
      expect(group, isNot(HeldGroup(sector: _number(49), streets: const [])));
      expect(group.toString(), contains('49'));
      expect(const OrganiseDone().hashCode, const OrganiseDone().hashCode);
      expect(
        const OrganiseSkipped().hashCode,
        const OrganiseSkipped().hashCode,
      );
      expect(const OrganiseDone().toString(), 'OrganiseDone');
      expect(const OrganiseSkipped().toString(), 'OrganiseSkipped');
      expect(
        const OrganiseRefused(OrganiseProblem.gone),
        isNot(const OrganiseRefused(OrganiseProblem.noNetwork)),
      );
      expect(
        const OrganiseRefused(OrganiseProblem.gone).hashCode,
        const OrganiseRefused(OrganiseProblem.gone).hashCode,
      );
      expect(
        const OrganiseRefused(OrganiseProblem.gone).toString(),
        'OrganiseRefused(gone)',
      );
      expect(
        const OrganiseNeedsConfirmation(2),
        isNot(const OrganiseNeedsConfirmation(3)),
      );
      expect(
        const OrganiseNeedsConfirmation(2).hashCode,
        const OrganiseNeedsConfirmation(2).hashCode,
      );
      expect(
        const OrganiseNeedsConfirmation(2).toString(),
        'OrganiseNeedsConfirmation(2)',
      );
    });

    test('should say each failure of a use case as the screens say it', () {
      expect(
        {
          for (final failure in OrganiseFailure.values)
            failure: problemOfOrganise(failure),
        },
        {
          OrganiseFailure.noNetwork: OrganiseProblem.noNetwork,
          OrganiseFailure.notAllowed: OrganiseProblem.notAllowed,
          OrganiseFailure.serviceUnavailable:
              OrganiseProblem.serviceUnavailable,
          OrganiseFailure.gone: OrganiseProblem.gone,
          OrganiseFailure.alreadyHeld: OrganiseProblem.alreadyHeld,
        },
      );
    });
  });
}
