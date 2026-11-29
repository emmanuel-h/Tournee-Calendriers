// An AdminDirectory in memory, for the Administrateurs screen (PLAN
// §5.23). A test plays the server: the documents it holds ([admins]), a
// phone without network ([offline]) or no longer the super admin's
// ([refusing]), and answers held back ([gate]). It records what was
// added, changed and removed, and applies it to [admins] as the server
// would.
import 'dart:async';

import 'package:tournee_calendriers/application/ports/admin_directory.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';

final class FakeAdminDirectory implements AdminDirectory {
  FakeAdminDirectory([Iterable<Administrator> admins = const []])
    : admins = {for (final admin in admins) admin.id: admin};

  /// The documents on the server, by uid.
  final Map<MemberId, Administrator> admins;

  /// Plays a phone without network: every call fails with `noNetwork`.
  var offline = false;

  /// Plays a phone that no longer holds the global `admins`: every call
  /// fails with `refused`.
  var refusing = false;

  /// Set and then completed by the test to hold the next answers back;
  /// none by default. (Not a completer completed at once: one made in
  /// `setUp`, outside a widget test's fake time, would hold the answers
  /// until the test ends.)
  Completer<void>? gate;

  Future<void> _wait() async {
    if (gate case final gate?) await gate.future;
  }

  var listed = 0;

  /// Every (administrator, added by) of [add], in order.
  final added = <(Administrator, MemberId)>[];

  /// Every (uid, name, grants) of [change], in order.
  final changed = <(MemberId, MemberName, AdminGrants)>[];

  /// Every uid of [remove], in order.
  final removed = <MemberId>[];

  AdminsFailure? get _failure => offline
      ? AdminsFailure.noNetwork
      : refusing
      ? AdminsFailure.refused
      : null;

  @override
  Future<Result<List<Administrator>, AdminsFailure>> list() async {
    listed++;
    await _wait();
    if (_failure case final failure?) return Err(failure);
    return Ok(admins.values.toList());
  }

  @override
  Future<Result<void, AdminsFailure>> add(
    MemberId admin, {
    required MemberName name,
    required AdminGrants grants,
    required MemberId by,
  }) async {
    final named = Administrator(id: admin, name: name, grants: grants);
    added.add((named, by));
    await _wait();
    if (_failure case final failure?) return Err(failure);
    if (admins.containsKey(admin)) {
      return const Err(AdminsFailure.alreadyAdmin);
    }
    admins[admin] = named;
    return const Ok(null);
  }

  @override
  Future<Result<void, AdminsFailure>> change(
    MemberId admin, {
    required MemberName name,
    required AdminGrants grants,
  }) async {
    changed.add((admin, name, grants));
    await _wait();
    if (_failure case final failure?) return Err(failure);
    final before = admins[admin];
    if (before == null) return const Err(AdminsFailure.gone);
    admins[admin] = Administrator(
      id: admin,
      name: name,
      // The global permissions stay as the console wrote them.
      grants: AdminGrants(
        centres: {
          for (final centre in grants.centres) centre: grants.inCentre(centre),
        },
        global: {
          for (final global in GlobalPermission.values)
            if (before.grants.holds(global)) global,
        },
      ),
      holdsGlobal: before.holdsGlobal,
    );
    return const Ok(null);
  }

  @override
  Future<Result<void, AdminsFailure>> remove(MemberId admin) async {
    removed.add(admin);
    await _wait();
    if (_failure case final failure?) return Err(failure);
    admins.remove(admin);
    return const Ok(null);
  }
}
