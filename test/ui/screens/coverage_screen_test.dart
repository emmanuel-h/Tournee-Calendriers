// The Couverture of a CS (PLAN §5.22, mockups Centre, Couverture,
// CoverageGap, CoverageOutside): COUVERTURE on the CS page, the gaps and
// overlaps, a gap set aside « Hors CS » from its sheet, and « Rétablir ».
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/application/ports/address_directory.dart';
import 'package:tournee_calendriers/application/ports/outside_streets.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';
import 'package:tournee_calendriers/ui/app.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_screen.dart';
import 'package:tournee_calendriers/ui/screens/coverage/outside_screen.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_address_directory.dart';
import '../../support/fakes/fake_admin_status.dart';
import '../../support/fakes/fake_campaign_store.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_outside_streets.dart';
import '../../support/fakes/fake_phone_settings.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/fakes/fake_sector_repository.dart';
import '../../support/results.dart';
import '../../support/street_fixtures.dart' show part;
import '../support/app_overrides.dart';
import '../support/navigation.dart';

final _year = valueOf(CampaignYear.create(2026));
final _villefranche = villefrancheCommune.commune;
StreetName _name(String text) => valueOf(StreetName.create(text));

final _pasteur = BanStreetId('69264_0100');
final _gambetta = BanStreetId('69264_0200');
final _nationale = BanStreetId('69264_0300');
final _tilleuls = BanStreetId('69264_0400');
final _lavoir = BanStreetId('69264_0500');
final _vignes = BanStreetId('69264_0600');

SectorOverview _overview(String id, int number) => SectorOverview(
  id: SectorId(id),
  number: valueOf(SectorNumber.create(number)),
  centre: csVillefranche,
  campaign: _year,
  activeMembers: 3,
  pendingRequests: 0,
  callerIsActive: false,
  communes: [_villefranche],
);

Street _street(String id, String name, BanStreetId banId, StreetPart held) =>
    valueOf(
      Street.create(
        id: StreetId(id),
        name: name,
        commune: _villefranche,
        banId: banId,
        part: held,
        houses: [House(number: HouseNumber.plain(1))],
      ),
    );

DirectoryStreet _ban(BanStreetId id, String name, int count) =>
    DirectoryStreet(id: id, name: _name(name), numberCount: count);

Result<StreetNumbers, AddressDirectoryFailure> _numbers(
  BanStreetId id,
  String name,
  Iterable<int> numbers,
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

void main() {
  late FakeSectorDirectory directory;
  late FakeAddressDirectory addresses;
  late FakeOutsideStreets outside;

  /// Sam's phone, holding [permissions] in the CS Villefranche, on its CS
  /// page: the 49 holds Rue Nationale whole and Rue Gambetta up to 29, the
  /// 50 Rue Nationale whole too; Chemin des Vignes is set aside by Léa.
  Future<void> pumpCentre(
    WidgetTester tester, {
    Set<Permission>? permissions,
    Map<String, Result<CommuneStreets, AddressDirectoryFailure>>? communes,
  }) async {
    directory = FakeSectorDirectory()
      ..overviews = [_overview('t49', 49), _overview('t50', 50)];
    final campaigns = FakeCampaignStore()
      ..streets[(SectorId('t49'), _year)] = [
        _street('nationale', 'Rue Nationale', _nationale, StreetPart.whole),
        _street(
          'gambetta',
          'Rue Gambetta',
          _gambetta,
          part(odd: valueOf(SidePart.range(1, 29)), even: SidePart.all),
        ),
      ]
      ..streets[(SectorId('t50'), _year)] = [
        _street('nationale', 'Rue Nationale', _nationale, StreetPart.whole),
      ];
    addresses = FakeAddressDirectory(
      communes:
          communes ??
          {
            '69264': Ok(
              CommuneStreets(
                commune: _villefranche,
                streets: [
                  _ban(_pasteur, 'Rue Pasteur', 22),
                  _ban(_gambetta, 'Rue Gambetta', 30),
                  _ban(_nationale, 'Rue Nationale', 40),
                  _ban(_tilleuls, 'Impasse des Tilleuls', 6),
                  _ban(_lavoir, 'Chemin du Lavoir', 1),
                  _ban(_vignes, 'Chemin des Vignes', 4),
                ],
                skippedStreets: 0,
              ),
            ),
          },
      streets: {
        _gambetta: _numbers(_gambetta, 'Rue Gambetta', [
          for (var n = 1; n <= 46; n++) n,
        ]),
        _nationale: _numbers(_nationale, 'Rue Nationale', [
          for (var n = 1; n <= 40; n++) n,
        ]),
      },
    );
    outside = FakeOutsideStreets()
      ..stored[csVillefranche.key] = [
        OutsideStreet(
          id: _vignes,
          name: _name('Chemin des Vignes'),
          commune: 'Villefranche-sur-Saône',
          setBy: MemberId('uid-lea'),
          setAt: DateTime(2026, 12, 12, 10),
          setByName: nameOf('Léa'),
        ),
      ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakePhone(
          sectorDirectory: directory,
          campaigns: campaigns,
          directory: addresses,
          outside: outside,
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
    await tester.tap(
      find.byKey(const ValueKey('allSectors.centre.villefranche')),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openCoverage(WidgetTester tester) =>
      tapVisible(tester, find.byKey(const Key('centre.coverage.gaps')));

  testWidgets('should sum the Couverture up on the CS page', (tester) async {
    await pumpCentre(tester);

    expect(find.text('COUVERTURE · VILLEFRANCHE-SUR-SAÔNE'), findsOneWidget);
    expect(find.text('4 rues sans secteur'), findsOneWidget);
    expect(find.text('6 rues · 2 dans un secteur'), findsOneWidget);
    expect(find.text('1 chevauchement'), findsOneWidget);
    expect(find.text('des numéros dans deux secteurs'), findsOneWidget);
    expect(find.byKey(const Key('centre.coverage.covered')), findsNothing);
  });

  testWidgets('should say everything is covered', (tester) async {
    await pumpCentre(
      tester,
      communes: {
        '69264': Ok(
          CommuneStreets(
            commune: _villefranche,
            streets: [_ban(_vignes, 'Chemin des Vignes', 4)],
            skippedStreets: 0,
          ),
        ),
      },
    );

    expect(find.text('Tout est couvert'), findsOneWidget);
    expect(find.text('1 rue · 0 dans un secteur'), findsOneWidget);
    expect(find.byKey(const Key('centre.coverage.gaps')), findsNothing);
    expect(find.byKey(const Key('centre.coverage.overlaps')), findsNothing);

    await tapVisible(tester, find.byKey(const Key('centre.coverage.covered')));
    expect(find.byType(CoverageScreen), findsOneWidget);
  });

  testWidgets('should show no COUVERTURE without « Rues »', (tester) async {
    await pumpCentre(tester, permissions: {Permission.campaign});

    expect(find.textContaining('COUVERTURE'), findsNothing);
    expect(addresses.communesAsked, isEmpty);
  });

  testWidgets('should say the BAN is not reachable, then try again', (
    tester,
  ) async {
    await pumpCentre(
      tester,
      communes: {'69264': const Err(AddressDirectoryFailure.noNetwork)},
    );

    expect(
      find.text(
        'Pas de réseau\u00a0: la couverture ne peut pas être calculée.',
      ),
      findsOneWidget,
    );

    await tapVisible(tester, find.byKey(const Key('centre.coverage.retry')));

    expect(addresses.communesAsked, ['69264', '69264']);
  });

  testWidgets('should show the commune, the gaps, three first, and the '
      'overlaps', (tester) async {
    await pumpCentre(tester);
    await openCoverage(tester);

    expect(find.byType(CoverageScreen), findsOneWidget);
    expect(find.text('CS Villefranche · campagne 2026'), findsOneWidget);
    expect(find.text('6 rues · 2 dans un secteur · 1 hors CS'), findsOneWidget);
    expect(find.text('SANS SECTEUR (4)'), findsOneWidget);
    expect(find.text('Chemin du Lavoir'), findsOneWidget);
    expect(find.text('Toute la rue · 1 numéro'), findsOneWidget);
    expect(find.text('Impairs 31–45 · 8 numéros'), findsOneWidget);
    expect(find.text('Impasse des Tilleuls'), findsOneWidget);
    expect(find.text('Rue Pasteur'), findsNothing);
    expect(find.text('Voir l\'autre'), findsOneWidget);
    expect(find.text('CHEVAUCHEMENTS (1)'), findsOneWidget);
    expect(find.text('N° 1–40 · Secteur 49 et Secteur 50'), findsOneWidget);
    expect(find.text('Hors CS (1)'), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('coverage.seeMore')));

    expect(find.text('Rue Pasteur'), findsOneWidget);
    expect(find.text('Toute la rue · 22 numéros'), findsOneWidget);
    expect(find.byKey(const Key('coverage.seeMore')), findsNothing);
  });

  testWidgets('should set a gap aside from its sheet, then put it back '
      'from « Hors CS »', (tester) async {
    await pumpCentre(tester);
    await openCoverage(tester);

    await tapVisible(
      tester,
      find.bySemanticsLabel('Que faire de Impasse des Tilleuls'),
    );
    expect(
      find.text('Sans secteur · toute la rue · 6 numéros'),
      findsOneWidget,
    );
    expect(
      find.text('Ne plus la signaler (un autre CS, personne n\'y habite)'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('coverage.setAside')));
    await tester.pumpAndSettle();

    expect(
      outside.calls,
      contains(
        'setAside villefranche 69264_0400 Impasse des Tilleuls '
        'Villefranche-sur-Saône by uid-sam',
      ),
    );
    expect(find.text('SANS SECTEUR (3)'), findsOneWidget);
    expect(find.text('Hors CS (2)'), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('coverage.outside')));

    expect(find.byType(OutsideScreen), findsOneWidget);
    expect(
      find.text('CS Villefranche · plus signalées dans Couverture'),
      findsOneWidget,
    );
    expect(find.textContaining('par vous, le '), findsOneWidget);
    expect(
      find.text('Villefranche-sur-Saône · par Léa, le 12 déc.'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Rétablir Chemin des Vignes'));
    await tester.pumpAndSettle();

    expect(outside.calls.last, 'restore villefranche 69264_0600');
    expect(find.text('Chemin des Vignes'), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('SANS SECTEUR (4)'), findsOneWidget);
  });

  testWidgets('should keep the gap and say why it could not be set aside', (
    tester,
  ) async {
    await pumpCentre(tester);
    await openCoverage(tester);
    outside.writeFailure = OutsideFailure.notAllowed;

    await tapVisible(
      tester,
      find.byKey(const ValueKey('coverage.gap.69264_0400')),
    );
    await tester.tap(find.byKey(const Key('coverage.setAside')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Vous n\'avez plus la permission «\u00a0Rues\u00a0» dans ce centre.',
      ),
      findsOneWidget,
    );
    expect(find.text('SANS SECTEUR (4)'), findsOneWidget);
  });

  testWidgets('should say why a street could not be put back', (tester) async {
    await pumpCentre(tester);
    await openCoverage(tester);
    await tapVisible(tester, find.byKey(const Key('coverage.outside')));
    outside.writeFailure = OutsideFailure.noNetwork;

    await tester.tap(find.bySemanticsLabel('Rétablir Chemin des Vignes'));
    await tester.pumpAndSettle();

    expect(
      find.text('Pas de réseau. Réessayez une fois connecté.'),
      findsOneWidget,
    );
    expect(find.text('Chemin des Vignes'), findsOneWidget);
  });
}
