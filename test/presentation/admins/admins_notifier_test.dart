import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test/test.dart';
import 'package:tournee_calendriers/application/ports/admin_directory.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/presentation/admins/admin_form_state.dart';
import 'package:tournee_calendriers/presentation/admins/admins_notifier.dart';
import 'package:tournee_calendriers/presentation/admins/admins_state.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_admin_directory.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/results.dart';

final csGleize = valueOf(RescueCentre.create('CS Gleizé'));

/// Manu's own document: the super admin, typed in the console, with every
/// permission in the CS Villefranche.
final manuSuper = Administrator(
  id: manuId,
  name: nameOf('Manu'),
  grants: AdminGrants(
    centres: {csVillefranche.key: Permission.values.toSet()},
    global: {GlobalPermission.admins, GlobalPermission.centres},
  ),
  holdsGlobal: true,
);

/// Léa: everything in the CS Villefranche, « Équipes » in the CS Gleizé.
final leaAdmin = Administrator(
  id: leaId,
  name: nameOf('Léa'),
  grants: AdminGrants(
    centres: {
      csVillefranche.key: Permission.values.toSet(),
      csGleize.key: {Permission.teams},
    },
  ),
);

/// Paul: « Campagne » and « Rues » in the CS Gleizé.
final paulAdmin = Administrator(
  id: paulId,
  name: nameOf('Paul'),
  grants: AdminGrants(
    centres: {
      csGleize.key: {Permission.streets, Permission.campaign},
    },
  ),
);

/// A document typed in the console without a name nor a permission.
final unnamed = Administrator(id: MemberId('7Hq2xxxxxxxxxxxxxxxxxxxxxLc1'));

void main() {
  late FakeAdminDirectory admins;
  late FakeSectorDirectory sectors;
  late FakeMemberAccount account;

  ProviderContainer open() {
    final container = ProviderContainer(
      overrides: [
        adminDirectoryProvider.overrideWithValue(admins),
        sectorDirectoryProvider.overrideWithValue(sectors),
        memberAccountProvider.overrideWithValue(account),
      ],
    );
    addTearDown(container.dispose);
    // Kept alive as the screen keeps it while it shows.
    container.listen(adminsProvider, (_, _) {});
    return container;
  }

  setUp(() {
    admins = FakeAdminDirectory([unnamed, paulAdmin, leaAdmin, manuSuper]);
    sectors = FakeSectorDirectory()..centres = [csGleize, csVillefranche];
    account = FakeMemberAccount(signedInMember: manuId);
  });

  test('should be loading until the server answers', () {
    expect(open().read(adminsProvider), const AdminsLoading());
  });

  test('should list the super admin first, then the named ones in French '
      'order, then the unnamed', () async {
    final container = open();
    await pumpEventQueue();

    final shown = container.read(adminsProvider) as AdminsShown;
    expect(shown.rows.map((row) => row.name), ['Manu', 'Léa', 'Paul', null]);
    expect(shown.others, 3);
  });

  test('should show the super admin as « (vous) », super, changed but '
      'never removed', () async {
    final container = open();
    await pumpEventQueue();

    final me = (container.read(adminsProvider) as AdminsShown).rows.first;
    expect(
      me,
      AdminRow(
        id: manuId,
        name: 'Manu',
        shortId: 'uid-manu',
        isMe: true,
        isSuperAdmin: true,
        centres: [
          CentreGrantLine(
            centre: 'CS Villefranche',
            permissions: Permission.values,
          ),
        ],
        mayChange: true,
        mayRemove: false,
      ),
    );
    expect(me.hasMenu, isTrue);
    expect(me.centres.single.all, isTrue);
  });

  test('should name each CS, by name, its permissions in order', () async {
    final container = open();
    await pumpEventQueue();

    final rows = (container.read(adminsProvider) as AdminsShown).rows;
    expect(rows[1].centres, [
      CentreGrantLine(centre: 'CS Gleizé', permissions: [Permission.teams]),
      CentreGrantLine(
        centre: 'CS Villefranche',
        permissions: Permission.values,
      ),
    ]);
    expect(rows[1].centres.first.all, isFalse);
    expect(rows[2].centres, [
      CentreGrantLine(
        centre: 'CS Gleizé',
        permissions: [Permission.campaign, Permission.streets],
      ),
    ]);
    expect(rows[1].isMe, isFalse);
    expect(rows[1].isSuperAdmin, isFalse);
    expect(rows[1].mayChange, isTrue);
    expect(rows[1].mayRemove, isTrue);
  });

  test('should show the start and end of an unnamed identifier', () async {
    final container = open();
    await pumpEventQueue();

    final last = (container.read(adminsProvider) as AdminsShown).rows.last;
    expect(last.name, isNull);
    expect(last.shortId, '7Hq2…Lc1');
    expect(last.centres, isEmpty);
  });

  test('should name a CS the app does not know by its key', () async {
    admins.admins[leaId] = Administrator(
      id: leaId,
      name: nameOf('Léa'),
      grants: AdminGrants(
        centres: {
          RescueCentreKey.fromStored('anse')!: {Permission.teams},
        },
      ),
    );
    final container = open();
    await pumpEventQueue();

    final lea = (container.read(adminsProvider) as AdminsShown).rows[1];
    expect(lea.centres.single.centre, 'anse');
  });

  test(
    'should give no menu to another document with a global permission',
    () async {
      admins.admins[samId] = Administrator(
        id: samId,
        name: nameOf('Sam'),
        grants: AdminGrants(global: {GlobalPermission.admins}),
        holdsGlobal: true,
      );
      final container = open();
      await pumpEventQueue();

      final sam = (container.read(adminsProvider) as AdminsShown).rows
          .singleWhere((row) => row.id == samId);
      expect(sam.isSuperAdmin, isTrue);
      expect(sam.mayChange, isFalse);
      expect(sam.mayRemove, isFalse);
      expect(sam.hasMenu, isFalse);
    },
  );

  test('should sort two unnamed documents, and two of the same name, by '
      'identifier', () async {
    admins = FakeAdminDirectory([
      Administrator(id: MemberId('zzzzzzzzzz')),
      Administrator(id: MemberId('aaaaaaaaaa')),
      Administrator(id: MemberId('uid-lea-2'), name: nameOf('LÉA')),
      Administrator(id: MemberId('uid-lea-1'), name: nameOf('Léa')),
      manuSuper,
    ]);
    final container = open();
    await pumpEventQueue();

    expect(
      (container.read(adminsProvider) as AdminsShown).rows.map(
        (row) => row.id.value,
      ),
      ['uid-manu', 'uid-lea-1', 'uid-lea-2', 'aaaaaaaaaa', 'zzzzzzzzzz'],
    );
  });

  test('should keep the super admin first even when listed last', () async {
    admins = FakeAdminDirectory([manuSuper, unnamed]);
    final container = open();
    await pumpEventQueue();

    expect(
      (container.read(adminsProvider) as AdminsShown).rows.map(
        (row) => row.isMe,
      ),
      [true, false],
    );
  });

  test('should say offline without network for the list', () async {
    admins.offline = true;
    final container = open();
    await pumpEventQueue();

    expect(container.read(adminsProvider), const AdminsOffline());
  });

  test('should say offline without network for the centres', () async {
    sectors.offline = true;
    final container = open();
    await pumpEventQueue();

    expect(container.read(adminsProvider), const AdminsOffline());
  });

  test('should say the phone is no longer the super admin\'s', () async {
    admins.refusing = true;
    final container = open();
    await pumpEventQueue();

    expect(container.read(adminsProvider), const AdminsRefused());
  });

  test('should ask again on « Réessayer », loading meanwhile', () async {
    admins.offline = true;
    final container = open();
    await pumpEventQueue();
    admins
      ..offline = false
      ..gate = Completer<void>();

    final retried = container.read(adminsProvider.notifier).retry();
    expect(container.read(adminsProvider), const AdminsLoading());
    admins.gate!.complete();
    await retried;

    expect(container.read(adminsProvider), isA<AdminsShown>());
  });

  test('should keep the old list on screen while it is asked again', () async {
    final container = open();
    await pumpEventQueue();
    final before = container.read(adminsProvider);
    admins
      ..admins.remove(paulId)
      ..gate = Completer<void>();

    final refreshed = container.read(adminsProvider.notifier).refresh();
    expect(container.read(adminsProvider), before);
    admins.gate!.complete();
    await refreshed;

    expect((container.read(adminsProvider) as AdminsShown).others, 2);
  });

  group('formFor', () {
    test('should start a new administrator from the known centres', () async {
      final container = open();
      await pumpEventQueue();

      expect(
        container.read(adminsProvider.notifier).formFor(null),
        AdminFormSubject(centres: [csGleize, csVillefranche]),
      );
    });

    test('should start « Modifier » from the administrator listed', () async {
      final container = open();
      await pumpEventQueue();

      expect(
        container.read(adminsProvider.notifier).formFor(leaId),
        AdminFormSubject(admin: leaAdmin, centres: [csGleize, csVillefranche]),
      );
    });

    test('should give nothing for an administrator not listed', () async {
      final container = open();
      await pumpEventQueue();

      expect(container.read(adminsProvider.notifier).formFor(samId), isNull);
    });

    test('should give nothing while the list is not shown', () {
      final container = open();

      expect(container.read(adminsProvider.notifier).formFor(null), isNull);
    });
  });

  group('remove', () {
    test('should remove the administrator, then list again', () async {
      final container = open();
      await pumpEventQueue();

      final failure = await container
          .read(adminsProvider.notifier)
          .remove(leaId);

      expect(failure, isNull);
      expect(admins.removed, [leaId]);
      expect(
        (container.read(adminsProvider) as AdminsShown).rows.map(
          (row) => row.id,
        ),
        [manuId, paulId, unnamed.id],
      );
    });

    test('should say why it failed, the list kept', () async {
      final container = open();
      await pumpEventQueue();
      admins.offline = true;

      final failure = await container
          .read(adminsProvider.notifier)
          .remove(leaId);

      expect(failure, AdminsProblem.noNetwork);
      expect((container.read(adminsProvider) as AdminsShown).others, 3);
    });

    test('should refuse the super admin\'s own row, sending nothing', () async {
      final container = open();
      await pumpEventQueue();

      final failure = await container
          .read(adminsProvider.notifier)
          .remove(manuId);

      expect(failure, AdminsProblem.consoleOnly);
      expect(admins.removed, isEmpty);
    });

    test('should do nothing for an administrator not listed', () async {
      final container = open();
      await pumpEventQueue();

      final failure = await container
          .read(adminsProvider.notifier)
          .remove(samId);

      expect(failure, isNull);
      expect(admins.removed, isEmpty);
    });

    test(
      'should not touch a screen closed before the server answered',
      () async {
        final container = ProviderContainer(
          overrides: [
            adminDirectoryProvider.overrideWithValue(admins),
            sectorDirectoryProvider.overrideWithValue(sectors),
            memberAccountProvider.overrideWithValue(account),
          ],
        );
        addTearDown(container.dispose);
        final listening = container.listen(adminsProvider, (_, _) {});
        await pumpEventQueue();
        final notifier = container.read(adminsProvider.notifier);
        admins.gate = Completer<void>();

        final removing = notifier.remove(leaId);
        listening.close();
        await pumpEventQueue();
        admins.gate!.complete();

        expect(await removing, isNull);
        expect(admins.removed, [leaId]);
      },
    );
  });

  test('should not touch a screen closed before the list came', () async {
    admins.gate = Completer<void>();
    final container = ProviderContainer(
      overrides: [
        adminDirectoryProvider.overrideWithValue(admins),
        sectorDirectoryProvider.overrideWithValue(sectors),
        memberAccountProvider.overrideWithValue(account),
      ],
    );
    addTearDown(container.dispose);
    container.listen(adminsProvider, (_, _) {}).close();
    await pumpEventQueue();

    admins.gate!.complete();
    await pumpEventQueue();

    expect(admins.listed, 1);
  });

  group('the rows', () {
    test('should be equal holding the same values', () {
      AdminRow row({String? name = 'Léa', bool mayRemove = true}) => AdminRow(
        id: leaId,
        name: name,
        shortId: 'uid-lea',
        isMe: false,
        isSuperAdmin: false,
        centres: [
          CentreGrantLine(centre: 'CS Gleizé', permissions: [Permission.teams]),
        ],
        mayChange: true,
        mayRemove: mayRemove,
      );

      expect(row(), row());
      expect(row().hashCode, row().hashCode);
      expect(row(), isNot(row(name: null)));
      expect(row(), isNot(row(mayRemove: false)));
      expect(AdminsShown([row()]), AdminsShown([row()]));
      expect(AdminsShown([row()]).hashCode, AdminsShown([row()]).hashCode);
      expect(AdminsShown([row()]), isNot(AdminsShown([row(name: null)])));
      expect('${row()}', contains('Léa'));
    });

    test('should tell CS lines apart by name and permissions', () {
      final line = CentreGrantLine(
        centre: 'CS Gleizé',
        permissions: [Permission.teams],
      );

      expect(
        line,
        CentreGrantLine(centre: 'CS Gleizé', permissions: [Permission.teams]),
      );
      expect(
        line.hashCode,
        CentreGrantLine(
          centre: 'CS Gleizé',
          permissions: [Permission.teams],
        ).hashCode,
      );
      expect(
        line,
        isNot(
          CentreGrantLine(
            centre: 'CS Gleizé',
            permissions: [Permission.streets],
          ),
        ),
      );
      expect('$line', 'CentreGrantLine(CS Gleizé: teams)');
    });
  });

  group('shortIdentifier', () {
    test('should keep 4 characters, then the last 3', () {
      expect(shortIdentifier(MemberId('123456789')), '1234…789');
    });

    test('should show 8 characters or fewer whole', () {
      expect(shortIdentifier(MemberId('12345678')), '12345678');
    });
  });

  test('should word each failure of the application as the screens do', () {
    expect(
      {
        for (final failure in AdminsFailure.values)
          failure: AdminsProblem.of(failure),
      },
      {
        AdminsFailure.noNetwork: AdminsProblem.noNetwork,
        AdminsFailure.refused: AdminsProblem.refused,
        AdminsFailure.alreadyAdmin: AdminsProblem.alreadyAdmin,
        AdminsFailure.gone: AdminsProblem.gone,
        AdminsFailure.consoleOnly: AdminsProblem.consoleOnly,
      },
    );
  });
}
