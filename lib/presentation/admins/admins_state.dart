import 'package:tournee_calendriers/application/ports/admin_directory.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/french_text.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/same_items.dart';

/// What the Administrateurs screen shows the super admin (PLAN §5.23,
/// Admins mockup). `sealed`: the screen's `switch` handles each case.
sealed class AdminsState {
  const AdminsState();
}

/// The server is being asked.
final class AdminsLoading extends AdminsState {
  const AdminsLoading();
}

/// The server could not be reached (« Pas de réseau : la liste ne peut pas
/// être affichée. » and « Réessayer »).
final class AdminsOffline extends AdminsState {
  const AdminsOffline();
}

/// The server refused the list: the phone no longer holds the global
/// `admins` (« Vous n'êtes plus super administrateur. »).
final class AdminsRefused extends AdminsState {
  const AdminsRefused();
}

/// The administrators, the super admin on the phone first.
final class AdminsShown extends AdminsState {
  AdminsShown(List<AdminRow> rows) : rows = List.unmodifiable(rows);

  /// The rows of [admins], [caller] being the super admin on the phone,
  /// each CS named as [centres] name it (by its key when none does): the
  /// caller first, then the named administrators in French order, then
  /// the unnamed ones by identifier.
  factory AdminsShown.of(
    List<Administrator> admins, {
    required MemberId caller,
    required List<RescueCentre> centres,
  }) {
    final names = {for (final centre in centres) centre.key: centre.name};
    final sorted = [...admins]..sort((a, b) => _order(a, b, caller));
    return AdminsShown([
      for (final admin in sorted)
        AdminRow.of(admin, caller: caller, names: names),
    ]);
  }

  final List<AdminRow> rows;

  /// « Administrateurs  3 › » in Paramètres: the administrators other than
  /// the super admin on the phone.
  int get others => rows.where((row) => !row.isMe).length;

  static int _order(Administrator a, Administrator b, MemberId caller) {
    if (a.id == caller) return -1;
    if (b.id == caller) return 1;
    final (aName, bName) = (a.name, b.name);
    if (aName == null && bName == null) return a.id.value.compareTo(b.id.value);
    if (aName == null) return 1;
    if (bName == null) return -1;
    final byName = searchKey(aName.text).compareTo(searchKey(bName.text));
    return byName != 0 ? byName : a.id.value.compareTo(b.id.value);
  }

  @override
  bool operator ==(Object other) =>
      other is AdminsShown && sameItems(other.rows, rows);

  @override
  int get hashCode => Object.hashAll(rows);
}

/// What one administrator may do in one CS: « CS Villefranche : tout »,
/// « CS Gleizé : Campagne, Rues ».
final class CentreGrantLine {
  CentreGrantLine({required this.centre, required List<Permission> permissions})
    : permissions = List.unmodifiable(permissions);

  /// The CS's name (« CS Gleizé »).
  final String centre;

  /// The permissions held there, in the order of [Permission].
  final List<Permission> permissions;

  /// All four: « tout ».
  bool get all => permissions.length == Permission.values.length;

  @override
  bool operator ==(Object other) =>
      other is CentreGrantLine &&
      other.centre == centre &&
      sameItems(other.permissions, permissions);

  @override
  int get hashCode => Object.hash(centre, Object.hashAll(permissions));

  @override
  String toString() =>
      'CentreGrantLine($centre: ${permissions.map((p) => p.name).join(', ')})';
}

/// One administrator: « Manu (vous) » over « Super administrateur · CS
/// Villefranche : tout », « Sans nom » over « 7Hq2…Lc1 · aucune
/// permission », and what its ⋮ offers.
final class AdminRow {
  AdminRow({
    required this.id,
    required this.name,
    required this.shortId,
    required this.isMe,
    required this.isSuperAdmin,
    required List<CentreGrantLine> centres,
    required this.mayChange,
    required this.mayRemove,
  }) : centres = List.unmodifiable(centres);

  /// [admin] seen by the super admin [caller], each CS named by [names].
  factory AdminRow.of(
    Administrator admin, {
    required MemberId caller,
    required Map<RescueCentreKey, String> names,
  }) {
    final lines = [
      for (final centre in admin.grants.centres)
        CentreGrantLine(
          centre: names[centre] ?? centre.value,
          permissions: [
            for (final permission in Permission.values)
              if (admin.grants.may(permission, centre)) permission,
          ],
        ),
    ]..sort((a, b) => searchKey(a.centre).compareTo(searchKey(b.centre)));
    return AdminRow(
      id: admin.id,
      name: admin.name?.text,
      shortId: shortIdentifier(admin.id),
      isMe: admin.id == caller,
      isSuperAdmin: admin.isSuperAdmin,
      centres: lines,
      mayChange: admin.mayBeChangedBy(caller),
      mayRemove: admin.mayBeRemovedBy(caller),
    );
  }

  final MemberId id;

  /// Null for a document added in the console without one: « Sans nom ».
  final String? name;

  /// The start and the end of the identifier (« 7Hq2…Lc1 »), shown under
  /// « Sans nom » and in its place in a title.
  final String shortId;

  /// The super admin on the phone: « (vous) ».
  final bool isMe;

  /// Holds the global `admins`: « Super administrateur ».
  final bool isSuperAdmin;

  /// The CS and their permissions, by name; none reads « aucune
  /// permission ».
  final List<CentreGrantLine> centres;

  /// « Modifier » in the ⋮: the super admin's own row, or a document
  /// without a global permission.
  final bool mayChange;

  /// « Retirer » in the ⋮: never the super admin's own row, never a
  /// document with a global permission.
  final bool mayRemove;

  /// Whether the row has a ⋮ at all.
  bool get hasMenu => mayChange || mayRemove;

  @override
  bool operator ==(Object other) =>
      other is AdminRow &&
      other.id == id &&
      other.name == name &&
      other.shortId == shortId &&
      other.isMe == isMe &&
      other.isSuperAdmin == isSuperAdmin &&
      sameItems(other.centres, centres) &&
      other.mayChange == mayChange &&
      other.mayRemove == mayRemove;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    shortId,
    isMe,
    isSuperAdmin,
    Object.hashAll(centres),
    mayChange,
    mayRemove,
  );

  @override
  String toString() =>
      'AdminRow(${id.value}, $name, $shortId, me: $isMe, super: '
      '$isSuperAdmin, $centres, change: $mayChange, remove: $mayRemove)';
}

/// The start and the end of [id] (« 7Hq2…Lc1 »): enough to tell two
/// unnamed administrators apart. A short identifier (typed by hand in the
/// console) is shown whole.
String shortIdentifier(MemberId id) {
  final value = id.value;
  if (value.length <= 8) return value;
  return '${value.substring(0, 4)}…${value.substring(value.length - 3)}';
}

/// Why adding, changing or removing an administrator did nothing, as the
/// screens word it: the application's [AdminsFailure], which `ui/` may not
/// name.
enum AdminsProblem {
  /// « Pas de réseau : rien n'a changé. »
  noNetwork,

  /// « Vous n'êtes plus super administrateur. »
  refused,

  /// « Cet appareil est déjà administrateur. »
  alreadyAdmin,

  /// « Cet administrateur a été retiré entre-temps. »
  gone,

  /// « Ce compte ne se change que dans la console Firebase. »
  consoleOnly;

  /// The problem of [failure].
  static AdminsProblem of(AdminsFailure failure) => switch (failure) {
    AdminsFailure.noNetwork => noNetwork,
    AdminsFailure.refused => refused,
    AdminsFailure.alreadyAdmin => alreadyAdmin,
    AdminsFailure.gone => gone,
    AdminsFailure.consoleOnly => consoleOnly,
  };
}
