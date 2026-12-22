import 'package:tournee_calendriers/application/ports/street_shapes.dart';
import 'package:tournee_calendriers/domain/map/sector_area.dart';
import 'package:tournee_calendriers/domain/shared/geo_point.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street/street_shape.dart';

/// The line of a street as it is stored (PLAN §5.18): the road of the BAN
/// street [banId] from IGN BD TOPO, else the map's roads named [name], both
/// looked for around [around] (`shapeSearchArea`), then simplified. What a
/// tick on « Ajouter des rues » (`LookUpStreetShape`), the fill of a street
/// without one (`FillStreetShape`) and a street added from the CS page
/// (`AddStreetToSector`, #196) store.
///
/// [StreetShape.none] when no road is found, and without asking anything
/// when [around] has no position (a street whose numbers have none); a
/// [StreetShapesFailure] when the service could not answer.
Future<Result<StreetShape, StreetShapesFailure>> streetRoad(
  StreetShapes shapes, {
  required BanStreetId? banId,
  required StreetName name,
  required Iterable<GeoPoint> around,
}) async {
  final area = shapeSearchArea(around);
  if (area == null) return const Ok(StreetShape.none);
  return (await shapes.shapeOf(
    banId: banId,
    name: name,
    area: area,
  )).map((shape) => shape.simplified());
}
