import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:tournee_calendriers/application/ports/outside_streets.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_layout.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/outside_document_mapper.dart';

/// The [OutsideStreets] over Firestore: `rescueCentres/{centreKey}/outside/
/// {banId}` (PLAN §5.22, §6.2), which the security rules let only an admin
/// holding « Rues » in the CS read and write.
///
/// The list is read from the server (`Source.server`), with the
/// `admins/{uid}` of each admin who set a street aside, for their name.
/// Each write is a transaction: Firestore runs one only with the server,
/// so offline it fails at once instead of waiting in its queue, and the
/// transaction reads the document first, so a street set aside already
/// (by another admin) is left as it is, and one restored already is not
/// deleted twice.
final class FirestoreOutsideStreets implements OutsideStreets {
  const FirestoreOutsideStreets(this._db);

  final FirebaseFirestore _db;

  static const _server = GetOptions(source: Source.server);

  @override
  Future<Result<List<OutsideStreet>, OutsideFailure>> of(
    RescueCentreKey centre,
  ) => _guard(() async {
    final docs = await FirestoreLayout.outsideOf(_db, centre).get(_server);
    final setters = {for (final doc in docs.docs) ?outsideSetterOf(doc.data())}
        .toList();
    final admins = await Future.wait([
      for (final setter in setters)
        FirestoreLayout.admin(_db, setter).get(_server),
    ]);
    final names = {
      for (final (index, setter) in setters.indexed)
        setter: admins[index].data(),
    };
    final streets = <OutsideStreet>[];
    for (final doc in docs.docs) {
      final data = doc.data();
      try {
        streets.add(
          outsideStreetFrom(doc.id, data, setter: names[outsideSetterOf(data)]),
        );
      } on FormatException catch (error) {
        // An entry the app did not write: the street is not set aside.
        debugPrint('Unreadable street set aside ${doc.id}: $error');
      }
    }
    return Ok(List<OutsideStreet>.unmodifiable(streets));
  });

  @override
  Future<Result<void, OutsideFailure>> setAside(
    RescueCentreKey centre, {
    required BanStreetId street,
    required StreetName name,
    required String commune,
    required MemberId by,
  }) {
    final ref = FirestoreLayout.outsideOf(_db, centre).doc(street.value);
    return _guard(
      () =>
          _db.runTransaction<Result<void, OutsideFailure>>((transaction) async {
            // A `set` over a document that is there would be an update, which
            // the rules refuse: the street is set aside already.
            if ((await transaction.get(ref)).exists) return const Ok(null);
            transaction.set(
              ref,
              outsideDocument(name: name, commune: commune, by: by),
            );
            return const Ok(null);
          }),
    );
  }

  @override
  Future<Result<void, OutsideFailure>> restore(
    RescueCentreKey centre,
    BanStreetId street,
  ) {
    final ref = FirestoreLayout.outsideOf(_db, centre).doc(street.value);
    return _guard(
      () =>
          _db.runTransaction<Result<void, OutsideFailure>>((transaction) async {
            if ((await transaction.get(ref)).exists) transaction.delete(ref);
            return const Ok(null);
          }),
    );
  }

  /// [ask], with Firestore's errors the admin can act on as failures.
  static Future<Result<T, OutsideFailure>> _guard<T>(
    Future<Result<T, OutsideFailure>> Function() ask,
  ) async {
    try {
      return await ask();
    } on FirebaseException catch (error) {
      if (isNoNetwork(error)) return const Err(OutsideFailure.noNetwork);
      if (isRefused(error)) return const Err(OutsideFailure.notAllowed);
      rethrow;
    }
  }
}
