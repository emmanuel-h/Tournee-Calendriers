import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/sector_part.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_change.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';

/// Why the server did not take a read or a write of [CentreStreets].
enum CentreStreetsFailure {
  /// The phone could not reach the server: organising a CS needs the
  /// network (« Connexion internet nécessaire. », PLAN §5.22).
  noNetwork,

  /// The server refused: only an admin holding « Rues » in the CS works on
  /// the streets of a secteur from the CS page (PLAN §5.23), and the phone
  /// no longer holds it.
  notAllowed,
}

/// The streets of any secteur of a centre de secours, as the server has
/// them, for an admin holding « Rues » organising the CS (PLAN §5.22, #178):
/// a gap added to a secteur, a street moved to another, its part changed,
/// or removed from its secteur.
///
/// An application port: the use cases own it, an adapter in
/// `infrastructure/` implements it with Firestore (the street documents of
/// the secteur's current campaign, and its entries of `streetParts/{banId}`,
/// PLAN §6.2), tests use a fake. Unlike the open secteur's streets
/// (`StreetRepository`), nothing here is kept on the phone: every read asks
/// the server, every write is awaited, and offline each fails with
/// [CentreStreetsFailure.noNetwork].
///
/// Each write also tells the shared index who holds which part of the
/// street (PLAN §5.15), as the open secteur's writes do
/// (`IndexedStreetRepository`); an index write refused is only logged.
abstract interface class CentreStreets {
  /// The street [street] of the current campaign of [sector], in the
  /// Corbeille or not; null when there is none (or it cannot be read).
  Future<Result<Street?, CentreStreetsFailure>> find(
    SectorOverview sector,
    StreetId street,
  );

  /// The street of [sector]'s current campaign imported from the BAN street
  /// [banId], in the Corbeille or not; null when it has none.
  Future<Result<Street?, CentreStreetsFailure>> findByBanId(
    SectorOverview sector,
    BanStreetId banId,
  );

  /// Stores [street], new to [sector], as a new street is stored (its first
  /// houses with its document, then the next ones a few per write), and
  /// says in the index that [sector] holds its part.
  Future<Result<void, CentreStreetsFailure>> add(
    SectorOverview sector,
    Street street,
  );

  /// Stores [changes], in their order, which turned the street of [sector]
  /// into [street]: only the fields each names, as the open secteur's
  /// streets are written (PLAN §6.2). Then the index, as the last change
  /// that tells (`holdsAfter`) says.
  Future<Result<void, CentreStreetsFailure>> save(
    SectorOverview sector,
    Street street,
    List<StreetChange> changes,
  );

  /// Moves the street [source] of [from] to [to] as [moved] (#178, PLAN
  /// §5.22): with its own id when [to] holds none of the BAN street, or as
  /// the street [to] held already, the two joined (`Street.absorb`). One
  /// write stores [moved] whole, its marks included, naming where it comes
  /// from, and deletes [source] from [from] (the security rules want both
  /// together, `isStreetMove`). Then the index: [to] holds the part of
  /// [moved], [from] none of it.
  Future<Result<void, CentreStreetsFailure>> move(
    Street moved, {
    required SectorOverview from,
    required StreetId source,
    required SectorOverview to,
  });

  /// What the secteurs hold of the BAN street [street], read from the shared
  /// index (PLAN §5.15 « Other secteurs »), the secteur [besides] left out,
  /// every secteur's when it is null; in no particular order. The hatching
  /// of « Partie de la rue » opened from the CS page (#195): relative to the
  /// secteur being organised, not to the one the phone has open, as
  /// `StreetPartIndex.othersOf` is.
  ///
  /// Only a hint, unlike the rest of this port: read from the server when
  /// it answers, else from the phone's copy, and none when it cannot be
  /// read (offline and never read, refused), without a failure.
  Future<List<SectorPart>> partsOf(BanStreetId street, {SectorId? besides});
}
