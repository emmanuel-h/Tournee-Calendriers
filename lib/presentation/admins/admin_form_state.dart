import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/shared/same_items.dart';
import 'package:tournee_calendriers/presentation/admins/admins_state.dart';

/// What the form of « + Ajouter » or « Modifier » starts from (PLAN §5.23,
/// AdminEdit mockup): the [admin] changed (null for a new one) and the
/// centres de secours the app knows, to pick from. The key of the form's
/// provider, so equal by value.
final class AdminFormSubject {
  AdminFormSubject({this.admin, required List<RescueCentre> centres})
    : centres = List.unmodifiable(centres);

  final Administrator? admin;
  final List<RescueCentre> centres;

  @override
  bool operator ==(Object other) =>
      other is AdminFormSubject &&
      other.admin == admin &&
      sameItems(other.centres, centres);

  @override
  int get hashCode => Object.hash(admin, Object.hashAll(centres));
}

/// One CS of the form: « CS VILLEFRANCHE   Tout ☑ » over its four
/// permissions.
final class CentreSection {
  CentreSection({
    required this.key,
    required this.name,
    required Set<Permission> permissions,
  }) : permissions = Set.unmodifiable(permissions);

  final RescueCentreKey key;

  /// « CS Villefranche »; its key when the app knows no name for it.
  final String name;

  /// The permissions ticked.
  final Set<Permission> permissions;

  /// « Tout » ticked: the four are.
  bool get all => permissions.length == Permission.values.length;

  CentreSection withPermissions(Set<Permission> permissions) =>
      CentreSection(key: key, name: name, permissions: permissions);

  @override
  bool operator ==(Object other) =>
      other is CentreSection &&
      other.key == key &&
      other.name == name &&
      other.permissions.length == permissions.length &&
      other.permissions.containsAll(permissions);

  @override
  int get hashCode =>
      Object.hash(key, name, Object.hashAllUnordered(permissions));
}

/// The form « Nouvel administrateur » or « Léa » (PLAN §5.23, AdminEdit
/// mockup).
final class AdminFormState {
  AdminFormState({
    required this.editing,
    required this.identifier,
    required this.name,
    required List<CentreSection> sections,
    required List<RescueCentre> addable,
    this.saving = false,
    this.failure,
    this.saved = false,
  }) : sections = List.unmodifiable(sections),
       addable = List.unmodifiable(addable);

  /// The administrator changed; null for « Nouvel administrateur ».
  final Administrator? editing;

  /// The identifier as typed or pasted; for « Modifier », the
  /// administrator's, which cannot change.
  final String identifier;

  /// The name as typed.
  final String name;

  /// The CS of the administrator, in the order they were added.
  final List<CentreSection> sections;

  /// The known CS not in [sections] yet: « + Ajouter un centre de
  /// secours » lists them, and is gone with none left.
  final List<RescueCentre> addable;

  /// « Ajouter Léa » / « Enregistrer » was tapped and the server has not
  /// answered yet.
  final bool saving;

  /// Why the last « Ajouter » / « Enregistrer » did nothing; cleared by the
  /// next change.
  final AdminsProblem? failure;

  /// The server took it: the screen goes back to the list.
  final bool saved;

  /// Whether this is « Nouvel administrateur ».
  bool get isNew => editing == null;

  /// The title of « Modifier »: the name, or the start and end of the
  /// identifier for one without a name.
  String? get editedName => switch (editing) {
    null => null,
    final admin => admin.name?.text ?? shortIdentifier(admin.id),
  };

  /// Why the identifier cannot be taken, once something is typed (the
  /// empty field says nothing: the button is simply off).
  DeviceIdentifierFailure? get identifierProblem =>
      switch (DeviceIdentifier.parse(identifier)) {
        Ok() || Err(failure: DeviceIdentifierFailure.blank) => null,
        Err(failure: DeviceIdentifierFailure.malformed) =>
          DeviceIdentifierFailure.malformed,
      };

  /// The four last characters to check together (« Ha4s »), once the
  /// identifier has the shape of one.
  String? get lastFour => switch (DeviceIdentifier.parse(identifier)) {
    Ok(:final value) => value.value.substring(value.value.length - 4),
    Err() => null,
  };

  /// The name, once valid; null while blank or too long.
  MemberName? get validName => switch (MemberName.create(name)) {
    Ok(:final value) => value,
    Err() => null,
  };

  /// Whether the name is longer than the 30 characters taken (« Nom limité
  /// à 30 caractères. »).
  bool get nameTooLong => switch (MemberName.create(name)) {
    Err(failure: MemberNameFailure.tooLong) => true,
    Ok() || Err(failure: MemberNameFailure.blank) => false,
  };

  /// « Ajouter Léa » / « Enregistrer » is on: a valid name, an identifier
  /// of the right shape for a new administrator (the one changed has
  /// theirs already), and nothing on its way.
  bool get canSave =>
      !saving && (!isNew || lastFour != null) && validName != null;

  AdminFormState copyWith({
    String? identifier,
    String? name,
    List<CentreSection>? sections,
    List<RescueCentre>? addable,
    bool? saving,
    AdminsProblem? Function()? failure,
    bool? saved,
  }) => AdminFormState(
    editing: editing,
    identifier: identifier ?? this.identifier,
    name: name ?? this.name,
    sections: sections ?? this.sections,
    addable: addable ?? this.addable,
    saving: saving ?? this.saving,
    failure: failure == null ? this.failure : failure(),
    saved: saved ?? this.saved,
  );
}
