import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/domain/round/round_id.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/building/dwelling.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/presentation/admins/admin_form_state.dart';
import 'package:tournee_calendriers/presentation/building/building_grid_notifier.dart';
import 'package:tournee_calendriers/presentation/launch/launch_place.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';
import 'package:tournee_calendriers/ui/screens/add_streets/add_streets_screen.dart';
import 'package:tournee_calendriers/ui/screens/add_streets/manual_street_screen.dart';
import 'package:tournee_calendriers/ui/screens/admins/admin_form_screen.dart';
import 'package:tournee_calendriers/ui/screens/admins/admins_screen.dart';
import 'package:tournee_calendriers/ui/screens/all_sectors/all_sectors_screen.dart';
import 'package:tournee_calendriers/ui/screens/building/adjust_doors_screen.dart';
import 'package:tournee_calendriers/ui/screens/centre/centre_screen.dart';
import 'package:tournee_calendriers/ui/screens/come_backs/come_backs_screen.dart';
import 'package:tournee_calendriers/ui/screens/component_gallery_screen.dart';
import 'package:tournee_calendriers/ui/screens/corbeille/corbeille_screen.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_screen.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_streets_screen.dart';
import 'package:tournee_calendriers/ui/screens/coverage/outside_screen.dart';
import 'package:tournee_calendriers/ui/screens/edit_street/edit_street_screen.dart';
import 'package:tournee_calendriers/ui/screens/home/start_or_home.dart';
import 'package:tournee_calendriers/ui/screens/map_gallery_screen.dart';
import 'package:tournee_calendriers/ui/screens/onboarding/create_sector_screen.dart';
import 'package:tournee_calendriers/ui/screens/onboarding/join_pending_screen.dart';
import 'package:tournee_calendriers/ui/screens/onboarding/join_sector_screen.dart';
import 'package:tournee_calendriers/ui/screens/onboarding/welcome_screen.dart';
import 'package:tournee_calendriers/ui/screens/round/collecte_dons_screen.dart';
import 'package:tournee_calendriers/ui/screens/round/collecte_screen.dart';
import 'package:tournee_calendriers/ui/screens/round/correct_round_screen.dart';
import 'package:tournee_calendriers/ui/screens/round/dons_screen.dart';
import 'package:tournee_calendriers/ui/screens/round/forgotten_street_screen.dart';
import 'package:tournee_calendriers/ui/screens/round/round_recap_screen.dart';
import 'package:tournee_calendriers/ui/screens/round/which_house_screen.dart';
import 'package:tournee_calendriers/ui/screens/settings/changelog_screen.dart';
import 'package:tournee_calendriers/ui/screens/settings/privacy_screen.dart';
import 'package:tournee_calendriers/ui/screens/settings/settings_screen.dart';
import 'package:tournee_calendriers/ui/screens/street/street_screen.dart';
import 'package:tournee_calendriers/ui/screens/team/team_screen.dart';

/// Builds the app's navigation: one route per screen of PLAN §5 built so
/// far (a screen still to build gets its route with it).
///
/// `go_router` maps a path (`/equipe`) to a screen, so any screen can be
/// opened by its path from anywhere (`context.go` replaces the stack,
/// `context.push` stacks on top). The gallery route only exists when
/// [showGallery] is true, which the app sets to `kDebugMode`.
///
/// [navigatorKey] reaches the app's navigator from outside any screen (the
/// dialog of a failed save, `SaveFailedAlert`).
GoRouter buildAppRouter({
  required bool showGallery,
  GlobalKey<NavigatorState>? navigatorKey,
  String initialLocation = AppRoutes.home,
}) => GoRouter(
  navigatorKey: navigatorKey,
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      // Accueil while a secteur is open, « Aucun secteur ouvert » otherwise.
      builder: (context, state) => StartOrHome(showGallery: showGallery),
    ),
    GoRoute(
      path: AppRoutes.addStreets,
      builder: (context, state) => const AddStreetsScreen(),
    ),
    GoRoute(
      path: AppRoutes.manualStreet,
      builder: (context, state) => const ManualStreetScreen(),
    ),
    // `/rue?id=…`; the start list passes the street's name as `extra`, so
    // the title shows before the street is read. `&numero=12` (and
    // `&porte=A5-51`) come from « À repasser » or a reminder: the house
    // (or the door) to show ringed.
    GoRoute(
      path: AppRoutes.street,
      builder: (context, state) => StreetScreen(
        streetId: _streetIdOf(state),
        title: switch (state.extra) {
          final String name => name,
          _ => null,
        },
        ringAt: _ringedHouseOf(state),
        ringDoor: switch (state.uri.queryParameters['porte']) {
          final String id => DwellingKey.parse(id),
          null => null,
        },
      ),
    ),
    // `/rue/modifier?id=…`, pushed by ✏ on the street screen.
    GoRoute(
      path: AppRoutes.editStreet,
      builder: (context, state) =>
          EditStreetScreen(streetId: _streetIdOf(state)),
    ),
    // `/rue/modifier/portes?id=…&numero=8`, pushed by « Modifier les
    // portes » in the « Gérer l'immeuble » menu of the grid.
    GoRoute(
      path: AppRoutes.adjustDoors,
      builder: (context, state) =>
          AdjustDoorsScreen(building: _buildingOf(state)),
    ),
    GoRoute(
      path: AppRoutes.welcome,
      builder: (context, state) => const WelcomeScreen(),
    ),
    // `extra`: the centre picked first, from the CS page.
    GoRoute(
      path: AppRoutes.create,
      builder: (context, state) => CreateSectorScreen(
        centre: switch (state.extra) {
          final RescueCentre centre => centre,
          _ => null,
        },
      ),
    ),
    GoRoute(
      path: AppRoutes.join,
      builder: (context, state) => const JoinSectorScreen(),
    ),
    // `/rejoindre/attente?id=…`; without a secteur, the start screen.
    GoRoute(
      path: AppRoutes.joinPending,
      redirect: (context, state) =>
          _sectorIdOf(state) == null ? AppRoutes.home : null,
      builder: (context, state) =>
          JoinPendingScreen(sector: _sectorIdOf(state)!),
    ),
    // Pushed by Accueil's title; Secteur pushes « Ajouter des
    // rues », the Corbeille and « Collecte ».
    GoRoute(
      path: AppRoutes.team,
      builder: (context, state) => const TeamScreen(),
    ),
    // Pushed by « Tous les secteurs › » of « Mes secteurs » (admins).
    GoRoute(
      path: AppRoutes.allSectors,
      builder: (context, state) => const AllSectorsScreen(),
    ),
    // Pushed by a centre's header of « Tous les secteurs », with the
    // centre as `extra`; a link without one goes to the list.
    GoRoute(
      path: AppRoutes.centre,
      redirect: (context, state) =>
          state.extra is RescueCentre ? null : AppRoutes.allSectors,
      builder: (context, state) =>
          CentreScreen(centre: state.extra! as RescueCentre),
    ),
    // Pushed from the CS page, then from the Couverture, with the centre
    // as `extra`; a link without one goes to the list.
    GoRoute(
      path: AppRoutes.coverage,
      redirect: (context, state) =>
          state.extra is RescueCentre ? null : AppRoutes.allSectors,
      builder: (context, state) =>
          CoverageScreen(centre: state.extra! as RescueCentre),
    ),
    GoRoute(
      path: AppRoutes.coverageOutside,
      redirect: (context, state) =>
          state.extra is RescueCentre ? null : AppRoutes.allSectors,
      builder: (context, state) =>
          OutsideScreen(centre: state.extra! as RescueCentre),
    ),
    GoRoute(
      path: AppRoutes.coverageStreets,
      redirect: (context, state) =>
          state.extra is RescueCentre ? null : AppRoutes.allSectors,
      builder: (context, state) =>
          CoverageStreetsScreen(centre: state.extra! as RescueCentre),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.privacy,
      builder: (context, state) => const PrivacyScreen(),
    ),
    GoRoute(
      path: AppRoutes.changelog,
      builder: (context, state) => const ChangelogScreen(),
    ),
    // Pushed by « Administrateurs › » of Paramètres (the super admin).
    GoRoute(
      path: AppRoutes.admins,
      builder: (context, state) => const AdminsScreen(),
    ),
    // Pushed by Administrateurs with the form's subject as `extra`; a link
    // without one (nothing to start from) goes to the list.
    GoRoute(
      path: AppRoutes.adminForm,
      redirect: (context, state) =>
          state.extra is AdminFormSubject ? null : AppRoutes.admins,
      builder: (context, state) =>
          AdminFormScreen(subject: state.extra! as AdminFormSubject),
    ),
    GoRoute(
      path: AppRoutes.trash,
      builder: (context, state) => const CorbeilleScreen(),
    ),
    GoRoute(
      path: AppRoutes.roundDons,
      builder: (context, state) => const DonsScreen(),
    ),
    GoRoute(
      path: AppRoutes.roundRecap,
      builder: (context, state) => const RoundRecapScreen(),
    ),
    // Pushed by « À repasser » on Accueil, or a reminder of several houses.
    GoRoute(
      path: AppRoutes.comeBacks,
      builder: (context, state) => const ComeBacksScreen(),
    ),
    // Pushed by « COLLECTE 2026 » of Secteur.
    GoRoute(
      path: AppRoutes.collecte,
      builder: (context, state) => const CollecteScreen(),
    ),
    // Pushed by Collecte for one validated tournée (`?id=…`, PLAN §5.20);
    // a link without one goes back to Collecte.
    GoRoute(
      path: AppRoutes.collecteDons,
      redirect: _toCollecteWithoutRound,
      builder: (context, state) =>
          CollecteDonsScreen(round: _roundIdOf(state)!),
    ),
    GoRoute(
      path: AppRoutes.correctRound,
      redirect: _toCollecteWithoutRound,
      builder: (context, state) =>
          CorrectRoundScreen(round: _roundIdOf(state)!),
    ),
    GoRoute(
      path: AppRoutes.whichHouse,
      redirect: _toCollecteWithoutRound,
      builder: (context, state) => WhichHouseScreen(round: _roundIdOf(state)!),
    ),
    GoRoute(
      path: AppRoutes.forgottenStreet,
      redirect: (context, state) =>
          _roundIdOf(state) == null || _forgottenStreetOf(state) == null
          ? AppRoutes.collecte
          : null,
      builder: (context, state) => ForgottenStreetScreen(
        round: _roundIdOf(state)!,
        street: _forgottenStreetOf(state)!,
      ),
    ),
    if (showGallery)
      GoRoute(
        path: AppRoutes.gallery,
        builder: (context, state) => const ComponentGalleryScreen(),
      ),
    if (showGallery)
      GoRoute(
        path: AppRoutes.galleryMap,
        builder: (context, state) => const MapGalleryScreen(),
      ),
  ],
);

/// The street named by the link's `id`, or null when it names none.
StreetId? _streetIdOf(GoRouterState state) =>
    switch (state.uri.queryParameters['id']) {
      final String id when id.trim().isNotEmpty => StreetId(id),
      _ => null,
    };

/// The validated tournée named by the link's `id`, or null when it names
/// none.
RoundId? _roundIdOf(GoRouterState state) =>
    switch (state.uri.queryParameters['id']) {
      final String id when id.trim().isNotEmpty => RoundId(id),
      _ => null,
    };

/// The street named by the link's `rue`, or null when it names none.
StreetId? _forgottenStreetOf(GoRouterState state) =>
    switch (state.uri.queryParameters['rue']) {
      final String id when id.trim().isNotEmpty => StreetId(id),
      _ => null,
    };

/// Collecte, for a link to a tournée's screen that names no tournée.
String? _toCollecteWithoutRound(BuildContext context, GoRouterState state) =>
    _roundIdOf(state) == null ? AppRoutes.collecte : null;

/// The secteur named by the link's `id`, or null when it names none.
SectorId? _sectorIdOf(GoRouterState state) =>
    switch (state.uri.queryParameters['id']) {
      final String id when id.trim().isNotEmpty => SectorId(id),
      _ => null,
    };

/// Where the app opens to show [place] (PLAN §4).
String launchLocation(LaunchPlace place) => switch (place) {
  LaunchOnStreets() => AppRoutes.home,
  LaunchOnWelcome() => AppRoutes.welcome,
  LaunchOnRequest(:final sector) => AppRoutes.joinPendingOf(sector),
};

/// The house of the link's `numero`, or null when it names none.
HouseNumber? _ringedHouseOf(GoRouterState state) =>
    switch (state.uri.queryParameters['numero']) {
      final String text => switch (HouseNumber.parse(text)) {
        Ok(:final value) => value,
        Err() => null,
      },
      null => null,
    };

/// The building named by the link's `id` and `numero`, or null when it
/// names none.
BuildingGridKey? _buildingOf(GoRouterState state) {
  final street = _streetIdOf(state);
  final number = switch (state.uri.queryParameters['numero']) {
    final String text => HouseNumber.parse(text),
    null => null,
  };
  return switch ((street, number)) {
    (final StreetId street, Ok(value: final number)) => (
      street: street,
      number: number,
    ),
    _ => null,
  };
}
