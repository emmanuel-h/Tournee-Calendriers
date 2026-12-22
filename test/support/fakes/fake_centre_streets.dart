// A hand-written CentreStreets: the streets of each secteur in a map, each
// call recorded, and a failure a test may set for every call, so the use
// cases organising a CS need no Firestore. The shared index is a map too,
// answering what a test put in [parts].
import 'dart:async';

import 'package:tournee_calendriers/application/ports/centre_streets.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/sector_part.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_change.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';

final class FakeCentreStreets implements CentreStreets {
  /// The streets of each secteur, by id; changed by the writes.
  final streets = <SectorId, Map<StreetId, Street>>{};

  /// When set, every read fails with it.
  CentreStreetsFailure? readFailure;

  /// When set, every write fails with it.
  CentreStreetsFailure? writeFailure;

  /// Completed by the test to let the writes finish; already done by
  /// default.
  Completer<void> gate = Completer<void>()..complete();

  /// Every write, in order: `add t49 <id>`, `save t49 <id> StreetDeleted…`,
  /// `move t49/<id> → t50 <id>`.
  final calls = <String>[];

  /// The changes of each `save`, in order.
  final saved = <List<StreetChange>>[];

  /// What each secteur holds of each BAN street in the index: what
  /// [partsOf] answers, in the order put.
  final parts = <BanStreetId, Map<SectorId, SectorPart>>{};

  /// Every [partsOf] asked, in order: the street and the secteur left out.
  final partsAsked = <(BanStreetId, SectorId?)>[];

  /// When set, [partsOf] answers only once the test completes it.
  Completer<void>? holdPartsReads;

  /// Puts [street] in [sector].
  void hold(String sector, Street street) =>
      (streets[SectorId(sector)] ??= {})[street.id] = street;

  /// The street [id] of [sector] now; null when there is none.
  Street? streetOf(String sector, String id) =>
      streets[SectorId(sector)]?[StreetId(id)];

  @override
  Future<Result<Street?, CentreStreetsFailure>> find(
    SectorOverview sector,
    StreetId street,
  ) async {
    if (readFailure case final failure?) return Err(failure);
    return Ok(streets[sector.id]?[street]);
  }

  @override
  Future<Result<Street?, CentreStreetsFailure>> findByBanId(
    SectorOverview sector,
    BanStreetId banId,
  ) async {
    if (readFailure case final failure?) return Err(failure);
    for (final street in streets[sector.id]?.values ?? const <Street>[]) {
      if (street.banId == banId) return Ok(street);
    }
    return const Ok(null);
  }

  @override
  Future<Result<void, CentreStreetsFailure>> add(
    SectorOverview sector,
    Street street,
  ) => _write('add ${sector.id.value} ${street.id.value}', () {
    (streets[sector.id] ??= {})[street.id] = street;
  });

  @override
  Future<Result<void, CentreStreetsFailure>> save(
    SectorOverview sector,
    Street street,
    List<StreetChange> changes,
  ) => _write('save ${sector.id.value} ${street.id.value} '
      '${changes.map((change) => change.runtimeType).join(' ')}', () {
    saved.add(changes);
    (streets[sector.id] ??= {})[street.id] = street;
  });

  @override
  Future<Result<void, CentreStreetsFailure>> move(
    Street moved, {
    required SectorOverview from,
    required StreetId source,
    required SectorOverview to,
  }) => _write('move ${from.id.value}/${source.value} → ${to.id.value} '
      '${moved.id.value}', () {
    streets[from.id]?.remove(source);
    (streets[to.id] ??= {})[moved.id] = moved;
  });

  @override
  Future<List<SectorPart>> partsOf(
    BanStreetId street, {
    SectorId? besides,
  }) async {
    partsAsked.add((street, besides));
    await holdPartsReads?.future;
    return [
      for (final MapEntry(key: sector, value: part)
          in parts[street]?.entries ?? const <MapEntry<SectorId, SectorPart>>[])
        if (sector != besides) part,
    ];
  }

  Future<Result<void, CentreStreetsFailure>> _write(
    String call,
    void Function() apply,
  ) async {
    calls.add(call);
    await gate.future;
    if (writeFailure case final failure?) return Err(failure);
    apply();
    return const Ok(null);
  }
}
