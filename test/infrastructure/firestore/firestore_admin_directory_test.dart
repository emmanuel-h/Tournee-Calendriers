// The administrators of the Administrateurs screen against an in-memory
// Firestore (fake_cloud_firestore, PLAN §11). The rules' side of the same
// writes is in firebase/test/admins.test.mjs.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:tournee_calendriers/application/ports/admin_directory.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_admin_directory.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/results.dart';

FirebaseException firestoreError(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

final gleize = valueOf(RescueCentre.create('CS Gleizé')).key;

void main() {
  late FakeFirebaseFirestore db;
  late FirestoreAdminDirectory directory;

  setUp(() async {
    db = FakeFirebaseFirestore();
    directory = FirestoreAdminDirectory(db);
    // The super admin, typed in the console, and Léa, named by him.
    await db.doc('admins/uid-manu').set({
      'name': 'Manu',
      'global': ['admins', 'centres'],
      'centres': {
        'villefranche': ['campaign', 'sectors', 'teams', 'streets'],
      },
    });
    await db.doc('admins/uid-lea').set({
      'name': 'Léa',
      'addedAt': Timestamp.fromDate(DateTime.utc(2026, 11, 20, 8)),
      'addedBy': 'uid-manu',
      'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 11, 20, 8)),
      'centres': {
        'villefranche': ['teams'],
      },
    });
  });

  Future<Map<String, dynamic>?> stored(String path) async =>
      (await db.doc(path).get()).data();

  /// Makes every read of [reference] fail with [code].
  void failing(DocumentReference<Object?> reference, String code) {
    whenCalling(Invocation.method(#get, null))
        .on(reference)
        .thenThrow(firestoreError(code));
  }

  group('list', () {
    test('should list every administrator', () async {
      final admins = valueOf(await directory.list());

      expect(
        admins,
        unorderedEquals([
          Administrator(
            id: leaId,
            name: nameOf('Léa'),
            grants: grantsInVillefranche({Permission.teams}),
          ),
          Administrator(
            id: manuId,
            name: nameOf('Manu'),
            grants: AdminGrants(
              centres: {csVillefranche.key: Permission.values.toSet()},
              global: {GlobalPermission.admins, GlobalPermission.centres},
            ),
            holdsGlobal: true,
          ),
        ]),
      );
    });

    test('should fail without network', () async {
      failing(db.doc('admins/uid-lea'), 'unavailable');

      expect(failureOf(await directory.list()), AdminsFailure.noNetwork);
    });

    test('should tell a phone that no longer holds « admins »', () async {
      failing(db.doc('admins/uid-lea'), 'permission-denied');

      expect(failureOf(await directory.list()), AdminsFailure.refused);
    });

    test('should throw any other failure of the server', () async {
      failing(db.doc('admins/uid-lea'), 'internal');

      await expectLater(directory.list(), throwsA(isA<FirebaseException>()));
    });
  });

  group('add', () {
    test('should write exactly the fields the rules take', () async {
      valueOf(
        await directory.add(
          paulId,
          name: nameOf('Paul'),
          grants: AdminGrants(
            centres: {
              gleize: {Permission.campaign, Permission.streets},
            },
            global: {GlobalPermission.admins},
          ),
          by: manuId,
        ),
      );

      final paul = (await stored('admins/uid-paul'))!;
      expect(paul.keys.toSet(), {
        'name',
        'addedAt',
        'addedBy',
        'updatedAt',
        'centres',
      });
      expect(paul['name'], 'Paul');
      expect(paul['addedBy'], 'uid-manu');
      expect(paul['addedAt'], isA<Timestamp>());
      expect(paul['updatedAt'], isA<Timestamp>());
      expect(paul['centres'], {
        'gleize': ['campaign', 'streets'],
      });
    });

    test('should refuse an identifier already an administrator\'s, '
        'changing nothing', () async {
      expect(
        failureOf(
          await directory.add(
            leaId,
            name: nameOf('Léa B.'),
            grants: AdminGrants(
              centres: {
                gleize: {Permission.teams},
              },
            ),
            by: manuId,
          ),
        ),
        AdminsFailure.alreadyAdmin,
      );
      expect((await stored('admins/uid-lea'))!['name'], 'Léa');
    });

    test('should fail without network', () async {
      failing(db.doc('admins/uid-paul'), 'unavailable');

      expect(
        failureOf(
          await directory.add(
            paulId,
            name: nameOf('Paul'),
            grants: AdminGrants.none,
            by: manuId,
          ),
        ),
        AdminsFailure.noNetwork,
      );
    });

    test('should tell a refusal of the rules', () async {
      failing(db.doc('admins/uid-paul'), 'permission-denied');

      expect(
        failureOf(
          await directory.add(
            paulId,
            name: nameOf('Paul'),
            grants: AdminGrants.none,
            by: manuId,
          ),
        ),
        AdminsFailure.refused,
      );
    });
  });

  group('change', () {
    test('should replace the name and the CS, the rest kept', () async {
      valueOf(
        await directory.change(
          leaId,
          name: nameOf('Léa B.'),
          grants: AdminGrants(
            centres: {
              gleize: {Permission.sectors},
            },
          ),
        ),
      );

      final lea = (await stored('admins/uid-lea'))!;
      expect(lea['name'], 'Léa B.');
      expect(lea['centres'], {
        'gleize': ['sectors'],
      });
      expect(lea['addedBy'], 'uid-manu');
      expect(lea['addedAt'], Timestamp.fromDate(DateTime.utc(2026, 11, 20, 8)));
      expect(
        lea['updatedAt'],
        isNot(Timestamp.fromDate(DateTime.utc(2026, 11, 20, 8))),
      );
    });

    test('should keep the super admin\'s global permissions on their own '
        'document', () async {
      valueOf(
        await directory.change(
          manuId,
          name: nameOf('Manu'),
          grants: AdminGrants(
            centres: {
              gleize: {Permission.teams},
            },
            global: {GlobalPermission.centres},
          ),
        ),
      );

      final manu = (await stored('admins/uid-manu'))!;
      expect(manu['global'], ['admins', 'centres']);
      expect(manu['centres'], {
        'gleize': ['teams'],
      });
    });

    test('should tell an administrator removed meanwhile', () async {
      expect(
        failureOf(
          await directory.change(
            paulId,
            name: nameOf('Paul'),
            grants: AdminGrants.none,
          ),
        ),
        AdminsFailure.gone,
      );
      expect(await stored('admins/uid-paul'), isNull);
    });

    test('should fail without network', () async {
      failing(db.doc('admins/uid-lea'), 'deadline-exceeded');

      expect(
        failureOf(
          await directory.change(
            leaId,
            name: nameOf('Léa'),
            grants: AdminGrants.none,
          ),
        ),
        AdminsFailure.noNetwork,
      );
    });
  });

  group('remove', () {
    test('should delete the document', () async {
      valueOf(await directory.remove(leaId));

      expect(await stored('admins/uid-lea'), isNull);
      expect(await stored('admins/uid-manu'), isNotNull);
    });

    test('should be done already when the document is gone', () async {
      valueOf(await directory.remove(paulId));

      expect(await stored('admins/uid-paul'), isNull);
    });

    test('should tell a refusal of the rules', () async {
      failing(db.doc('admins/uid-lea'), 'permission-denied');

      expect(failureOf(await directory.remove(leaId)), AdminsFailure.refused);
    });

    test('should throw any other failure of the server', () async {
      failing(db.doc('admins/uid-lea'), 'internal');

      await expectLater(
        directory.remove(leaId),
        throwsA(isA<FirebaseException>()),
      );
    });
  });

  test('should name the documents by uid', () async {
    valueOf(
      await directory.add(
        MemberId('k3Jx9vQe2LmT8pWzR1cYb6NdHa4s'),
        name: nameOf('Nina'),
        grants: AdminGrants.none,
        by: manuId,
      ),
    );

    expect(await stored('admins/k3Jx9vQe2LmT8pWzR1cYb6NdHa4s'), isNotNull);
  });
}
