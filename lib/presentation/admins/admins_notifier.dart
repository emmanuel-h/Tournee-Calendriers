import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/application/ports/admin_directory.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/presentation/admins/admin_form_state.dart';
import 'package:tournee_calendriers/presentation/admins/admins_state.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';

/// The administrators, for the Administrateurs screen and the count of
/// Paramètres (PLAN §5.23). `autoDispose`: asked of the server again each
/// time Paramètres opens, so never older than the screen.
final adminsProvider =
    NotifierProvider.autoDispose<AdminsNotifier, AdminsState>(
      AdminsNotifier.new,
    );

/// Lists the administrators and the known centres de secours (to name
/// each CS, and for « + Ajouter un centre de secours »), and removes one.
/// Needs the network: the phone's copy may be stale.
final class AdminsNotifier extends Notifier<AdminsState> {
  /// The administrators last listed, by uid, for the form and [remove].
  final _admins = <MemberId, Administrator>{};

  /// The centres de secours last listed, by name.
  List<RescueCentre> _centres = const [];

  @override
  AdminsState build() {
    // `unawaited`: `build` must return the state now, the answer sets it
    // later.
    unawaited(_load());
    return const AdminsLoading();
  }

  /// « Réessayer », after the server could not be reached.
  Future<void> retry() async {
    state = const AdminsLoading();
    await _load();
  }

  /// After a change: the list asked again, the old one shown meanwhile.
  Future<void> refresh() => _load();

  /// What the form of « + Ajouter » (null [admin]) or of « Modifier »
  /// starts from; null while the list is not shown, or for an
  /// administrator it does not hold.
  AdminFormSubject? formFor(MemberId? admin) {
    if (state is! AdminsShown) return null;
    if (admin == null) return AdminFormSubject(centres: _centres);
    final known = _admins[admin];
    if (known == null) return null;
    return AdminFormSubject(admin: known, centres: _centres);
  }

  /// « Retirer », once confirmed: removes [admin], then lists again.
  /// Returns why it failed, or null once done.
  Future<AdminsProblem?> remove(MemberId admin) async {
    final known = _admins[admin];
    if (known == null) return null;
    final removed = await ref.read(removeAdminProvider)(known);
    if (!ref.mounted) return null;
    switch (removed) {
      case Ok():
        await refresh();
        return null;
      case Err(:final failure):
        return AdminsProblem.of(failure);
    }
  }

  Future<void> _load() async {
    // Both at once: the list waits for the slower only.
    final (listed, centres) = await (
      ref.read(listAdminsProvider)(),
      ref.read(listRescueCentresProvider)(),
    ).wait;
    // The screen may have closed while the server answered.
    if (!ref.mounted) return;
    switch ((listed, centres)) {
      case (Ok(value: final list), Ok(value: final known)):
        _admins
          ..clear()
          ..addEntries([
            for (final admin in list.admins) MapEntry(admin.id, admin),
          ]);
        _centres = known;
        state = AdminsShown.of(
          list.admins,
          caller: list.caller,
          centres: known,
        );
      case (Err(failure: AdminsFailure.refused), _):
        state = const AdminsRefused();
      // Listing the centres fails only without network: it needs no admin
      // power.
      case (Err(), _) || (_, Err()):
        state = const AdminsOffline();
    }
  }
}
