// Once the centre de secours ended the year (PLAN §5.22, mockups RunEnded
// and RunNewYear): Accueil says « Campagne 2026 terminée » and offers no
// tournée, a tap on a house says so, the members' setup entries are
// hidden (an admin with « Rues » keeps them); and « La campagne 2027 a
// commencé. » once the phone follows the new year.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/domain/sector/my_sectors.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/ui/app.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';

import '../../domain/sector/my_sectors_fixtures.dart';
import '../../domain/sector/sector_fixtures.dart';
import '../../support/building_fixtures.dart';
import '../../support/fakes/fake_admin_status.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/fakes/fake_sector_repository.dart';
import '../../support/fakes/fake_street_repository.dart';
import '../../support/results.dart';
import '../../support/street_fixtures.dart';
import '../support/app_overrides.dart';
import '../support/navigation.dart';

final _id = StreetId('lilas');

/// 7 a house to do; 8 a building, its RdC with two doors.
final _lilas = valueOf(
  Street.create(
    id: _id,
    name: 'Rue des Lilas',
    commune: villefranche,
    houses: [
      House(number: n('7')),
      House(number: n('8'), building: building(topFloor: 0, doors: 2)),
    ],
  ),
);

/// Rue Gambetta, in the Corbeille since Paul deleted it.
final _gambetta = valueOf(
  Street.create(
    id: StreetId('gambetta'),
    name: 'Rue Gambetta',
    commune: villefranche,
    houses: [House(number: n('1'))],
  ),
).delete(by: paul, at: threePm).$1;

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  late FakeSectorDirectory directory;
  late FakeMySectorsStore store;

  /// Léa's phone, a member of the 49, holding [permissions] in its CS (none
  /// by default), on Accueil; the year's end told by the server.
  Future<void> pumpHome(
    WidgetTester tester, {
    Set<Permission> permissions = const {},
    bool ended = true,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    directory = FakeSectorDirectory();
    store = FakeMySectorsStore(
      valueOf(MySectors.none.remember(sector49).open(sector49.id)),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakePhone(
          streets: FakeStreetRepository([_lilas, _gambetta]),
          sectors: FakeSectorRepository([team()]),
          mySectors: store,
          sectorDirectory: directory,
          // Léa as the 49's team knows her.
          member: leaId,
          admins: FakeAdminStatus(
            phoneGrants: grantsInVillefranche(permissions),
          ),
        ),
        child: const TourneeApp(showGallery: false),
      ),
    );
    await tester.pumpAndSettle();
    directory.hearCampaignEnded(sector49.id, campaign2026, ended);
    await tester.pumpAndSettle();
  }

  GoRouter routerOf(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  Future<void> openStreet(WidgetTester tester) async {
    unawaitedPush(routerOf(tester), AppRoutes.streetOf(_id));
    await tester.pumpAndSettle();
  }

  testWidgets('should say the year is ended on Accueil, with no '
      '« Commencer une tournée »', (tester) async {
    await pumpHome(tester);

    expect(_key('home.campaignEnded'), findsOneWidget);
    expect(find.text('Campagne 2026 terminée'), findsOneWidget);
    expect(
      find.text(
        'Merci ! Les maisons ne peuvent plus être marquées. La prochaine '
        'campagne démarrera plus tard.',
      ),
      findsOneWidget,
    );
    expect(_key('round.start'), findsNothing);
  });

  testWidgets('should offer « Commencer une tournée » and no note while the '
      'year runs', (tester) async {
    await pumpHome(tester, ended: false);

    expect(_key('home.campaignEnded'), findsNothing);
    expect(_key('round.start'), findsOneWidget);
  });

  testWidgets('should say no house can be marked when one is tapped, and '
      'hide ✏ and « Gérer l\'immeuble »', (tester) async {
    await pumpHome(tester);
    await openStreet(tester);

    expect(_key('street.edit'), findsNothing);
    await tester.tap(_key('street.tile.7'));
    await tester.pumpAndSettle();
    expect(_key('house.number'), findsNothing);
    expect(
      find.text(
        'Campagne 2026 terminée : les maisons ne peuvent plus être '
        'marquées.',
      ),
      findsOneWidget,
    );

    await tester.tap(_key('street.tile.8'));
    await tester.pumpAndSettle();
    expect(_key('grid.manage'), findsNothing);
  });

  testWidgets('should keep ✏ and « Gérer l\'immeuble » for an admin with '
      '« Rues »', (tester) async {
    await pumpHome(tester, permissions: {Permission.streets});
    await openStreet(tester);

    expect(_key('street.edit'), findsOneWidget);
    await tester.tap(_key('street.tile.8'));
    await tester.pumpAndSettle();
    expect(_key('grid.manage'), findsOneWidget);
  });

  testWidgets('should hide « + Ajouter des rues » in Secteur and '
      '« Restaurer » in the Corbeille', (tester) async {
    await pumpHome(tester);
    unawaitedPush(routerOf(tester), AppRoutes.team);
    await tester.pumpAndSettle();
    // The Corbeille's row is there, maybe below the fold; « Ajouter des
    // rues » above it is not.
    expect(
      find.byKey(const ValueKey('team.corbeille'), skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('team.addStreets'), skipOffstage: false),
      findsNothing,
    );

    unawaitedPush(routerOf(tester), AppRoutes.trash);
    await tester.pumpAndSettle();
    expect(find.text('Rue Gambetta'), findsOneWidget);
    expect(_key('corbeille.restore'), findsNothing);
  });

  testWidgets('should keep « + Ajouter des rues » and « Restaurer » while the '
      'year runs', (tester) async {
    await pumpHome(tester, ended: false);
    unawaitedPush(routerOf(tester), AppRoutes.team);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('team.addStreets'), skipOffstage: false),
      findsOneWidget,
    );

    unawaitedPush(routerOf(tester), AppRoutes.trash);
    await tester.pumpAndSettle();

    expect(_key('corbeille.restore'), findsOneWidget);
  });

  testWidgets('should say once the new year has started when the phone '
      'follows it', (tester) async {
    await pumpHome(tester);

    await store.save(
      store.mySectors.remember(sector49.followedTo(campaign2027)!),
    );
    await tester.pumpAndSettle();

    expect(find.text('La campagne 2027 a commencé.'), findsOneWidget);
    expect(find.text('Secteur 49 · 2027'), findsOneWidget);
  });
}
