import 'package:test/test.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/application/use_cases/create_sector.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/campaign_state.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/member.dart';
import 'package:tournee_calendriers/domain/sector/my_sectors.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/sector/sector_repository.dart';
import 'package:tournee_calendriers/domain/sector/sector_summary.dart';
import 'package:tournee_calendriers/domain/shared/change_stamp.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';

import '../../domain/sector/my_sectors_fixtures.dart';
import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_admin_status.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_ports.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/fakes/fake_sector_repository.dart';
import '../../support/results.dart';
import '../../support/scripted_random.dart';

void main() {
  final csAnse = valueOf(RescueCentre.create('CS Anse'));
  final number12 = valueOf(SectorNumber.create(12));

  group('ListRescueCentres', () {
    test('should give the centres the app knows', () async {
      final directory = FakeSectorDirectory()
        ..centres = [csAnse, csVillefranche];

      expect(valueOf(await ListRescueCentres(directory)()), [
        csAnse,
        csVillefranche,
      ]);
    });

    test('should fail offline', () async {
      final directory = FakeSectorDirectory()..offline = true;

      expect(
        failureOf(await ListRescueCentres(directory)()),
        DirectoryFailure.noNetwork,
      );
    });
  });

  group('CheckSectorTaken', () {
    test('should say a number taken in the same station is taken', () async {
      final directory = FakeSectorDirectory()
        ..taken.add((csVillefranche.key, number49));
      final cis = valueOf(RescueCentre.create('CIS Villefranche'));

      expect(valueOf(await CheckSectorTaken(directory)(cis, number49)), isTrue);
      expect(directory.takenAsked, [(cis, number49)]);
    });

    test('should say another number is free', () async {
      final directory = FakeSectorDirectory()
        ..taken.add((csVillefranche.key, number49));

      expect(
        valueOf(await CheckSectorTaken(directory)(csVillefranche, number12)),
        isFalse,
      );
    });

    test('should fail offline', () async {
      final directory = FakeSectorDirectory()..offline = true;

      expect(
        failureOf(await CheckSectorTaken(directory)(csVillefranche, number49)),
        DirectoryFailure.noNetwork,
      );
    });
  });

  group('CreateSector', () {
    late FakeSectorRepository sectors;
    late FakeSectorDirectory directory;
    late FakeMemberAccount account;
    late FakeAdminStatus admins;
    late FakeMySectorsStore store;
    final now = DateTime.utc(2026, 10, 9, 18, 30);

    setUp(() {
      sectors = FakeSectorRepository();
      directory = FakeSectorDirectory()..centres = [csAnse, csVillefranche];
      account = FakeMemberAccount(signedInMember: manuId);
      admins = FakeAdminStatus(phoneIsAdmin: true);
      store = FakeMySectorsStore();
    });

    /// « Créer » the 49 of [centre] (the CS Villefranche by default),
    /// campaign 2026, as Manu; the code drawn is `234567` (the indexes of
    /// `2`…`7` in the alphabet).
    Future<Result<Sector, CreateSectorFailure>> createIn([
      RescueCentre? centre,
      bool campaignEnded = false,
    ]) =>
        CreateSector(
          sectors,
          directory,
          account,
          admins,
          store,
          FakeClock(now),
          FakeIdGenerator('sector'),
          ScriptedRandom([23, 24, 25, 26, 27, 28]),
        )(
          centre: centre ?? csVillefranche,
          number: number49,
          campaign: campaign2026,
          creatorName: nameOf('Manu'),
          communes: [villefrancheCommune, gleizeCommune],
          campaignEnded: campaignEnded,
        );

    Future<Sector> create() async => valueOf(await createIn());

    test('should store the secteur with Manu as its only member', () async {
      final created = await create();

      expect(sectors.added, [created]);
      expect(sectors.addedEnded, [false]);
      expect(created.id, SectorId('sector-1'));
      expect(created.number, number49);
      expect(created.centre, csVillefranche);
      expect(created.currentCampaign, campaign2026);
      expect(created.joinCode, codeOf('234567'));
      expect(created.createdBy, manuId);
      expect(created.createdAt, now);
      expect(created.communes, [villefrancheCommune, gleizeCommune]);
      expect(created.members, [
        Member(
          id: manuId,
          name: nameOf('Manu'),
          requestedAt: now,
          acceptance: ChangeStamp(by: manuId, at: now),
        ),
      ]);
    });

    test('should store its first campaign ended in a CS whose year is '
        'ended', () async {
      final created = valueOf(await createIn(csVillefranche, true));

      expect(sectors.added, [created]);
      expect(sectors.addedEnded, [true]);
    });

    test(
      'should keep the secteur among Manu\'s and open it when it is created',
      () async {
        store = FakeMySectorsStore(MySectors.none.remember(sector12));

        final created = await create();

        final summary = SectorSummary(
          id: created.id,
          number: number49,
          centre: csVillefranche,
          campaign: campaign2026,
          status: MemberStatus.active,
          memberName: nameOf('Manu'),
        );
        expect(store.saves, [
          valueOf(
            MySectors.none
                .remember(sector12)
                .remember(summary)
                .open(created.id),
          ),
        ]);
      },
    );

    test(
      'should give the code the server stored when the one drawn was taken',
      () async {
        sectors.addCodeTaken = firstCode;

        final created = await create();

        expect(created.joinCode, firstCode);
      },
    );

    test('should sign in first when the phone has no account yet', () async {
      account = FakeMemberAccount(nextMember: leaId);

      final created = await create();

      expect(account.signInCalls, 1);
      expect(created.createdBy, leaId);
    });

    test(
      'should fail and store nothing when the sign-in finds no network',
      () async {
        account = FakeMemberAccount();

        final failure = failureOf(await createIn());

        expect(failure, CreateSectorFailure.noNetwork);
        expect(sectors.added, isEmpty);
        expect(store.saves, isEmpty);
      },
    );

    test('should fail and open nothing when the number is taken', () async {
      sectors.addFailure = AddSectorFailure.alreadyExists;

      final failure = failureOf(await createIn());

      expect(failure, CreateSectorFailure.alreadyExists);
      expect(store.saves, isEmpty);
    });

    test(
      'should fail and open nothing when the server cannot be reached',
      () async {
        sectors.addFailure = AddSectorFailure.noNetwork;

        final failure = failureOf(await createIn());

        expect(failure, CreateSectorFailure.noNetwork);
        expect(store.saves, isEmpty);
      },
    );

    test('should fail and open nothing when the server says the creator is '
        'no longer an admin', () async {
      sectors.addFailure = AddSectorFailure.notAdmin;

      final failure = failureOf(await createIn());

      expect(failure, CreateSectorFailure.notAdmin);
      expect(store.saves, isEmpty);
    });

    group('the permissions (PLAN §5.23)', () {
      final csGleize = valueOf(RescueCentre.create('CS Gleizé'));

      test('should refuse a CS without « Secteurs » in it before asking the '
          'server', () async {
        admins = FakeAdminStatus(
          phoneGrants: AdminGrants(
            centres: {
              csVillefranche.key: {
                Permission.campaign,
                Permission.teams,
                Permission.streets,
              },
              csAnse.key: {Permission.sectors},
            },
          ),
        );

        expect(failureOf(await createIn()), CreateSectorFailure.notAdmin);
        expect(sectors.added, isEmpty);
        expect(store.saves, isEmpty);
        expect(directory.centresAsked, 0);
      });

      test('should refuse an existing CS to the holder of « centres » alone, '
          'once the server says the CS exists', () async {
        admins = FakeAdminStatus(
          phoneGrants: AdminGrants(
            global: {GlobalPermission.admins, GlobalPermission.centres},
          ),
        );

        expect(failureOf(await createIn()), CreateSectorFailure.notAdmin);
        expect(directory.centresAsked, 1);
        expect(sectors.added, isEmpty);
      });

      test('should refuse an existing CS written another way to the holder '
          'of « centres » alone', () async {
        admins = FakeAdminStatus(
          phoneGrants: AdminGrants(global: {GlobalPermission.centres}),
        );

        final failure = failureOf(
          await createIn(valueOf(RescueCentre.create('CIS Villefranche'))),
        );

        expect(failure, CreateSectorFailure.notAdmin);
        expect(sectors.added, isEmpty);
      });

      test('should create a new CS with its first secteur for the holder of '
          '« centres »', () async {
        admins = FakeAdminStatus(
          phoneGrants: AdminGrants(global: {GlobalPermission.centres}),
        );

        final created = valueOf(await createIn(csGleize));

        expect(sectors.added, [created]);
        expect(created.centre, csGleize);
        expect(directory.centresAsked, 1);
      });

      test('should refuse a new CS without « centres », even with « Secteurs » '
          'granted for it', () async {
        admins = FakeAdminStatus(
          phoneGrants: AdminGrants(
            centres: {
              csGleize.key: {Permission.sectors},
            },
          ),
        );

        expect(
          failureOf(await createIn(csGleize)),
          CreateSectorFailure.notAdmin,
        );
        expect(sectors.added, isEmpty);
      });

      test('should not ask whether the CS exists when both permissions are '
          'held', () async {
        admins = FakeAdminStatus(
          phoneGrants: AdminGrants(
            centres: {
              csVillefranche.key: {Permission.sectors},
            },
            global: {GlobalPermission.centres},
          ),
        );

        expect(valueOf(await createIn()).centre, csVillefranche);
        expect(directory.centresAsked, 0);
      });

      test(
        'should fail offline when it must ask whether the CS exists',
        () async {
          admins = FakeAdminStatus(
            phoneGrants: AdminGrants(global: {GlobalPermission.centres}),
          );
          directory.offline = true;

          expect(
            failureOf(await createIn(csGleize)),
            CreateSectorFailure.noNetwork,
          );
          expect(sectors.added, isEmpty);
        },
      );

      test('should refuse when the grants cannot be read', () async {
        admins = FakeAdminStatus(phoneIsAdmin: true)..unreadable = true;

        expect(failureOf(await createIn()), CreateSectorFailure.notAdmin);
        expect(sectors.added, isEmpty);
      });
    });
  });

  group('ReadCentreYear', () {
    late FakeSectorDirectory directory;
    late FakeMemberAccount account;
    final csGleize = valueOf(RescueCentre.create('CS Gleizé'));
    final campaign2027 = valueOf(CampaignYear.create(2027));

    SectorOverview overview(
      String id,
      RescueCentre centre,
      CampaignYear campaign, {
      bool ended = false,
    }) => SectorOverview(
      id: SectorId(id),
      number: number49,
      centre: centre,
      campaign: campaign,
      activeMembers: 2,
      pendingRequests: 0,
      callerIsActive: false,
      campaignEnded: ended,
    );

    setUp(() {
      directory = FakeSectorDirectory();
      account = FakeMemberAccount(signedInMember: manuId);
    });

    Future<Result<CampaignState?, DirectoryFailure>> read() =>
        ReadCentreYear(directory, account)(csVillefranche);

    test('should give the year all the secteurs of the CS work on', () async {
      directory.overviews = [
        overview('s1', csVillefranche, campaign2027),
        overview(
          's2',
          valueOf(RescueCentre.create('CIS Villefranche')),
          campaign2027,
        ),
        overview('s3', csGleize, campaign2026),
      ];

      expect(
        valueOf(await read()),
        CampaignState(year: campaign2027, isEnded: false),
      );
      expect(directory.allAsked, [manuId]);
      expect(directory.allCentresAsked, [
        {csVillefranche.key},
      ]);
    });

    test('should tell the year is ended once every secteur of the CS has '
        'it ended', () async {
      directory.overviews = [
        overview('s1', csVillefranche, campaign2027, ended: true),
        overview('s2', csVillefranche, campaign2027, ended: true),
      ];

      expect(
        valueOf(await read()),
        CampaignState(year: campaign2027, isEnded: true),
      );
    });

    test('should tell the year still runs while a secteur has it '
        'running', () async {
      directory.overviews = [
        overview('s1', csVillefranche, campaign2027, ended: true),
        overview('s2', csVillefranche, campaign2027),
      ];

      expect(
        valueOf(await read()),
        CampaignState(year: campaign2027, isEnded: false),
      );
    });

    test('should give no year to a CS without secteur', () async {
      directory.overviews = [overview('s3', csGleize, campaign2026)];

      expect(valueOf(await read()), isNull);
    });

    test('should give no year when its secteurs disagree', () async {
      directory.overviews = [
        overview('s1', csVillefranche, campaign2026),
        overview('s2', csVillefranche, campaign2027),
      ];

      expect(valueOf(await read()), isNull);
    });

    test('should sign in first when the phone has no account yet', () async {
      account = FakeMemberAccount(nextMember: leaId);
      directory.overviews = [overview('s1', csVillefranche, campaign2026)];

      expect(valueOf(await read())?.year, campaign2026);
      expect(account.signInCalls, 1);
      expect(directory.allAsked, [leaId]);
    });

    test('should fail offline, for the sign-in or the list', () async {
      account = FakeMemberAccount();
      expect(failureOf(await read()), DirectoryFailure.noNetwork);
      expect(directory.allAsked, isEmpty);

      account = FakeMemberAccount(signedInMember: manuId);
      directory.offline = true;
      expect(failureOf(await read()), DirectoryFailure.noNetwork);
    });

    test('should fail when the server refuses the list', () async {
      directory.notAdmin = true;

      expect(failureOf(await read()), DirectoryFailure.notAdmin);
    });
  });
}
