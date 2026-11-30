// « Déplacer vers un autre secteur… » in a street's edit mode (#178, PLAN
// §5.22, mockup EditMove): for an admin holding « Rues » in the CS, the
// sheet listing the other secteurs, the street moved there, Accueil once
// done.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/application/ports/centre_streets.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/my_sectors.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/ui/app.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';

import '../../domain/sector/my_sectors_fixtures.dart';
import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_admin_status.dart';
import '../../support/fakes/fake_centre_streets.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/fakes/fake_sector_repository.dart';
import '../../support/fakes/fake_street_repository.dart';
import '../../support/results.dart';
import '../../support/street_fixtures.dart';
import '../support/app_overrides.dart';
import '../support/navigation.dart';

final _id = StreetId('lilas');

final _lilas = valueOf(
  Street.create(
    id: _id,
    name: 'Rue des Lilas',
    commune: villefranche,
    houses: [House(number: n('1'))],
  ),
);

SectorOverview _overview(String id, int number) => SectorOverview(
  id: SectorId(id),
  number: valueOf(SectorNumber.create(number)),
  centre: csVillefranche,
  campaign: campaign2026,
  activeMembers: 2,
  pendingRequests: 0,
  callerIsActive: true,
);

void main() {
  late FakeSectorDirectory directory;
  late FakeCentreStreets centreStreets;

  /// The 49 open on Sam's phone, holding [permissions] in the CS
  /// Villefranche, the edit mode of its Rue des Lilas open.
  Future<void> openEditMode(
    WidgetTester tester, {
    Set<Permission> permissions = const {Permission.streets},
    List<SectorOverview>? overviews,
  }) async {
    tester.view
      ..physicalSize = const Size(393 * 3, 1100 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    directory = FakeSectorDirectory()
      ..overviews = overviews ?? [_overview('t50', 50), _overview('t49', 49)];
    centreStreets = FakeCentreStreets()..hold('t49', _lilas);
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakePhone(
          streets: FakeStreetRepository([_lilas]),
          sectors: FakeSectorRepository([team()]),
          mySectors: FakeMySectorsStore(
            valueOf(MySectors.none.remember(sector49).open(sector49.id)),
          ),
          sectorDirectory: directory,
          centreStreets: centreStreets,
          member: samId,
          account: FakeMemberAccount(signedInMember: samId),
          admins: FakeAdminStatus(
            phoneGrants: AdminGrants(
              centres: {csVillefranche.key: permissions},
            ),
          ),
        ),
        child: const TourneeApp(showGallery: false),
      ),
    );
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    unawaitedPush(router, AppRoutes.editStreetOf(_id));
    await tester.pumpAndSettle();
  }

  testWidgets('should move the street to the secteur chosen, then go to '
      'Accueil', (tester) async {
    await openEditMode(tester);

    expect(find.text('Déplacer vers un autre secteur…'), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit.move')));
    await tester.pumpAndSettle();

    expect(find.text('Déplacer Rue des Lilas'), findsOneWidget);
    expect(
      find.text(
        'Ses numéros, ses immeubles et les marques de 2026 partent avec elle.',
      ),
      findsOneWidget,
    );
    expect(find.text('Connexion internet nécessaire.'), findsOneWidget);
    expect(find.byKey(const ValueKey('editMove.to.49')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('editMove.to.50')));
    await tester.pumpAndSettle();

    expect(centreStreets.calls, ['move t49/lilas → t50 lilas']);
    expect(find.byKey(const Key('edit.move')), findsNothing);
    expect(
      find.text('Rue des Lilas déplacée vers le secteur 50.'),
      findsOneWidget,
    );
  });

  testWidgets('should keep edit mode and say why the street did not move', (
    tester,
  ) async {
    await openEditMode(tester);
    centreStreets.writeFailure = CentreStreetsFailure.notAllowed;

    await tester.tap(find.byKey(const Key('edit.move')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editMove.to.50')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('edit.move')), findsOneWidget);
    expect(
      find.text('Vous n\'avez plus la permission « Rues » dans ce centre.'),
      findsOneWidget,
    );
  });

  testWidgets('should say the street changed when it is gone', (tester) async {
    await openEditMode(tester);
    centreStreets.streets[SectorId('t49')]!.clear();

    await tester.tap(find.byKey(const Key('edit.move')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('editMove.to.50')));
    await tester.pumpAndSettle();

    expect(
      find.text('La rue ou son secteur a changé entre-temps.'),
      findsOneWidget,
    );
  });

  testWidgets('should say why the secteurs could not be read', (tester) async {
    await openEditMode(tester);
    directory.offline = true;

    await tester.tap(find.byKey(const Key('edit.move')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('editMove.problem')), findsOneWidget);
    expect(
      find.text('Pas de réseau. Réessayez une fois connecté.'),
      findsOneWidget,
    );
  });

  testWidgets('should say the secteur is no longer in its CS', (tester) async {
    await openEditMode(tester, overviews: [_overview('t50', 50)]);

    await tester.tap(find.byKey(const Key('edit.move')));
    await tester.pumpAndSettle();

    expect(
      find.text('La rue ou son secteur a changé entre-temps.'),
      findsOneWidget,
    );
  });

  testWidgets('should say the CS has no other secteur', (tester) async {
    await openEditMode(tester, overviews: [_overview('t49', 49)]);

    await tester.tap(find.byKey(const Key('edit.move')));
    await tester.pumpAndSettle();

    expect(
      find.text('Le centre de secours n\'a pas d\'autre secteur.'),
      findsOneWidget,
    );
  });

  testWidgets('should not offer the move without « Rues »', (tester) async {
    await openEditMode(
      tester,
      permissions: {Permission.campaign, Permission.sectors, Permission.teams},
    );

    expect(find.byKey(const Key('edit.move')), findsNothing);
  });
}
