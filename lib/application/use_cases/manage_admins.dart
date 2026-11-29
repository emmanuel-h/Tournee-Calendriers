import 'package:tournee_calendriers/application/ports/admin_directory.dart';
import 'package:tournee_calendriers/application/ports/member_account.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';

// The Administrateurs screen of the super admin (PLAN §5.23): the list of
// the administrators, and naming, changing and removing one. Each needs
// the network and the phone's account (the super admin's uid is
// `addedBy`, and tells their own row). The security rules check the same
// things again on the server.

/// The administrators, and who of them is on the phone (« (vous) »).
final class AdminList {
  AdminList({required this.caller, required List<Administrator> admins})
    : admins = List.unmodifiable(admins);

  /// The member on the phone: the super admin.
  final MemberId caller;

  final List<Administrator> admins;
}

/// Every administrator, for the holder of the global `admins`. Fails with
/// [AdminsFailure.noNetwork] offline and [AdminsFailure.refused] when the
/// phone no longer holds it.
final class ListAdmins {
  const ListAdmins(this._directory, this._account);

  final AdminDirectory _directory;
  final MemberAccount _account;

  Future<Result<AdminList, AdminsFailure>> call() async {
    switch (await _account.signInIfNeeded()) {
      case Ok(value: final caller):
        return (await _directory.list()).map(
          (admins) => AdminList(caller: caller, admins: admins),
        );
      case Err():
        return const Err(AdminsFailure.noNetwork);
    }
  }
}

/// « Ajouter »: names the phone [id] an administrator called [name],
/// holding [centres] (a CS given no permission is left out), added by the
/// super admin on the phone. Fails with [AdminsFailure.alreadyAdmin] when
/// [id] is one already, the super admin's own included.
final class AddAdmin {
  const AddAdmin(this._directory, this._account);

  final AdminDirectory _directory;
  final MemberAccount _account;

  Future<Result<void, AdminsFailure>> call({
    required MemberId id,
    required MemberName name,
    required Map<RescueCentreKey, Set<Permission>> centres,
  }) async {
    switch (await _account.signInIfNeeded()) {
      case Ok(value: final caller):
        return _directory.add(
          id,
          name: name,
          grants: AdminGrants(centres: centres),
          by: caller,
        );
      case Err():
        return const Err(AdminsFailure.noNetwork);
    }
  }
}

/// « Modifier » → « Enregistrer »: gives [admin] the [name] and the CS
/// grants [centres] in place of theirs. Refused with
/// [AdminsFailure.consoleOnly], before asking the server, for a document
/// holding a global permission that is not the super admin's own.
final class ChangeAdmin {
  const ChangeAdmin(this._directory, this._account);

  final AdminDirectory _directory;
  final MemberAccount _account;

  Future<Result<void, AdminsFailure>> call(
    Administrator admin, {
    required MemberName name,
    required Map<RescueCentreKey, Set<Permission>> centres,
  }) async {
    switch (await _account.signInIfNeeded()) {
      case Ok(value: final caller):
        if (!admin.mayBeChangedBy(caller)) {
          return const Err(AdminsFailure.consoleOnly);
        }
        return _directory.change(
          admin.id,
          name: name,
          grants: AdminGrants(centres: centres),
        );
      case Err():
        return const Err(AdminsFailure.noNetwork);
    }
  }
}

/// « Retirer », once confirmed: [admin] is no longer an administrator, at
/// once on every phone that reads the server (PLAN §5.23); a member of
/// secteurs stays one. Refused with [AdminsFailure.consoleOnly], before
/// asking the server, for the super admin's own document and any holding
/// a global permission.
final class RemoveAdmin {
  const RemoveAdmin(this._directory, this._account);

  final AdminDirectory _directory;
  final MemberAccount _account;

  Future<Result<void, AdminsFailure>> call(Administrator admin) async {
    switch (await _account.signInIfNeeded()) {
      case Ok(value: final caller):
        if (!admin.mayBeRemovedBy(caller)) {
          return const Err(AdminsFailure.consoleOnly);
        }
        return _directory.remove(admin.id);
      case Err():
        return const Err(AdminsFailure.noNetwork);
    }
  }
}
