import 'package:test/test.dart';
import 'package:tournee_calendriers/application/ports/address_directory.dart';
import 'package:tournee_calendriers/application/ports/campaign_store.dart';
import 'package:tournee_calendriers/application/ports/outside_streets.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/application/use_cases/coverage.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/change_stamp.dart';
import 'package:tournee_calendriers/domain/shared/commune.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/domain/street_coverage/number_span.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_address_directory.dart';
import '../../support/fakes/fake_campaign_store.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_outside_streets.dart';
import '../../support/fakes/fake_ports.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/results.dart';
import '../../support/street_fixtures.dart' show part;

final _villefranche = villefrancheCommune.commune;
final _gleize = gleizeCommune.commune;
final _year = valueOf(CampaignYear.create(2026));
final _csGleize = valueOf(RescueCentre.create('CS Gleizé'));

StreetName _name(String text) => valueOf(StreetName.create(text));
SectorNumber _sector(int value) => valueOf(SectorNumber.create(value));

final _pasteur = BanStreetId('69264_0100');
final _gambetta = BanStreetId('69264_0200');
final _nationale = BanStreetId('69264_0300');
final _gleizeStreet = BanStreetId('69092_0100');

/// Secteur [number] of [centre] (the CS Villefranche) on 2026, covering
/// [communes].
SectorOverview _overview(
  String id,
  int number, {
  RescueCentre? centre,
  List<Commune> communes = const [],
}) => SectorOverview(
  id: SectorId(id),
  number: _sector(number),
  centre: centre ?? csVillefranche,
  campaign: _year,
  activeMembers: 2,
  pendingRequests: 0,
  callerIsActive: false,
  communes: communes,
);

/// A street of a secteur, from the BAN street [banId] (none: typed in by
/// hand), holding [held].
Street _street(
  String id,
  String name, {
  BanStreetId? banId,
  Commune? commune,
  StreetPart held = StreetPart.whole,
  bool deleted = false,
}) => valueOf(
  Street.create(
    id: StreetId(id),
    name: name,
    commune: commune ?? _villefranche,
    banId: banId,
    part: held,
    houses: [House(number: HouseNumber.plain(1))],
    deletion: deleted
        ? ChangeStamp(by: leaId, at: DateTime.utc(2026, 11, 2))
        : null,
  ),
);

DirectoryStreet _ban(BanStreetId id, String name, int count) =>
    DirectoryStreet(id: id, name: _name(name), numberCount: count);

Result<CommuneStreets, AddressDirectoryFailure> _communeOf(
  Commune commune,
  List<DirectoryStreet> streets,
) => Ok(CommuneStreets(commune: commune, streets: streets, skippedStreets: 0));

Result<StreetNumbers, AddressDirectoryFailure> _numbersOf(
  BanStreetId id,
  String name,
  List<int> numbers,
) => Ok(
  StreetNumbers(
    id: id,
    name: _name(name),
    commune: _villefranche,
    numbers: [
      for (final number in numbers)
        DirectoryNumber(number: HouseNumber.plain(number)),
    ],
    invalidNumbers: 0,
    duplicateNumbers: 0,
  ),
);

OutsideStreet _outside(BanStreetId id, String name) => OutsideStreet(
  id: id,
  name: _name(name),
  commune: 'Villefranche-sur-Saône',
  setBy: leaId,
  setAt: DateTime.utc(2026, 12, 12),
  setByName: nameOf('Léa'),
);

void main() {
  group('ReadCoverage', () {
    late FakeSectorDirectory directory;
    late FakeMemberAccount account;
    late FakeCampaignStore campaigns;
    late FakeAddressDirectory addresses;
    late FakeOutsideStreets outside;

    setUp(() {
      directory = FakeSectorDirectory()
        ..overviews = [
          _overview('t49', 49, communes: [_villefranche]),
          _overview('t50', 50),
          _overview('g3', 3, centre: _csGleize, communes: [_gleize]),
        ];
      account = FakeMemberAccount(signedInMember: samId);
      campaigns = FakeCampaignStore()
        ..streets[(SectorId('t49'), _year)] = [
          _street('nationale-49', 'Rue Nationale', banId: _nationale),
          _street(
            'gambetta',
            'Rue Gambetta',
            banId: _gambetta,
            held: part(odd: valueOf(SidePart.range(1, 29)), even: SidePart.all),
          ),
          // In the Corbeille: holds nothing.
          _street('pasteur', 'Rue Pasteur', banId: _pasteur, deleted: true),
          // Typed in by hand: not compared.
          _street('chemin', 'Chemin du Lavoir'),
        ]
        ..streets[(SectorId('t50'), _year)] = [
          _street('nationale-50', 'Rue Nationale', banId: _nationale),
        ];
      addresses = FakeAddressDirectory(
        communes: {
          '69264': _communeOf(_villefranche, [
            _ban(_pasteur, 'Rue Pasteur', 22),
            _ban(_gambetta, 'Rue Gambetta', 4),
            _ban(_nationale, 'Rue Nationale', 3),
          ]),
        },
        streets: {
          _gambetta: _numbersOf(_gambetta, 'Rue Gambetta', [29, 30, 31, 33]),
          _nationale: _numbersOf(_nationale, 'Rue Nationale', [1, 2, 3]),
        },
      );
      outside = FakeOutsideStreets();
    });

    Future<Result<CoverageRead, CoverageFailure>> read() => ReadCoverage(
      directory,
      account,
      campaigns,
      addresses,
      outside,
    )(csVillefranche);

    test('should compare the BAN streets of the CS\'s communes with what '
        'its secteurs hold', () async {
      final answer = valueOf(await read());

      expect(answer.admin, samId);
      expect(answer.coverage.communes, [
        CommuneCoverage(
          commune: _villefranche,
          streets: 3,
          inSector: 2,
          outside: 0,
        ),
      ]);
      expect(answer.coverage.gaps, [
        CoverageGap(
          street: _gambetta,
          name: _name('Rue Gambetta'),
          commune: _villefranche,
          numbers: SomeNumbersGap(
            NumberSpan.of([HouseNumber.plain(31), HouseNumber.plain(33)])!,
          ),
        ),
        CoverageGap(
          street: _pasteur,
          name: _name('Rue Pasteur'),
          commune: _villefranche,
          numbers: const WholeStreetGap(22),
        ),
      ]);
      expect(answer.coverage.overlaps, [
        CoverageOverlap(
          street: _nationale,
          name: _name('Rue Nationale'),
          commune: _villefranche,
          numbers: NumberSpan.of([
            for (final n in [1, 2, 3]) HouseNumber.plain(n),
          ])!,
          sectors: [_sector(49), _sector(50)],
        ),
      ]);
    });

    test('should give the secteurs of the CS by number, and every street '
        'they hold out of the Corbeille', () async {
      directory.overviews = [
        _overview('t50', 50),
        _overview('t49', 49, communes: [_villefranche]),
      ];

      final answer = valueOf(await read());

      expect(
        [for (final sector in answer.sectors) sector.id.value],
        ['t49', 't50'],
      );
      expect(answer.coverage.held, [
        HeldStreet(
          sector: _sector(49),
          street: StreetId('chemin'),
          name: _name('Chemin du Lavoir'),
          part: StreetPart.whole,
          numberCount: 1,
        ),
        HeldStreet(
          sector: _sector(49),
          street: StreetId('gambetta'),
          name: _name('Rue Gambetta'),
          banId: _gambetta,
          part: part(odd: valueOf(SidePart.range(1, 29)), even: SidePart.all),
          numberCount: 1,
        ),
        HeldStreet(
          sector: _sector(49),
          street: StreetId('nationale-49'),
          name: _name('Rue Nationale'),
          banId: _nationale,
          part: StreetPart.whole,
          numberCount: 1,
        ),
        HeldStreet(
          sector: _sector(50),
          street: StreetId('nationale-50'),
          name: _name('Rue Nationale'),
          banId: _nationale,
          part: StreetPart.whole,
          numberCount: 1,
        ),
      ]);
    });

    test('should ask the secteurs of the CS only, each in its year, as the '
        'admin on the phone', () async {
      await read();

      expect(directory.allAsked, [samId]);
      expect(directory.allCentresAsked, [
        {csVillefranche.key},
      ]);
      expect(
        campaigns.steps,
        unorderedEquals(['streetsOf t49 2026', 'streetsOf t50 2026']),
      );
      expect(outside.calls, ['of villefranche']);
    });

    test('should ask the numbers only of the streets held in part or by '
        'two secteurs', () async {
      await read();

      expect(addresses.communesAsked, ['69264']);
      expect(addresses.streetsAsked, unorderedEquals([_gambetta, _nationale]));
    });

    test('should add the communes of the secteurs\' streets to those '
        'picked, each once', () async {
      campaigns.streets[(SectorId('t50'), _year)] = [
        _street(
          'gleize',
          'Allée Verte',
          banId: _gleizeStreet,
          commune: _gleize,
        ),
        _street('nationale-50', 'Rue Nationale', banId: _nationale),
      ];

      await read();

      expect(addresses.communesAsked, unorderedEquals(['69264', '69092']));
    });

    test('should not ask the commune of a street in the Corbeille, nor of '
        'one typed in by hand', () async {
      directory.overviews = [_overview('t49', 49)];
      campaigns.streets[(SectorId('t49'), _year)] = [
        _street(
          'gleize',
          'Allée Verte',
          banId: _gleizeStreet,
          commune: _gleize,
          deleted: true,
        ),
        _street('chemin', 'Chemin du Lavoir', commune: _gleize),
      ];

      await read();

      expect(addresses.communesAsked, isEmpty);
    });

    test('should leave the streets set aside out of the gaps', () async {
      outside.stored[csVillefranche.key] = [_outside(_pasteur, 'Rue Pasteur')];

      final coverage = valueOf(await read()).coverage;

      expect(coverage.gaps.map((gap) => gap.street), [_gambetta]);
      expect(coverage.outside, [_outside(_pasteur, 'Rue Pasteur')]);
      expect(coverage.communes.single.outside, 1);
    });

    test('should leave out a commune the BAN does not know', () async {
      addresses = FakeAddressDirectory();

      final coverage = valueOf(await read()).coverage;

      expect(coverage.communes, isEmpty);
      expect(coverage.gaps, isEmpty);
    });

    test('should take a street the BAN no longer knows as having no '
        'number', () async {
      addresses = FakeAddressDirectory(
        communes: {
          '69264': _communeOf(_villefranche, [
            _ban(_gambetta, 'Rue Gambetta', 4),
          ]),
        },
      );

      final coverage = valueOf(await read()).coverage;

      expect(coverage.gaps, isEmpty);
      expect(addresses.streetsAsked, [_gambetta]);
    });

    test('should fail without network when the phone cannot sign in', () async {
      account = FakeMemberAccount();

      expect(failureOf(await read()), CoverageFailure.noNetwork);
      expect(directory.allAsked, isEmpty);
    });

    test('should fail without network when the secteurs cannot be '
        'read', () async {
      directory.offline = true;

      expect(failureOf(await read()), CoverageFailure.noNetwork);
    });

    test('should be refused when the server refuses the secteurs', () async {
      directory.notAdmin = true;

      expect(failureOf(await read()), CoverageFailure.notAllowed);
    });

    test('should fail without network when a secteur\'s streets cannot be '
        'read', () async {
      campaigns.failures['streetsOf t50 2026'] = CampaignFailure.noNetwork;

      expect(failureOf(await read()), CoverageFailure.noNetwork);
    });

    test('should be refused when a secteur\'s streets are refused', () async {
      campaigns.failures['streetsOf t50 2026'] = CampaignFailure.notAdmin;

      expect(failureOf(await read()), CoverageFailure.notAllowed);
    });

    test('should fail without network when the streets set aside cannot be '
        'read', () async {
      outside.readFailure = OutsideFailure.noNetwork;

      expect(failureOf(await read()), CoverageFailure.noNetwork);
      expect(addresses.communesAsked, isEmpty);
    });

    test('should be refused when the streets set aside are refused', () async {
      outside.readFailure = OutsideFailure.notAllowed;

      expect(failureOf(await read()), CoverageFailure.notAllowed);
    });

    test('should fail without network when the BAN cannot be reached for a '
        'commune', () async {
      addresses = FakeAddressDirectory(
        communes: {'69264': const Err(AddressDirectoryFailure.noNetwork)},
      );

      expect(failureOf(await read()), CoverageFailure.noNetwork);
      expect(addresses.streetsAsked, isEmpty);
    });

    test('should tell the BAN is unavailable when it fails for a '
        'commune', () async {
      addresses = FakeAddressDirectory(
        communes: {'69264': const Err(AddressDirectoryFailure.serviceError)},
      );

      expect(failureOf(await read()), CoverageFailure.serviceUnavailable);
    });

    test('should fail without network when the BAN cannot be reached for a '
        'street\'s numbers', () async {
      addresses = FakeAddressDirectory(
        communes: {
          '69264': _communeOf(_villefranche, [
            _ban(_nationale, 'Rue Nationale', 3),
          ]),
        },
        streets: {_nationale: const Err(AddressDirectoryFailure.noNetwork)},
      );

      expect(failureOf(await read()), CoverageFailure.noNetwork);
    });

    test('should tell the BAN is unavailable when it fails for a street\'s '
        'numbers', () async {
      addresses = FakeAddressDirectory(
        communes: {
          '69264': _communeOf(_villefranche, [
            _ban(_nationale, 'Rue Nationale', 3),
          ]),
        },
        streets: {_nationale: const Err(AddressDirectoryFailure.serviceError)},
      );

      expect(failureOf(await read()), CoverageFailure.serviceUnavailable);
    });
  });

  group('CoverageRead', () {
    test('should compare by coverage and admin', () {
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
      final read = CoverageRead(coverage: coverage(2), admin: samId);

      expect(read, CoverageRead(coverage: coverage(2), admin: samId));
      expect(
        read.hashCode,
        CoverageRead(coverage: coverage(2), admin: samId).hashCode,
      );
      expect(read, isNot(CoverageRead(coverage: coverage(3), admin: samId)));
      expect(read, isNot(CoverageRead(coverage: coverage(2), admin: leaId)));
      expect(read.toString(), endsWith(', uid-sam, )'));
    });

    test('should compare by secteurs too', () {
      final coverage = CentreCoverage(
        communes: const [],
        holdings: const {},
        numbers: const {},
        outside: const [],
      );
      final read = CoverageRead(
        coverage: coverage,
        admin: samId,
        sectors: [_overview('t49', 49), _overview('t50', 50)],
      );

      expect(
        read,
        CoverageRead(
          coverage: coverage,
          admin: samId,
          sectors: [_overview('t49', 49), _overview('t50', 50)],
        ),
      );
      expect(
        read,
        isNot(
          CoverageRead(
            coverage: coverage,
            admin: samId,
            sectors: [_overview('t49', 49)],
          ),
        ),
      );
      expect(read.toString(), endsWith(', uid-sam, 49 50)'));
    });
  });

  group('SetStreetOutside', () {
    final gap = CoverageGap(
      street: _pasteur,
      name: _name('Rue Pasteur'),
      commune: _villefranche,
      numbers: const WholeStreetGap(22),
    );
    final now = DateTime.utc(2026, 12, 12, 9);

    test('should set the street of the gap aside, as the admin on the '
        'phone, and give it as set aside now', () async {
      final outside = FakeOutsideStreets();

      final set = valueOf(
        await SetStreetOutside(
          FakeMemberAccount(signedInMember: samId),
          outside,
          FakeClock(now),
        )(csVillefranche, gap),
      );

      expect(outside.calls, [
        'setAside villefranche 69264_0100 Rue Pasteur Villefranche-sur-Saône '
            'by uid-sam',
      ]);
      expect(
        set,
        OutsideStreet(
          id: _pasteur,
          name: _name('Rue Pasteur'),
          commune: 'Villefranche-sur-Saône',
          setBy: samId,
          setAt: now,
        ),
      );
    });

    test('should fail without network when the phone cannot sign in', () async {
      final outside = FakeOutsideStreets();

      final failure = failureOf(
        await SetStreetOutside(FakeMemberAccount(), outside, FakeClock(now))(
          csVillefranche,
          gap,
        ),
      );

      expect(failure, OutsideFailure.noNetwork);
      expect(outside.calls, isEmpty);
    });

    test('should give the failure of the server', () async {
      final outside = FakeOutsideStreets()
        ..writeFailure = OutsideFailure.notAllowed;

      final failure = failureOf(
        await SetStreetOutside(
          FakeMemberAccount(signedInMember: samId),
          outside,
          FakeClock(now),
        )(csVillefranche, gap),
      );

      expect(failure, OutsideFailure.notAllowed);
    });
  });

  group('RestoreOutsideStreet', () {
    test('should put the street back for the centre', () async {
      final outside = FakeOutsideStreets();

      valueOf(await RestoreOutsideStreet(outside)(csVillefranche, _pasteur));

      expect(outside.calls, ['restore villefranche 69264_0100']);
    });

    test('should give the failure of the server', () async {
      final outside = FakeOutsideStreets()
        ..writeFailure = OutsideFailure.noNetwork;

      expect(
        failureOf(
          await RestoreOutsideStreet(outside)(csVillefranche, _pasteur),
        ),
        OutsideFailure.noNetwork,
      );
    });
  });
}
