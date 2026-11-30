import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// `Override` (the type of a ProviderScope's overrides) lives in misc.dart.
import 'package:flutter_riverpod/misc.dart';
import 'package:http/http.dart' as http;
import 'package:tournee_calendriers/application/ports/address_directory.dart';
import 'package:tournee_calendriers/application/ports/commune_search.dart';
import 'package:tournee_calendriers/application/ports/pending_sync.dart';
import 'package:tournee_calendriers/application/ports/phone_cache_reset.dart';
import 'package:tournee_calendriers/application/ports/server_connection.dart';
import 'package:tournee_calendriers/application/ports/street_part_index.dart';
import 'package:tournee_calendriers/application/ports/street_shapes.dart';
import 'package:tournee_calendriers/application/ports/unreadable_streets.dart';
import 'package:tournee_calendriers/application/services/indexed_street_repository.dart';
import 'package:tournee_calendriers/bootstrap/cache_reset.dart';
import 'package:tournee_calendriers/domain/sector/member.dart';
import 'package:tournee_calendriers/domain/street/sector_part.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_change.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street/street_repository.dart';
import 'package:tournee_calendriers/domain/street/unreadable_street.dart';
import 'package:tournee_calendriers/infrastructure/ban/ban_address_directory.dart';
import 'package:tournee_calendriers/infrastructure/firebase_auth/anonymous_auth.dart';
import 'package:tournee_calendriers/infrastructure/firebase_auth/firebase_identity.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_admin_directory.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_admin_status.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_campaign_store.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_centre_streets.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_layout.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_outside_streets.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_round_ledger.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_sector_directory.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_sector_repository.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_street_part_index.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_street_repository.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_streets_download.dart';
import 'package:tournee_calendriers/infrastructure/geo_api/fallback_commune_search.dart';
import 'package:tournee_calendriers/infrastructure/geo_api/geo_commune_search.dart';
import 'package:tournee_calendriers/infrastructure/geo_api/geopf_commune_search.dart';
import 'package:tournee_calendriers/infrastructure/geopf/ign_street_shapes.dart';
import 'package:tournee_calendriers/infrastructure/local_storage/local_identity.dart';
import 'package:tournee_calendriers/infrastructure/local_storage/local_my_sectors.dart';
import 'package:tournee_calendriers/infrastructure/local_storage/local_open_round.dart';
import 'package:tournee_calendriers/infrastructure/local_storage/local_phone_settings.dart';
import 'package:tournee_calendriers/infrastructure/local_storage/local_reminder_preferences.dart';
import 'package:tournee_calendriers/infrastructure/local_storage/local_sector_downloads.dart';
import 'package:tournee_calendriers/infrastructure/local_storage/local_street_view_preferences.dart';
import 'package:tournee_calendriers/infrastructure/local_storage/local_unfinished_streets.dart';
import 'package:tournee_calendriers/infrastructure/local_storage/retired_files.dart';
import 'package:tournee_calendriers/infrastructure/map_tiles/openfreemap_street_shapes.dart';
import 'package:tournee_calendriers/infrastructure/maplibre_offline/maplibre_offline_map_store.dart';
import 'package:tournee_calendriers/infrastructure/notifications/local_notifications_scheduler.dart';
import 'package:tournee_calendriers/infrastructure/system/random_id_generator.dart';
import 'package:tournee_calendriers/infrastructure/system/system_clock.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';
import 'package:tournee_calendriers/presentation/my_sectors/my_sectors_notifier.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/map/map_style.dart';
import 'package:tournee_calendriers/ui/screens/come_backs/come_back_words.dart';

/// The one HTTP client of the app, shared by the services that need the
/// network (the BAN and geo.api.gouv.fr). Riverpod calls `onDispose` when the
/// `ProviderScope` goes away, which closes the client and its connections.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Binds every port of `presentation/dependencies.dart` to its adapter, as
/// the overrides of the app's `ProviderScope`.
///
/// - [storage]: the folder of the phone storage. The id the phone made for
///   itself goes in `member_id`, the street screens' « Masquer faits » in
///   `street_view.json`, « Mes secteurs » and the open one in
///   `my_tournees.json`, the name and the theme in `settings.json`, the
///   secteurs downloaded for offline use in `tournee_downloads.json`, the
///   new streets of a campaign not yet all handed to Firestore in
///   `unfinished_streets/<secteur>/<year>/` (#104), and the tournée on
///   (one outing, #63) in `open_round.json`, the switch « Rappels pour
///   repasser » in `reminders.json` (#82). The file names that say
///   « tournee » date from before the code said « sector » (#116); they
///   stay, so an updated phone keeps its data. What older versions kept
///   and nothing reads any more (the streets of a phone with no secteur
///   open, #119) is deleted first.
/// - [cacheReset]: empties Firestore's copy on the phone at a next start
///   once a secteur is forgotten (`startCacheReset`, run before this).
/// - [auth]: Firebase anonymous sign-in. Its uid is the member; until the
///   first sign-in succeeds, the phone's own id stands in for the marks,
///   and creating or joining a secteur signs in again (`MemberAccount`).
/// - [firestore]: gives the Firestore database, asked once, only when a
///   screen first needs it (following a request to join, the open
///   secteur's team and streets, whether the phone is an admin, a
///   validated tournée), so a phone that shows none of them never touches
///   it. It serves the phone's copy first, so an offline cold start works.
/// - [addressDirectory]: replaces the BAN, so the instrumented suite can
///   import streets without the network.
/// - [communeSearch]: replaces geo.api.gouv.fr, for the same reason.
/// - [streetShapes]: replaces IGN BD TOPO and the OpenFreeMap tiles'
///   roads, for the same reason (a zone drawn on « Ajouter des rues »).
///
/// The streets follow the open secteur: those of its current campaign in
/// Firestore while one is open, none while none is (streets only live in a
/// secteur, PLAN §5.0). So does the pending sync: the Firestore streets'
/// own count of unsent streets, 0 with none open; and so does whether the
/// phone is offline, from the same listener.
///
/// Async because the member id, the street view preferences, « Mes
/// secteurs », the settings and the tournée on are read from the phone before the first
/// screen, so reading them later never waits.
Future<List<Override>> bindAdapters({
  required Directory storage,
  required PhoneCacheReset cacheReset,
  required AnonymousAuth auth,
  required FirebaseFirestore Function() firestore,
  AddressDirectory? addressDirectory,
  CommuneSearch? communeSearch,
  StreetShapes? streetShapes,
}) async {
  await deleteRetiredFiles(storage);
  final ids = RandomIdGenerator();
  final phoneIdentity = await LocalIdentity.load(
    File('${storage.path}${Platform.pathSeparator}member_id'),
    ids,
  );
  final identity = FirebaseIdentity(auth, beforeSignIn: phoneIdentity);
  // Not awaited: the first screen must not wait for the network. After an
  // offline first start, creating or joining a secteur tries again.
  unawaited(identity.signInIfNeeded());
  File fileOf(String name) =>
      File('${storage.path}${Platform.pathSeparator}$name');
  final streetView = await LocalStreetViewPreferences.load(
    fileOf('street_view.json'),
  );
  final mySectors = await LocalMySectors.load(fileOf('my_tournees.json'));
  final settings = await LocalPhoneSettings.load(fileOf('settings.json'));
  final sectorDownloads = await LocalSectorDownloads.load(
    fileOf(sectorDownloadsFile),
  );
  final openRound = await LocalOpenRound.load(fileOf('open_round.json'));
  final reminderPreferences = await LocalReminderPreferences.load(
    fileOf('reminders.json'),
  );
  // The French words of the notifications: the app's translations, read
  // here because no screen is there when a reminder is scheduled.
  final l10n = lookupAppLocalizations(const Locale('fr'));
  const clock = SystemClock();
  // `late final` with a value: computed the first time it is read, then
  // kept. So Firestore is asked for once, by whichever adapter needs it
  // first, and never on a phone that does not.
  late final db = firestore();
  // The operating system's secure source: a join code drawn from the
  // plain `Random()` could be predicted (PLAN §5.2).
  final random = Random.secure();
  // The streets of the open secteur's current campaign in Firestore, null
  // while none is open. A provider of its own, made here because it needs
  // the database and the phone storage above, so that the street repository
  // and the pending sync share one adapter, hence one listener.
  //
  // Built again each time another secteur (or none) is opened, which
  // builds again every use case, and every screen, that watches it. The
  // old secteur's listener stops (`onDispose`, which Riverpod runs before
  // building again).
  final sectorStreets = Provider<FirestoreStreetRepository?>((ref) {
    // `select`: only the secteur and its campaign name the streets; the
    // summary changing otherwise (a new centre name) keeps them.
    final open = ref.watch(
      currentSectorProvider.select(
        (sector) => sector == null ? null : (sector.id, sector.campaign),
      ),
    );
    if (open == null) return null;
    final (sector, campaign) = open;
    final streets = FirestoreStreetRepository(
      db,
      sector: sector,
      campaign: campaign,
      unfinished: LocalUnfinishedStreets(
        Directory(
          [
            storage.path,
            'unfinished_streets',
            // Percent-encoded: whatever the id holds, it stays one folder.
            Uri.encodeComponent(sector.value),
            '${campaign.value}',
          ].join(Platform.pathSeparator),
        ),
      ),
    );
    ref.onDispose(() => unawaited(streets.close()));
    return streets;
  });
  // The shared index of who holds which part of a street (PLAN §5.15),
  // as the open secteur writes and reads it: built again for another
  // secteur, null while none is open.
  final sectorPartIndex = Provider<FirestoreStreetPartIndex?>((ref) {
    final open = ref.watch(
      currentSectorProvider.select(
        (sector) => sector == null
            ? null
            : (sector.id, sector.number, sector.centre, sector.status),
      ),
    );
    if (open == null) return null;
    final (sector, number, centre, status) = open;
    final index = FirestoreStreetPartIndex(
      db,
      sector: sector,
      number: number,
      centre: centre,
    );
    // The rules let a member read the index only once their phone named
    // the secteur it has open (#147). An admin who visits needs no name,
    // and a phone without an account yet has no uid to name it for.
    if (status == MemberStatus.active) {
      if (identity.signedInMember case final member?) {
        index.declareReader(member);
      }
    }
    return index;
  });
  return [
    // The open secteur's streets, wrapped so that each write changing what
    // the secteur holds of a street also tells the shared index.
    streetRepositoryProvider.overrideWith((ref) {
      final streets = ref.watch(sectorStreets);
      final index = ref.watch(sectorPartIndex);
      return streets == null || index == null
          ? const _NoStreets()
          : IndexedStreetRepository(
              streets,
              index,
              // A refused index write is logged like every write sent in
              // the background, never failing the street's.
              report: sendInBackground,
            );
    }),
    streetPartIndexProvider.overrideWith(
      (ref) => ref.watch(sectorPartIndex) ?? const _NoIndex(),
    ),
    // The same adapter as the streets: its one listener on the secteur
    // also tells which streets still have writes waiting.
    pendingSyncProvider.overrideWith(
      (ref) => ref.watch(sectorStreets) ?? const _NothingToSend(),
    ),
    // The same adapter again: whether its listener answers from the
    // phone's copy says whether the phone is offline (PLAN §5.3). With no
    // secteur open no listener runs, so nothing says offline.
    serverConnectionProvider.overrideWith(
      (ref) => ref.watch(sectorStreets) ?? const _NothingToTell(),
    ),
    // The same adapter again: its listener keeps apart the streets it
    // cannot read (#149).
    unreadableStreetsProvider.overrideWith(
      (ref) => ref.watch(sectorStreets) ?? const _NoneUnreadable(),
    ),
    addressDirectoryProvider.overrideWith(
      (ref) =>
          addressDirectory ??
          BanAddressDirectory(ref.watch(httpClientProvider)),
    ),
    communeSearchProvider.overrideWith(
      (ref) =>
          communeSearch ??
          // geo.api.gouv.fr first (all the postcodes, the large towns
          // first), the Géoplateforme when it fails (#137).
          FallbackCommuneSearch(
            GeoCommuneSearch(ref.watch(httpClientProvider)),
            GeopfCommuneSearch(ref.watch(httpClientProvider)),
          ),
    ),
    streetShapesProvider.overrideWith(
      (ref) =>
          streetShapes ??
          // IGN BD TOPO by BAN id, the map's roads by name when it has
          // none (PLAN §5.18).
          IgnStreetShapes(
            ref.watch(httpClientProvider),
            byName: OpenFreeMapStreetShapes(ref.watch(httpClientProvider)),
          ),
    ),
    clockProvider.overrideWithValue(clock),
    idGeneratorProvider.overrideWithValue(ids),
    identityProvider.overrideWithValue(identity),
    memberAccountProvider.overrideWithValue(identity),
    streetViewPreferencesProvider.overrideWithValue(streetView),
    mySectorsStoreProvider.overrideWithValue(mySectors),
    phoneCacheResetProvider.overrideWithValue(cacheReset),
    phoneSettingsProvider.overrideWithValue(settings),
    // The tournée on and its dons stay on the phone (PLAN §6.3); once
    // validated, only its summary goes to the secteur, in Firestore
    // (#110), kept on the phone until the server has it (#143).
    openRoundStoreProvider.overrideWithValue(openRound),
    roundLedgerProvider.overrideWith((ref) => FirestoreRoundLedger(db)),
    // `overrideWith`: built the first time it is read, not at start-up.
    sectorDirectoryProvider.overrideWith((ref) => FirestoreSectorDirectory(db)),
    sectorRepositoryProvider.overrideWith(
      (ref) => FirestoreSectorRepository(db, random: random),
    ),
    // A new campaign, started by an admin (PLAN §5.10).
    campaignStoreProvider.overrideWith((ref) => FirestoreCampaignStore(db)),
    // The streets « Hors CS » of a CS's Couverture (PLAN §5.22).
    outsideStreetsProvider.overrideWith((ref) => FirestoreOutsideStreets(db)),
    // Any secteur's streets, for an admin organising a CS (PLAN §5.22).
    centreStreetsProvider.overrideWith((ref) => FirestoreCentreStreets(db)),
    randomProvider.overrideWithValue(random),
    // The offline download (PLAN §7): the streets read from the server,
    // the map regions of the map library over the very style the map
    // shows, and what was downloaded, kept on the phone.
    streetsDownloadProvider.overrideWith((ref) => FirestoreStreetsDownload(db)),
    offlineMapStoreProvider.overrideWithValue(
      const MapLibreOfflineMapStore(styleUrl: openFreeMapStyle),
    ),
    sectorDownloadsProvider.overrideWithValue(sectorDownloads),
    // The reminders to come back (PLAN §5.17): Android's local
    // notifications, worded in French, and the switch kept on the phone.
    reminderSchedulerProvider.overrideWithValue(
      LocalNotificationsScheduler(
        words: (reminder) => reminderText(l10n, reminder),
        channelName: l10n.reminderChannelName,
        channelDescription: l10n.reminderChannelDescription,
      ),
    ),
    reminderPreferencesProvider.overrideWithValue(reminderPreferences),
    // Whether the phone, or a member, is an admin (PLAN §5.12): the
    // phone's own `admins/{uid}` once it has an account.
    adminStatusProvider.overrideWith(
      (ref) => FirestoreAdminStatus(db, identity),
    ),
    // The administrators, for the super admin's Administrateurs screen
    // (PLAN §5.23).
    adminDirectoryProvider.overrideWith((ref) => FirestoreAdminDirectory(db)),
  ];
}

/// The pending sync while no secteur is open: there is no street, so
/// nothing ever waits to be sent.
final class _NothingToSend implements PendingSync {
  const _NothingToSend();

  @override
  Stream<int> watchUnsentStreets() => Stream.value(0);
}

/// Whether the phone is offline while no secteur is open: no listener runs
/// to tell, so it says online, which leaves « Mes secteurs » as it is.
final class _NothingToTell implements ServerConnection {
  const _NothingToTell();

  @override
  Stream<bool> watchOffline() => Stream.value(false);
}

/// The unreadable streets while no secteur is open: there is no street,
/// so none is unreadable, and no screen offers to delete one.
final class _NoneUnreadable implements UnreadableStreets {
  const _NoneUnreadable();

  @override
  Stream<List<UnreadableStreet>> watchUnreadable() => Stream.value(const []);

  @override
  Future<void> delete(StreetId id) async {}
}

/// The streets while no secteur is open (PLAN §5.0): none. Streets only
/// live in a secteur, and no screen offers to add one with none open; the
/// reads answer « nothing » at once, so a screen still on its way out (a
/// secteur lost while a street showed) shows nothing rather than failing.
///
/// A write would have nowhere to go: it fails with a [StateError], a bug,
/// since no screen sends one with no secteur open.
final class _NoStreets implements StreetRepository {
  const _NoStreets();

  @override
  Future<Street?> find(StreetId id) async => null;

  @override
  Future<Street?> findByBanId(BanStreetId banId) async => null;

  @override
  Stream<Street?> watch(StreetId id) => Stream.value(null);

  @override
  Stream<List<Street>> watchAll() => Stream.value(const []);

  @override
  Stream<List<Street>> watchDeleted() => Stream.value(const []);

  @override
  Future<void> add(Street street) => _nowhere();

  @override
  Future<void> save(Street street, StreetChange change) => _nowhere();

  @override
  Future<void> purge(StreetId id) => _nowhere();

  static Future<void> _nowhere() => Future.error(
    StateError('No secteur is open: a street has nowhere to go.'),
  );
}

/// The shared index while no secteur is open: no screen reads or writes it
/// then, and it would have no secteur to write for. It tells nothing and
/// keeps nothing.
final class _NoIndex implements StreetPartIndex {
  const _NoIndex();

  @override
  Future<void> hold(BanStreetId street, StreetPart part) async {}

  @override
  Future<void> release(BanStreetId street) async {}

  @override
  Future<List<SectorPart>> othersOf(BanStreetId street) async => const [];
}
