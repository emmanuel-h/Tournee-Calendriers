import 'package:test/test.dart';
import 'package:tournee_calendriers/application/ports/admin_directory.dart';
import 'package:tournee_calendriers/application/use_cases/manage_admins.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_admin_directory.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/results.dart';

final gleize = valueOf(RescueCentre.create('CS Gleizé')).key;

/// Manu's own document: the super admin, set up in the console.
final manuSuper = Administrator(
  id: manuId,
  name: nameOf('Manu'),
  grants: AdminGrants(
    centres: {csVillefranche.key: Permission.values.toSet()},
    global: {GlobalPermission.admins, GlobalPermission.centres},
  ),
  holdsGlobal: true,
);

/// Léa, named by Manu: « Équipes » in the CS Villefranche.
final leaAdmin = Administrator(
  id: leaId,
  name: nameOf('Léa'),
  grants: grantsInVillefranche({Permission.teams}),
);

/// Sam, another document typed in the console with a global permission.
final samConsole = Administrator(
  id: samId,
  grants: AdminGrants(global: {GlobalPermission.centres}),
  holdsGlobal: true,
);

void main() {
  late FakeAdminDirectory directory;
  late FakeMemberAccount account;

  setUp(() {
    directory = FakeAdminDirectory([manuSuper, leaAdmin]);
    account = FakeMemberAccount(signedInMember: manuId);
  });

  group('ListAdmins', () {
    test('should list every administrator and who is on the phone', () async {
      final list = valueOf(await ListAdmins(directory, account)());

      expect(list.caller, manuId);
      expect(list.admins, [manuSuper, leaAdmin]);
    });

    test('should sign in first when the phone has no account yet', () async {
      account = FakeMemberAccount(nextMember: manuId);

      final list = valueOf(await ListAdmins(directory, account)());

      expect(account.signInCalls, 1);
      expect(list.caller, manuId);
    });

    test(
      'should fail without network for the sign-in, asking nothing',
      () async {
        account = FakeMemberAccount();

        expect(
          failureOf(await ListAdmins(directory, account)()),
          AdminsFailure.noNetwork,
        );
        expect(directory.listed, 0);
      },
    );

    test('should pass on what the server says', () async {
      directory.refusing = true;

      expect(
        failureOf(await ListAdmins(directory, account)()),
        AdminsFailure.refused,
      );
    });

    test('should keep the list from changing afterwards', () async {
      final list = valueOf(await ListAdmins(directory, account)());

      expect(() => list.admins.add(samConsole), throwsUnsupportedError);
    });
  });

  group('AddAdmin', () {
    test('should name the administrator with their CS grants, added by the '
        'super admin', () async {
      valueOf(
        await AddAdmin(directory, account)(
          id: paulId,
          name: nameOf('Paul'),
          centres: {
            gleize: {Permission.campaign, Permission.streets},
            // No permission: no CS.
            csVillefranche.key: const {},
          },
        ),
      );

      final paul = Administrator(
        id: paulId,
        name: nameOf('Paul'),
        grants: AdminGrants(
          centres: {
            gleize: {Permission.campaign, Permission.streets},
          },
        ),
      );
      expect(directory.added, [(paul, manuId)]);
      expect(directory.admins[paulId], paul);
    });

    test('should refuse an identifier already an administrator\'s', () async {
      expect(
        failureOf(
          await AddAdmin(directory, account)(
            id: leaId,
            name: nameOf('Léa B.'),
            centres: {
              gleize: {Permission.teams},
            },
          ),
        ),
        AdminsFailure.alreadyAdmin,
      );
      expect(directory.admins[leaId], leaAdmin);
    });

    test(
      'should fail without network for the sign-in, sending nothing',
      () async {
        account = FakeMemberAccount();

        expect(
          failureOf(
            await AddAdmin(directory, account)(
              id: paulId,
              name: nameOf('Paul'),
              centres: const {},
            ),
          ),
          AdminsFailure.noNetwork,
        );
        expect(directory.added, isEmpty);
      },
    );
  });

  group('ChangeAdmin', () {
    test('should give another administrator their new name and CS', () async {
      valueOf(
        await ChangeAdmin(directory, account)(
          leaAdmin,
          name: nameOf('Léa B.'),
          centres: {
            gleize: {Permission.sectors},
          },
        ),
      );

      expect(directory.changed, [
        (
          leaId,
          nameOf('Léa B.'),
          AdminGrants(
            centres: {
              gleize: {Permission.sectors},
            },
          ),
        ),
      ]);
    });

    test('should let the super admin change their own CS grants', () async {
      valueOf(
        await ChangeAdmin(directory, account)(
          manuSuper,
          name: nameOf('Manu'),
          centres: {
            gleize: {Permission.teams},
          },
        ),
      );

      expect(directory.changed.single.$1, manuId);
      // The console's global permissions stay.
      expect(directory.admins[manuId]!.isSuperAdmin, isTrue);
    });

    test('should refuse another document holding a global permission, '
        'sending nothing', () async {
      expect(
        failureOf(
          await ChangeAdmin(directory, account)(
            samConsole,
            name: nameOf('Sam'),
            centres: const {},
          ),
        ),
        AdminsFailure.consoleOnly,
      );
      expect(directory.changed, isEmpty);
    });

    test('should pass on what the server says', () async {
      directory.admins.remove(leaId);

      expect(
        failureOf(
          await ChangeAdmin(directory, account)(
            leaAdmin,
            name: nameOf('Léa'),
            centres: const {},
          ),
        ),
        AdminsFailure.gone,
      );
    });

    test(
      'should fail without network for the sign-in, sending nothing',
      () async {
        account = FakeMemberAccount();

        expect(
          failureOf(
            await ChangeAdmin(directory, account)(
              leaAdmin,
              name: nameOf('Léa'),
              centres: const {},
            ),
          ),
          AdminsFailure.noNetwork,
        );
        expect(directory.changed, isEmpty);
      },
    );
  });

  group('RemoveAdmin', () {
    test('should remove another administrator', () async {
      valueOf(await RemoveAdmin(directory, account)(leaAdmin));

      expect(directory.removed, [leaId]);
      expect(directory.admins.keys, [manuId]);
    });

    test('should refuse the super admin\'s own document', () async {
      expect(
        failureOf(await RemoveAdmin(directory, account)(manuSuper)),
        AdminsFailure.consoleOnly,
      );
      expect(directory.removed, isEmpty);
    });

    test(
      'should refuse another document holding a global permission',
      () async {
        expect(
          failureOf(await RemoveAdmin(directory, account)(samConsole)),
          AdminsFailure.consoleOnly,
        );
        expect(directory.removed, isEmpty);
      },
    );

    test('should pass on what the server says', () async {
      directory.offline = true;

      expect(
        failureOf(await RemoveAdmin(directory, account)(leaAdmin)),
        AdminsFailure.noNetwork,
      );
    });

    test(
      'should fail without network for the sign-in, sending nothing',
      () async {
        account = FakeMemberAccount();

        expect(
          failureOf(await RemoveAdmin(directory, account)(leaAdmin)),
          AdminsFailure.noNetwork,
        );
        expect(directory.removed, isEmpty);
      },
    );
  });
}
