// The documents `rescueCentres/{centreKey}/outside/{banId}` (PLAN §5.22,
// §6.2): a BAN street an admin set aside for the CS (« Hors CS »), with
// its name and commune, who set it aside and when.
//
//     rescueCentres/villefranche/outside/69264_0100
//       { name: "Rue Pasteur", commune: "Villefranche-sur-Saône",
//         setBy: "uid-lea", setAt: <the server's time> }
//
// Pure functions, tested without Firestore.
import 'package:cloud_firestore/cloud_firestore.dart' show FieldValue;
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/stored_values.dart';

/// The document that sets the street named [name], in the commune
/// [commune], aside, by [by], at the server's time (the security rules want
/// exactly that time and the caller).
Map<String, Object?> outsideDocument({
  required StreetName name,
  required String commune,
  required MemberId by,
}) => {
  'name': name.text,
  'commune': commune,
  'setBy': by.value,
  'setAt': FieldValue.serverTimestamp(),
};

/// The street set aside stored under [id] as [data], named after [setter]
/// (its admin's `admins/{uid}` document, null when there is none). Throws
/// a [FormatException] when the document is not one the app writes.
OutsideStreet outsideStreetFrom(
  String id,
  Map<String, Object?> data, {
  Map<String, Object?>? setter,
}) => switch (data) {
  {
    'name': final String name,
    'commune': final String commune,
    'setBy': final String by,
    'setAt': final Object at,
  }
      when commune.trim().isNotEmpty =>
    OutsideStreet(
      id: identifier(id, BanStreetId.new),
      name: valid(StreetName.create(name), 'street name'),
      commune: commune.trim(),
      setBy: identifier(by, MemberId.new),
      setAt: timeFrom(at),
      setByName: switch (setter?['name']) {
        final String text => switch (MemberName.create(text)) {
          Ok(:final value) => value,
          Err() => null,
        },
        _ => null,
      },
    ),
  _ => throw FormatException('Not a street set aside', data),
};

/// Who set aside the street stored as [data]: the uid whose `admins/{uid}`
/// names them; null when it is not readable.
MemberId? outsideSetterOf(Map<String, Object?> data) => switch (data['setBy']) {
  final String by when by.trim().isNotEmpty => MemberId(by),
  _ => null,
};
