// The streets « Hors CS » of a centre against an in-memory Firestore
// (fake_cloud_firestore, PLAN §11). The rules' side of the same writes is
// in firebase/test/outside.test.mjs.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:tournee_calendriers/application/ports/outside_streets.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_outside_streets.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/results.dart';

FirebaseException firestoreError(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

const _path = 'rescueCentres/villefranche/outside';
final _pasteur = BanStreetId('69264_0100');
final _setAt = DateTime.utc(2026, 12, 12, 9);
StreetName _name(String text) => valueOf(StreetName.create(text));

void main() {
  late FakeFirebaseFirestore db;
  late FirestoreOutsideStreets outside;

  setUp(() async {
    db = FakeFirebaseFirestore();
    outside = FirestoreOutsideStreets(db);
    await db.doc('admins/uid-lea').set({'name': 'Léa'});
  });

  Future<void> storePasteur({String by = 'uid-lea'}) =>
      db.doc('$_path/69264_0100').set({
        'name': 'Rue Pasteur',
        'commune': 'Villefranche-sur-Saône',
        'setBy': by,
        'setAt': Timestamp.fromDate(_setAt),
      });

  /// Makes every read of [reference] fail with [code].
  void failing(Object reference, String code) {
    whenCalling(Invocation.method(#get, null))
        .on(reference)
        .thenThrow(firestoreError(code));
  }

  group('of', () {
    test(
      'should list the streets set aside, named after their admin',
      () async {
        await storePasteur();
        await db.doc('$_path/69264_0200').set({
          'name': 'Rue Gambetta',
          'commune': 'Villefranche-sur-Saône',
          'setBy': 'uid-gone',
          'setAt': Timestamp.fromDate(_setAt),
        });

        final streets = valueOf(await outside.of(csVillefranche.key));

        expect(
          streets,
          unorderedEquals([
            OutsideStreet(
              id: _pasteur,
              name: _name('Rue Pasteur'),
              commune: 'Villefranche-sur-Saône',
              setBy: leaId,
              setAt: _setAt,
              setByName: nameOf('Léa'),
            ),
            OutsideStreet(
              id: BanStreetId('69264_0200'),
              name: _name('Rue Gambetta'),
              commune: 'Villefranche-sur-Saône',
              setBy: MemberId('uid-gone'),
              setAt: _setAt,
            ),
          ]),
        );
      },
    );

    test('should leave out an entry it cannot read', () async {
      await storePasteur();
      await db.doc('$_path/69264_0300').set({'name': 'Rue Nationale'});

      final streets = valueOf(await outside.of(csVillefranche.key));

      expect(streets.map((street) => street.id), [_pasteur]);
    });

    test('should list none for a centre with none', () async {
      expect(valueOf(await outside.of(csVillefranche.key)), isEmpty);
    });

    test('should fail without network', () async {
      await storePasteur();
      failing(db.doc('$_path/69264_0100'), 'unavailable');

      expect(
        failureOf(await outside.of(csVillefranche.key)),
        OutsideFailure.noNetwork,
      );
    });

    test('should tell a refusal of the rules', () async {
      await storePasteur();
      failing(db.doc('$_path/69264_0100'), 'permission-denied');

      expect(
        failureOf(await outside.of(csVillefranche.key)),
        OutsideFailure.notAllowed,
      );
    });

    test('should throw any other failure of the server', () async {
      await storePasteur();
      failing(db.doc('$_path/69264_0100'), 'internal');

      await expectLater(
        outside.of(csVillefranche.key),
        throwsA(isA<FirebaseException>()),
      );
    });
  });

  group('setAside', () {
    Future<Result<void, OutsideFailure>> setPasteur() => outside.setAside(
      csVillefranche.key,
      street: _pasteur,
      name: _name('Rue Pasteur'),
      commune: 'Villefranche-sur-Saône',
      by: samId,
    );

    test('should store the street with who set it aside, at the server\'s '
        'time', () async {
      valueOf(await setPasteur());

      final stored = (await db.doc('$_path/69264_0100').get()).data()!;
      expect(
        stored.keys,
        unorderedEquals(['name', 'commune', 'setBy', 'setAt']),
      );
      expect(stored['name'], 'Rue Pasteur');
      expect(stored['commune'], 'Villefranche-sur-Saône');
      expect(stored['setBy'], 'uid-sam');
      expect(stored['setAt'], isA<Timestamp>());
    });

    test('should leave a street set aside already as it was', () async {
      await storePasteur();

      valueOf(await setPasteur());

      final stored = (await db.doc('$_path/69264_0100').get()).data()!;
      expect(stored['setBy'], 'uid-lea');
      expect(stored['setAt'], Timestamp.fromDate(_setAt));
    });

    test('should fail without network', () async {
      failing(db.doc('$_path/69264_0100'), 'unavailable');

      expect(failureOf(await setPasteur()), OutsideFailure.noNetwork);
    });

    test('should tell a refusal of the rules', () async {
      failing(db.doc('$_path/69264_0100'), 'permission-denied');

      expect(failureOf(await setPasteur()), OutsideFailure.notAllowed);
    });
  });

  group('restore', () {
    test('should delete the street set aside', () async {
      await storePasteur();

      valueOf(await outside.restore(csVillefranche.key, _pasteur));

      expect((await db.doc('$_path/69264_0100').get()).exists, isFalse);
    });

    test('should do nothing for a street not set aside', () async {
      valueOf(await outside.restore(csVillefranche.key, _pasteur));

      expect((await db.collection(_path).get()).docs, isEmpty);
    });

    test('should fail without network', () async {
      failing(db.doc('$_path/69264_0100'), 'unavailable');

      expect(
        failureOf(await outside.restore(csVillefranche.key, _pasteur)),
        OutsideFailure.noNetwork,
      );
    });
  });
}
