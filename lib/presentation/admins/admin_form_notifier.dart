import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/presentation/admins/admin_form_state.dart';
import 'package:tournee_calendriers/presentation/admins/admins_state.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';

/// The form of « + Ajouter » or « Modifier » (`family`: one per
/// [AdminFormSubject]; `autoDispose`: forgotten when the screen goes, so
/// each opening starts from the server's list).
final adminFormProvider = NotifierProvider.autoDispose
    .family<AdminFormNotifier, AdminFormState, AdminFormSubject>(
      AdminFormNotifier.new,
    );

/// « Nouvel administrateur » or « Léa » (PLAN §5.23, AdminEdit mockup): the
/// identifier pasted (only for a new one), the name, the CS with their
/// four permissions (« Tout » ticks or unticks them all), « + Ajouter un
/// centre de secours », then « Ajouter Léa » or « Enregistrer », which
/// waits for the server.
final class AdminFormNotifier extends Notifier<AdminFormState> {
  AdminFormNotifier(this.subject);

  final AdminFormSubject subject;

  @override
  AdminFormState build() {
    final admin = subject.admin;
    final names = {
      for (final centre in subject.centres) centre.key: centre.name,
    };
    final sections = [
      if (admin != null)
        for (final centre in admin.grants.centres)
          CentreSection(
            key: centre,
            name: names[centre] ?? centre.value,
            permissions: admin.grants.inCentre(centre),
          ),
    ];
    return AdminFormState(
      editing: admin,
      identifier: admin?.id.value ?? '',
      name: admin?.name?.text ?? '',
      sections: sections,
      addable: _notIn(sections),
    );
  }

  /// The identifier field; fixed for « Modifier ».
  void setIdentifier(String text) {
    if (!state.isNew) return;
    state = state.copyWith(identifier: text, failure: () => null);
  }

  void setName(String text) =>
      state = state.copyWith(name: text, failure: () => null);

  /// Ticks or unticks [permission] in the CS [centre].
  void toggle(RescueCentreKey centre, Permission permission) =>
      _change(centre, (permissions) {
        final changed = {...permissions};
        if (!changed.remove(permission)) changed.add(permission);
        return changed;
      });

  /// « Tout »: ticks the four permissions of [centre], or unticks them all
  /// when they already are.
  void toggleAll(RescueCentreKey centre) => _change(
    centre,
    (permissions) => permissions.length == Permission.values.length
        ? const {}
        : Permission.values.toSet(),
  );

  /// « + Ajouter un centre de secours » → [centre]: its section, every
  /// permission off, at the end.
  void addCentre(RescueCentre centre) {
    if (!state.addable.contains(centre)) return;
    final sections = [
      ...state.sections,
      CentreSection(key: centre.key, name: centre.name, permissions: const {}),
    ];
    state = state.copyWith(
      sections: sections,
      addable: _notIn(sections),
      failure: () => null,
    );
  }

  /// « Ajouter Léa » / « Enregistrer »: once the server took it, [saved]
  /// says so; otherwise [failure] says why. A CS left with no permission
  /// is not written.
  Future<void> save() async {
    final name = state.validName;
    final admin = state.editing;
    final id = admin?.id ?? _typedId();
    if (!state.canSave || name == null || id == null) return;
    state = state.copyWith(saving: true, failure: () => null);
    final centres = {
      for (final section in state.sections) section.key: section.permissions,
    };
    final result = admin == null
        ? await ref.read(addAdminProvider)(id: id, name: name, centres: centres)
        : await ref.read(changeAdminProvider)(
            admin,
            name: name,
            centres: centres,
          );
    // The screen may have closed while the server answered.
    if (!ref.mounted) return;
    state = switch (result) {
      Ok() => state.copyWith(saving: false, saved: true),
      Err(:final failure) => state.copyWith(
        saving: false,
        failure: () => AdminsProblem.of(failure),
      ),
    };
  }

  /// The identifier typed, once it has the shape of one (`canSave` says
  /// it has, before [save] asks).
  MemberId? _typedId() => switch (DeviceIdentifier.parse(state.identifier)) {
    Ok(:final value) => value,
    Err() => null,
  };

  void _change(
    RescueCentreKey centre,
    Set<Permission> Function(Set<Permission>) change,
  ) {
    state = state.copyWith(
      sections: [
        for (final section in state.sections)
          section.key == centre
              ? section.withPermissions(change(section.permissions))
              : section,
      ],
      failure: () => null,
    );
  }

  /// The known centres not among [sections], in the order they were
  /// listed.
  List<RescueCentre> _notIn(List<CentreSection> sections) {
    final taken = {for (final section in sections) section.key};
    return [
      for (final centre in subject.centres)
        if (!taken.contains(centre.key)) centre,
    ];
  }
}
