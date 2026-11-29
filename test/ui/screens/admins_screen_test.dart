// The super admin's Administrateurs (PLAN §5.23): reached from
// Paramètres only by the holder of « admins », adding an administrator
// and removing one after the confirmation.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/my_sectors.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/ui/app.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';

import '../../domain/sector/my_sectors_fixtures.dart';
import '../../domain/sector/sector_fixtures.dart';
import '../../presentation/admins/admins_notifier_test.dart'
    show csGleize, leaAdmin, manuSuper, unnamed;
import '../../support/fakes/fake_admin_directory.dart';
import '../../support/fakes/fake_admin_status.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/fakes/fake_sector_repository.dart';
import '../../support/results.dart';
import '../support/app_overrides.dart';
import '../support/navigation.dart';

/// Léa's phone, as she reads it in Paramètres.
const ninaPhone = 'k3Jx9vQe2LmT8pWzR1cYb6NdHa4s';

void main() {
  late FakeAdminDirectory directory;

  /// Paramètres over the start screen of Manu, with [grants].
  Future<void> pumpSettings(WidgetTester tester, {AdminGrants? grants}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakePhone(
          member: manuId,
          account: FakeMemberAccount(signedInMember: manuId),
          admins: FakeAdminStatus(phoneGrants: grants ?? manuSuper.grants),
          adminDirectory: directory,
          sectorDirectory: FakeSectorDirectory()
            ..centres = [csGleize, csVillefranche],
          sectors: FakeSectorRepository([team()]),
          mySectors: FakeMySectorsStore(
            valueOf(MySectors.none.remember(sector49).open(sector49.id)),
          ),
        ),
        child: const TourneeApp(showGallery: false),
      ),
    );
    await tester.pumpAndSettle();
    unawaitedPush(
      GoRouter.of(tester.element(find.byType(Scaffold).first)),
      AppRoutes.settings,
    );
    await tester.pumpAndSettle();
  }

  /// « Administrateurs » of Paramètres, scrolled to and tapped.
  Future<void> openAdmins(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings.admins')),
      100,
      // The screen's list: the selectable uid has a scrollable of its own.
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('settings.admins')));
    await tester.pumpAndSettle();
  }

  setUp(() {
    directory = FakeAdminDirectory([manuSuper, leaAdmin, unnamed]);
  });

  testWidgets('should offer « Administrateurs » with the count of the '
      'others to the super admin', (tester) async {
    await pumpSettings(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings.admins')),
      100,
      // The screen's list: the selectable uid has a scrollable of its own.
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('ADMINISTRATION'), findsOneWidget);
    expect(find.bySemanticsLabel('Administrateurs, 2'), findsOneWidget);
  });

  testWidgets('should show nothing of it to an admin without « admins »', (
    tester,
  ) async {
    await pumpSettings(tester, grants: allInVillefranche);
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings.credits')),
      100,
      // The screen's list: the selectable uid has a scrollable of its own.
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.byKey(const Key('settings.admins')), findsNothing);
    expect(find.text('ADMINISTRATION'), findsNothing);
    expect(directory.listed, 0);
  });

  testWidgets('should list the super admin first, then the others with '
      'their CS', (tester) async {
    await pumpSettings(tester);
    await openAdmins(tester);

    expect(find.text('Manu (vous)'), findsOneWidget);
    expect(
      find.text('Super administrateur · CS Villefranche : tout'),
      findsOneWidget,
    );
    expect(
      find.text('CS Gleizé : Équipes · CS Villefranche : tout'),
      findsOneWidget,
    );
    expect(find.text('Sans nom'), findsOneWidget);
    expect(find.text('7Hq2…Lc1 · aucune permission'), findsOneWidget);
  });

  testWidgets('should offer only « Modifier » on the super admin\'s own row', (
    tester,
  ) async {
    await pumpSettings(tester);
    await openAdmins(tester);

    await tester.tap(find.byKey(const ValueKey('admins.options.uid-manu')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admins.change')), findsOneWidget);
    expect(find.byKey(const Key('admins.remove')), findsNothing);
  });

  testWidgets('should give no ⋮ to another document holding a global '
      'permission', (tester) async {
    directory.admins[samId] = Administrator(
      id: samId,
      name: nameOf('Sam'),
      grants: AdminGrants(global: {GlobalPermission.centres}),
      holdsGlobal: true,
    );
    await pumpSettings(tester);
    await openAdmins(tester);

    expect(find.text('Sam'), findsOneWidget);
    expect(find.byKey(const ValueKey('admins.options.uid-sam')), findsNothing);
  });

  testWidgets('should remove an administrator once « Retirer » is '
      'confirmed', (tester) async {
    await pumpSettings(tester);
    await openAdmins(tester);

    await tester.tap(find.byKey(const ValueKey('admins.options.uid-lea')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('admins.remove')));
    await tester.pumpAndSettle();

    expect(find.text('Retirer Léa ?'), findsOneWidget);
    expect(
      find.text(
        'Léa ne pourra plus gérer CS Gleizé ni CS Villefranche, mais restera '
        'membre de ses secteurs.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('admins.remove.ok')));
    await tester.pumpAndSettle();

    expect(directory.removed, [leaId]);
    expect(find.text('Léa'), findsNothing);
  });

  testWidgets('should remove nobody when « Retirer » is cancelled', (
    tester,
  ) async {
    await pumpSettings(tester);
    await openAdmins(tester);

    await tester.tap(find.byKey(const ValueKey('admins.options.uid-lea')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('admins.remove')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admins.remove.cancel')));
    await tester.pumpAndSettle();

    expect(directory.removed, isEmpty);
    expect(find.text('Léa'), findsOneWidget);
  });

  testWidgets('should add an administrator with a CS, then show them in '
      'the list', (tester) async {
    await pumpSettings(tester);
    await openAdmins(tester);

    await tester.tap(find.byKey(const Key('admins.add')));
    await tester.pumpAndSettle();
    expect(find.text('Nouvel administrateur'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('adminForm.identifier')),
      ninaPhone,
    );
    await tester.enterText(find.byKey(const Key('adminForm.name')), 'Nina');
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Vérifiez ensemble les 4 derniers caractères'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('adminForm.addCentre')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('adminForm.pick.gleize')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('adminForm.gleize.all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('adminForm.save')));
    await tester.pumpAndSettle();

    expect(directory.added.single.$1.id, MemberId(ninaPhone));
    expect(
      directory.added.single.$1.grants.inCentre(csGleize.key),
      Permission.values.toSet(),
    );
    expect(find.text('Nina'), findsOneWidget);
    expect(find.text('CS Gleizé : tout'), findsOneWidget);
  });

  testWidgets('should say a pasted text is no identifier, the button off', (
    tester,
  ) async {
    await pumpSettings(tester);
    await openAdmins(tester);
    await tester.tap(find.byKey(const Key('admins.add')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('adminForm.identifier')),
      'k3Jx9',
    );
    await tester.enterText(find.byKey(const Key('adminForm.name')), 'Nina');
    await tester.pumpAndSettle();

    expect(
      find.text(
        "Ce n'est pas un identifiant : copiez-le depuis Paramètres, sur "
        'son téléphone.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.descendant(
              of: find.byKey(const Key('adminForm.save')),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('should change the super admin\'s own CS from « Modifier »', (
    tester,
  ) async {
    await pumpSettings(tester);
    await openAdmins(tester);

    await tester.tap(find.byKey(const ValueKey('admins.options.uid-manu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('admins.change')));
    await tester.pumpAndSettle();
    expect(find.text('uid-manu'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('adminForm.villefranche.teams')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('adminForm.save')));
    await tester.pumpAndSettle();

    expect(directory.changed.single.$1, manuId);
    expect(directory.changed.single.$3.inCentre(csVillefranche.key), {
      Permission.campaign,
      Permission.sectors,
      Permission.streets,
    });
    expect(
      find.text(
        'Super administrateur · CS Villefranche : Campagne, Secteurs, '
        'Rues',
      ),
      findsOneWidget,
    );
  });

  testWidgets('should say offline, then show the list on « Réessayer »', (
    tester,
  ) async {
    directory.offline = true;
    await pumpSettings(tester);
    await openAdmins(tester);

    expect(find.byKey(const Key('admins.offline')), findsOneWidget);
    directory.offline = false;
    await tester.tap(find.byKey(const Key('admins.retry')));
    await tester.pumpAndSettle();

    expect(find.text('Manu (vous)'), findsOneWidget);
  });
}
