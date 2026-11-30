import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/french_text.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/same_items.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';

// The view state of the Couverture (PLAN §5.22, mockups Couverture,
// CoverageGap, CoverageOutside, and the COUVERTURE rows of Centre): plain
// data, tested without widgets.

/// What the Couverture shows. `sealed`: the screens' `switch` handles each
/// case.
sealed class CoverageState {
  const CoverageState();
}

/// The server and the BAN are being asked.
final class CoverageLoading extends CoverageState {
  const CoverageLoading();

  @override
  bool operator ==(Object other) => other is CoverageLoading;

  @override
  int get hashCode => (CoverageLoading).hashCode;
}

/// Why the Couverture is not shown.
enum CoverageProblem {
  /// « Pas de réseau : la couverture ne peut pas être calculée. » and
  /// « Réessayer ».
  noNetwork,

  /// The BAN failed: « La Base Adresse Nationale ne répond pas. Réessayez
  /// plus tard. » and « Réessayer ».
  serviceUnavailable,

  /// The server refused: the phone no longer holds « Rues » in the CS. No
  /// « Réessayer »: it would be refused again.
  notAllowed,
}

/// The Couverture could not be read, for [problem].
final class CoverageFailed extends CoverageState {
  const CoverageFailed(this.problem);

  final CoverageProblem problem;

  @override
  bool operator ==(Object other) =>
      other is CoverageFailed && other.problem == problem;

  @override
  int get hashCode => Object.hash(CoverageFailed, problem);
}

/// Why setting a street aside, or « Rétablir », did not go through: said
/// in a snackbar.
enum OutsideActionFailure {
  /// « Pas de réseau. Réessayez une fois connecté. »
  noNetwork,

  /// « Vous n'avez plus la permission « Rues » dans ce centre. »
  notAllowed,
}

/// Why an action organising the CS (#178) did not go through: said in a
/// snackbar.
enum OrganiseProblem {
  /// « Pas de réseau. Réessayez une fois connecté. »
  noNetwork,

  /// « Vous n'avez plus la permission « Rues » dans ce centre. »
  notAllowed,

  /// « La Base Adresse Nationale ne répond pas. Réessayez plus tard. »
  serviceUnavailable,

  /// « La rue a changé entre-temps : la couverture est à jour. »
  gone,

  /// « Le secteur 50 a déjà cette rue : modifiez sa partie. »
  alreadyHeld,
}

/// How an action organising the CS ended (#178). `sealed`: the screen
/// handles each case.
sealed class OrganiseOutcome {
  const OrganiseOutcome();
}

/// Done; the Couverture is read again.
final class OrganiseDone extends OrganiseOutcome {
  const OrganiseDone();

  @override
  bool operator ==(Object other) => other is OrganiseDone;

  @override
  int get hashCode => (OrganiseDone).hashCode;

  @override
  String toString() => 'OrganiseDone';
}

/// Nothing was done: no Couverture shown, or the street already busy.
final class OrganiseSkipped extends OrganiseOutcome {
  const OrganiseSkipped();

  @override
  bool operator ==(Object other) => other is OrganiseSkipped;

  @override
  int get hashCode => (OrganiseSkipped).hashCode;

  @override
  String toString() => 'OrganiseSkipped';
}

/// Nothing was done, for [problem].
final class OrganiseRefused extends OrganiseOutcome {
  const OrganiseRefused(this.problem);

  final OrganiseProblem problem;

  @override
  bool operator ==(Object other) =>
      other is OrganiseRefused && other.problem == problem;

  @override
  int get hashCode => problem.hashCode;

  @override
  String toString() => 'OrganiseRefused(${problem.name})';
}

/// The new part leaves out [count] numbers with marks: the screen asks
/// first, then calls again confirmed.
final class OrganiseNeedsConfirmation extends OrganiseOutcome {
  const OrganiseNeedsConfirmation(this.count);

  final int count;

  @override
  bool operator ==(Object other) =>
      other is OrganiseNeedsConfirmation && other.count == count;

  @override
  int get hashCode => count.hashCode;

  @override
  String toString() => 'OrganiseNeedsConfirmation($count)';
}

/// The streets one secteur holds in « Rues dans un secteur »: « Secteur 49
/// (38) » and its rows.
final class HeldGroup {
  HeldGroup({required this.sector, required List<HeldStreet> streets})
    : streets = List.unmodifiable(streets);

  final SectorNumber sector;

  /// By name. Read-only.
  final List<HeldStreet> streets;

  @override
  bool operator ==(Object other) =>
      other is HeldGroup &&
      other.sector == sector &&
      sameItems(other.streets, streets);

  @override
  int get hashCode => Object.hash(sector, Object.hashAll(streets));

  @override
  String toString() => 'HeldGroup(${sector.value}, $streets)';
}

/// One street of the « Hors CS » list: « Chemin des Vignes » over
/// « Villefranche-sur-Saône · par Léa, le 12 déc. ».
final class OutsideRow {
  const OutsideRow({
    required this.street,
    required this.name,
    required this.commune,
    required this.byMe,
    required this.setAt,
    this.byName,
  });

  /// The row of [street], seen by [admin]: « par vous » when it is theirs.
  factory OutsideRow.of(OutsideStreet street, MemberId admin) => OutsideRow(
    street: street.id,
    name: street.name.text,
    commune: street.commune,
    byMe: street.setBy == admin,
    byName: street.setByName?.text,
    // The phone's time zone: « le 12 déc. » as the admin lived it.
    setAt: street.setAt.toLocal(),
  );

  /// Which street « Rétablir » puts back.
  final BanStreetId street;
  final String name;
  final String commune;

  /// « par vous ».
  final bool byMe;

  /// « par Léa »; null (and not [byMe]): no name said.
  final String? byName;
  final DateTime setAt;

  @override
  bool operator ==(Object other) =>
      other is OutsideRow &&
      other.street == street &&
      other.name == name &&
      other.commune == commune &&
      other.byMe == byMe &&
      other.byName == byName &&
      other.setAt == setAt;

  @override
  int get hashCode => Object.hash(street, name, commune, byMe, byName, setAt);

  @override
  String toString() =>
      'OutsideRow(${street.value}, $name, $commune, '
      '${byMe ? 'me' : byName ?? '-'}, $setAt)';
}

/// The Couverture, read: the cards of the communes, « SANS SECTEUR »,
/// « CHEVAUCHEMENTS », « Hors CS (n) », and the CS page's summary.
final class CoverageShown extends CoverageState {
  CoverageShown({
    required this.coverage,
    required this.admin,
    List<SectorNumber> sectors = const [],
    Set<BanStreetId> busy = const {},
    Set<StreetId> busyStreets = const {},
  }) : sectors = List.unmodifiable(sectors),
       busy = Set.unmodifiable(busy),
       busyStreets = Set.unmodifiable(busyStreets);

  final CentreCoverage coverage;

  /// The admin on the phone (« par vous »).
  final MemberId admin;

  /// The secteurs of the CS, by number: those a gap is added to, a street
  /// moved to (#178). Read-only.
  final List<SectorNumber> sectors;

  /// The gaps being set aside, put back or added to a secteur, and the
  /// overlaps being worked on: their button waits. Read-only.
  final Set<BanStreetId> busy;

  /// The streets of « Rues dans un secteur » being moved, removed or given
  /// a new part: their ⋮ waits. Read-only.
  final Set<StreetId> busyStreets;

  /// The secteurs of the CS but [sector], where a street of it may move.
  List<SectorNumber> sectorsBut(SectorNumber sector) => [
    for (final each in sectors)
      if (each != sector) each,
  ];

  /// « Rues dans un secteur » (#178): the streets held, grouped by secteur
  /// by number, those whose name holds [query] (accents, capitals and
  /// hyphens aside; every street when blank). A secteur with none is left
  /// out.
  List<HeldGroup> heldGroups([String query = '']) {
    final key = searchKey(query);
    final groups = <SectorNumber, List<HeldStreet>>{};
    for (final street in coverage.held) {
      if (key.isNotEmpty && !searchKey(street.name.text).contains(key)) {
        continue;
      }
      groups.putIfAbsent(street.sector, () => []).add(street);
    }
    return [
      for (final MapEntry(:key, :value) in groups.entries)
        HeldGroup(sector: key, streets: value),
    ];
  }

  /// Every street counted, in every commune: « 412 rues ».
  int get streets =>
      coverage.communes.fold(0, (sum, card) => sum + card.streets);

  /// Those a secteur holds: « 393 dans un secteur ».
  int get inSector =>
      coverage.communes.fold(0, (sum, card) => sum + card.inSector);

  /// The names of the communes, by name: « Couverture ·
  /// Villefranche-sur-Saône ».
  List<String> get communeNames => [
    for (final card in coverage.communes) card.commune.name,
  ];

  /// Whether a gap names its commune: only when there are several.
  bool get namesCommunes => coverage.communes.length > 1;

  /// Nothing to report: « ✓ Tout est couvert ».
  bool get allCovered => coverage.gaps.isEmpty && coverage.overlaps.isEmpty;

  /// The « Hors CS » list, the latest first.
  List<OutsideRow> get outside => [
    for (final street in coverage.outside) OutsideRow.of(street, admin),
  ];

  /// The same Couverture with [coverage], [busy] and [busyStreets]
  /// changed.
  CoverageShown copyWith({
    CentreCoverage? coverage,
    Set<BanStreetId>? busy,
    Set<StreetId>? busyStreets,
  }) => CoverageShown(
    coverage: coverage ?? this.coverage,
    admin: admin,
    sectors: sectors,
    busy: busy ?? this.busy,
    busyStreets: busyStreets ?? this.busyStreets,
  );

  @override
  bool operator ==(Object other) =>
      other is CoverageShown &&
      other.coverage == coverage &&
      other.admin == admin &&
      sameItems(other.sectors, sectors) &&
      other.busy.length == busy.length &&
      other.busy.containsAll(busy) &&
      other.busyStreets.length == busyStreets.length &&
      other.busyStreets.containsAll(busyStreets);

  @override
  int get hashCode => Object.hash(
    coverage,
    admin,
    Object.hashAll(sectors),
    Object.hashAllUnordered(busy),
    Object.hashAllUnordered(busyStreets),
  );

  @override
  String toString() =>
      'CoverageShown($coverage, ${admin.value}, $sectors, $busy, '
      '$busyStreets)';
}
