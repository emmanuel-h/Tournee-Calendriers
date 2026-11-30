// The document of a street moved from another secteur of the CS (#178,
// PLAN §5.22, §6.2). Pure functions, tested alone.
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/street_document_mapper.dart';

/// The field naming where a moved street comes from.
const movedFromField = 'movedFrom';

/// The document of [moved], for a `set` in the secteur it moves to: the
/// street whole, its marks included, and `movedFrom`, the street [source]
/// of the secteur [from] it comes from. The security rules let an admin
/// with « Rues » write a street's marks at once only so, and only with
/// that street deleted in the same write (`isStreetMove`). The field stays
/// on the document: a later write leaves it as it is, and the reader of a
/// street ignores it.
Map<String, Object?> movedStreetDocument(
  Street moved, {
  required SectorId from,
  required StreetId source,
}) => {
  ...streetToDocument(moved),
  movedFromField: {'sector': from.value, 'street': source.value},
};
