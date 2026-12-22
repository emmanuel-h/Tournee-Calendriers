import 'package:tournee_calendriers/domain/map/part_drawing.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/street/house_numbers_input.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street/street_part_choice.dart';
import 'package:tournee_calendriers/presentation/street_part/other_sectors.dart';

// The view state of « Partie de la rue » (PLAN §5.15, StreetPart mockup).

/// What « Partie de la rue » opens with: the street's name, for the title,
/// and the choice it starts from (the street's numbers with their
/// positions, its road and its part). Edit mode reads it with
/// `ReadStreetPartChoice`; « Ajouter des rues » makes it from the BAN's
/// numbers before the street is added.
///
/// Compared by identity (no `==`): each opening of the screen is its own,
/// with its own state, even for the same street.
final class StreetPartRequest {
  const StreetPartRequest({
    required this.streetName,
    required this.choice,
    this.banId,
    this.othersOf = const OthersOfOpenSector(),
  });

  final String streetName;
  final StreetPartChoice choice;

  /// The BAN street, whose other secteurs' parts the screen reads from the
  /// shared index; null for a street typed by hand, which none can hold.
  final BanStreetId? banId;

  /// Which secteur the « other secteurs » hatched are other than: the open
  /// one by default, the one organised from the CS page (#195).
  final OthersOf othersOf;
}

/// Which secteur « Partie de la rue » chooses a part for, so which ones it
/// hatches as « other secteurs » (PLAN §5.15). `sealed`: the notifier reads
/// the index one way or the other, and names a centre relative to the
/// right one.
sealed class OthersOf {
  const OthersOf();
}

/// Edit mode and « Ajouter des rues »: the secteur open on the phone, left
/// out by its own index (`ReadOtherSectorParts`).
final class OthersOfOpenSector extends OthersOf {
  const OthersOfOpenSector();
}

/// The CS page of [centre] (#195): the secteur [sector] whose part an admin
/// changes, whatever secteur the phone has open, if any. Null for a gap of
/// the Couverture, whose secteur is chosen once its part is: every secteur
/// holding some of the street is then hatched (`ReadSectorOtherParts`).
final class OthersOfCentreSector extends OthersOf {
  const OthersOfCentreSector(this.centre, {this.sector});

  final RescueCentre centre;
  final SectorId? sector;
}

/// Everything « Partie de la rue » shows.
final class StreetPartView {
  const StreetPartView({
    required this.streetName,
    required this.lowest,
    required this.highest,
    required this.side,
    required this.part,
    required this.keptCount,
    required this.numberCount,
    required this.drawing,
    required this.bounds,
    this.overlaps = const [],
  });

  /// The view of [choice], for the street named [streetName]; [overlaps]
  /// are the numbers other secteurs hold too.
  factory StreetPartView.of(
    String streetName,
    StreetPartChoice choice, {
    List<OverlapLine> overlaps = const [],
  }) => StreetPartView(
    streetName: streetName,
    lowest: choice.lowest,
    highest: choice.highest,
    side: choice.side,
    part: choice.part,
    keptCount: choice.keptCount,
    numberCount: choice.numberCount,
    drawing: choice.drawing,
    bounds: choice.bounds,
    overlaps: overlaps,
  );

  /// Under the title: « Rue Nationale · n° 1 à 41 ».
  final String streetName;
  final int? lowest;
  final int? highest;

  /// « Les deux | Impairs | Pairs ».
  final Sides side;

  /// The part chosen so far: « Impairs 7–21 · pairs 2–30 ».
  final StreetPart part;

  /// « 23 numéros gardés sur 41 ».
  final int keptCount;
  final int numberCount;

  /// The map, or null for a street without positions: then « Du n° » and
  /// « Au n° » choose the part.
  final PartDrawing? drawing;

  /// What « Du n° » and « Au n° » show when the side changes.
  final ({int? from, int? to}) bounds;

  /// The amber block above « Valider », one line per other secteur
  /// holding some of the numbers kept: a warning only, « Valider » stays.
  /// None while the index is read, offline, or when it cannot be read.
  final List<OverlapLine> overlaps;
}
