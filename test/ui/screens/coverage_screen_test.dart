// The Couverture of a CS (PLAN §5.22, mockups Centre, Couverture,
// CoverageGap, CoverageOutside): COUVERTURE on the CS page, the gaps and
// overlaps, a gap set aside « Hors CS » from its sheet, and « Rétablir ».
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/application/ports/address_directory.dart';
import 'package:tournee_calendriers/application/ports/centre_streets.dart';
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
import 'package:tournee_calendriers/domain/street/visit_status.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';
import 'package:tournee_calendriers/ui/app.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_screen.dart';
import 'package:tournee_calendriers/ui/screens/coverage/outside_screen.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_address_directory.dart';
import '../../support/fakes/fake_admin_status.dart';
import '../../support/fakes/fake_campaign_store.dart';
import '../../support/fakes/fake_centre_streets.dart';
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
  late FakeCentreStreets centreStreets;

  /// Sam's phone, holding [permissions] in the CS Villefranche, on its CS
  /// page: the 49 holds Rue Nationale whole and Rue Gambetta up to 29, the
  /// 50 Rue Nationale whole too; Chemin des Vignes is set aside by Léa.
  Future<void> pumpCentre(
    WidgetTester tester, {
    Set<Permission>? permissions,
    Map<String, Result<CommuneStreets, AddressDirectoryFailure>>? communes,
    Map<BanStreetId, Result<StreetNumbers, AddressDirectoryFailure>>? numbers,
  }) async {
    directory = FakeSectorDirectory()
      ..overviews = [_overview('t49', 49), _overview('t50', 50)];
    final held49 = [
      _street('nationale', 'Rue Nationale', _nationale, StreetPart.whole),
      _street(
        'gambetta',
        'Rue Gambetta',
        _gambetta,
        part(odd: valueOf(SidePart.range(1, 29)), even: SidePart.all),
      ),
    ];
    final held50 = [
      _street('nationale', 'Rue Nationale', _nationale, StreetPart.whole),
    ];
    final campaigns = FakeCampaignStore()
      ..streets[(SectorId('t49'), _year)] = held49
      ..streets[(SectorId('t50'), _year)] = held50;
    centreStreets = FakeCentreStreets();
    for (final street in held49) {
      centreStreets.hold('t49', street);
    }
    for (final street in held50) {
      centreStreets.hold('t50', street);
    }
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
        _tilleuls: _numbers(_tilleuls, 'Impasse des Tilleuls', [
          for (var n = 1; n <= 6; n++) n,
        ]),
        ...?numbers,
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
          centreStreets: centreStreets,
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

  group('organising the CS (#178)', () {
    Future<void> openGap(WidgetTester tester, String banId) async {
      await openCoverage(tester);
      await tapVisible(
        tester,
        find.byKey(ValueKey('coverage.gap.$banId.actions')),
      );
    }

    testWidgets('should add a gap to the secteur chosen in its sheet', (
      tester,
    ) async {
      await pumpCentre(tester);
      await openGap(tester, '69264_0400');

      expect(find.text('+ Ajouter au secteur 49'), findsOneWidget);
      expect(find.text('+ Ajouter au secteur 50'), findsOneWidget);
      expect(find.text('Ajouter une partie…'), findsOneWidget);
      expect(find.text('Choisir les numéros, puis le secteur'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('coverage.addTo.50')));
      await tester.pumpAndSettle();

      expect(centreStreets.calls, ['add t50 street-1']);
      expect(centreStreets.streetOf('t50', 'street-1')!.part, StreetPart.whole);
      expect(
        find.text('Impasse des Tilleuls ajoutée au secteur 50.'),
        findsOneWidget,
      );
    });

    testWidgets('should add a part chosen on « Partie de la rue » to the '
        'secteur picked after', (tester) async {
      await pumpCentre(tester);
      await openGap(tester, '69264_0400');

      await tester.tap(find.byKey(const Key('coverage.addPart')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('part.sides.odd')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('part.nothing')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('part.validate')));
      await tester.pumpAndSettle();

      expect(find.text('Ajouter tous les pairs'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('coverage.partTo.49')));
      await tester.pumpAndSettle();

      expect(centreStreets.calls, ['add t49 street-1']);
      expect(
        centreStreets.streetOf('t49', 'street-1')!.part,
        part(odd: SidePart.none, even: SidePart.all),
      );
    });

    testWidgets('should say why the numbers of a gap could not be read', (
      tester,
    ) async {
      await pumpCentre(
        tester,
        numbers: {_tilleuls: const Err(AddressDirectoryFailure.noNetwork)},
      );
      await openGap(tester, '69264_0400');

      await tester.tap(find.byKey(const Key('coverage.addPart')));
      await tester.pumpAndSettle();

      expect(
        find.text('Pas de réseau. Réessayez une fois connecté.'),
        findsOneWidget,
      );
      expect(centreStreets.calls, isEmpty);
    });

    testWidgets('should say the secteur holds another part of the street', (
      tester,
    ) async {
      await pumpCentre(tester);
      centreStreets.hold(
        't50',
        _street(
          'gambetta-50',
          'Rue Gambetta',
          _gambetta,
          part(odd: valueOf(SidePart.range(1, 1)), even: SidePart.none),
        ),
      );
      await openGap(tester, '69264_0200');

      await tester.tap(find.byKey(const ValueKey('coverage.addTo.50')));
      await tester.pumpAndSettle();

      expect(
        find.text('Le secteur 50 a déjà cette rue\u00a0: modifiez sa partie.'),
        findsOneWidget,
      );
      expect(centreStreets.calls, isEmpty);
    });

    testWidgets('should move a street of an overlap to the other secteur', (
      tester,
    ) async {
      await pumpCentre(tester);
      await openCoverage(tester);

      await tapVisible(
        tester,
        find.byKey(const ValueKey('coverage.overlap.69264_0300')),
      );
      expect(find.text('N° 1–40 dans deux secteurs'), findsOneWidget);
      expect(find.text('SECTEUR 49 · TOUTE LA RUE · 1 NUMÉRO'), findsOneWidget);
      expect(find.text('SECTEUR 50 · TOUTE LA RUE · 1 NUMÉRO'), findsOneWidget);
      expect(find.text('Retirer du secteur 49'), findsOneWidget);
      expect(find.text('Retirer du secteur 50'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('coverage.move.49.nationale')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('coverage.move.49.nationale.49')),
        findsNothing,
      );
      await tester.tap(
        find.byKey(const ValueKey('coverage.move.49.nationale.50')),
      );
      await tester.pumpAndSettle();

      expect(centreStreets.calls, ['move t49/nationale → t50 nationale']);
      expect(
        find.text('Rue Nationale déplacée vers le secteur 50.'),
        findsOneWidget,
      );
    });

    testWidgets('should fold the secteurs away again', (tester) async {
      await pumpCentre(tester);
      await openCoverage(tester);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('coverage.overlap.69264_0300')),
      );

      await tester.tap(
        find.byKey(const ValueKey('coverage.move.49.nationale')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('coverage.move.49.nationale')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('coverage.move.49.nationale.50')),
        findsNothing,
      );
    });

    testWidgets('should remove a street from its secteur once confirmed', (
      tester,
    ) async {
      await pumpCentre(tester);
      await openCoverage(tester);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('coverage.overlap.69264_0300')),
      );

      await tester.tap(
        find.byKey(const ValueKey('coverage.remove.50.nationale')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Retirer Rue Nationale du secteur 50 ?'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Elle part dans la Corbeille du secteur 50 (30 jours) et redevient '
          '« sans secteur » dans Couverture.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Retirer'));
      await tester.pumpAndSettle();

      expect(centreStreets.calls, ['save t50 nationale StreetDeleted']);
      expect(find.text('Rue Nationale retirée du secteur 50.'), findsOneWidget);
    });

    testWidgets('should remove nothing when the confirmation is cancelled', (
      tester,
    ) async {
      await pumpCentre(tester);
      await openCoverage(tester);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('coverage.overlap.69264_0300')),
      );
      await tester.tap(
        find.byKey(const ValueKey('coverage.remove.50.nationale')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();

      expect(centreStreets.calls, isEmpty);
    });

    testWidgets('should change the part of a street, asking first when marks '
        'leave', (tester) async {
      await pumpCentre(tester);
      centreStreets.hold(
        't49',
        valueOf(
          _street(
            'nationale',
            'Rue Nationale',
            _nationale,
            StreetPart.whole,
          ).markHouse(
            HouseNumber.plain(1),
            VisitStatus.done,
            by: leaId,
            at: DateTime.utc(2026, 11, 2),
          ),
        ).$1,
      );
      await openCoverage(tester);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('coverage.overlap.69264_0300')),
      );

      await tester.tap(
        find.byKey(const ValueKey('coverage.part.49.nationale')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('part.nothing')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('part.validate')));
      await tester.pumpAndSettle();

      expect(find.text('Changer la partie de la rue ?'), findsOneWidget);
      await tester.tap(find.text('Changer'));
      await tester.pumpAndSettle();

      expect(centreStreets.calls, ['save t49 nationale StreetPartChanged']);
    });

    testWidgets('should say why the part could not be read', (tester) async {
      await pumpCentre(tester);
      await openCoverage(tester);
      await tapVisible(
        tester,
        find.byKey(const ValueKey('coverage.overlap.69264_0300')),
      );
      centreStreets.readFailure = CentreStreetsFailure.notAllowed;

      await tester.tap(
        find.byKey(const ValueKey('coverage.part.49.nationale')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Vous n\'avez plus la permission « Rues » dans ce centre.'),
        findsOneWidget,
      );
    });

    testWidgets('should list the streets in a secteur, search them and act on '
        'one', (tester) async {
      await pumpCentre(tester);
      await openCoverage(tester);

      await tester.scrollUntilVisible(
        find.byKey(const Key('coverage.held')),
        200,
      );
      expect(find.text('Rues dans un secteur (3)'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('coverage.held')));

      expect(find.text('CS Villefranche · 3 rues'), findsOneWidget);
      expect(find.text('SECTEUR 49 (2)'), findsOneWidget);
      expect(find.text('SECTEUR 50 (1)'), findsOneWidget);
      expect(find.text('Impairs 1–29 · tous les pairs'), findsOneWidget);
      expect(find.text('Toute la rue · 1 numéro'), findsNWidgets(2));

      await tester.enterText(find.byKey(const Key('held.search')), 'gamb');
      await tester.pumpAndSettle();
      expect(find.text('SECTEUR 50 (1)'), findsNothing);
      expect(find.text('Rue Gambetta'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('held.search')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Aucune rue ne correspond.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('held.search')), '');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Que faire de Rue Gambetta'));
      await tester.pumpAndSettle();

      expect(
        find.text('Secteur 49 · impairs 1–29 · tous les pairs'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('coverage.move.49.gambetta')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('coverage.move.49.gambetta.50')),
      );
      await tester.pumpAndSettle();

      expect(centreStreets.calls, ['move t49/gambetta → t50 gambetta']);
      expect(
        find.text('Rue Gambetta déplacée vers le secteur 50.'),
        findsOneWidget,
      );
    });

    testWidgets('should say the street changed meanwhile', (tester) async {
      await pumpCentre(tester);
      await openCoverage(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('coverage.held')),
        200,
      );
      await tapVisible(tester, find.byKey(const Key('coverage.held')));
      centreStreets.streets[SectorId('t49')]!.remove(StreetId('gambetta'));

      await tester.tap(find.byTooltip('Que faire de Rue Gambetta'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('coverage.move.49.gambetta')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('coverage.move.49.gambetta.50')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('La rue a changé entre-temps : la couverture est à jour.'),
        findsOneWidget,
      );
    });
  });
}
