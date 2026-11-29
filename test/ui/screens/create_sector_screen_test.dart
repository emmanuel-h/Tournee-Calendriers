import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/application/ports/commune_search.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/sector/sector_repository.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/ui/app.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';
import 'package:tournee_calendriers/ui/screens/home/home_screen.dart';
import 'package:tournee_calendriers/ui/screens/home/start_or_home.dart';
import 'package:tournee_calendriers/ui/screens/onboarding/create_sector_screen.dart';
import 'package:tournee_calendriers/ui/screens/onboarding/join_sector_screen.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_admin_status.dart';
import '../../support/fakes/fake_commune_search.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_phone_settings.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/fakes/fake_sector_repository.dart';
import '../../support/results.dart';
import '../support/app_overrides.dart';
import '../support/buttons.dart';
import '../support/clipboard.dart';
import '../support/large_text.dart';
import '../support/navigation.dart';

void main() {
  final csVillefrancheSurSaone = valueOf(
    RescueCentre.create('CS Villefranche-sur-Saône'),
  );
  final csGleize = valueOf(RescueCentre.create('CS Gleizé'));
  late FakeSectorDirectory directory;
  late FakeAdminStatus admins;
  late FakeSectorRepository sectors;
  late FakeMySectorsStore store;

  /// Opens « Nouveau secteur » over the start screen on Léa's phone,
  /// signed in, her name kept.
  Future<void> open(WidgetTester tester) async {
    sectors = FakeSectorRepository();
    store = FakeMySectorsStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakePhone(
          sectorDirectory: directory,
          admins: admins,
          sectors: sectors,
          mySectors: store,
          settings: FakePhoneSettings(memberName: nameOf('Léa')),
          account: FakeMemberAccount(signedInMember: MemberId('uid-lea')),
          communes: FakeCommuneSearch(
            answers: {
              'Villef': Ok([
                CommuneMatch(
                  commune: villefrancheCommune.commune,
                  postcodes: const ['69400'],
                  centre: villefrancheCommune.centre,
                ),
              ]),
              'Gleiz': Ok([
                CommuneMatch(
                  commune: gleizeCommune.commune,
                  postcodes: const ['69400'],
                  centre: gleizeCommune.centre,
                ),
              ]),
            },
          ),
        ),
        child: const TourneeApp(showGallery: false),
      ),
    );
    unawaitedPush(
      GoRouter.of(tester.element(find.byType(StartOrHome))),
      AppRoutes.create,
    );
    await tester.pumpAndSettle();
  }

  /// Picks the commune found for [typed] under « Ajouter une commune… ».
  Future<void> pickCommune(
    WidgetTester tester,
    String typed,
    String code,
  ) async {
    await tester.enterText(find.byKey(const Key('communes.field')), typed);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(ValueKey('communes.suggestion.$code')));
    await tester.pumpAndSettle();
  }

  /// Opens the sheet of « Centre de secours » and taps [key] in it.
  Future<void> pickInSheet(WidgetTester tester, Key key) async {
    await tester.tap(find.byKey(const Key('create.centre')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  /// Picks the CS Villefranche in the sheet, picks
  /// Villefranche-sur-Saône, then types 49.
  Future<void> fillIn(WidgetTester tester) async {
    await pickInSheet(tester, const ValueKey('create.centre.villefranche'));
    await pickCommune(tester, 'Villef', '69264');
    await tester.enterText(find.byKey(const Key('create.number')), '49');
    await tester.pumpAndSettle();
  }

  final createButton = find.byKey(const Key('create.create'));

  setUp(() {
    directory = FakeSectorDirectory()
      ..centres = [csGleize, csVillefranche, csVillefrancheSurSaone];
    // « Secteurs » in two CS of the three: nothing is picked at once.
    admins = FakeAdminStatus(
      phoneGrants: AdminGrants(
        centres: {
          csVillefranche.key: {Permission.sectors},
          csVillefrancheSurSaone.key: {Permission.sectors},
          csGleize.key: {Permission.teams},
        },
      ),
    );
  });

  testWidgets('should keep « Créer » off until a commune is picked, then '
      'create the secteur on the communes picked', (tester) async {
    await open(tester);
    await pickInSheet(tester, const ValueKey('create.centre.villefranche'));
    await tester.enterText(find.byKey(const Key('create.number')), '49');
    await tester.pumpAndSettle();
    expect(isEnabled(tester, createButton), isFalse);

    await pickCommune(tester, 'Villef', '69264');
    await pickCommune(tester, 'Gleiz', '69092');

    expect(find.text('Villefranche-sur-Saône (69400)'), findsOneWidget);
    expect(find.text('Gleizé (69400)'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('communes.field')))
          .controller!
          .text,
      '',
    );
    expect(isEnabled(tester, createButton), isTrue);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('create.commune.69264')),
        matching: find.byTooltip('Retirer Villefranche-sur-Saône'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Villefranche-sur-Saône (69400)'), findsNothing);

    await tapVisible(tester, createButton);
    await tester.pumpAndSettle();

    expect(sectors.added.single.communes, [gleizeCommune]);
  });

  testWidgets('should list only the centres with « Secteurs » in the sheet, '
      '✓ on the one picked, and no new centre for an admin', (tester) async {
    await open(tester);
    expect(find.text('Choisir un centre de secours'), findsOneWidget);
    expect(isEnabled(tester, createButton), isFalse);

    await pickInSheet(tester, const ValueKey('create.centre.villefranche'));
    expect(find.text('CS Villefranche'), findsOneWidget);
    await tester.tap(find.byKey(const Key('create.centre')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('create.centre.villefranche')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('create.centre.villefranche-sur-saone')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('create.centre.gleize')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('create.centre.villefranche')),
        matching: find.byKey(const Key('create.centre.picked')),
      ),
      findsOneWidget,
    );
    expect(
      find.text('Les centres où vous avez la permission « Secteurs ».'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('create.centre.new')), findsNothing);
    expect(find.text('SUPER ADMINISTRATEUR SEULEMENT'), findsNothing);
    // Nothing tells an admin a super admin exists (PLAN §5.23).
    expect(find.textContaining('super administrateur'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('create.centre.villefranche-sur-saone')),
    );
    await tester.pumpAndSettle();

    expect(find.text('CS Villefranche-sur-Saône'), findsOneWidget);
  });

  testWidgets('should pick the only centre at once and show its year, not '
      'to be changed', (tester) async {
    admins = FakeAdminStatus(phoneIsAdmin: true);
    directory.overviews = [
      SectorOverview(
        id: SectorId('s12'),
        number: valueOf(SectorNumber.create(12)),
        centre: csVillefranche,
        campaign: valueOf(CampaignYear.create(2027)),
        activeMembers: 3,
        pendingRequests: 0,
        callerIsActive: false,
      ),
    ];
    await open(tester);

    expect(find.text('CS Villefranche'), findsOneWidget);
    expect(find.text('2027 (celle du CS)'), findsOneWidget);
    expect(find.byKey(const Key('create.year')), findsNothing);

    await pickCommune(tester, 'Villef', '69264');
    await tester.enterText(find.byKey(const Key('create.number')), '49');
    await tester.pumpAndSettle();
    await tapVisible(tester, createButton);
    await tester.pumpAndSettle();

    expect(
      sectors.added.single.currentCampaign,
      valueOf(CampaignYear.create(2027)),
    );
  });

  testWidgets('should let the holder of « centres » type a new centre, say a '
      'known one exists, and create the secteur in the new one', (
    tester,
  ) async {
    admins = FakeAdminStatus(
      phoneGrants: AdminGrants(
        centres: {
          csVillefranche.key: {Permission.sectors},
          csVillefrancheSurSaone.key: {Permission.sectors},
        },
        global: {GlobalPermission.admins, GlobalPermission.centres},
      ),
    );
    await open(tester);
    await tester.tap(find.byKey(const Key('create.centre')));
    await tester.pumpAndSettle();
    expect(find.text('SUPER ADMINISTRATEUR SEULEMENT'), findsOneWidget);
    expect(
      find.textContaining('Un nouveau centre\u00a0: le super administrateur.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('create.centre.new')));
    await tester.pumpAndSettle();
    final add = find.byKey(const Key('create.newCentre.add'));
    bool addEnabled() => tester.widget<TextButton>(add).enabled;
    expect(addEnabled(), isFalse);

    await tester.enterText(
      find.byKey(const Key('create.newCentre.name')),
      'CIS Gleizé',
    );
    await tester.pumpAndSettle();
    expect(find.text('CS Gleizé existe déjà.'), findsOneWidget);
    expect(addEnabled(), isFalse);

    await tester.enterText(
      find.byKey(const Key('create.newCentre.name')),
      'A' * (RescueCentre.maxLength + 1),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nom limité à 80 caractères.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('create.newCentre.name')),
      ' CS  Anse ',
    );
    await tester.pumpAndSettle();
    expect(addEnabled(), isTrue);
    await tester.tap(add);
    await tester.pumpAndSettle();

    expect(find.text('CS Anse'), findsOneWidget);
    // A new CS has no year yet: typed.
    expect(find.byKey(const Key('create.year')), findsOneWidget);
    await pickCommune(tester, 'Villef', '69264');
    await tester.enterText(find.byKey(const Key('create.number')), '49');
    await tester.pumpAndSettle();
    await tapVisible(tester, createButton);
    await tester.pumpAndSettle();

    expect(
      sectors.added.single.centre,
      valueOf(RescueCentre.create('CS Anse')),
    );
  });

  testWidgets('should pick nothing when the new centre is cancelled', (
    tester,
  ) async {
    admins = FakeAdminStatus(
      phoneGrants: AdminGrants(global: {GlobalPermission.centres}),
    );
    await open(tester);
    await pickInSheet(tester, const Key('create.centre.new'));

    await tester.tap(find.byKey(const Key('create.newCentre.cancel')));
    await tester.pumpAndSettle();

    expect(find.text('Choisir un centre de secours'), findsOneWidget);
  });

  testWidgets('should say the centres cannot be listed offline and list them '
      'on « Réessayer »', (tester) async {
    directory.offline = true;
    await open(tester);

    expect(
      find.text('Pas de réseau : la liste ne peut pas être affichée.'),
      findsOneWidget,
    );
    directory.offline = false;
    await tester.tap(find.byKey(const Key('create.centresRetry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('create.centresOffline')), findsNothing);
    await pickInSheet(tester, const ValueKey('create.centre.villefranche'));
    expect(find.text('CS Villefranche'), findsOneWidget);
  });

  testWidgets(
    'should say the secteur exists, refuse « Créer » and offer to join '
    'when the number is taken in the centre',
    (tester) async {
      directory.taken.add((csVillefranche.key, number49));
      await open(tester);

      await fillIn(tester);

      expect(
        find.text('Le secteur 49 du CS Villefranche existe déjà.'),
        findsOneWidget,
      );
      expect(
        find.text(
          "Demandez le code ou le QR code à la personne qui l'a créée.",
        ),
        findsOneWidget,
      );
      expect(isEnabled(tester, createButton), isFalse);

      await tapVisible(tester, find.byKey(const Key('create.joinWithCode')));
      await tester.pumpAndSettle();

      expect(find.byType(JoinSectorScreen), findsOneWidget);
      expect(find.byType(CreateSectorScreen), findsNothing);
    },
  );

  testWidgets(
    'should let a free number be created once the taken one is changed',
    (tester) async {
      directory.taken.add((csVillefranche.key, number49));
      await open(tester);
      await fillIn(tester);

      await tester.enterText(find.byKey(const Key('create.number')), '48');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('create.taken')), findsNothing);
      expect(isEnabled(tester, createButton), isTrue);
    },
  );

  testWidgets('should say the phone is no longer an admin\'s and keep '
      '« Créer » off when the server refuses the creation', (tester) async {
    await open(tester);
    sectors.addFailure = AddSectorFailure.notAdmin;
    await fillIn(tester);

    await tapVisible(tester, createButton);
    await tester.pumpAndSettle();

    expect(find.text("Vous n'êtes plus administrateur."), findsOneWidget);
    expect(find.byKey(const Key('create.notAdmin')), findsOneWidget);
    expect(isEnabled(tester, createButton), isFalse);
    expect(store.saves, isEmpty);
  });

  testWidgets('should say nothing exists when the number is free', (
    tester,
  ) async {
    await open(tester);

    await fillIn(tester);

    expect(find.byKey(const Key('create.taken')), findsNothing);
    expect(find.byKey(const Key('create.joinWithCode')), findsNothing);
    expect(isEnabled(tester, createButton), isTrue);
  });

  testWidgets(
    'should show the code and its QR code once created, then open the '
    'start screen on the new secteur',
    (tester) async {
      await open(tester);
      await fillIn(tester);

      await tapVisible(tester, createButton);
      await tester.pumpAndSettle();

      expect(
        find.text(
          "Secteur 49 · CS Villefranche est prêt. Montrez ce code à l'équipe.",
        ),
        findsOneWidget,
      );
      expect(find.text('234-567'), findsOneWidget);
      expect(
        find.bySemanticsLabel('QR code du secteur, code 234-567'),
        findsOneWidget,
      );
      expect(sectors.added.single.number, number49);

      // Built only once scrolled to: the code card fills the screen.
      await tapVisible(tester, find.byKey(const Key('create.continue')));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Secteur 49 · 2026'), findsOneWidget);
    },
  );

  testWidgets('should put the code on the clipboard and say so when the '
      'copy button is tapped', (tester) async {
    await open(tester);
    await fillIn(tester);
    await tapVisible(tester, createButton);
    await tester.pumpAndSettle();
    final clipboard = FakeClipboard.install(tester);

    final copy = find.byTooltip('Copier le code');
    expect(copy, findsOneWidget);
    expect(tester.getSize(find.byKey(const Key('create.copy'))).height, 48);
    // Under the form: scrolled to first, so the tap lands on it.
    await tester.ensureVisible(copy);
    await tester.pumpAndSettle();
    await tester.tap(copy);
    await tester.pumpAndSettle();

    expect(clipboard.text, '234-567');
    expect(find.text('Code copié'), findsOneWidget);
  });

  testWidgets('should say the number is no secteur number', (tester) async {
    await open(tester);

    await tester.enterText(find.byKey(const Key('create.number')), '0');
    await tester.pumpAndSettle();

    expect(find.text('Un numéro de 1 à 9999.'), findsOneWidget);
  });

  group('at 200 % text', () {
    setUpAll(loadAppFonts);

    testWidgets('should show « Nouveau secteur » with no overflow when the '
        'text is twice as large', (tester) async {
      useLargeText(tester);

      await open(tester);

      expect(find.byType(CreateSectorScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('should label every control and make it 48 dp at least', (
    tester,
  ) async {
    await open(tester);

    await expectAccessibleControls(tester);
  });
}
