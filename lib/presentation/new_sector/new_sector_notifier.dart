import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/application/use_cases/create_sector.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/insee_code.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/presentation/account/account_notifier.dart';
import 'package:tournee_calendriers/presentation/account/account_state.dart';
import 'package:tournee_calendriers/presentation/admin/admin_notifier.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';
import 'package:tournee_calendriers/presentation/import_streets/import_state.dart';
import 'package:tournee_calendriers/presentation/new_sector/new_sector_state.dart';

/// How long the duplicate check waits after the last change of the centre
/// or the number, so typing « 149 » asks the server once, not three times.
/// A provider so tests can set it to zero.
final duplicateCheckDelayProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 300),
);

/// « Nouveau secteur ». `autoDispose`: each visit starts afresh.
final newSectorProvider =
    NotifierProvider.autoDispose<NewSectorNotifier, NewSectorState>(
      NewSectorNotifier.new,
    );

/// « Nouveau secteur » (PLAN §5.2, §5.23): the centre de secours picked
/// from those where the admin holds « Secteurs » (the only one picked at
/// once), or a new one typed by the holder of « centres »; the communes
/// it covers, the number checked as it is typed, the year (the CS's once
/// it has one, PLAN §5.22), then « Créer », which shows the code and the
/// QR code once done.
///
/// Everything asked of the server waits for the phone's account
/// (`accountProvider`): after an offline first start, « Réessayer » there
/// is enough, no restart.
final class NewSectorNotifier extends Notifier<NewSectorState> {
  /// Raised by each change of the centre or the number, and by « Créer ».
  /// A check remembers the value it started with and gives up when it has
  /// changed: that is both the pause in the typing and the guard against a
  /// late answer about an older number.
  var _checks = 0;

  /// Raised by each centre picked: the year of an older pick answering
  /// late is ignored.
  var _yearReads = 0;

  @override
  NewSectorState build() {
    // `listen`, not `watch`: the account signing in must not start the
    // form again, only let it ask the server.
    ref.listen(accountProvider, (_, account) => _follow(account));
    // `listen` too: grants known later (the phone's copy, then the
    // server) list the admin's CS without starting the form again.
    ref.listen(adminProvider, (_, grants) {
      state = state.copyWith(grants: grants);
      _pickTheOnlyChoice();
    });
    final signedIn = ref.read(accountProvider) is AccountSignedIn;
    if (signedIn) {
      // After `build` has returned: the state does not exist before.
      scheduleMicrotask(_askServer);
    }
    return NewSectorState.start(
      // The year on the phone's calendar.
      initialYear: '${ref.read(clockProvider).now().toLocal().year}',
      signedIn: signedIn,
      hasName: ref.read(readPhoneSettingsProvider)().name != null,
      grants: ref.read(adminProvider),
    );
  }

  void _follow(AccountState account) {
    final signedIn = account is AccountSignedIn;
    if (signedIn == state.signedIn) return;
    state = state.copyWith(signedIn: signedIn);
    if (signedIn) _askServer();
  }

  /// Now that the phone has its account: the known centres, and whether
  /// what is typed already exists.
  void _askServer() {
    if (!ref.mounted) return;
    unawaited(_listCentres());
    unawaited(_check());
  }

  Future<void> _listCentres() async {
    state = state.copyWith(known: const CentresLoading());
    final listed = await ref.read(listRescueCentresProvider)();
    if (!ref.mounted) return;
    state = state.copyWith(
      known: switch (listed) {
        Ok(:final value) => CentresLoaded(value),
        Err() => const CentresUnavailable(),
      },
    );
    _pickTheOnlyChoice();
  }

  /// « Réessayer » once the centres could not be listed.
  Future<void> retryCentres() => _listCentres();

  /// With a single CS to choose from, it is picked at once (PLAN §5.2):
  /// the sheet would offer nothing else to an admin of one CS.
  void _pickTheOnlyChoice() {
    final choices = state.choices;
    if (state.centre != null || state.isCreated || choices.length != 1) {
      return;
    }
    chooseCentre(choices.single);
  }

  /// A centre of the sheet is picked: a known CS, where the admin holds
  /// « Secteurs ».
  void chooseCentre(RescueCentre centre) {
    state = state.copyWith(centre: centre, centreIsNew: false);
    unawaited(_check());
    unawaited(_readYear(centre));
  }

  /// A new CS typed under « + Nouveau centre de secours » is picked:
  /// created with the secteur, its year typed. Only for the holder of
  /// « centres », and only for a station the app does not know.
  void chooseNewCentre(RescueCentre centre) {
    if (!state.mayAddCentre) return;
    if (state.checkNewCentre(centre.name) is! NewCentreFree) return;
    _yearReads++;
    state = state.copyWith(
      centre: centre,
      centreIsNew: true,
      centreYear: const CentreYearOpen(),
    );
    unawaited(_check());
  }

  /// The year of [centre], which « Créer » waits for. Not told (no secteur
  /// there, secteurs on different years, no answer): the creator types it.
  Future<void> _readYear(RescueCentre centre) async {
    final read = ++_yearReads;
    state = state.copyWith(centreYear: const CentreYearLoading());
    final year = await ref.read(readCentreYearProvider)(centre);
    if (!ref.mounted || read != _yearReads) return;
    state = state.copyWith(
      centreYear: switch (year) {
        Ok(value: final year?) => CentreYearOfCentre(
          year.year,
          ended: year.isEnded,
        ),
        Ok() || Err() => const CentreYearOpen(),
      },
    );
  }

  /// A commune picked under « Ajouter une commune… »: a chip after the
  /// others. One already picked, or one too many, changes nothing.
  void addCommune(CommuneOption commune) {
    if (!state.canAddCommune) return;
    if (state.communes.any((other) => other.inseeCode == commune.inseeCode)) {
      return;
    }
    state = state.copyWith(communes: [...state.communes, commune]);
  }

  /// ✕ on the chip of the commune [code].
  void removeCommune(InseeCode code) => state = state.copyWith(
    communes: [
      for (final commune in state.communes)
        if (commune.inseeCode != code) commune,
    ],
  );

  /// « N° de secteur » changed to [text].
  void typeNumber(String text) {
    final number = SectorNumber.parse(text);
    state = state.copyWith(
      number: () => _valueOf(number),
      numberInvalid: text.trim().isNotEmpty && number is Err,
    );
    unawaited(_check());
  }

  /// « Année » changed to [text].
  void typeYear(String text) {
    final year = CampaignYear.parse(text);
    state = state.copyWith(
      year: () => _valueOf(year),
      yearInvalid: text.trim().isNotEmpty && year is Err,
    );
  }

  /// Asks, after a pause in the typing, whether the number exists in the
  /// picked centre.
  Future<void> _check() async {
    final check = ++_checks;
    final (centre, number) = (state.centre, state.number);
    state = state.copyWith(duplicate: DuplicateCheck.unknown);
    if (centre == null || number == null || !state.signedIn) return;
    await Future<void>.delayed(ref.read(duplicateCheckDelayProvider));
    if (!ref.mounted || check != _checks) return;
    final taken = await ref.read(checkSectorTakenProvider)(centre, number);
    if (!ref.mounted || check != _checks) return;
    state = state.copyWith(
      duplicate: switch (taken) {
        Ok(value: true) => DuplicateCheck.taken,
        Ok(value: false) => DuplicateCheck.free,
        // Not known: « Créer » still asks the server, which refuses a
        // duplicate.
        Err() => DuplicateCheck.unknown,
      },
    );
  }

  /// « Créer »: creates the secteur and opens it on the phone; the screen
  /// then shows its code. A number taken meanwhile shows as taken.
  Future<void> create() async {
    final name = ref.read(readPhoneSettingsProvider)().name;
    if (!state.canCreate || name == null) return;
    // An answer to a check started before must not overwrite this one's.
    _checks++;
    final (centre, number, year, ended) = (
      state.centre!,
      state.number!,
      state.campaign!,
      state.campaignEnded,
    );
    state = state.copyWith(run: const CreateInProgress());
    final created = await ref.read(createSectorProvider)(
      centre: centre,
      number: number,
      campaign: year,
      creatorName: name,
      communes: [for (final commune in state.communes) commune.sectorCommune],
      campaignEnded: ended,
    );
    if (!ref.mounted) return;
    state = switch (created) {
      Ok(:final value) => state.copyWith(run: SectorCreated.of(value)),
      Err(failure: CreateSectorFailure.alreadyExists) => state.copyWith(
        run: const CreateIdle(),
        duplicate: DuplicateCheck.taken,
      ),
      Err(failure: CreateSectorFailure.noNetwork) => state.copyWith(
        run: const CreateOffline(),
      ),
      Err(failure: CreateSectorFailure.notAdmin) => state.copyWith(
        run: const CreateNotAdmin(),
      ),
    };
  }
}

/// The value of [result], or null when it failed.
T? _valueOf<T, F>(Result<T, F> result) => switch (result) {
  Ok(:final value) => value,
  Err() => null,
};
