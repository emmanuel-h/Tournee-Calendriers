// Instrumented admin flows (PLAN §5.12, §5.22, §5.23, §11), run inside the real app
// on the
// Android emulator against the LOCAL Firebase emulators (Auth + Firestore with
// the real `firebase/firestore.rules`), never the real project:
//
//   tool/admin_e2e.sh
//
// The script starts the emulators, runs this file, and stops them. Run
// alone (`flutter test integration_test/admin_test.dart`) without the
// emulators, it fails at once: nothing answers on 10.0.2.2.
//
// Why emulators: an admin is an `admins/{uid}` document (its CS grants, and
// the global permissions only the console writes), and the app gets a new
// anonymous uid at each install. Here the test plays the console: it writes
// and removes `admins/{uid}` itself, bypassing the rules (« Bearer owner »,
// which only the emulator accepts).
//
// Each file of `integration_test/` runs in its own app process, so this one
// can point Firebase at the emulators without touching `app_test.dart`.
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tournee_calendriers/application/ports/address_directory.dart';
import 'package:tournee_calendriers/application/ports/commune_search.dart';
import 'package:tournee_calendriers/bootstrap/bootstrap.dart';
import 'package:tournee_calendriers/bootstrap/firebase.dart';
import 'package:tournee_calendriers/bootstrap/firebase_options.dart';
import 'package:tournee_calendriers/domain/shared/commune.dart';
import 'package:tournee_calendriers/domain/shared/geo_point.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street/street_shape.dart';

import '../test/support/fakes/fake_address_directory.dart';
import '../test/support/fakes/fake_commune_search.dart';
import '../test/support/fakes/fake_street_shapes.dart';

/// The value of [result], which the test data guarantees.
T _ok<T, F>(Result<T, F> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => throw StateError('$failure'),
};

final _villefranche = _ok(
  Commune.create(inseeCode: '69264', name: 'Villefranche-sur-Saône'),
);
final _villefrancheCentre = _ok(
  GeoPoint.create(latitude: 45.9837, longitude: 4.726),
);

/// The number [n] of Rue Pasteur on the map, the numbers going east.
GeoPoint _pasteurAt(int n) =>
    _ok(GeoPoint.create(latitude: 45.9837, longitude: 4.726 + n * 0.0002));

/// How the Android emulator reaches the computer it runs on, where the
/// Firebase emulators listen (`firebase/firebase.json`).
const _host = '10.0.2.2';
const _authPort = 9099;
const _firestorePort = 8080;

/// The project the app's options name. The emulators run with
/// `singleProjectMode: false`, so they serve it like any other project id,
/// with the same rules; nothing reaches the real one.
String get _project => Firebase.app().options.projectId;

/// The Firestore emulator's REST API for the document at [path], as the
/// project owner: the security rules are bypassed, as the console does.
Future<int> _asOwner(String method, String path, [Object? body]) async {
  final client = HttpClient();
  try {
    final request = await client.openUrl(
      method,
      Uri.parse(
        'http://$_host:$_firestorePort/v1/projects/$_project'
        '/databases/(default)/documents/$path',
      ),
    );
    request.headers
      ..set(HttpHeaders.authorizationHeader, 'Bearer owner')
      ..contentType = ContentType.json;
    if (body != null) request.write(jsonEncode(body));
    final response = await request.close();
    final status = response.statusCode;
    await response.drain<void>();
    return status;
  } finally {
    client.close();
  }
}

/// Writes the document at [path] with [fields] in the REST API's typed
/// form (`{'stringValue': 'Léa'}`), as the owner.
Future<void> _put(String path, Map<String, Object?> fields) async {
  final status = await _asOwner('PATCH', path, {'fields': fields});
  expect(status, 200, reason: 'writing $path on the emulator');
}

/// The JSON of the documents of the collection at [path], as the owner.
Future<String> _get(String path) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(
      Uri.parse(
        'http://$_host:$_firestorePort/v1/projects/$_project'
        '/databases/(default)/documents/$path',
      ),
    );
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer owner');
    final response = await request.close();
    expect(response.statusCode, 200, reason: 'reading $path');
    return await response.transform(utf8.decoder).join();
  } finally {
    client.close();
  }
}

Map<String, Object?> _text(String value) => {'stringValue': value};
Map<String, Object?> _int(int value) => {'integerValue': '$value'};
Map<String, Object?> _time(String value) => {'timestampValue': value};
Map<String, Object?> _texts(List<String> values) => {
  'arrayValue': {
    'values': [for (final value in values) _text(value)],
  },
};
Map<String, Object?> _map(Map<String, Object?> fields) => {
  'mapValue': {'fields': fields},
};

/// The four permissions an admin may hold in a CS (PLAN §5.23).
final _allPermissions = _texts(['campaign', 'sectors', 'teams', 'streets']);

/// Secteur 12 of the CS Villefranche, created by Léa, who is its only
/// member: one the admin on the phone is not in. Its centre is then known
/// to « Nouveau secteur ». Shaped as the Firestore
/// mappers write it (PLAN §6.2).
Future<void> _seedSector12() async {
  const id = 'e2eSector12';
  const at = '2026-10-01T08:00:00Z';
  await _put('sectors/$id', {
    'number': _int(12),
    'centreKey': _text('villefranche'),
    'centreName': _text('CS Villefranche'),
    'joinCode': _text('K7P2QX'),
    'createdBy': _text('uidLea'),
    'createdAt': _time(at),
    'currentCampaign': _int(2026),
  });
  await _put('sectors/$id/members/uidLea', {
    'displayName': _text('Léa'),
    'status': _text('active'),
    'requestedAt': _time(at),
    'acceptedBy': _text('uidLea'),
    'acceptedAt': _time(at),
  });
  // Its year, as « Nouveau secteur » writes it: what « Terminer » ends.
  await _put('sectors/$id/campaigns/2026', {
    'startedAt': _time(at),
    'previousYear': {'nullValue': null},
  });
  await _put('rescueCentres/villefranche', {'name': _text('CS Villefranche')});
  await _put('sectorKeys/villefranche_12', {'sectorId': _text(id)});
  await _put('joinCodes/K7P2QX', {
    'sectorId': _text(id),
    'number': _int(12),
    'centreName': _text('CS Villefranche'),
    'campaign': _int(2026),
  });
}

/// Pumps frames until [finder] finds something: the emulators answer in
/// real time, not in the test's fake time. Fails after [timeout].
Future<void> _waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) fail('Nothing found for $finder');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
}

/// Pumps frames until [finder] finds nothing any more. Fails after
/// [timeout].
Future<void> _waitGone(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (finder.evaluate().isNotEmpty) {
    if (DateTime.now().isAfter(end)) fail('Still found: $finder');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
}

/// Taps [key] once it is in sight.
Future<void> _tap(WidgetTester tester, Key key) async {
  final button = find.byKey(key);
  await _waitFor(tester, button);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Firebase is connected here, before the app does it: `startFirebase`
    // then finds it connected and skips App Check, which only the real
    // project knows (the emulators do not ask for it).
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Both must come before anything asks Auth or Firestore anything.
    await FirebaseAuth.instance.useAuthEmulator(_host, _authPort);
    offlineFirestore().useFirestoreEmulator(_host, _firestorePort);
    // Nothing kept from an earlier run (an account, a cached document)
    // may leak into this one.
    await offlineFirestore().clearPersistence();
    await FirebaseAuth.instance.signOut();
  });

  // The next start of the app (`app_test.dart`, the developer) signs in
  // again on the real project rather than reusing the emulator's account.
  tearDownAll(() => FirebaseAuth.instance.signOut());

  testWidgets(
    'should let an admin of the CS create a secteur in it, visit and join '
    'another one, end the CS\'s year, set a street aside from its '
    'Couverture and put it back, add it to a secteur and move it to '
    'another, and start the next; give the super '
    'admin no power over secteurs, but let them add an admin and remove '
    'them, and create a new CS with its first secteur; and offer nothing '
    'once admins/{uid} is removed',
    (tester) async {
      final storage = await Directory.systemTemp.createTemp('admin_flow');
      addTearDown(() => storage.delete(recursive: true));

      // geo.api.gouv.fr played by a fake: the commune of « Nouveau
      // secteur » needs no network outside the emulators.
      await bootstrap(
        storage: storage,
        // The BAN played by a fake too: Villefranche has one street, in no
        // secteur, for the Couverture (#177).
        addressDirectory: FakeAddressDirectory(
          communes: {
            '69264': Ok(
              CommuneStreets(
                commune: _villefranche,
                streets: [
                  DirectoryStreet(
                    id: BanStreetId('69264_0100'),
                    name: _ok(StreetName.create('Rue Pasteur')),
                    numberCount: 22,
                  ),
                ],
                skippedStreets: 0,
              ),
            ),
          },
          // Its numbers, added to a secteur from the Couverture (#178).
          streets: {
            BanStreetId('69264_0100'): Ok(
              StreetNumbers(
                id: BanStreetId('69264_0100'),
                name: _ok(StreetName.create('Rue Pasteur')),
                commune: _villefranche,
                numbers: [
                  for (var n = 1; n <= 5; n++)
                    DirectoryNumber(
                      number: HouseNumber.plain(n),
                      position: _pasteurAt(n),
                    ),
                ],
                invalidNumbers: 0,
                duplicateNumbers: 0,
              ),
            ),
          },
        ),
        // Its road, stored with the street when it is added (#196).
        streetShapes: FakeStreetShapes(
          Ok(
            StreetShape([
              [_pasteurAt(0), _pasteurAt(6)],
            ]),
          ),
        ),
        communeSearch: FakeCommuneSearch(
          answers: {
            'Villef': Ok([
              CommuneMatch(
                commune: _villefranche,
                postcodes: const ['69400'],
                centre: _villefrancheCentre,
              ),
            ]),
          },
        ),
      );
      await tester.pumpAndSettle();
      // The anonymous sign-in runs in the background, against the Auth
      // emulator.
      final end = DateTime.now().add(const Duration(seconds: 20));
      while (FirebaseAuth.instance.currentUser == null) {
        if (DateTime.now().isAfter(end)) fail('No sign-in on the emulator');
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      final uid = FirebaseAuth.instance.currentUser!.uid;

      // The super admin makes the phone an admin of the CS Villefranche,
      // with every permission: « Bienvenue » offers « Créer un secteur ».
      await _put('admins/$uid', {
        'name': _text('Sam'),
        'addedAt': _time('2026-11-20T08:00:00Z'),
        'addedBy': _text('uidManu'),
        'updatedAt': _time('2026-11-20T08:00:00Z'),
        'centres': _map({'villefranche': _allPermissions}),
      });
      await _seedSector12();
      // A secteur 50 of the CS holds the 1 and the 3 of Rue Pasteur, as far
      // as the shared index says: what « Partie de la rue » hatches (#195).
      await _put('streetParts/69264_0100', {
        'sector': _text('e2eSector50'),
        'parts': _map({
          'e2eSector50': _map({
            'number': _int(50),
            'centreName': _text('CS Villefranche'),
            'odd': {
              'arrayValue': {
                'values': [_int(1), _int(3)],
              },
            },
            'even': _text('none'),
          }),
        }),
      });
      await tester.enterText(find.byKey(const Key('welcome.name')), 'Sam');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await _tap(tester, const Key('welcome.create'));

      // « Nouveau secteur »: the CS Villefranche, the only one where Sam
      // holds « Secteurs », picked at once (#181); its year is the 12's.
      // Number 49, « Créer ».
      await _waitFor(tester, find.text('2026 (celle du CS)'));
      expect(find.text('CS Villefranche'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('communes.field')), 'Villef');
      await tester.pumpAndSettle();
      await _tap(tester, const ValueKey('communes.suggestion.69264'));
      await tester.enterText(find.byKey(const Key('create.number')), '49');
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      await _tap(tester, const Key('create.create'));
      await _waitFor(tester, find.byKey(const Key('create.code')));
      await _tap(tester, const Key('create.continue'));
      expect(find.text('Secteur 49 · 2026'), findsOneWidget);

      // Secteur (the title, PLAN §5.14, #135): the creator is in the team,
      // as an admin.
      await _tap(tester, const Key('home.sector'));
      await _waitFor(tester, find.text('Sam (vous) · admin'));
      // « Ajouter des rues » is in Secteur now, and its ✕ comes back here.
      final addStreets = find.byKey(const Key('team.addStreets'));
      await _waitFor(tester, addStreets);
      await tester.ensureVisible(addStreets);
      await tester.pumpAndSettle();
      await tester.tap(addStreets);
      // The map comes first, with MapLibre on the device: it may never
      // settle.
      await tester.pump(const Duration(seconds: 2));
      expect(find.byKey(const Key('addStreets.tab.map')), findsOneWidget);
      await tester.tap(find.byTooltip('Fermer'));
      await tester.pumpAndSettle();
      expect(addStreets, findsOneWidget);
      // The commune went with the secteur, through the rules (#78).
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('team.commune.69264')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byTooltip('Retour'));
      await tester.pumpAndSettle();

      // « Tous les secteurs » → the 12, which Sam is not in: the banner
      // « Administrateur · pas membre », then « Rejoindre ». « Mes
      // secteurs » is « Changer de secteur » in Secteur (#135).
      await _tap(tester, const Key('home.sector'));
      await _tap(tester, const Key('team.changeSector'));
      await _tap(tester, const Key('mySectors.all'));
      await _tap(tester, const ValueKey('allSectors.e2eSector12'));
      expect(find.text('Secteur 12 · 2026'), findsOneWidget);
      await _waitFor(tester, find.byKey(const Key('home.adminBanner')));
      await _tap(tester, const Key('home.adminJoin'));
      await _waitGone(tester, find.byKey(const Key('home.adminBanner')));

      // The CS page (#40, PLAN §5.22), from the header of the CS
      // Villefranche: « Terminer 2026 », confirmed, ends the year of the
      // 49 and the 12 through the real rules; « Par Sam, le … ».
      Future<void> openCentre() async {
        await _tap(tester, const Key('home.sector'));
        await _tap(tester, const Key('team.changeSector'));
        await _tap(tester, const Key('mySectors.all'));
        await _tap(tester, const ValueKey('allSectors.centre.villefranche'));
      }

      await openCentre();
      await _waitFor(tester, find.text('Terminer 2026'));
      expect(find.text('Centre de secours · 2 secteurs'), findsOneWidget);
      await _tap(tester, const Key('centre.end'));
      await _tap(tester, const ValueKey('centre.confirmEnd.ok'));
      await _waitFor(tester, find.text('Démarrer 2027'));
      expect(find.textContaining('Par Sam, le '), findsOneWidget);
      expect(find.text('Rouvrir 2026'), findsOneWidget);

      // COUVERTURE (#177): Rue Pasteur is in no secteur. Set aside « Hors
      // CS » from its sheet, then put back, through the real rules.
      await _waitFor(tester, find.text('1 rue sans secteur'));
      await _tap(tester, const Key('centre.coverage.gaps'));
      await _waitFor(tester, find.text('SANS SECTEUR (1)'));
      await _tap(tester, const ValueKey('coverage.gap.69264_0100.actions'));
      await _tap(tester, const Key('coverage.setAside'));
      await _waitFor(tester, find.text('Hors CS (1)'));
      expect(find.text('Rue Pasteur'), findsNothing);
      await _tap(tester, const Key('coverage.outside'));
      expect(find.textContaining('par vous, le '), findsOneWidget);
      await _tap(tester, const ValueKey('outside.69264_0100.restore'));
      await _waitFor(tester, find.text("Aucune rue n'est hors CS."));
      await tester.tap(find.byTooltip('Retour'));
      await tester.pumpAndSettle();
      expect(find.text('SANS SECTEUR (1)'), findsOneWidget);

      // Organising the CS (#178), the year ended: Rue Pasteur added to the
      // 12 from its gap (its numbers two per write, its index entry), then
      // moved from « Rues dans un secteur » to the 49, its id kept, the
      // 12's deleted in the same batch (isStreetMove).
      await _tap(tester, const ValueKey('coverage.gap.69264_0100.actions'));
      await _tap(tester, const ValueKey('coverage.addTo.12'));
      await _waitFor(tester, find.text('Rue Pasteur ajoutée au secteur 12.'));
      await _waitGone(tester, find.text('SANS SECTEUR (1)'));
      // The rules took the street with its line in its first write (#196).
      expect(
        await _get('sectors/e2eSector12/campaigns/2026/streets'),
        matches(RegExp(r'"shape":\s*\{\s*"arrayValue":\s*\{\s*"values"')),
      );
      await _tap(tester, const Key('coverage.held'));
      await _waitFor(tester, find.text('SECTEUR 12 (1)'));
      await tester.tap(find.byTooltip('Que faire de Rue Pasteur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Déplacer vers le secteur…'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Secteur 49'),
        ),
      );
      await _waitFor(
        tester,
        find.text('Rue Pasteur déplacée vers le secteur 49.'),
      );
      await _waitFor(tester, find.text('SECTEUR 49 (1)'));
      expect(find.text('SECTEUR 12 (1)'), findsNothing);
      // « Partie de la rue » from the CS page: the 50's numbers named, not
      // the 49's own, whose part is changed (#195).
      await tester.tap(find.byTooltip('Que faire de Rue Pasteur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modifier la partie'));
      await _waitFor(
        tester,
        find.text('Le 1 et le 3 sont aussi dans le secteur 50.'),
      );
      expect(find.textContaining('dans le secteur 49'), findsNothing);
      await _tap(tester, const Key('part.close'));
      await tester.tap(find.byTooltip('Retour'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Retour'));
      await tester.pumpAndSettle();

      // The 12's Accueil: « Campagne 2026 terminée », no tournée to start.
      await _tap(tester, const ValueKey('centre.sector.e2eSector12'));
      await _waitFor(tester, find.byKey(const Key('home.campaignEnded')));
      expect(find.byKey(const Key('round.start')), findsNothing);

      // « Démarrer 2027 », confirmed: both secteurs move to 2027, and the
      // phone follows the open one, saying so once.
      await openCentre();
      await _tap(tester, const Key('centre.start'));
      await _tap(tester, const ValueKey('centre.confirmStart.ok'));
      await _waitFor(tester, find.text('La campagne 2027 a commencé.'));
      await _waitFor(tester, find.text('Terminer 2027'));
      await _tap(tester, const ValueKey('centre.sector.e2eSector12'));
      await _waitFor(tester, find.text('Secteur 12 · 2027'));
      expect(find.byKey(const Key('home.campaignEnded')), findsNothing);
      // The snackbar would cover the buttons tapped next (« Enregistrer »).
      await _waitGone(tester, find.text('La campagne 2027 a commencé.'));

      // Paramètres says « Administrateur » under the identifier.
      await _tap(tester, const Key('home.settings'));
      await tester.scrollUntilVisible(
        find.byKey(const Key('settings.role')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Administrateur'), findsOneWidget);

      // The console makes the phone the super admin's, with the global
      // permissions alone (PLAN §5.23): « Super administrateur », and no
      // power over a secteur, « Tous les secteurs » gone.
      await _put('admins/$uid', {
        'global': _texts(['admins', 'centres']),
      });
      await _waitFor(tester, find.text('Super administrateur'));

      // The super admin names an admin in the app (#180, PLAN §5.23):
      // Administrateurs, their own row « Sans nom (vous) » (the console
      // gave no name), « + Ajouter un administrateur » with Nina's
      // identifier and name, the CS Villefranche with « Tout »; then
      // « Retirer » her, through the real rules both times.
      const nina = 'e2eNinaPhone0000000000000000';
      await _tap(tester, const Key('settings.admins'));
      await _waitFor(tester, find.text('Sans nom (vous)'));
      await _tap(tester, const Key('admins.add'));
      await tester.enterText(
        find.byKey(const Key('adminForm.identifier')),
        nina,
      );
      await tester.enterText(find.byKey(const Key('adminForm.name')), 'Nina');
      await tester.pumpAndSettle();
      await _tap(tester, const Key('adminForm.addCentre'));
      await _tap(tester, const ValueKey('adminForm.pick.villefranche'));
      await _tap(tester, const ValueKey('adminForm.villefranche.all'));
      await _tap(tester, const Key('adminForm.save'));
      await _waitFor(tester, find.text('CS Villefranche\u00a0: tout'));
      expect(find.text('Nina'), findsOneWidget);
      expect(await _asOwner('GET', 'admins/$nina'), 200);
      await _tap(tester, const ValueKey('admins.options.$nina'));
      await _tap(tester, const Key('admins.remove'));
      await _tap(tester, const ValueKey('admins.remove.ok'));
      await _waitGone(tester, find.text('Nina'));
      expect(await _asOwner('GET', 'admins/$nina'), 404);
      await tester.tap(find.byTooltip('Retour'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Retour'));
      await tester.pumpAndSettle();
      await _tap(tester, const Key('home.sector'));
      await _tap(tester, const Key('team.changeSector'));
      expect(find.byKey(const Key('mySectors.all')), findsNothing);

      // « Créer » still shows: « centres » creates a new CS (#181). The
      // sheet lists no CS (no « Secteurs » anywhere); the CS Villefranche
      // typed as new is known; the CS Gleizé is created with its secteur 1,
      // in one write through the real rules.
      await _tap(tester, const Key('mySectors.create'));
      await _tap(tester, const Key('create.centre'));
      expect(
        find.byKey(const ValueKey('create.centre.villefranche')),
        findsNothing,
      );
      await _tap(tester, const Key('create.centre.new'));
      await tester.enterText(
        find.byKey(const Key('create.newCentre.name')),
        'CIS Villefranche',
      );
      await tester.pumpAndSettle();
      expect(find.text('CS Villefranche existe déjà.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('create.newCentre.name')),
        'CS Gleizé',
      );
      await tester.pumpAndSettle();
      await _tap(tester, const Key('create.newCentre.add'));
      await tester.enterText(find.byKey(const Key('communes.field')), 'Villef');
      await tester.pumpAndSettle();
      await _tap(tester, const ValueKey('communes.suggestion.69264'));
      await tester.enterText(find.byKey(const Key('create.number')), '1');
      // A new CS has no year yet: typed, whatever the phone's calendar.
      await tester.enterText(find.byKey(const Key('create.year')), '2026');
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      await _tap(tester, const Key('create.create'));
      await _waitFor(tester, find.byKey(const Key('create.code')));
      expect(await _asOwner('GET', 'rescueCentres/gleize'), 200);
      await _tap(tester, const Key('create.continue'));
      expect(find.text('Secteur 1 · 2026'), findsOneWidget);
      await _tap(tester, const Key('home.sector'));

      // The console removes admins/{uid}: back on Secteur, « Mes
      // secteurs » no longer offers « Créer ».
      expect(await _asOwner('DELETE', 'admins/$uid'), 200);
      await _tap(tester, const Key('team.changeSector'));
      expect(find.byKey(const Key('mySectors.create')), findsNothing);
      expect(find.byKey(const Key('mySectors.all')), findsNothing);
    },
  );
}
