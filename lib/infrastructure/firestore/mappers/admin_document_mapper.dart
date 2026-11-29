// The document of an administrator (PLAN §5.23, §6.2). Pure functions,
// tested alone.
//
//   admins/{uid}   { name, addedAt, addedBy, updatedAt,
//                    centres: { villefranche: ['campaign', 'sectors',
//                                              'teams', 'streets'] },
//                    global: ['admins', 'centres'] }   ← console only
//
// The app writes `name`, the times, `addedBy` and `centres` (the
// Administrateurs screen, #180), never `global`.
import 'package:cloud_firestore/cloud_firestore.dart' show FieldValue;
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';

/// The names a [Permission] is stored under in `centres`.
const _permissions = {
  'campaign': Permission.campaign,
  'sectors': Permission.sectors,
  'teams': Permission.teams,
  'streets': Permission.streets,
};

/// The names a [GlobalPermission] is stored under in `global`.
const _globals = {
  'admins': GlobalPermission.admins,
  'centres': GlobalPermission.centres,
};

/// What the admin document [data] grants; [AdminGrants.none] when there is
/// none (null: not an admin).
///
/// Lenient on purpose: the document is typed by hand in the console (the
/// global permissions always, the CS grants until the Administrateurs
/// screen writes them), and the security rules cannot check each value of
/// `centres` (no loops). Whatever is not a known name, a well-formed CS key
/// or a list grants nothing and is skipped, as the rules do: an unknown
/// value matches no permission there either.
AdminGrants adminGrantsFrom(Map<String, Object?>? data) {
  final centres = <RescueCentreKey, Set<Permission>>{};
  if (data?['centres'] case final Map<Object?, Object?> stored) {
    for (final MapEntry(key: name, value: permissions) in stored.entries) {
      final centre = name is String ? RescueCentreKey.fromStored(name) : null;
      if (centre == null || permissions is! List<Object?>) continue;
      centres[centre] = {
        for (final permission in permissions) ?_permissions[permission],
      };
    }
  }
  final global = <GlobalPermission>{
    if (data?['global'] case final List<Object?> stored)
      for (final permission in stored) ?_globals[permission],
  };
  return AdminGrants(centres: centres, global: global);
}

/// The administrator of the document `admins/{id}` holding [data], as the
/// Administrateurs screen lists them (PLAN §5.23). As lenient as
/// [adminGrantsFrom]: a name that is missing or not one the app would
/// write (blank, too long) is no name (« Sans nom »). Whether [data] holds
/// a `global` field at all is kept apart from what it grants: the rules
/// protect the document either way.
Administrator administratorFrom(String id, Map<String, Object?> data) =>
    Administrator(
      id: MemberId(id),
      name: switch (data['name']) {
        final String text => switch (MemberName.create(text)) {
          Ok(:final value) => value,
          Err() => null,
        },
        _ => null,
      },
      grants: adminGrantsFrom(data),
      holdsGlobal: data.containsKey('global'),
    );

/// The document naming an administrator called [name], holding the CS
/// [grants], added by [by]: exactly the fields the rules take (`name`,
/// `addedAt`, `addedBy`, `updatedAt`, `centres`), the times the server's
/// own. Never a `global`.
Map<String, Object> newAdminDocument({
  required MemberName name,
  required AdminGrants grants,
  required MemberId by,
}) => {
  'name': name.text,
  'addedAt': FieldValue.serverTimestamp(),
  'addedBy': by.value,
  'updatedAt': FieldValue.serverTimestamp(),
  'centres': centresDocument(grants),
};

/// The document [stored] once changed: the administrator's [name], their
/// CS [grants] in place of the old ones (a CS left out is gone), and the
/// server's time; every other field (`global`, `addedAt`, `addedBy`) as it
/// was, so the rules see only `name`, `updatedAt` and `centres` change.
/// Never the global permissions of [grants].
///
/// The whole document rather than an `update` of three fields: the
/// in-memory Firestore of the tests merges a map given to `update` into
/// the old one, where the server replaces it; a whole document is
/// replaced by both.
Map<String, Object?> changedAdminDocument(
  Map<String, Object?> stored, {
  required MemberName name,
  required AdminGrants grants,
}) => {
  ...stored,
  'name': name.text,
  'updatedAt': FieldValue.serverTimestamp(),
  'centres': centresDocument(grants),
};

/// The `centres` map of [grants]: each CS key with its permissions' names,
/// the keys sorted and the permissions in the order of [Permission], so
/// the same grants always make the same document. The global permissions
/// are left out: only the console writes them.
Map<String, List<String>> centresDocument(AdminGrants grants) {
  final names = {
    for (final entry in _permissions.entries) entry.value: entry.key,
  };
  final keys = [for (final centre in grants.centres) centre]
    ..sort((a, b) => a.value.compareTo(b.value));
  return {
    for (final centre in keys)
      centre.value: [
        for (final permission in Permission.values)
          if (grants.may(permission, centre)) names[permission]!,
      ],
  };
}
