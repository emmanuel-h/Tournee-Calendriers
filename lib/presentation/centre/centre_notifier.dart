import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/application/use_cases/campaigns.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/presentation/admin/admin_notifier.dart';
import 'package:tournee_calendriers/presentation/centre/centre_state.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';

/// The CS page of one centre de secours.
///
/// `family`: one per centre, the one « Tous les secteurs » opened.
/// `autoDispose`: each visit asks the server again, so the page is never
/// older than the screen.
final centreProvider = NotifierProvider.autoDispose
    .family<CentreNotifier, CentreState, RescueCentre>(CentreNotifier.new);

/// Reads a centre de secours for its page (`ReadCentre`, PLAN §5.22) and
/// sends the admin's « Terminer », « Démarrer » and « Rouvrir » to the use
/// cases, then reads the page again: what the server now holds is what it
/// shows. Opens a secteur tapped. Needs the network.
final class CentreNotifier extends Notifier<CentreState> {
  CentreNotifier(this.centre);

  final RescueCentre centre;

  /// The page last read, shown again when the grants change.
  CentreReport? _report;

  @override
  CentreState build() {
    // `ref.listen`, not `ref.watch`: grants known later (the server after
    // the phone's copy) show or hide the actions without asking the
    // server for the page again.
    ref.listen(adminProvider, (_, grants) {
      final (report, shown) = (_report, state);
      if (report != null && shown is CentreShown) {
        state = CentreShown.of(report, grants).withRun(shown.run);
      }
    });
    // `unawaited`: `build` must return the state now, the answer sets it
    // later.
    unawaited(_load());
    return const CentreLoading();
  }

  /// « Réessayer », after the server could not be reached.
  Future<void> retry() async {
    state = const CentreLoading();
    await _load();
  }

  /// Opens the secteur [id] of SECTEURS on the normal screens, as the
  /// admin's own or as visited, as « Tous les secteurs » does.
  Future<void> open(SectorId id) async {
    final sectors = _report?.sectors ?? const <CentreSector>[];
    for (final sector in sectors) {
      if (sector.overview.id == id) {
        await ref.read(openAsAdminProvider)(sector.overview);
        return;
      }
    }
  }

  /// « Terminer » of « Terminer 2026 ? ».
  Future<void> end() => _run(
    CentreAction.end,
    (card) => card.canEnd ? card.year : null,
    (year) async => switch (await ref.read(endCampaignProvider)(centre, year)) {
      Ok() => null,
      Err(failure: EndCampaignFailure.noNetwork) =>
        CentreActionFailure.noNetwork,
      Err(failure: EndCampaignFailure.notAdmin) =>
        CentreActionFailure.notAllowed,
      Err(
        failure: EndCampaignFailure.noSector ||
            EndCampaignFailure.mixedYears ||
            EndCampaignFailure.otherYear,
      ) =>
        CentreActionFailure.changedMeanwhile,
    },
  );

  /// « Démarrer » of « Démarrer 2027 ? ».
  Future<void> start() => _run(
    CentreAction.start,
    (card) => card.canStart ? card.nextYear : null,
    (year) async =>
        switch (await ref.read(startCampaignProvider)(centre, year)) {
          Ok() => null,
          Err(failure: StartCampaignFailure.noNetwork) =>
            CentreActionFailure.noNetwork,
          Err(failure: StartCampaignFailure.notAdmin) =>
            CentreActionFailure.notAllowed,
          Err(
            failure: StartCampaignFailure.noSector ||
                StartCampaignFailure.mixedYears ||
                StartCampaignFailure.notLater ||
                StartCampaignFailure.notEnded,
          ) =>
            CentreActionFailure.changedMeanwhile,
        },
  );

  /// « Rouvrir 2026 ».
  Future<void> reopen() => _run(
    CentreAction.reopen,
    (card) => card.canReopen ? card.year : null,
    (year) async =>
        switch (await ref.read(reopenCampaignProvider)(centre, year)) {
          Ok() => null,
          Err(failure: ReopenCampaignFailure.noNetwork) =>
            CentreActionFailure.noNetwork,
          Err(failure: ReopenCampaignFailure.notAdmin) =>
            CentreActionFailure.notAllowed,
          Err(
            failure: ReopenCampaignFailure.noSector ||
                ReopenCampaignFailure.nextYearStarted ||
                ReopenCampaignFailure.notEnded,
          ) =>
            CentreActionFailure.changedMeanwhile,
        },
  );

  /// Runs [action] on the year [yearOf] picks from the card shown (null:
  /// the card does not offer it, nothing is done), one action at a time.
  /// Done, or refused because the year moved meanwhile, the page is read
  /// again; a failure the admin can act on stays under the card.
  Future<void> _run(
    CentreAction action,
    CampaignYear? Function(CampaignCard card) yearOf,
    Future<CentreActionFailure?> Function(CampaignYear year) act,
  ) async {
    final shown = state;
    if (shown is! CentreShown || shown.run is CentreRunning) return;
    final card = shown.card;
    final year = card == null ? null : yearOf(card);
    if (year == null) return;
    state = shown.withRun(CentreRunning(action));
    final failure = await act(year);
    if (!ref.mounted) return;
    switch (failure) {
      case null:
        await _load();
      case CentreActionFailure.changedMeanwhile:
        await _load();
        if (!ref.mounted) return;
        final read = state;
        if (read is CentreShown) {
          state = read.withRun(CentreFailed(action, failure));
        }
      case CentreActionFailure.noNetwork || CentreActionFailure.notAllowed:
        if (state case final CentreShown now) {
          state = now.withRun(CentreFailed(action, failure));
        }
    }
  }

  /// Reads the page from the server. After an action, the page shown
  /// stays, its button in progress, until the answer replaces it: the
  /// whole page does not blink.
  Future<void> _load() async {
    final read = await ref.read(readCentreProvider)(centre);
    if (!ref.mounted) return;
    switch (read) {
      case Ok(:final value):
        _report = value;
        state = CentreShown.of(value, ref.read(adminProvider));
      case Err(failure: DirectoryFailure.noNetwork):
        state = const CentreOffline();
      case Err(failure: DirectoryFailure.notAdmin):
        state = const CentreNotAdmin();
    }
  }
}
