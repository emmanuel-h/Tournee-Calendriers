import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';

/// Why a pasted text cannot be a phone's identifier.
enum DeviceIdentifierFailure {
  /// Nothing but spaces.
  blank,

  /// Not the shape of an identifier: too short, too long, or holding
  /// anything but ASCII letters and digits.
  malformed,
}

/// The identifier of a phone (« Identifiant de l'appareil » in Paramètres,
/// PLAN §5.12): its account's uid, which the super admin pastes to name a
/// new administrator (PLAN §5.23).
///
/// Only its shape can be checked: whether an account has that uid is known
/// to Firebase Auth alone, which the phone cannot ask. A typo names nobody
/// and grants nothing, hence the four last characters checked together on
/// the screen.
abstract final class DeviceIdentifier {
  /// The shortest identifier taken. Firebase's anonymous uids have 28
  /// characters; a little room is left below, a fragment stays refused.
  static const minLength = 20;

  /// The longest: Firebase Auth's limit for a uid.
  static const maxLength = 128;

  static final _shape = RegExp('^[A-Za-z0-9]{$minLength,$maxLength}\$');

  /// The identifier in [text], the spaces and line breaks a paste brings
  /// around it dropped; fails with a [DeviceIdentifierFailure].
  static Result<MemberId, DeviceIdentifierFailure> parse(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return const Err(DeviceIdentifierFailure.blank);
    if (!_shape.hasMatch(trimmed)) {
      return const Err(DeviceIdentifierFailure.malformed);
    }
    return Ok(MemberId(trimmed));
  }
}

/// One administrator of the app as the Administrateurs screen lists them
/// (PLAN §5.23): their `admins/{uid}` document.
///
/// What the super admin may do to it follows the security rules: change
/// the [name] and the CS grants of any document but one holding a
/// `global` field, their own excepted; remove any document but one
/// holding a `global` field, so never their own. The global permissions
/// themselves are written only in the Firebase console.
final class Administrator {
  const Administrator({
    required this.id,
    this.name,
    this.grants = AdminGrants.none,
    this.holdsGlobal = false,
  });

  /// The uid of the administrator's phone.
  final MemberId id;

  /// The name the super admin gave; null for a document typed in the
  /// console without one (« Sans nom »).
  final MemberName? name;

  /// What the administrator may do, per centre de secours and globally.
  final AdminGrants grants;

  /// Whether the document holds a `global` field, whatever is in it: an
  /// empty list or an unknown name grants nothing, but the security rules
  /// still protect the document (`'global' in resource.data`).
  final bool holdsGlobal;

  /// Whether this is a « Super administrateur »: holds the global
  /// `admins`.
  bool get isSuperAdmin => grants.holds(GlobalPermission.admins);

  /// Whether the super admin [caller] may change the name and the CS
  /// grants: their own document, or one without a `global` field.
  bool mayBeChangedBy(MemberId caller) => id == caller || !holdsGlobal;

  /// Whether the super admin [caller] may remove it: never their own, never
  /// one with a `global` field, which only the console removes.
  bool mayBeRemovedBy(MemberId caller) => id != caller && !holdsGlobal;

  @override
  bool operator ==(Object other) =>
      other is Administrator &&
      other.id == id &&
      other.name == name &&
      other.grants == grants &&
      other.holdsGlobal == holdsGlobal;

  @override
  int get hashCode => Object.hash(id, name, grants, holdsGlobal);

  @override
  String toString() =>
      'Administrator(${id.value}, ${name?.text ?? '-'}, $grants'
      '${holdsGlobal ? ', global' : ''})';
}
