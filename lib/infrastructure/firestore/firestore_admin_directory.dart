import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tournee_calendriers/application/ports/admin_directory.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_layout.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/admin_document_mapper.dart';

/// The [AdminDirectory] over Firestore: the `admins/{uid}` documents
/// (PLAN §5.23, §6.2), which the security rules let only the holder of the
/// global `admins` list and write.
///
/// The list is read from the server (`Source.server`), never from the
/// phone's copy. Each write is a transaction: Firestore runs one only with
/// the server, so offline it fails at once instead of being queued, and
/// the screen knows the change passed (or why not) before it shows it.
/// The transaction also reads the document first, which tells an
/// identifier already an admin's, or an admin removed meanwhile.
final class FirestoreAdminDirectory implements AdminDirectory {
  const FirestoreAdminDirectory(this._db);

  final FirebaseFirestore _db;

  static const _server = GetOptions(source: Source.server);

  @override
  Future<Result<List<Administrator>, AdminsFailure>> list() => _guard(() async {
    final snapshot = await _db.collection(FirestoreLayout.admins).get(_server);
    return Ok([
      for (final doc in snapshot.docs) administratorFrom(doc.id, doc.data()),
    ]);
  });

  @override
  Future<Result<void, AdminsFailure>> add(
    MemberId admin, {
    required MemberName name,
    required AdminGrants grants,
    required MemberId by,
  }) {
    final ref = FirestoreLayout.admin(_db, admin);
    return _guard(
      () =>
          _db.runTransaction<Result<void, AdminsFailure>>((transaction) async {
            if ((await transaction.get(ref)).exists) {
              return const Err(AdminsFailure.alreadyAdmin);
            }
            // A `set` on a document that does not exist: the rules' `create`.
            transaction.set(
              ref,
              newAdminDocument(name: name, grants: grants, by: by),
            );
            return const Ok(null);
          }),
    );
  }

  @override
  Future<Result<void, AdminsFailure>> change(
    MemberId admin, {
    required MemberName name,
    required AdminGrants grants,
  }) {
    final ref = FirestoreLayout.admin(_db, admin);
    return _guard(
      () =>
          _db.runTransaction<Result<void, AdminsFailure>>((transaction) async {
            final stored = (await transaction.get(ref)).data();
            if (stored == null) return const Err(AdminsFailure.gone);
            // A `set` over the document read in the same transaction: nothing
            // written by someone else in between is lost (Firestore runs it
            // again if the document changed), and the rules' `update` sees
            // only the three fields that changed.
            transaction.set(
              ref,
              changedAdminDocument(stored, name: name, grants: grants),
            );
            return const Ok(null);
          }),
    );
  }

  @override
  Future<Result<void, AdminsFailure>> remove(MemberId admin) {
    final ref = FirestoreLayout.admin(_db, admin);
    return _guard(
      () =>
          _db.runTransaction<Result<void, AdminsFailure>>((transaction) async {
            // Already gone: nothing to do. The rules refuse deleting a missing
            // document (they read its `global`).
            if ((await transaction.get(ref)).exists) transaction.delete(ref);
            return const Ok(null);
          }),
    );
  }

  /// Runs [ask], telling a phone without network and a refusal of the
  /// rules (the phone no longer holds `admins`) as failures the screen
  /// words; any other failure is thrown.
  static Future<Result<T, AdminsFailure>> _guard<T>(
    Future<Result<T, AdminsFailure>> Function() ask,
  ) async {
    try {
      return await ask();
    } on FirebaseException catch (error) {
      if (isNoNetwork(error)) return const Err(AdminsFailure.noNetwork);
      if (isRefused(error)) return const Err(AdminsFailure.refused);
      rethrow;
    }
  }
}
