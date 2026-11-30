import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/commune.dart';
import 'package:tournee_calendriers/domain/shared/french_text.dart';
import 'package:tournee_calendriers/domain/shared/same_items.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street_coverage/number_span.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';

// The Couverture of a centre de secours (PLAN §5.22): every BAN street of
// the communes its secteurs use is expected in exactly one secteur, or in
// one part of a split street (§5.15). What no secteur holds is a gap
// (« SANS SECTEUR »), what two hold an overlap (« CHEVAUCHEMENTS »); a
// street set aside (« Hors CS ») is no longer a gap.

/// What one secteur of the CS holds of a BAN street: its number and the
/// part of the street (§5.15). An immutable value.
final class SectorHolding {
  const SectorHolding({required this.sector, required this.part});

  final SectorNumber sector;
  final StreetPart part;

  @override
  bool operator ==(Object other) =>
      other is SectorHolding && other.sector == sector && other.part == part;

  @override
  int get hashCode => Object.hash(sector, part);

  @override
  String toString() =>
      'SectorHolding(${sector.value}, ${part.odd}, '
      '${part.even})';
}

/// A street a secteur of the CS holds, as « Rues dans un secteur » lists it
/// and the actions of an overlap name it (#178, PLAN §5.22): « Rue des
/// Lilas » over « Impairs 1–57 · pairs 2–30 », or « Toute la rue · 58
/// numéros ». An immutable value.
final class HeldStreet {
  const HeldStreet({
    required this.sector,
    required this.street,
    required this.name,
    required this.part,
    required this.numberCount,
    this.banId,
  });

  /// The secteur holding it.
  final SectorNumber sector;

  /// The street in that secteur.
  final StreetId street;
  final StreetName name;

  /// The street in the BAN; null for a street typed in by hand.
  final BanStreetId? banId;
  final StreetPart part;

  /// How many numbers it shows (out of the Corbeille).
  final int numberCount;

  @override
  bool operator ==(Object other) =>
      other is HeldStreet &&
      other.sector == sector &&
      other.street == street &&
      other.name == name &&
      other.banId == banId &&
      other.part == part &&
      other.numberCount == numberCount;

  @override
  int get hashCode =>
      Object.hash(sector, street, name, banId, part, numberCount);

  @override
  String toString() =>
      'HeldStreet(${sector.value}, ${street.value}, ${name.text}, '
      '${banId?.value ?? '-'}, ${part.odd} ${part.even}, $numberCount)';
}

/// A street of a commune as the BAN lists it: enough for the Couverture
/// to count it and name it. Its numbers are asked only when a secteur
/// holds part of it (see [CentreCoverage.needsNumbers]).
final class BanStreet {
  const BanStreet({
    required this.id,
    required this.name,
    required this.numberCount,
  });

  final BanStreetId id;
  final StreetName name;

  /// How many numbers the BAN gives it; 0 for a place without houses.
  final int numberCount;

  @override
  bool operator ==(Object other) =>
      other is BanStreet &&
      other.id == id &&
      other.name == name &&
      other.numberCount == numberCount;

  @override
  int get hashCode => Object.hash(id, name, numberCount);

  @override
  String toString() => 'BanStreet(${id.value}, ${name.text}, $numberCount)';
}

/// The BAN streets of one commune the CS's secteurs use.
final class CommuneStreetList {
  CommuneStreetList({required this.commune, required List<BanStreet> streets})
    : streets = List.unmodifiable(streets);

  final Commune commune;

  /// Read-only.
  final List<BanStreet> streets;
}

/// Which numbers of a street are in no secteur. `sealed`: the screen's
/// `switch` words each kind.
sealed class GapNumbers {
  const GapNumbers();

  /// How many numbers are in no secteur; at least 1.
  int get count;
}

/// No secteur holds any number of the street (« Toute la rue · 22
/// numéros »).
final class WholeStreetGap extends GapNumbers {
  const WholeStreetGap(this.count);

  @override
  final int count;

  @override
  bool operator ==(Object other) =>
      other is WholeStreetGap && other.count == count;

  @override
  int get hashCode => Object.hash(WholeStreetGap, count);

  @override
  String toString() => 'WholeStreetGap($count)';
}

/// Secteurs hold some numbers of the street, not these (« Impairs 31–45 ·
/// 8 numéros »).
final class SomeNumbersGap extends GapNumbers {
  const SomeNumbersGap(this.span);

  final NumberSpan span;

  @override
  int get count => span.count;

  @override
  bool operator ==(Object other) =>
      other is SomeNumbersGap && other.span == span;

  @override
  int get hashCode => Object.hash(SomeNumbersGap, span);

  @override
  String toString() => 'SomeNumbersGap($span)';
}

/// A street, or numbers of it, in no secteur of the CS (« SANS SECTEUR »).
final class CoverageGap {
  const CoverageGap({
    required this.street,
    required this.name,
    required this.commune,
    required this.numbers,
  });

  final BanStreetId street;
  final StreetName name;
  final Commune commune;
  final GapNumbers numbers;

  @override
  bool operator ==(Object other) =>
      other is CoverageGap &&
      other.street == street &&
      other.name == name &&
      other.commune == commune &&
      other.numbers == numbers;

  @override
  int get hashCode => Object.hash(street, name, commune, numbers);

  @override
  String toString() =>
      'CoverageGap(${street.value}, ${name.text}, ${commune.name}, $numbers)';
}

/// Numbers of a street held by two secteurs of the CS or more
/// (« CHEVAUCHEMENTS »): « N° 1–40 · Secteur 49 et Secteur 50 ».
final class CoverageOverlap {
  CoverageOverlap({
    required this.street,
    required this.name,
    required this.commune,
    required this.numbers,
    required List<SectorNumber> sectors,
  }) : sectors = List.unmodifiable(sectors);

  final BanStreetId street;
  final StreetName name;
  final Commune commune;

  /// The numbers held twice or more.
  final NumberSpan numbers;

  /// Every secteur holding one of [numbers], by number; at least two.
  /// Read-only.
  final List<SectorNumber> sectors;

  @override
  bool operator ==(Object other) =>
      other is CoverageOverlap &&
      other.street == street &&
      other.name == name &&
      other.commune == commune &&
      other.numbers == numbers &&
      sameItems(other.sectors, sectors);

  @override
  int get hashCode =>
      Object.hash(street, name, commune, numbers, Object.hashAll(sectors));

  @override
  String toString() =>
      'CoverageOverlap(${street.value}, ${name.text}, ${commune.name}, '
      '$numbers, ${sectors.map((sector) => sector.value).join(' ')})';
}

/// The card of one commune: « 412 rues · 393 dans un secteur · 5 hors
/// CS ».
final class CommuneCoverage {
  const CommuneCoverage({
    required this.commune,
    required this.streets,
    required this.inSector,
    required this.outside,
  });

  final Commune commune;

  /// Its streets counted: those with a number in the BAN, and those a
  /// secteur holds.
  final int streets;

  /// Those a secteur holds, all or part.
  final int inSector;

  /// Those set aside that no secteur holds.
  final int outside;

  @override
  bool operator ==(Object other) =>
      other is CommuneCoverage &&
      other.commune == commune &&
      other.streets == streets &&
      other.inSector == inSector &&
      other.outside == outside;

  @override
  int get hashCode => Object.hash(commune, streets, inSector, outside);

  @override
  String toString() =>
      'CommuneCoverage(${commune.name}, $streets, $inSector in, '
      '$outside out)';
}

/// The Couverture of a centre de secours (PLAN §5.22), computed from what
/// the BAN lists and what the secteurs hold: the cards of its communes,
/// its gaps, its overlaps and the streets set aside.
///
/// Immutable: [setAside] and [restore] give the Couverture with one more
/// or one fewer street « Hors CS », computed again from the same BAN
/// answers (no new request).
final class CentreCoverage {
  /// Compares [communes] (the BAN streets) with [holdings] (what each
  /// secteur holds of a street, by BAN id) and [numbers] (the BAN numbers
  /// of the streets [needsNumbers] asked for), leaving out of the gaps the
  /// streets [outside].
  ///
  /// A secteur holding nothing of a street (« Rien ») holds no number of
  /// it; one listed twice for a street counts once.
  ///
  /// [held] is every street the secteurs hold, typed by hand ones included:
  /// « Rues dans un secteur » and the actions of an overlap (#178).
  factory CentreCoverage({
    required List<CommuneStreetList> communes,
    required Map<BanStreetId, List<SectorHolding>> holdings,
    required Map<BanStreetId, List<HouseNumber>> numbers,
    required List<OutsideStreet> outside,
    List<HeldStreet> held = const [],
  }) {
    final sortedCommunes = [...communes]
      ..sort((a, b) => compareFrench(a.commune.name, b.commune.name));
    final outsideIds = {for (final street in outside) street.id};
    final cards = <CommuneCoverage>[];
    final gaps = <CoverageGap>[];
    final overlaps = <CoverageOverlap>[];
    for (final list in sortedCommunes) {
      var counted = 0;
      var inSector = 0;
      var setAside = 0;
      final streets = [...list.streets]
        ..sort((a, b) => compareFrench(a.name.text, b.name.text));
      for (final street in streets) {
        final held = _holdingsOf(holdings[street.id] ?? const []);
        if (street.numberCount == 0 && held.isEmpty) continue;
        counted++;
        final isOutside = outsideIds.contains(street.id);
        if (held.isNotEmpty) {
          inSector++;
        } else if (isOutside) {
          setAside++;
        }
        final (missing, shared) = _compare(
          street,
          held,
          numbers[street.id] ?? const [],
        );
        if (missing != null && !isOutside) {
          gaps.add(
            CoverageGap(
              street: street.id,
              name: street.name,
              commune: list.commune,
              numbers: missing,
            ),
          );
        }
        if (shared != null) {
          overlaps.add(
            CoverageOverlap(
              street: street.id,
              name: street.name,
              commune: list.commune,
              numbers: shared.$1,
              sectors: shared.$2,
            ),
          );
        }
      }
      cards.add(
        CommuneCoverage(
          commune: list.commune,
          streets: counted,
          inSector: inSector,
          outside: setAside,
        ),
      );
    }
    final sortedOutside = [...outside]
      ..sort((a, b) {
        final byTime = b.setAt.compareTo(a.setAt);
        return byTime != 0 ? byTime : compareFrench(a.name.text, b.name.text);
      });
    return CentreCoverage._(
      // Copied, so changing the maps given here afterwards does not change
      // what [setAside] and [restore] compute from.
      (
        communes: List.unmodifiable(communes),
        holdings: Map.unmodifiable({
          for (final MapEntry(:key, :value) in holdings.entries)
            key: List<SectorHolding>.unmodifiable(value),
        }),
        numbers: Map.unmodifiable({
          for (final MapEntry(:key, :value) in numbers.entries)
            key: List<HouseNumber>.unmodifiable(value),
        }),
      ),
      communes: cards,
      gaps: gaps,
      overlaps: overlaps,
      outside: sortedOutside,
      held: [...held]
        ..sort((a, b) {
          final bySector = a.sector.value.compareTo(b.sector.value);
          return bySector != 0
              ? bySector
              : compareFrench(a.name.text, b.name.text);
        }),
    );
  }

  CentreCoverage._(
    this._inputs, {
    required List<CommuneCoverage> communes,
    required List<CoverageGap> gaps,
    required List<CoverageOverlap> overlaps,
    required List<OutsideStreet> outside,
    required List<HeldStreet> held,
  }) : communes = List.unmodifiable(communes),
       gaps = List.unmodifiable(gaps),
       overlaps = List.unmodifiable(overlaps),
       outside = List.unmodifiable(outside),
       held = List.unmodifiable(held);

  /// Whether the numbers of a street held by [holdings] must be asked from
  /// the BAN: a street no secteur holds is a gap whole, and one a single
  /// secteur holds whole is covered, both told by the BAN's count alone.
  static bool needsNumbers(List<SectorHolding> holdings) {
    final held = _holdingsOf(holdings);
    return switch (held) {
      [] => false,
      [final only] => !only.part.isWhole,
      _ => true,
    };
  }

  /// One card per commune, by name.
  final List<CommuneCoverage> communes;

  /// The gaps, by commune then by street name. Read-only.
  final List<CoverageGap> gaps;

  /// The overlaps, by commune then by street name. Read-only.
  final List<CoverageOverlap> overlaps;

  /// The streets set aside, the latest first. Read-only.
  final List<OutsideStreet> outside;

  /// Every street the secteurs hold, by secteur number then by name
  /// (« Rues dans un secteur »). Read-only.
  final List<HeldStreet> held;

  final _Inputs _inputs;

  /// The streets of the BAN street [street] the secteurs hold, by secteur
  /// number: one block each in the sheet of an overlap (#178).
  List<HeldStreet> heldOf(BanStreetId street) => [
    for (final kept in held)
      if (kept.banId == street) kept,
  ];

  /// The part of [gap]'s street that no secteur holds, as it is added to a
  /// secteur (« + Ajouter au secteur 49 », #178): the whole street for a
  /// street no secteur holds, otherwise the smallest part holding the
  /// numbers of the gap (`StreetPart.covering`), which may hold numbers of
  /// a secteur left between them.
  StreetPart partOf(CoverageGap gap) {
    switch (gap.numbers) {
      case WholeStreetGap():
        return StreetPart.whole;
      case SomeNumbersGap():
        final numbers = _inputs.numbers[gap.street] ?? const <HouseNumber>[];
        final holdings = _holdingsOf(_inputs.holdings[gap.street] ?? const []);
        return StreetPart.covering(
          numbers.where(
            (number) => !holdings.any((holding) => holding.part.holds(number)),
          ),
          among: numbers,
        );
    }
  }

  /// The Couverture once [street] is set aside (« Hors CS »): it replaces
  /// an entry of the same street.
  CentreCoverage setAside(OutsideStreet street) => CentreCoverage(
    communes: _inputs.communes,
    holdings: _inputs.holdings,
    numbers: _inputs.numbers,
    held: held,
    outside: [
      for (final kept in outside)
        if (kept.id != street.id) kept,
      street,
    ],
  );

  /// The Couverture once [street] is no longer set aside (« Rétablir »):
  /// a gap again if no secteur holds it.
  CentreCoverage restore(BanStreetId street) => CentreCoverage(
    communes: _inputs.communes,
    holdings: _inputs.holdings,
    numbers: _inputs.numbers,
    held: held,
    outside: [
      for (final kept in outside)
        if (kept.id != street) kept,
    ],
  );

  /// [holdings] without those holding nothing, each secteur once.
  static List<SectorHolding> _holdingsOf(List<SectorHolding> holdings) {
    final seen = <SectorNumber>{};
    return [
      for (final holding in holdings)
        if (!holding.part.isNothing && seen.add(holding.sector)) holding,
    ];
  }

  /// The numbers of [street] in no secteur, and those in two or more with
  /// the secteurs holding them; null for none. [held] is never told by
  /// [numbers] when no secteur, or one holding it whole, holds it.
  static (GapNumbers?, (NumberSpan, List<SectorNumber>)?) _compare(
    BanStreet street,
    List<SectorHolding> held,
    List<HouseNumber> numbers,
  ) {
    switch (held) {
      case []:
        return (WholeStreetGap(street.numberCount), null);
      case [final only] when only.part.isWhole:
        return (null, null);
      case _:
        final missing = <HouseNumber>[];
        final shared = <HouseNumber>[];
        final sharers = <SectorNumber>{};
        for (final number in numbers) {
          final holders = [
            for (final holding in held)
              if (holding.part.holds(number)) holding.sector,
          ];
          if (holders.isEmpty) missing.add(number);
          if (holders.length > 1) {
            shared.add(number);
            sharers.addAll(holders);
          }
        }
        final gap = switch (NumberSpan.of(missing)) {
          null => null,
          final span when span.count == numbers.toSet().length =>
            WholeStreetGap(span.count),
          final span => SomeNumbersGap(span),
        };
        final overlap = switch (NumberSpan.of(shared)) {
          null => null,
          final span => (
            span,
            sharers.toList()..sort((a, b) => a.value.compareTo(b.value)),
          ),
        };
        return (gap, overlap);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is CentreCoverage &&
      sameItems(other.communes, communes) &&
      sameItems(other.gaps, gaps) &&
      sameItems(other.overlaps, overlaps) &&
      sameItems(other.outside, outside) &&
      sameItems(other.held, held);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(communes),
    Object.hashAll(gaps),
    Object.hashAll(overlaps),
    Object.hashAll(outside),
    Object.hashAll(held),
  );

  @override
  String toString() =>
      'CentreCoverage($communes, $gaps, $overlaps, $outside, $held)';
}

/// What a [CentreCoverage] is computed from, kept to compute it again.
typedef _Inputs = ({
  List<CommuneStreetList> communes,
  Map<BanStreetId, List<SectorHolding>> holdings,
  Map<BanStreetId, List<HouseNumber>> numbers,
});
