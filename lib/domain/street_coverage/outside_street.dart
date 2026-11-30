import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';

/// A BAN street an admin set aside for a centre de secours (« Hors CS »,
/// PLAN §5.22): another CS covers it, or nobody lives there, so the
/// Couverture no longer counts it « sans secteur ». « Rétablir » undoes it.
///
/// Stored for the CS (`rescueCentres/{centreKey}/outside/{banId}`, §6.2)
/// with the street's name and commune, so the « Hors CS » list reads
/// without the BAN. An immutable value, equal to another with the same
/// fields.
final class OutsideStreet {
  const OutsideStreet({
    required this.id,
    required this.name,
    required this.commune,
    required this.setBy,
    required this.setAt,
    this.setByName,
  });

  /// The street in the BAN: one entry per street and CS.
  final BanStreetId id;
  final StreetName name;

  /// The name of its commune, as the list shows it (« Villefranche-sur-
  /// Saône »).
  final String commune;

  /// The admin who set it aside (« par vous » when it is the phone's).
  final MemberId setBy;

  /// When, at the server's time once stored.
  final DateTime setAt;

  /// The name of [setBy] as an administrator (« par Léa »); null when the
  /// server knows none (an admin removed since).
  final MemberName? setByName;

  @override
  bool operator ==(Object other) =>
      other is OutsideStreet &&
      other.id == id &&
      other.name == name &&
      other.commune == commune &&
      other.setBy == setBy &&
      other.setAt == setAt &&
      other.setByName == setByName;

  @override
  int get hashCode => Object.hash(id, name, commune, setBy, setAt, setByName);

  @override
  String toString() =>
      'OutsideStreet(${id.value}, ${name.text}, $commune, ${setBy.value}, '
      '$setAt, ${setByName?.text ?? '-'})';
}
