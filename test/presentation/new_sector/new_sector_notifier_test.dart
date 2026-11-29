import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test/test.dart';
import 'package:tournee_calendriers/application/ports/commune_search.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/sector/sector_repository.dart';
import 'package:tournee_calendriers/domain/shared/commune.dart';
import 'package:tournee_calendriers/presentation/account/account_notifier.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';
import 'package:tournee_calendriers/presentation/import_streets/import_state.dart';
import 'package:tournee_calendriers/presentation/new_sector/new_sector_notifier.dart';
import 'package:tournee_calendriers/presentation/new_sector/new_sector_state.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_admin_status.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_phone_settings.dart';
import '../../support/fakes/fake_ports.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/fakes/fake_sector_repository.dart';
import '../../support/results.dart';
import '../../support/scripted_random.dart';

/// Lets every pending future and zero-length timer run.
Future<void> _settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

RescueCentre _centre(String name) => valueOf(RescueCentre.create(name));

/// Villefranche-sur-Saône as the commune search suggests it.
final villefrancheOption = CommuneOption.of(
  CommuneMatch(
    commune: villefrancheCommune.commune,
    postcodes: const ['69400'],
    centre: villefrancheCommune.centre,
  ),
);

/// Gleizé as the commune search suggests it.
final gleizeOption = CommuneOption.of(
  CommuneMatch(
    commune: gleizeCommune.commune,
    postcodes: const ['69400'],
    centre: gleizeCommune.centre,
  ),
);

void main() {
  final csAnse = _centre('CS Anse');
  final csVillefrancheSurSaone = _centre('CS Villefranche-sur-Saône');
  final number12 = valueOf(SectorNumber.create(12));
  final now = DateTime.utc(2026, 11, 2, 14);

  late FakeMemberAccount account;
  late FakeAdminStatus admins;
  late FakeSectorDirectory directory;
  late FakeSectorRepository sectors;
  late FakeMySectorsStore store;
  late ProviderContainer container;

  /// Opens « Nouveau secteur » on Manu's phone; [name] is the name kept.
  Future<void> open({MemberName? name}) async {
    container = ProviderContainer(
      overrides: [
        memberAccountProvider.overrideWithValue(account),
        adminStatusProvider.overrideWithValue(admins),
        sectorDirectoryProvider.overrideWithValue(directory),
        sectorRepositoryProvider.overrideWithValue(sectors),
        mySectorsStoreProvider.overrideWithValue(store),
        phoneSettingsProvider.overrideWithValue(
          FakePhoneSettings(memberName: name),
        ),
        clockProvider.overrideWithValue(FakeClock(now)),
        idGeneratorProvider.overrideWithValue(FakeIdGenerator('sector')),
        // The indexes of `2`…`7` in the alphabet: the code `234567`.
        randomProvider.overrideWithValue(
          ScriptedRandom([23, 24, 25, 26, 27, 28]),
        ),
        duplicateCheckDelayProvider.overrideWithValue(Duration.zero),
      ],
    );
    addTearDown(container.dispose);
    // `listen` keeps the auto-disposed provider alive, as the screen does.
    container.listen(newSectorProvider, (_, _) {});
    await _settle();
  }

  NewSectorState state() => container.read(newSectorProvider);
  NewSectorNotifier form() => container.read(newSectorProvider.notifier);

  /// Picks the CS Villefranche, Villefranche-sur-Saône and types 49.
  Future<void> fill() async {
    form().chooseCentre(csVillefranche);
    form().addCommune(villefrancheOption);
    form().typeNumber('49');
    await _settle();
  }

  setUp(() {
    account = FakeMemberAccount(signedInMember: manuId);
    // « Secteurs » in two CS: nothing is picked at once.
    admins = FakeAdminStatus(
      phoneGrants: AdminGrants(
        centres: {
          csVillefranche.key: Permission.values.toSet(),
          csAnse.key: {Permission.sectors},
        },
      ),
    );
    directory = FakeSectorDirectory()
      ..centres = [csAnse, csVillefranche, csVillefrancheSurSaone];
    sectors = FakeSectorRepository();
    store = FakeMySectorsStore();
  });

  group('when the screen opens', () {
    test('should pre-fill the year and list the known centres', () async {
      await open(name: nameOf('Manu'));

      expect(state().initialYear, '2026');
      expect(state().year, valueOf(CampaignYear.create(2026)));
      expect(state().yearInvalid, isFalse);
      expect(state().signedIn, isTrue);
      expect(state().hasName, isTrue);
      expect(state().centre, isNull);
      expect(state().centreIsNew, isFalse);
      expect(state().centreYear, const CentreYearOpen());
      expect(state().number, isNull);
      expect(
        state().known,
        CentresLoaded([csAnse, csVillefranche, csVillefrancheSurSaone]),
      );
      expect(state().duplicate, DuplicateCheck.unknown);
      expect(state().run, isA<CreateIdle>());
      expect(directory.centresAsked, 1);
    });

    test('should say the phone has no name when none is kept', () async {
      await open();

      expect(state().hasName, isFalse);
    });

    test('should offer nothing to pick when the server cannot be reached, '
        'and list the centres on « Réessayer »', () async {
      directory.offline = true;

      await open(name: nameOf('Manu'));

      expect(state().known, const CentresUnavailable());
      expect(state().choices, isEmpty);

      directory.offline = false;
      await form().retryCentres();

      expect(state().choices, [csAnse, csVillefranche]);
      expect(directory.centresAsked, 2);
    });

    test('should wait 300 ms after the typing by default', () {
      final defaults = ProviderContainer();
      addTearDown(defaults.dispose);

      expect(
        defaults.read(duplicateCheckDelayProvider),
        const Duration(milliseconds: 300),
      );
    });

    test(
      'should ask the server nothing while the phone has no account',
      () async {
        account = FakeMemberAccount()..gate = Completer<void>();

        await open(name: nameOf('Manu'));
        await fill();

        expect(state().signedIn, isFalse);
        expect(state().known, const CentresLoading());
        expect(directory.centresAsked, 0);
        expect(directory.takenAsked, isEmpty);
        expect(state().canCreate, isFalse);
      },
    );
  });

  group('first start offline, then the network back', () {
    test(
      'should create the secteur after « Réessayer », without restart',
      () async {
        // No account, and no network for the sign-in.
        account = FakeMemberAccount();
        await open(name: nameOf('Manu'));
        await fill();
        expect(state().signedIn, isFalse);
        expect(state().canCreate, isFalse);

        account.nextMember = manuId;
        await container.read(accountProvider.notifier).retry();
        await _settle();

        expect(state().signedIn, isTrue);
        expect(state().known, isA<CentresLoaded>());
        expect(directory.takenAsked, [(csVillefranche, number49)]);
        expect(state().duplicate, DuplicateCheck.free);

        await form().create();

        expect(state().run, isA<SectorCreated>());
        expect(sectors.added.single.createdBy, manuId);
      },
    );
  });

  group('the centre de secours (PLAN §5.23)', () {
    final csGleize = _centre('CS Gleizé');

    SectorOverview overview(RescueCentre centre, CampaignYear campaign) =>
        SectorOverview(
          id: SectorId('s-${centre.key.value}-${campaign.value}'),
          number: number12,
          centre: centre,
          campaign: campaign,
          activeMembers: 3,
          pendingRequests: 0,
          callerIsActive: false,
        );

    test('should list only the known centres where the admin holds '
        '« Secteurs », by the server\'s order', () async {
      await open(name: nameOf('Manu'));

      expect(state().choices, [csAnse, csVillefranche]);
      expect(state().centre, isNull);
    });

    test('should list none and offer no new centre to an admin without '
        '« Secteurs »', () async {
      admins = FakeAdminStatus(
        phoneGrants: AdminGrants(
          centres: {
            csVillefranche.key: {
              Permission.campaign,
              Permission.teams,
              Permission.streets,
            },
          },
          global: {GlobalPermission.admins},
        ),
      );

      await open(name: nameOf('Manu'));

      expect(state().choices, isEmpty);
      expect(state().mayAddCentre, isFalse);
    });

    test(
      'should offer a new centre to the holder of « centres » only',
      () async {
        admins = FakeAdminStatus(
          phoneGrants: AdminGrants(global: {GlobalPermission.centres}),
        );

        await open(name: nameOf('Manu'));

        expect(state().mayAddCentre, isTrue);
        expect(state().choices, isEmpty);
      },
    );

    test('should pick the only centre at once', () async {
      admins = FakeAdminStatus(phoneIsAdmin: true);

      await open(name: nameOf('Manu'));

      expect(state().choices, [csVillefranche]);
      expect(state().centre, csVillefranche);
      expect(state().centreIsNew, isFalse);
    });

    test('should pick the only centre once the grants are known', () async {
      admins = FakeAdminStatus();
      await open(name: nameOf('Manu'));
      expect(state().centre, isNull);

      admins.phoneGrants = AdminGrants(
        centres: {
          csVillefrancheSurSaone.key: {Permission.sectors},
        },
      );
      await _settle();

      expect(state().grants, admins.phoneGrants);
      expect(state().centre, csVillefrancheSurSaone);
    });

    test('should keep the centre picked when the grants change', () async {
      await open(name: nameOf('Manu'));
      form().chooseCentre(csAnse);

      admins.phoneIsAdmin = true;
      await _settle();

      expect(state().centre, csAnse);
    });

    test('should take the centre picked from the sheet', () async {
      await open(name: nameOf('Manu'));

      form().chooseCentre(csAnse);

      expect(state().centre, csAnse);
      expect(state().centreIsNew, isFalse);
    });

    group('the year', () {
      test('should be the one the secteurs of the CS picked work on', () async {
        directory.overviews = [
          overview(csVillefranche, valueOf(CampaignYear.create(2027))),
          overview(csAnse, campaign2026),
        ];
        await open(name: nameOf('Manu'));

        form().chooseCentre(csVillefranche);
        expect(state().centreYear, const CentreYearLoading());
        expect(state().campaign, isNull);
        await _settle();

        expect(
          state().centreYear,
          CentreYearOfCentre(valueOf(CampaignYear.create(2027))),
        );
        expect(state().campaign, valueOf(CampaignYear.create(2027)));
        expect(directory.allCentresAsked, [
          {csVillefranche.key},
        ]);
      });

      test('should be typed for a CS without secteur', () async {
        directory.overviews = [overview(csAnse, campaign2026)];
        await open(name: nameOf('Manu'));

        form().chooseCentre(csVillefranche);
        await _settle();
        form().typeYear('2028');

        expect(state().centreYear, const CentreYearOpen());
        expect(state().campaign, valueOf(CampaignYear.create(2028)));
      });

      test('should be typed when the secteurs disagree', () async {
        directory.overviews = [
          overview(csVillefranche, campaign2026),
          overview(csVillefranche, valueOf(CampaignYear.create(2027))),
        ];
        await open(name: nameOf('Manu'));

        form().chooseCentre(csVillefranche);
        await _settle();

        expect(state().centreYear, const CentreYearOpen());
        expect(state().campaign, campaign2026);
      });

      test('should be typed when the server cannot tell', () async {
        directory.notAdmin = true;
        await open(name: nameOf('Manu'));

        form().chooseCentre(csVillefranche);
        await _settle();

        expect(state().centreYear, const CentreYearOpen());
      });

      test(
        'should be the last centre\'s when an older one answers late',
        () async {
          directory.overviews = [overview(csVillefranche, campaign2026)];
          await open(name: nameOf('Manu'));

          form()
            ..chooseCentre(csVillefranche)
            ..chooseCentre(csAnse);
          await _settle();

          expect(state().centre, csAnse);
          expect(state().centreYear, const CentreYearOpen());
        },
      );

      test('should keep « Créer » off while it is on its way', () async {
        await open(name: nameOf('Manu'));
        form()
          ..addCommune(villefrancheOption)
          ..typeNumber('49');
        await _settle();

        form().chooseCentre(csVillefranche);

        expect(state().canCreate, isFalse);
        await _settle();
        expect(state().canCreate, isTrue);
      });
    });

    group('a new centre', () {
      setUp(() {
        admins = FakeAdminStatus(
          phoneGrants: AdminGrants(
            centres: {
              csVillefranche.key: {Permission.sectors},
            },
            global: {GlobalPermission.centres},
          ),
        );
      });

      test('should say nothing names a station yet', () async {
        await open(name: nameOf('Manu'));

        expect(state().checkNewCentre('  CS  '), const NewCentreBlank());
      });

      test('should accept a name of 80 characters, not 81', () async {
        await open(name: nameOf('Manu'));

        expect(
          state().checkNewCentre('A' * RescueCentre.maxLength),
          NewCentreFree(_centre('A' * RescueCentre.maxLength)),
        );
        expect(
          state().checkNewCentre('A' * (RescueCentre.maxLength + 1)),
          const NewCentreTooLong(),
        );
      });

      test('should say a known station is known, written another way or '
          'not the admin\'s', () async {
        await open(name: nameOf('Manu'));

        expect(
          state().checkNewCentre('CIS Villefranche'),
          NewCentreKnown(csVillefranche),
        );
        expect(state().checkNewCentre('anse'), NewCentreKnown(csAnse));
      });

      test('should take a station no known centre is, cleaned', () async {
        await open(name: nameOf('Manu'));

        expect(
          state().checkNewCentre('  CS   Gleizé '),
          NewCentreFree(csGleize),
        );
      });

      test('should pick the new centre, its year typed, and check the '
          'number in it', () async {
        directory.taken.add((csGleize.key, number49));
        await open(name: nameOf('Manu'));
        form()
          ..chooseCentre(csVillefranche)
          ..typeNumber('49');

        form().chooseNewCentre(csGleize);
        await _settle();

        expect(state().centre, csGleize);
        expect(state().centreIsNew, isTrue);
        expect(state().centreYear, const CentreYearOpen());
        expect(directory.takenAsked.last, (csGleize, number49));
        expect(state().duplicate, DuplicateCheck.taken);
      });

      test('should go back to a known centre picked after it', () async {
        await open(name: nameOf('Manu'));
        form()
          ..chooseNewCentre(csGleize)
          ..chooseCentre(csVillefranche);

        expect(state().centre, csVillefranche);
        expect(state().centreIsNew, isFalse);
      });

      test('should not pick a known station as a new centre', () async {
        await open(name: nameOf('Manu'));

        form().chooseNewCentre(_centre('CIS Anse'));

        // Still the only CS of the admin's, picked at once.
        expect(state().centre, csVillefranche);
        expect(state().centreIsNew, isFalse);
      });

      test('should not pick a new centre without « centres »', () async {
        admins = FakeAdminStatus(phoneIsAdmin: true);
        await open(name: nameOf('Manu'));

        form().chooseNewCentre(csGleize);

        expect(state().centre, csVillefranche);
        expect(state().centreIsNew, isFalse);
      });

      test('should create the secteur with its new centre in the year '
          'typed', () async {
        await open(name: nameOf('Manu'));
        form()
          ..chooseNewCentre(csGleize)
          ..addCommune(gleizeOption)
          ..typeNumber('49')
          ..typeYear('2027');
        await _settle();

        await form().create();

        expect(state().run, isA<SectorCreated>());
        final created = sectors.added.single;
        expect(created.centre, csGleize);
        expect(created.currentCampaign, valueOf(CampaignYear.create(2027)));
      });
    });
  });

  group('the communes', () {
    setUp(() => open(name: nameOf('Manu')));

    test('should start without commune, one to add', () {
      expect(state().communes, isEmpty);
      expect(state().canAddCommune, isTrue);
    });

    test('should add each commune picked after the others', () {
      form()
        ..addCommune(villefrancheOption)
        ..addCommune(gleizeOption);

      expect(state().communes, [villefrancheOption, gleizeOption]);
    });

    test('should not add a commune picked twice', () {
      form()
        ..addCommune(villefrancheOption)
        ..addCommune(villefrancheOption);

      expect(state().communes, [villefrancheOption]);
    });

    test('should remove the commune of the chip', () {
      form()
        ..addCommune(villefrancheOption)
        ..addCommune(gleizeOption)
        ..removeCommune(villefrancheOption.inseeCode);

      expect(state().communes, [gleizeOption]);
    });

    test('should add up to the most communes a secteur covers, no more', () {
      final options = [
        for (var i = 1; i <= Sector.maxCommunes + 1; i++)
          CommuneOption(
            commune: valueOf(
              Commune.create(
                inseeCode: '69${'$i'.padLeft(3, '0')}',
                name: 'Commune $i',
              ),
            ),
            postcodes: const [],
          ),
      ];
      for (final option in options.take(Sector.maxCommunes - 1)) {
        form().addCommune(option);
      }
      expect(state().canAddCommune, isTrue);

      form().addCommune(options[Sector.maxCommunes - 1]);
      expect(state().canAddCommune, isFalse);
      form().addCommune(options.last);

      expect(state().communes, hasLength(Sector.maxCommunes));
    });

    test('should add no commune once the secteur is created', () async {
      await fill();
      await form().create();

      expect(state().canAddCommune, isFalse);
      form().addCommune(gleizeOption);
      expect(state().communes, [villefrancheOption]);
    });
  });

  group('the number and the year', () {
    setUp(() => open(name: nameOf('Manu')));

    test('should take a number from 1 to 9999', () {
      form().typeNumber('1');
      expect(state().number, valueOf(SectorNumber.create(1)));
      expect(state().numberInvalid, isFalse);

      form().typeNumber('9999');
      expect(state().number, valueOf(SectorNumber.create(9999)));
      expect(state().numberInvalid, isFalse);
    });

    test('should say 0, 10000 and letters are no number', () {
      for (final text in ['0', '10000', '4a']) {
        form().typeNumber(text);

        expect(state().number, isNull, reason: text);
        expect(state().numberInvalid, isTrue, reason: text);
      }
    });

    test('should say nothing of a blank number', () {
      form().typeNumber('4a');

      form().typeNumber(' ');

      expect(state().number, isNull);
      expect(state().numberInvalid, isFalse);
    });

    test('should take a year from 2000 to 2099', () {
      form().typeYear('2099');
      expect(state().year, valueOf(CampaignYear.create(2099)));
      expect(state().yearInvalid, isFalse);

      form().typeYear('2000');
      expect(state().year, valueOf(CampaignYear.create(2000)));
    });

    test('should say 1999 and 2100 are no year', () {
      for (final text in ['1999', '2100']) {
        form().typeYear(text);

        expect(state().year, isNull, reason: text);
        expect(state().yearInvalid, isTrue, reason: text);
      }
    });

    test('should say nothing of a blank year, and not create', () async {
      await fill();

      form().typeYear('');

      expect(state().year, isNull);
      expect(state().yearInvalid, isFalse);
      expect(state().canCreate, isFalse);
    });
  });

  group('the duplicate check', () {
    test('should say a number free in the picked centre is free', () async {
      await open(name: nameOf('Manu'));

      await fill();

      expect(directory.takenAsked, [(csVillefranche, number49)]);
      expect(state().duplicate, DuplicateCheck.free);
      expect(state().canCreate, isTrue);
    });

    test('should say a number taken in the picked centre is taken', () async {
      directory.taken.add((csVillefranche.key, number49));
      await open(name: nameOf('Manu'));

      await fill();

      expect(state().duplicate, DuplicateCheck.taken);
      expect(state().canCreate, isFalse);
    });

    test(
      'should ask once the typing pauses, for the last number only',
      () async {
        await open(name: nameOf('Manu'));
        form().chooseCentre(csVillefranche);
        await _settle();

        form().typeNumber('4');
        form().typeNumber('49');
        await _settle();

        expect(directory.takenAsked, [(csVillefranche, number49)]);
      },
    );

    test('should ignore a late answer about an older number', () async {
      directory.taken.add((csVillefranche.key, number49));
      final first = Completer<void>();
      final second = Completer<void>();
      directory.takenGates.addAll([first, second]);
      await open(name: nameOf('Manu'));
      await fill();

      form().typeNumber('12');
      await _settle();
      second.complete();
      await _settle();
      first.complete();
      await _settle();

      expect(directory.takenAsked, [
        (csVillefranche, number49),
        (csVillefranche, number12),
      ]);
      expect(state().duplicate, DuplicateCheck.free);
    });

    test('should not know when the server cannot be reached', () async {
      await open(name: nameOf('Manu'));
      directory.offline = true;

      await fill();

      expect(state().duplicate, DuplicateCheck.unknown);
      expect(state().canCreate, isTrue);
    });

    test('should ask again when another centre is picked', () async {
      directory.taken.add((csVillefranche.key, number49));
      await open(name: nameOf('Manu'));
      await fill();
      expect(state().duplicate, DuplicateCheck.taken);

      form().chooseCentre(csAnse);
      expect(state().duplicate, DuplicateCheck.unknown);
      await _settle();

      expect(directory.takenAsked.last, (csAnse, number49));
      expect(state().duplicate, DuplicateCheck.free);
    });

    test('should not ask without a centre picked', () async {
      await open(name: nameOf('Manu'));

      form().typeNumber('49');
      await _settle();

      expect(directory.takenAsked, isEmpty);
    });
  });

  group('« Créer »', () {
    test('should create the secteur and show its code', () async {
      await open(name: nameOf('Manu'));
      await fill();

      await form().create();

      expect(
        state().run,
        const SectorCreated(
          number: 49,
          centre: 'CS Villefranche',
          code: '234-567',
          qrData: '234567',
        ),
      );
      expect(state().isCreated, isTrue);
      expect(state().canCreate, isFalse);
      final created = sectors.added.single;
      expect(created.centre, csVillefranche);
      expect(created.number, number49);
      expect(created.currentCampaign, campaign2026);
      expect(created.members.single.name, nameOf('Manu'));
      expect(created.communes, [villefrancheCommune]);
      expect(store.mySectors.currentId, created.id);
      expect(sectors.addedEnded, [false]);
    });

    test('should create it in the year of the CS', () async {
      directory.overviews = [
        SectorOverview(
          id: SectorId('s12'),
          number: number12,
          centre: csVillefranche,
          campaign: valueOf(CampaignYear.create(2027)),
          activeMembers: 1,
          pendingRequests: 0,
          callerIsActive: false,
        ),
      ];
      await open(name: nameOf('Manu'));
      await fill();
      // Typed before the CS had its year: the CS's wins.
      form().typeYear('2030');

      await form().create();

      expect(
        sectors.added.single.currentCampaign,
        valueOf(CampaignYear.create(2027)),
      );
      expect(sectors.addedEnded, [false]);
    });

    test('should create it ended in a CS whose year is ended', () async {
      directory.overviews = [
        SectorOverview(
          id: SectorId('s12'),
          number: number12,
          centre: csVillefranche,
          campaign: valueOf(CampaignYear.create(2027)),
          activeMembers: 1,
          pendingRequests: 0,
          callerIsActive: false,
          campaignEnded: true,
        ),
      ];
      await open(name: nameOf('Manu'));
      await fill();

      expect(
        state().centreYear,
        CentreYearOfCentre(valueOf(CampaignYear.create(2027)), ended: true),
      );
      expect(state().campaignEnded, isTrue);
      await form().create();

      expect(
        sectors.added.single.currentCampaign,
        valueOf(CampaignYear.create(2027)),
      );
      expect(sectors.addedEnded, [true]);
    });

    test('should create it in the year typed', () async {
      await open(name: nameOf('Manu'));
      await fill();
      form().typeYear('2027');

      await form().create();

      expect(
        sectors.added.single.currentCampaign,
        valueOf(CampaignYear.create(2027)),
      );
    });

    test('should be creating while the server answers', () async {
      await open(name: nameOf('Manu'));
      await fill();

      final creating = form().create();

      expect(state().run, const CreateInProgress());
      expect(state().canCreate, isFalse);
      await creating;
    });

    test('should show the number taken when it was taken meanwhile', () async {
      sectors.addFailure = AddSectorFailure.alreadyExists;
      await open(name: nameOf('Manu'));
      await fill();

      await form().create();

      expect(state().run, const CreateIdle());
      expect(state().duplicate, DuplicateCheck.taken);
      expect(state().canCreate, isFalse);
      expect(store.saves, isEmpty);
    });

    test('should say offline and let it be tried again', () async {
      sectors.addFailure = AddSectorFailure.noNetwork;
      await open(name: nameOf('Manu'));
      await fill();

      await form().create();

      expect(state().run, const CreateOffline());
      expect(state().canCreate, isTrue);
      expect(store.saves, isEmpty);
    });

    test('should say the phone is no longer an admin\'s and not let it be '
        'tried again', () async {
      sectors.addFailure = AddSectorFailure.notAdmin;
      await open(name: nameOf('Manu'));
      await fill();

      await form().create();

      expect(state().run, const CreateNotAdmin());
      expect(state().canCreate, isFalse);
      expect(state().isCreated, isFalse);
      expect(store.saves, isEmpty);
    });

    test('should create nothing without a name kept', () async {
      await open();
      await fill();

      await form().create();

      expect(state().canCreate, isFalse);
      expect(sectors.added, isEmpty);
    });

    test('should create nothing without a centre picked', () async {
      await open(name: nameOf('Manu'));
      form().typeNumber('49');
      await _settle();

      await form().create();

      expect(sectors.added, isEmpty);
    });

    test('should create nothing without a commune', () async {
      await open(name: nameOf('Manu'));
      await fill();
      form().removeCommune(villefrancheOption.inseeCode);

      expect(state().canCreate, isFalse);
      await form().create();
      expect(sectors.added, isEmpty);
    });

    test('should create nothing without a number', () async {
      await open(name: nameOf('Manu'));
      form().chooseCentre(csVillefranche);
      await _settle();

      expect(state().canCreate, isFalse);
    });

    test(
      'should keep the created code when an older check answers late',
      () async {
        final late = Completer<void>();
        await open(name: nameOf('Manu'));
        directory.takenGates.add(late);
        await fill();

        await form().create();
        late.complete();
        await _settle();

        expect(state().run, isA<SectorCreated>());
        expect(state().duplicate, DuplicateCheck.unknown);
      },
    );
  });

  group('values', () {
    test('should equal created secteurs with the same values only', () {
      const created = SectorCreated(
        number: 49,
        centre: 'CS Villefranche',
        code: 'K7P-2QX',
        qrData: 'K7P2QX',
      );

      expect(
        created,
        const SectorCreated(
          number: 49,
          centre: 'CS Villefranche',
          code: 'K7P-2QX',
          qrData: 'K7P2QX',
        ),
      );
      expect(
        created.hashCode,
        const SectorCreated(
          number: 49,
          centre: 'CS Villefranche',
          code: 'K7P-2QX',
          qrData: 'K7P2QX',
        ).hashCode,
      );
      expect(
        created,
        isNot(
          const SectorCreated(
            number: 12,
            centre: 'CS Villefranche',
            code: 'K7P-2QX',
            qrData: 'K7P2QX',
          ),
        ),
      );
      expect(created.toString(), 'SectorCreated(49, CS Villefranche, K7P-2QX)');
    });

    test('should equal known centres with the same centres', () {
      expect(CentresLoaded([csAnse]), CentresLoaded([csAnse]));
      expect(
        CentresLoaded([csAnse]).hashCode,
        CentresLoaded([csAnse]).hashCode,
      );
      expect(CentresLoaded([csAnse]), isNot(CentresLoaded([csVillefranche])));
    });

    test('should equal years of a CS with the same year only', () {
      final of2026 = CentreYearOfCentre(campaign2026);

      expect(of2026, CentreYearOfCentre(campaign2026));
      expect(of2026.hashCode, CentreYearOfCentre(campaign2026).hashCode);
      expect(
        of2026,
        isNot(CentreYearOfCentre(valueOf(CampaignYear.create(2027)))),
      );
      expect(of2026, isNot(CentreYearOfCentre(campaign2026, ended: true)));
      expect(of2026, isNot(const CentreYearOpen()));
      expect(of2026.toString(), 'CentreYearOfCentre(2026)');
      expect(
        CentreYearOfCentre(campaign2026, ended: true).toString(),
        'CentreYearOfCentre(2026, ended)',
      );
    });

    test('should equal checks of a new centre with the same centre only', () {
      expect(NewCentreKnown(csAnse), NewCentreKnown(csAnse));
      expect(NewCentreKnown(csAnse).hashCode, NewCentreKnown(csAnse).hashCode);
      expect(NewCentreKnown(csAnse), isNot(NewCentreKnown(csVillefranche)));
      expect(NewCentreKnown(csAnse), isNot(NewCentreFree(csAnse)));
      expect(NewCentreFree(csAnse), NewCentreFree(csAnse));
      expect(NewCentreFree(csAnse).hashCode, NewCentreFree(csAnse).hashCode);
      expect(NewCentreFree(csAnse), isNot(NewCentreFree(csVillefranche)));
    });

    test('should start with an invalid year when the clock is past 2099', () {
      final start = NewSectorState.start(
        initialYear: '2100',
        signedIn: true,
        hasName: true,
      );

      expect(start.year, isNull);
      expect(start.yearInvalid, isTrue);
    });
  });
}
