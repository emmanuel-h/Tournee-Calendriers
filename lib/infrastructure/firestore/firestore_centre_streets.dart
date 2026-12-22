import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:tournee_calendriers/application/ports/centre_streets.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/application/services/indexed_street_repository.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/sector_part.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_change.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_layout.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_street_part_index.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/street_document_mapper.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/street_move_mapper.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/street_parts_document_mapper.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/street_update_mapper.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/street_writes.dart';

/// The [CentreStreets] over Firestore (#178, PLAN §5.22, §6.2): the street
/// documents of a secteur's current campaign, written by an admin's phone
/// that is not that secteur's.
///
/// - **Reads** ask the server (`Source.server`): offline they fail at once,
///   and nothing a secteur's phone has not sent yet is taken for the
///   street.
/// - **Writes** are the very writes the open secteur's streets make
///   (`newStreetWrites`, `streetUpdates`, PLAN §6.2), awaited one after the
///   other: each is on the server before the next goes, so the order the
///   security rules need is kept without watching the phone's copy
///   (`OrderedWrites`). A new street's houses after its first write touch
///   different houses of a document that exists, so they go at once.
/// - **A move** is one batch: the street written whole in the secteur it
///   moves to, naming its source (`movedStreetDocument`), and its source
///   deleted, as the rules want (`isStreetMove`).
/// - **The index** (`streetParts/{banId}`) follows each write, sent in the
///   background as the open secteur's are: a refusal is only logged. It is
///   read as the open secteur reads it (`readStreetParts`), only a hint.
final class FirestoreCentreStreets implements CentreStreets {
  const FirestoreCentreStreets(this._db);

  static const _server = GetOptions(source: Source.server);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _streetsOf(SectorOverview sector) =>
      FirestoreLayout.streetsOf(_db, sector.id, sector.campaign);

  @override
  Future<Result<Street?, CentreStreetsFailure>> find(
    SectorOverview sector,
    StreetId street,
  ) => _asked(() async {
    final doc = await _streetsOf(sector).doc(street.value).get(_server);
    return _read(doc.id, doc.data());
  });

  @override
  Future<Result<Street?, CentreStreetsFailure>> findByBanId(
    SectorOverview sector,
    BanStreetId banId,
  ) => _asked(() async {
    final docs = await _streetsOf(sector)
        .where('banId', isEqualTo: banId.value)
        .get(_server);
    for (final doc in docs.docs) {
      if (_read(doc.id, doc.data()) case final street?) return street;
    }
    return null;
  });

  @override
  Future<Result<void, CentreStreetsFailure>> add(
    SectorOverview sector,
    Street street,
  ) => _asked(() async {
    final doc = _streetsOf(sector).doc(street.id.value);
    final writes = newStreetWrites(street);
    await doc.set(writes.document);
    await Future.wait([
      for (final update in writes.updates) doc.update(_named(update)),
    ]);
    _hold(sector, street);
  });

  @override
  Future<Result<void, CentreStreetsFailure>> save(
    SectorOverview sector,
    Street street,
    List<StreetChange> changes,
  ) => _asked(() async {
    final doc = _streetsOf(sector).doc(street.id.value);
    bool? holds;
    for (final change in changes) {
      for (final update in streetUpdates(
        street,
        change,
        removal: FieldValue.delete(),
      )) {
        await doc.update(_named(update));
      }
      holds = holdsAfter(change) ?? holds;
    }
    switch (holds) {
      case true:
        _hold(sector, street);
      case false:
        _release(sector, street);
      case null:
    }
  });

  @override
  Future<Result<void, CentreStreetsFailure>> move(
    Street moved, {
    required SectorOverview from,
    required StreetId source,
    required SectorOverview to,
  }) => _asked(() async {
    await (_db.batch()
          ..set(
            _streetsOf(to).doc(moved.id.value),
            movedStreetDocument(moved, from: from.id, source: source),
          )
          ..delete(_streetsOf(from).doc(source.value)))
        .commit();
    _hold(to, moved);
    _release(from, moved);
  });

  @override
  Future<List<SectorPart>> partsOf(BanStreetId street, {SectorId? besides}) =>
      readStreetParts(_db, street, except: besides);

  /// The street stored as [data] in the document [id]; null when there is
  /// none, or it cannot be read (#149): it is not worked on from the CS.
  Street? _read(String id, Map<String, Object?>? data) {
    if (data == null) return null;
    try {
      return streetFromDocument(id, data);
    } on FormatException catch (error) {
      debugPrint('Unreadable street $id: $error');
      return null;
    }
  }

  /// [sector] holds the part of [street] in the shared index.
  void _hold(SectorOverview sector, Street street) {
    final banId = street.banId;
    if (banId == null) return;
    sendInBackground(
      'index hold ${banId.value} for ${sector.id.value}',
      FirestoreLayout.streetPart(_db, banId).set(
        heldPartWrite(
          sector.id,
          number: sector.number,
          centre: sector.centre,
          part: street.part,
        ),
        SetOptions(merge: true),
      ),
    );
  }

  /// [sector] holds none of [street] in the shared index.
  void _release(SectorOverview sector, Street street) {
    final banId = street.banId;
    if (banId == null) return;
    sendInBackground(
      'index release ${banId.value} for ${sector.id.value}',
      FirestoreLayout.streetPart(_db, banId).set(
        releasedPartWrite(sector.id, FieldValue.delete()),
        SetOptions(merge: true),
      ),
    );
  }

  /// Runs [step] against the server: offline it fails with
  /// [CentreStreetsFailure.noNetwork], refused by the security rules with
  /// [CentreStreetsFailure.notAllowed]. Any other failure is thrown: the
  /// user can do nothing about it.
  Future<Result<T, CentreStreetsFailure>> _asked<T>(
    Future<T> Function() step,
  ) async {
    try {
      return Ok(await step());
    } on FirebaseException catch (error) {
      if (isNoNetwork(error)) return const Err(CentreStreetsFailure.noNetwork);
      if (isRefused(error)) return const Err(CentreStreetsFailure.notAllowed);
      rethrow;
    }
  }
}

/// [update] with each top-level field written as its name: the same for
/// Firestore, and the only form the in-memory Firestore of the tests reads
/// for one segment (as `FirestoreStreetRepository.save` writes them).
Map<Object, Object?> _named(Map<FieldPath, Object?> update) => {
  for (final MapEntry(:key, :value) in update.entries)
    (key.components.length == 1 ? key.components.single : key): value,
};
