import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/shared/same_items.dart';
import 'package:tournee_calendriers/presentation/import_streets/import_state.dart';

/// The centres de secours the app knows (`rescueCentres`), as far as the
/// screen got them. `sealed`: the picker handles each case.
sealed class KnownCentres {
  const KnownCentres();
}

/// Not asked yet (the phone signs in first), or on their way.
final class CentresLoading extends KnownCentres {
  const CentresLoading();
}

/// The [centres] the app knows, by name: every one, the admin's or not, so
/// a new CS typed can be told apart from a known one.
final class CentresLoaded extends KnownCentres {
  CentresLoaded(List<RescueCentre> centres)
    : centres = List.unmodifiable(centres);

  final List<RescueCentre> centres;

  @override
  bool operator ==(Object other) =>
      other is CentresLoaded && sameItems(other.centres, centres);

  @override
  int get hashCode => Object.hashAll(centres);
}

/// The server could not be reached: nothing to pick (« Réessayer »).
final class CentresUnavailable extends KnownCentres {
  const CentresUnavailable();
}

/// What the server said of the number in the chosen centre (« Le secteur
/// 49 du CS Villefranche existe déjà »).
enum DuplicateCheck {
  /// Not asked yet, on its way, or the server could not be reached.
  unknown,

  /// No secteur has this number in this centre.
  free,

  /// The secteur exists: ask its creator for the code.
  taken,
}

/// Where « Créer » stands. `sealed`: the screen handles each case.
sealed class CreateRun {
  const CreateRun();
}

/// Nothing asked yet, or asked again after a refusal.
final class CreateIdle extends CreateRun {
  const CreateIdle();
}

/// The secteur is being created on the server.
final class CreateInProgress extends CreateRun {
  const CreateInProgress();
}

/// The server could not be reached (« Pas de réseau »): « Créer » again.
final class CreateOffline extends CreateRun {
  const CreateOffline();
}

/// The server refused: the member is no longer an admin (« Vous n'êtes
/// plus administrateur. »). « Créer » stays off: asking again would be
/// refused again.
final class CreateNotAdmin extends CreateRun {
  const CreateNotAdmin();
}

/// The secteur exists and is open on the phone: its code and QR code to
/// show the team (Create mockup).
final class SectorCreated extends CreateRun {
  const SectorCreated({
    required this.number,
    required this.centre,
    required this.code,
    required this.qrData,
  });

  /// [sector] as stored.
  factory SectorCreated.of(Sector sector) => SectorCreated(
    number: sector.number.value,
    centre: sector.centre.name,
    code: sector.joinCode.display,
    qrData: sector.joinCode.value,
  );

  final int number;
  final String centre;

  /// The code as shown, `K7P-2QX`.
  final String code;

  /// What the QR code holds: the code alone, `K7P2QX` (PLAN §5.2).
  final String qrData;

  @override
  bool operator ==(Object other) =>
      other is SectorCreated &&
      other.number == number &&
      other.centre == centre &&
      other.code == code &&
      other.qrData == qrData;

  @override
  int get hashCode => Object.hash(number, centre, code, qrData);

  @override
  String toString() => 'SectorCreated($number, $centre, $code)';
}

/// The year « Année » shows (PLAN §5.22, « Secteurs follow the CS »).
/// `sealed`: the screen handles each case.
sealed class CentreYear {
  const CentreYear();
}

/// The creator types it: no CS picked yet, a new CS, or one without a year
/// of its own (no secteur yet, secteurs on different years, or the server
/// could not tell).
final class CentreYearOpen extends CentreYear {
  const CentreYearOpen();
}

/// The year of the CS picked is on its way: « Créer » waits for it.
final class CentreYearLoading extends CentreYear {
  const CentreYearLoading();
}

/// The CS picked works on [year]: the new secteur is created in it,
/// « 2026 (celle du CS) », not to be changed; ended when the CS [ended] it
/// (PLAN §5.22: secteurs follow the CS).
final class CentreYearOfCentre extends CentreYear {
  const CentreYearOfCentre(this.year, {this.ended = false});

  final CampaignYear year;

  /// Whether the CS ended [year] (« Terminer »): the new secteur's first
  /// campaign is created ended too.
  final bool ended;

  @override
  bool operator ==(Object other) =>
      other is CentreYearOfCentre && other.year == year && other.ended == ended;

  @override
  int get hashCode => Object.hash(year, ended);

  @override
  String toString() =>
      'CentreYearOfCentre(${year.value}${ended ? ', ended' : ''})';
}

/// What the name typed for « + Nouveau centre de secours » would give.
/// `sealed`: the screen words each case.
sealed class NewCentreCheck {
  const NewCentreCheck();
}

/// Nothing names a station yet: « Ajouter » stays off, nothing is said.
final class NewCentreBlank extends NewCentreCheck {
  const NewCentreBlank();
}

/// Longer than `RescueCentre.maxLength` (« Nom limité à 80 caractères. »).
final class NewCentreTooLong extends NewCentreCheck {
  const NewCentreTooLong();
}

/// The app already knows that station, as [known] (« CS Villefranche
/// existe déjà. »): it is picked from the list, by an admin with
/// « Secteurs » in it.
final class NewCentreKnown extends NewCentreCheck {
  const NewCentreKnown(this.known);

  final RescueCentre known;

  @override
  bool operator ==(Object other) =>
      other is NewCentreKnown && other.known == known;

  @override
  int get hashCode => known.hashCode;
}

/// A station the app does not know: [centre] may be added.
final class NewCentreFree extends NewCentreCheck {
  const NewCentreFree(this.centre);

  final RescueCentre centre;

  @override
  bool operator ==(Object other) =>
      other is NewCentreFree && other.centre == centre;

  @override
  int get hashCode => centre.hashCode;
}

/// What « Nouveau secteur » shows (PLAN §5.2, §5.23; Create, CreateTaken
/// and CreateCentre mockups). Immutable: the notifier replaces it with
/// [copyWith].
final class NewSectorState {
  NewSectorState({
    required this.signedIn,
    required this.hasName,
    required this.grants,
    required this.centre,
    required this.centreIsNew,
    required this.known,
    required this.centreYear,
    required this.number,
    required this.numberInvalid,
    required this.initialYear,
    required this.year,
    required this.yearInvalid,
    required this.duplicate,
    required this.run,
    List<CommuneOption> communes = const [],
  }) : communes = List.unmodifiable(communes);

  /// The form as it opens: the year pre-filled with [initialYear].
  factory NewSectorState.start({
    required String initialYear,
    required bool signedIn,
    required bool hasName,
    AdminGrants grants = AdminGrants.none,
  }) {
    final year = switch (CampaignYear.parse(initialYear)) {
      Ok(:final value) => value,
      Err() => null,
    };
    return NewSectorState(
      signedIn: signedIn,
      hasName: hasName,
      grants: grants,
      centre: null,
      centreIsNew: false,
      known: const CentresLoading(),
      centreYear: const CentreYearOpen(),
      number: null,
      numberInvalid: false,
      initialYear: initialYear,
      year: year,
      yearInvalid: year == null,
      duplicate: DuplicateCheck.unknown,
      run: const CreateIdle(),
    );
  }

  /// The phone has its account: the server can be asked.
  final bool signedIn;

  /// The member gave their first name, which the team will see.
  final bool hasName;

  /// What the phone may do as an admin (`adminProvider`): which CS it
  /// lists, and whether it may add one.
  final AdminGrants grants;

  /// The centre picked from the list or added; null until then.
  final RescueCentre? centre;

  /// [centre] is a new CS, typed under « + Nouveau centre de secours »:
  /// it is created with the secteur.
  final bool centreIsNew;

  final KnownCentres known;

  /// What « Année » shows for [centre].
  final CentreYear centreYear;

  /// The number typed, when valid.
  final SectorNumber? number;

  /// The number typed is not one (« Un numéro de 1 à 9999. »); a blank
  /// field is not invalid, only incomplete.
  final bool numberInvalid;

  /// What « Année » holds when the screen opens: the current year.
  final String initialYear;

  /// The year typed, when valid (used while [centreYear] is open).
  final CampaignYear? year;

  /// The year typed is not one (« Une année de 2000 à 2099. »).
  final bool yearInvalid;
  final DuplicateCheck duplicate;
  final CreateRun run;

  /// « Communes »: the communes picked, in the order picked (a chip each,
  /// with ✕). At least one is needed to « Créer ».
  final List<CommuneOption> communes;

  /// « Ajouter une commune… » shows: the form is not done with, and the
  /// secteur may cover one more commune.
  bool get canAddCommune =>
      communes.length < Sector.maxCommunes && run is! SectorCreated;

  List<RescueCentre> get _knownCentres => switch (known) {
    CentresLoaded(:final centres) => centres,
    CentresLoading() || CentresUnavailable() => const [],
  };

  /// The sheet of « Centre de secours »: the known centres where the
  /// admin holds « Secteurs » (PLAN §5.23), by name. No free text: a CS
  /// not listed is not the admin's to create secteurs in.
  List<RescueCentre> get choices => [
    for (final centre in _knownCentres)
      if (grants.may(Permission.sectors, centre.key)) centre,
  ];

  /// « + Nouveau centre de secours » shows: only for the holder of the
  /// global « centres » (the super admin), whom the rules alone let
  /// create a CS.
  bool get mayAddCentre => grants.holds(GlobalPermission.centres);

  /// What [typed], under « + Nouveau centre de secours », would add.
  /// Compared as stations (`RescueCentreKey`) with every centre the app
  /// knows: « CIS Villefranche » is the CS Villefranche.
  NewCentreCheck checkNewCentre(String typed) {
    switch (RescueCentre.create(typed)) {
      case Err(failure: RescueCentreFailure.blank):
        return const NewCentreBlank();
      case Err(failure: RescueCentreFailure.tooLong):
        return const NewCentreTooLong();
      case Ok(value: final centre):
        for (final known in _knownCentres) {
          if (known.isSameStationAs(centre)) return NewCentreKnown(known);
        }
        return NewCentreFree(centre);
    }
  }

  /// The year the secteur is created in: the CS's, or the one typed when
  /// the CS has none; null while it is on its way or the typed one is not
  /// a year.
  CampaignYear? get campaign => switch (centreYear) {
    CentreYearOfCentre(:final year) => year,
    CentreYearOpen() => year,
    CentreYearLoading() => null,
  };

  /// Whether the secteur is created in a year its CS ended (PLAN §5.22).
  bool get campaignEnded => switch (centreYear) {
    CentreYearOfCentre(:final ended) => ended,
    CentreYearOpen() || CentreYearLoading() => false,
  };

  /// « Créer » can be pressed.
  bool get canCreate =>
      signedIn &&
      hasName &&
      centre != null &&
      communes.isNotEmpty &&
      number != null &&
      campaign != null &&
      duplicate != DuplicateCheck.taken &&
      (run is CreateIdle || run is CreateOffline);

  /// The secteur exists: the form is done with.
  bool get isCreated => run is SectorCreated;

  /// A copy with the given fields replaced. [number] and [year] are
  /// functions so they can be set back to null: `copyWith(number: () =>
  /// null)`.
  NewSectorState copyWith({
    bool? signedIn,
    AdminGrants? grants,
    RescueCentre? centre,
    bool? centreIsNew,
    KnownCentres? known,
    CentreYear? centreYear,
    SectorNumber? Function()? number,
    bool? numberInvalid,
    CampaignYear? Function()? year,
    bool? yearInvalid,
    DuplicateCheck? duplicate,
    CreateRun? run,
    List<CommuneOption>? communes,
  }) => NewSectorState(
    signedIn: signedIn ?? this.signedIn,
    hasName: hasName,
    grants: grants ?? this.grants,
    centre: centre ?? this.centre,
    centreIsNew: centreIsNew ?? this.centreIsNew,
    known: known ?? this.known,
    centreYear: centreYear ?? this.centreYear,
    number: number == null ? this.number : number(),
    numberInvalid: numberInvalid ?? this.numberInvalid,
    initialYear: initialYear,
    year: year == null ? this.year : year(),
    yearInvalid: yearInvalid ?? this.yearInvalid,
    duplicate: duplicate ?? this.duplicate,
    run: run ?? this.run,
    communes: communes ?? this.communes,
  );
}
