import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';

/// Why the Administrateurs screen could not list, add, change or remove an
/// administrator (PLAN §5.23).
enum AdminsFailure {
  /// The phone could not reach the server: the screen needs it, the
  /// phone's copy may be stale and a change must be known to have passed.
  noNetwork,

  /// The server refused: the phone no longer holds the global `admins`
  /// (the console took it away) while the screen was open.
  refused,

  /// « Ajouter »: that identifier is already an administrator's.
  alreadyAdmin,

  /// « Modifier »: the administrator was removed in the meantime.
  gone,

  /// The document holds a `global` field: only the Firebase console
  /// changes or removes it (and nobody removes their own).
  consoleOnly,
}

/// The `admins/{uid}` documents, for the super admin (PLAN §5.23): listed,
/// added, changed and removed from the Administrateurs screen.
///
/// An application port: the use cases own it, a Firestore adapter of
/// `infrastructure/` implements it, tests use a fake. Everything asks the
/// server and waits for its answer, offline included (then
/// [AdminsFailure.noNetwork]): nothing is queued, so the screen never
/// shows a change the server may still refuse. The security rules let
/// only the holder of the global `admins` do any of it, and never write a
/// global permission: the adapter writes the CS grants only.
abstract interface class AdminDirectory {
  /// Every administrator, in no particular order.
  Future<Result<List<Administrator>, AdminsFailure>> list();

  /// Names the phone [admin] an administrator called [name], holding the
  /// CS grants of [grants] (its global ones are never written), added by
  /// [by]; the times are the server's. Fails with
  /// [AdminsFailure.alreadyAdmin] when their document exists: nothing is
  /// changed then.
  Future<Result<void, AdminsFailure>> add(
    MemberId admin, {
    required MemberName name,
    required AdminGrants grants,
    required MemberId by,
  });

  /// Gives the administrator [admin] the [name] and the CS grants of
  /// [grants] (its global ones are never written), in place of theirs.
  /// Fails with [AdminsFailure.gone] when the document no longer exists.
  Future<Result<void, AdminsFailure>> change(
    MemberId admin, {
    required MemberName name,
    required AdminGrants grants,
  });

  /// Removes the administrator [admin]; done already when their document
  /// is gone.
  Future<Result<void, AdminsFailure>> remove(MemberId admin);
}
