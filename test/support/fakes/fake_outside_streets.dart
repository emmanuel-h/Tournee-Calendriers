// A hand-written OutsideStreets: the streets set aside of each centre in
// memory, every call recorded, a failure the test sets for each kind of
// call, and a gate to hold a write while the test looks at the screen.
import 'dart:async';

import 'package:tournee_calendriers/application/ports/outside_streets.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';

final class FakeOutsideStreets implements OutsideStreets {
  /// The streets set aside of each centre, as [of] gives them.
  final stored = <RescueCentreKey, List<OutsideStreet>>{};

  /// When set, [of] fails with it.
  OutsideFailure? readFailure;

  /// When set, [setAside] and [restore] fail with it.
  OutsideFailure? writeFailure;

  /// Every call, in order: `of villefranche`, `setAside villefranche
  /// 69264_0100 Rue Pasteur Villefranche-sur-Saône by uid-sam`, `restore
  /// villefranche 69264_0100`.
  final calls = <String>[];

  /// Completed by the test to let a write finish; already done by default.
  Completer<void> gate = Completer<void>()..complete();

  @override
  Future<Result<List<OutsideStreet>, OutsideFailure>> of(
    RescueCentreKey centre,
  ) async {
    calls.add('of ${centre.value}');
    if (readFailure case final failure?) return Err(failure);
    return Ok(List.unmodifiable(stored[centre] ?? const <OutsideStreet>[]));
  }

  @override
  Future<Result<void, OutsideFailure>> setAside(
    RescueCentreKey centre, {
    required BanStreetId street,
    required StreetName name,
    required String commune,
    required MemberId by,
  }) async {
    calls.add(
      'setAside ${centre.value} ${street.value} ${name.text} $commune by '
      '${by.value}',
    );
    await gate.future;
    if (writeFailure case final failure?) return Err(failure);
    return const Ok(null);
  }

  @override
  Future<Result<void, OutsideFailure>> restore(
    RescueCentreKey centre,
    BanStreetId street,
  ) async {
    calls.add('restore ${centre.value} ${street.value}');
    await gate.future;
    if (writeFailure case final failure?) return Err(failure);
    return const Ok(null);
  }
}
