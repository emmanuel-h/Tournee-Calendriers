import 'package:tournee_calendriers/domain/street/street.dart';

/// How much setup a campaign holds (PLAN §5.10, §5.22): its streets, their
/// numbers and the buildings among them, those in the Corbeille left out.
/// What « Démarrer 2027 ? » says it carries over (« 98 rues, 2 412
/// numéros, 14 immeubles ») and the CS page counts per secteur
/// (« 38 rues »).
///
/// An immutable value, equal to another with the same counts.
final class SetupTally {
  const SetupTally({
    required this.streets,
    required this.numbers,
    required this.buildings,
  });

  /// The tally of [streets]: only what the next campaign would copy
  /// (`Street.forNextCampaign`), so a street in the Corbeille counts for
  /// nothing, and neither does a number in it (it is not among the
  /// street's houses).
  factory SetupTally.of(Iterable<Street> streets) {
    final kept = [
      for (final street in streets)
        if (!street.isDeleted) street,
    ];
    return SetupTally(
      streets: kept.length,
      numbers: kept.fold(0, (sum, street) => sum + street.houses.length),
      buildings: kept.fold(
        0,
        (sum, street) =>
            sum + street.houses.where((house) => house.isBuilding).length,
      ),
    );
  }

  /// Nothing at all: the tally of a centre before any secteur is counted.
  static const none = SetupTally(streets: 0, numbers: 0, buildings: 0);

  final int streets;

  /// The house numbers of those streets, a building counting as one.
  final int numbers;

  /// The numbers that are buildings.
  final int buildings;

  /// The tally of two campaigns together: a centre's from its secteurs'.
  SetupTally operator +(SetupTally other) => SetupTally(
    streets: streets + other.streets,
    numbers: numbers + other.numbers,
    buildings: buildings + other.buildings,
  );

  @override
  bool operator ==(Object other) =>
      other is SetupTally &&
      other.streets == streets &&
      other.numbers == numbers &&
      other.buildings == buildings;

  @override
  int get hashCode => Object.hash(streets, numbers, buildings);

  @override
  String toString() =>
      'SetupTally($streets streets, $numbers numbers, '
      '$buildings buildings)';
}
