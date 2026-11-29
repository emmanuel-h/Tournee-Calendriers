import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/application/ports/clock.dart';
import 'package:tournee_calendriers/application/use_cases/fill_street_shape.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/presentation/campaign/street_setup_open.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';

/// The one [MissingShapes] of the app. A plain `Provider`, not
/// `autoDispose`: it lives as long as the app, so what it tried is
/// remembered for the session, whichever screen shows. It is built again,
/// with nothing tried, when another secteur opens (its use case follows
/// the open secteur's streets).
final missingShapesProvider = Provider<MissingShapes>((ref) {
  // `listen` rather than `watch`: whether the phone may change the setup
  // (PLAN §5.22) moves with the year's end, and a new [MissingShapes]
  // would forget what was tried. The latest answer is kept in a local
  // variable the closure reads: unlike `ref`, it stays usable by a run
  // still going once this provider is built again. Listening also keeps
  // the auto-disposed answer followed while the app runs.
  var setupOpen = true;
  ref.listen(
    streetSetupOpenProvider,
    (_, open) => setupOpen = open,
    fireImmediately: true,
  );
  return MissingShapes(
    ref.watch(fillStreetShapeProvider),
    ref.watch(clockProvider),
    setupOpen: () => setupOpen,
  );
});

/// Gives the open secteur's streets without a line on the map the road the
/// map draws for them (PLAN §5.3, #92): Accueil hands it the streets each
/// time they change, and it asks for the shapes in the background.
///
/// Gently, since the map is a public service and the phone may be offline:
/// - each street is asked **once a session**, whatever the answer (a road
///   found, or none of that name);
/// - **one street at a time**: streets handed while it works wait for the
///   current street to be done;
/// - **a failure** (no network, the service down) stops the run and puts
///   the next one off for [retryDelay]; the street that failed is asked
///   again then.
///
/// A shape is part of the street's setup: once the year is ended, a phone
/// that no longer prepares the streets asks for none (`setupOpen` false,
/// `isStreetSetupOpen`), since the rules would refuse it.
///
/// Nothing here is on the marking path: offline, it fails and waits.
final class MissingShapes {
  /// [setupOpen] tells, before each street, whether the phone may change
  /// the streets' setup now; always, when not given.
  MissingShapes(this._fill, this._clock, {bool Function()? setupOpen})
    : _setupOpen = setupOpen ?? _always;

  static bool _always() => true;

  /// How long after a failure the next run waits.
  static const retryDelay = Duration(minutes: 2);

  final FillStreetShape _fill;
  final Clock _clock;
  final bool Function() _setupOpen;

  final _tried = <StreetId>{};
  var _running = false;

  /// The streets handed while a run was going, for the next run.
  List<Street>? _waiting;

  /// No run before this time, after a failure.
  DateTime? _pausedUntil;

  /// Fills, one after the other, the shapes of the [streets] that need one
  /// (`Street.needsShape`) and were not asked yet. Returns once the run is
  /// over; a call made while a run goes returns at once, its streets taken
  /// by that run when it is done with its own.
  Future<void> fillAmong(Iterable<Street> streets) async {
    _waiting = streets.toList();
    if (_running) return;
    _running = true;
    try {
      // Round again while streets were handed during the run.
      for (var batch = _waiting; batch != null; batch = _waiting) {
        _waiting = null;
        if (_pausedUntil case final until? when _clock.now().isBefore(until)) {
          return;
        }
        await _run(batch);
      }
    } finally {
      _running = false;
    }
  }

  Future<void> _run(List<Street> streets) async {
    for (final street in streets) {
      // The year ended for this phone (PLAN §5.22): no more shapes, and
      // the streets left are not counted as asked, so they are once the
      // setup opens again (the year reopened).
      if (!_setupOpen()) return;
      // `add` is false when the street was asked already.
      if (!street.needsShape || !_tried.add(street.id)) continue;
      if (await _fill(street.id) case Err()) {
        _tried.remove(street.id);
        // The streets handed meanwhile wait for the next run too: the
        // pause stops the loop of [fillAmong].
        _pausedUntil = _clock.now().add(retryDelay);
        return;
      }
    }
  }
}
