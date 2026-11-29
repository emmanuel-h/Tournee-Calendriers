// The CS page (PLAN §5.22, mockups AllTournees, Centre, CentreEnd,
// CentreEnded, CentreStart): opened from a centre's header of « Tous les
// secteurs », its year ended, started and reopened by an admin with
// « Campagne », « + Nouveau secteur » with the centre picked.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/application/ports/campaign_store.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/ui/app.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';
import 'package:tournee_calendriers/ui/screens/centre/centre_screen.dart';
import 'package:tournee_calendriers/ui/screens/home/home_screen.dart';
import 'package:tournee_calendriers/ui/screens/onboarding/create_sector_screen.dart';

import '../../application/use_cases/street_fixtures.dart';
import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_admin_status.dart';
import '../../support/fakes/fake_campaign_store.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_phone_settings.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/fakes/fake_sector_repository.dart';
import '../../support/results.dart';
import '../support/app_overrides.dart';
import '../support/navigation.dart';

CampaignYear _year(int value) => valueOf(CampaignYear.create(value));

/// Secteur [number] of the CS Villefranche on 2026, ended or not.
SectorOverview _overview(
  String id,
  int number, {
  bool ended = false,
  int members = 3,
}) => SectorOverview(
  id: SectorId(id),
  number: valueOf(SectorNumber.create(number)),
  centre: csVillefranche,
  campaign: _year(2026),
  activeMembers: members,
  pendingRequests: 0,
  callerIsActive: false,
  campaignEnded: ended,
);

void main() {
  late FakeSectorDirectory directory;
  late FakeCampaignStore campaigns;
  late FakeMySectorsStore store;

  /// The secteurs 49 and 12 of the CS Villefranche, ended or not.
  List<SectorOverview> both({required bool ended}) => [
    _overview('t49', 49, ended: ended, members: 5),
    _overview('t12', 12, ended: ended, members: 0),
  ];

  /// Sam's phone, holding [permissions] in the CS Villefranche, on
  /// « Tous les secteurs ».
  Future<void> pumpAll(
    WidgetTester tester, {
    bool ended = false,
    Set<Permission>? permissions,
  }) async {
    directory = FakeSectorDirectory()..overviews = both(ended: ended);
    campaigns = FakeCampaignStore()
      ..streets[(SectorId('t49'), _year(2026))] = [lilas]
      ..facts[(SectorId('t49'), _year(2026))] = const CampaignFacts(
        validatedRounds: 9,
      )
      ..facts[(SectorId('t12'), _year(2026))] = CampaignFacts(
        validatedRounds: 5,
        end: ended
            ? CampaignEnd(
                at: DateTime(2027, 1, 15, 10),
                by: valueOf(MemberName.create('Léa')),
              )
            : null,
      );
    store = FakeMySectorsStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakePhone(
          mySectors: store,
          sectorDirectory: directory,
          campaigns: campaigns,
          sectors: FakeSectorRepository([team()]),
          member: samId,
          settings: FakePhoneSettings(memberName: nameOf('Sam')),
          account: FakeMemberAccount(signedInMember: samId),
          admins: FakeAdminStatus(
            phoneGrants: AdminGrants(
              centres: {
                csVillefranche.key: permissions ?? Permission.values.toSet(),
              },
            ),
          ),
        ),
        child: const TourneeApp(showGallery: false),
      ),
    );
    await tester.pumpAndSettle();
    unawaitedPush(
      GoRouter.of(tester.element(find.byType(Scaffold).first)),
      AppRoutes.allSectors,
    );
    await tester.pumpAndSettle();
  }

  /// The CS page, from the header of the CS Villefranche.
  Future<void> openCentre(WidgetTester tester) async {
    await tester.tap(
      find.byKey(const ValueKey('allSectors.centre.villefranche')),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  testWidgets('should open the CS page from the centre\'s header, its year '
      'running, its secteurs with their streets', (tester) async {
    await pumpAll(tester);
    expect(
      find.bySemanticsLabel('CS Villefranche, campagne 2026, gérer le centre'),
      findsOneWidget,
    );

    await openCentre(tester);

    expect(find.byType(CentreScreen), findsOneWidget);
    expect(find.text('Centre de secours · 2 secteurs'), findsOneWidget);
    expect(find.text('CAMPAGNE'), findsOneWidget);
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('En cours'), findsOneWidget);
    expect(
      find.text('14 tournées validées dans les 2 secteurs.'),
      findsOneWidget,
    );
    expect(find.text('Terminer 2026'), findsOneWidget);
    expect(find.byKey(const Key('centre.start')), findsNothing);
    expect(find.byKey(const Key('centre.reopen')), findsNothing);
    expect(find.text('SECTEURS (2)'), findsOneWidget);
    expect(find.text('5 membres · 1 rue'), findsOneWidget);
    expect(find.text('Aucun membre · aucune rue'), findsOneWidget);
    expect(find.text('+ Nouveau secteur'), findsOneWidget);
  });

  testWidgets('should end the year once confirmed, and not when '
      'cancelled', (tester) async {
    await pumpAll(tester);
    await openCentre(tester);

    await tapVisible(tester, const Key('centre.end'));
    expect(find.text('Terminer 2026 ?'), findsOneWidget);
    expect(
      find.text(
        'Dans les 2 secteurs du CS Villefranche, plus personne ne pourra '
        'marquer de maison ni valider de tournée.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('centre.confirmEnd.cancel')));
    await tester.pumpAndSettle();
    expect(campaigns.steps.where((step) => step.startsWith('end ')), isEmpty);

    await tapVisible(tester, const Key('centre.end'));
    await tester.tap(find.byKey(const ValueKey('centre.confirmEnd.ok')));
    await tester.pumpAndSettle();

    expect(
      campaigns.steps,
      containsAll(['end t49 2026 by uid-sam', 'end t12 2026 by uid-sam']),
    );
    expect(find.byKey(const Key('centre.failure')), findsNothing);
  });

  testWidgets('should show who ended the year and when, then start the next '
      'one once confirmed', (tester) async {
    await pumpAll(tester, ended: true);
    await openCentre(tester);

    expect(find.text('Par Léa, le 15 janv.'), findsOneWidget);
    expect(
      find.text(
        'Plus aucune maison ne peut être marquée. Préparez les secteurs pour '
        '2027 (rues, parties, immeubles), puis démarrez : tout sera '
        'repris.',
      ),
      findsOneWidget,
    );
    expect(find.text('Rouvrir 2026'), findsOneWidget);
    expect(find.byKey(const Key('centre.end')), findsNothing);

    await tapVisible(tester, const Key('centre.start'));
    expect(find.text('Démarrer 2027 ?'), findsOneWidget);
    expect(find.text('Repris de 2026'), findsOneWidget);
    expect(
      find.text('2 secteurs, leurs membres et leurs codes'),
      findsOneWidget,
    );
    expect(find.text('1 rue, 3 numéros, 1 immeuble'), findsOneWidget);
    expect(find.text('Connexion internet nécessaire.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('centre.confirmStart.ok')));
    await tester.pumpAndSettle();

    expect(
      campaigns.steps,
      containsAll(['switchTo t49 2027', 'switchTo t12 2027']),
    );
  });

  testWidgets('should reopen the year with « Rouvrir »', (tester) async {
    await pumpAll(tester, ended: true);
    await openCentre(tester);

    await tapVisible(tester, const Key('centre.reopen'));

    expect(
      campaigns.steps,
      containsAll(['reopen t49 2026', 'reopen t12 2026']),
    );
  });

  testWidgets('should say why the year could not be ended', (tester) async {
    await pumpAll(tester);
    await openCentre(tester);
    campaigns.failures['end t49 2026 by uid-sam'] = CampaignFailure.noNetwork;

    await tapVisible(tester, const Key('centre.end'));
    await tester.tap(find.byKey(const ValueKey('centre.confirmEnd.ok')));
    await tester.pumpAndSettle();

    expect(
      find.text('Pas de réseau. Réessayez une fois connecté.'),
      findsOneWidget,
    );
    expect(find.text('Terminer 2026'), findsOneWidget);
  });

  testWidgets('should offer nothing on the year without « Campagne », nor '
      '« + Nouveau secteur » without « Secteurs »', (tester) async {
    await pumpAll(tester, ended: true, permissions: {Permission.teams});
    await openCentre(tester);

    expect(find.text('Terminée'), findsOneWidget);
    expect(find.byKey(const Key('centre.start')), findsNothing);
    expect(find.byKey(const Key('centre.reopen')), findsNothing);
    expect(find.byKey(const Key('centre.newSector')), findsNothing);
  });

  testWidgets('should open « Nouveau secteur » with the centre picked', (
    tester,
  ) async {
    directory = FakeSectorDirectory();
    await pumpAll(tester);
    directory.centres = [csVillefranche];
    await openCentre(tester);

    await tapVisible(tester, const Key('centre.newSector'));

    expect(find.byType(CreateSectorScreen), findsOneWidget);
    expect(find.text('CS Villefranche'), findsOneWidget);
    expect(find.text('2026 (celle du CS)'), findsOneWidget);
  });

  testWidgets('should open a secteur of the list on Accueil', (tester) async {
    await pumpAll(tester);
    await openCentre(tester);

    await tapVisible(tester, const ValueKey('centre.sector.t49'));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(store.mySectors.current!.id, SectorId('t49'));
  });

  testWidgets('should say the page needs the network, then try again', (
    tester,
  ) async {
    await pumpAll(tester);
    directory.offline = true;
    await openCentre(tester);

    expect(
      find.text(
        'Pas de réseau : le centre de secours ne peut pas être affiché.',
      ),
      findsOneWidget,
    );

    directory.offline = false;
    await tester.tap(find.byKey(const Key('centre.retry')));
    await tester.pumpAndSettle();

    expect(find.text('Terminer 2026'), findsOneWidget);
  });

  testWidgets('should say the phone is no longer an admin\'s', (tester) async {
    await pumpAll(tester);
    directory.notAdmin = true;
    await openCentre(tester);

    expect(find.byKey(const Key('centre.notAdmin')), findsOneWidget);
    expect(find.byKey(const Key('centre.retry')), findsNothing);
  });
}
