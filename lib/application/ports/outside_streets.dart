import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';

/// Why the streets « Hors CS » of a centre could not be read or changed.
enum OutsideFailure {
  /// The phone could not reach the server: the Couverture needs the
  /// network.
  noNetwork,

  /// The server refused: only an admin holding « Rues » in the CS reads
  /// and changes them (PLAN §5.22, §5.23); the phone no longer holds it.
  notAllowed,
}

/// The streets an admin set aside for a centre de secours (« Hors CS »,
/// PLAN §5.22): the Couverture no longer counts them « sans secteur ».
///
/// An application port: the use cases own this interface, an adapter in
/// `infrastructure/` implements it with Firestore
/// (`rescueCentres/{centreKey}/outside/{banId}`, PLAN §6.2), tests use a
/// fake. Every call asks the server, never the phone's copy: offline it
/// fails with [OutsideFailure.noNetwork] rather than waiting.
abstract interface class OutsideStreets {
  /// Every street set aside for [centre], each with the name of who set it
  /// aside when the server knows one.
  Future<Result<List<OutsideStreet>, OutsideFailure>> of(
    RescueCentreKey centre,
  );

  /// Sets the BAN street [street], named [name] in the commune [commune],
  /// aside for [centre], recording that [by] did it, at the server's time.
  /// A street set aside already stays as it was.
  Future<Result<void, OutsideFailure>> setAside(
    RescueCentreKey centre, {
    required BanStreetId street,
    required StreetName name,
    required String commune,
    required MemberId by,
  });

  /// « Rétablir »: [street] is no longer set aside for [centre]. Nothing
  /// changes when it was not.
  Future<Result<void, OutsideFailure>> restore(
    RescueCentreKey centre,
    BanStreetId street,
  );
}
