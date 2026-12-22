/// The Riverpod providers that hand the use cases to the notifiers of
/// `presentation/`, and the ports those use cases need.
///
/// A provider is a global, lazily built value that a notifier reads with
/// `ref.watch(setHouseDetailsProvider)`. The **ports** are declared here, where
/// the layer rules let `presentation/` see them, but have no adapter here:
/// `presentation/` must not import `infrastructure/`. The composition root
/// (`bootstrap/`) binds each one to its adapter by *overriding* it in the
/// `ProviderScope`; tests override them with fakes the same way. Reading a
/// port nobody bound fails at once, naming it.
library;

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/application/ports/address_directory.dart';
import 'package:tournee_calendriers/application/ports/admin_directory.dart';
import 'package:tournee_calendriers/application/ports/admin_status.dart';
import 'package:tournee_calendriers/application/ports/campaign_store.dart';
import 'package:tournee_calendriers/application/ports/centre_streets.dart';
import 'package:tournee_calendriers/application/ports/clock.dart';
import 'package:tournee_calendriers/application/ports/commune_search.dart';
import 'package:tournee_calendriers/application/ports/id_generator.dart';
import 'package:tournee_calendriers/application/ports/identity_provider.dart';
import 'package:tournee_calendriers/application/ports/member_account.dart';
import 'package:tournee_calendriers/application/ports/my_sectors_store.dart';
import 'package:tournee_calendriers/application/ports/offline_map_store.dart';
import 'package:tournee_calendriers/application/ports/open_round_store.dart';
import 'package:tournee_calendriers/application/ports/outside_streets.dart';
import 'package:tournee_calendriers/application/ports/pending_sync.dart';
import 'package:tournee_calendriers/application/ports/phone_cache_reset.dart';
import 'package:tournee_calendriers/application/ports/phone_settings.dart';
import 'package:tournee_calendriers/application/ports/reminder_preferences.dart';
import 'package:tournee_calendriers/application/ports/reminder_scheduler.dart';
import 'package:tournee_calendriers/application/ports/round_ledger.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/application/ports/sector_downloads.dart';
import 'package:tournee_calendriers/application/ports/server_connection.dart';
import 'package:tournee_calendriers/application/ports/street_part_index.dart';
import 'package:tournee_calendriers/application/ports/street_shapes.dart';
import 'package:tournee_calendriers/application/ports/street_view_preferences.dart';
import 'package:tournee_calendriers/application/ports/streets_download.dart';
import 'package:tournee_calendriers/application/ports/unreadable_streets.dart';
import 'package:tournee_calendriers/application/use_cases/add_manual_street.dart';
import 'package:tournee_calendriers/application/use_cases/add_street_from_map.dart';
import 'package:tournee_calendriers/application/use_cases/admins.dart';
import 'package:tournee_calendriers/application/use_cases/calendars.dart';
import 'package:tournee_calendriers/application/use_cases/campaigns.dart';
import 'package:tournee_calendriers/application/use_cases/change_street_part.dart';
import 'package:tournee_calendriers/application/use_cases/choose_start_point.dart';
import 'package:tournee_calendriers/application/use_cases/coverage.dart';
import 'package:tournee_calendriers/application/use_cases/create_sector.dart';
import 'package:tournee_calendriers/application/use_cases/describe_building.dart';
import 'package:tournee_calendriers/application/use_cases/download_sector.dart';
import 'package:tournee_calendriers/application/use_cases/edit_street_numbers.dart';
import 'package:tournee_calendriers/application/use_cases/fill_street_shape.dart';
import 'package:tournee_calendriers/application/use_cases/find_imported_streets.dart';
import 'package:tournee_calendriers/application/use_cases/find_zone_streets.dart';
import 'package:tournee_calendriers/application/use_cases/hide_done.dart';
import 'package:tournee_calendriers/application/use_cases/import_reference_area.dart';
import 'package:tournee_calendriers/application/use_cases/join_sector.dart';
import 'package:tournee_calendriers/application/use_cases/list_commune_streets.dart';
import 'package:tournee_calendriers/application/use_cases/look_up_street.dart';
import 'package:tournee_calendriers/application/use_cases/look_up_street_shape.dart';
import 'package:tournee_calendriers/application/use_cases/manage_admins.dart';
import 'package:tournee_calendriers/application/use_cases/mark_dwelling.dart';
import 'package:tournee_calendriers/application/use_cases/my_sectors.dart';
import 'package:tournee_calendriers/application/use_cases/observe_corbeille.dart';
import 'package:tournee_calendriers/application/use_cases/observe_offline.dart';
import 'package:tournee_calendriers/application/use_cases/observe_pending_sync.dart';
import 'package:tournee_calendriers/application/use_cases/observe_street.dart';
import 'package:tournee_calendriers/application/use_cases/observe_streets.dart';
import 'package:tournee_calendriers/application/use_cases/organise_centre.dart';
import 'package:tournee_calendriers/application/use_cases/phone_settings.dart';
import 'package:tournee_calendriers/application/use_cases/purge_corbeille.dart';
import 'package:tournee_calendriers/application/use_cases/read_other_sector_parts.dart';
import 'package:tournee_calendriers/application/use_cases/read_street_numbers.dart';
import 'package:tournee_calendriers/application/use_cases/read_street_part_choice.dart';
import 'package:tournee_calendriers/application/use_cases/refresh_offline_maps.dart';
import 'package:tournee_calendriers/application/use_cases/reminders.dart';
import 'package:tournee_calendriers/application/use_cases/round_corrections.dart';
import 'package:tournee_calendriers/application/use_cases/round_visits.dart';
import 'package:tournee_calendriers/application/use_cases/rounds.dart';
import 'package:tournee_calendriers/application/use_cases/search_communes.dart';
import 'package:tournee_calendriers/application/use_cases/search_street.dart';
import 'package:tournee_calendriers/application/use_cases/sector_downloads.dart';
import 'package:tournee_calendriers/application/use_cases/set_house_details.dart';
import 'package:tournee_calendriers/application/use_cases/sign_in.dart';
import 'package:tournee_calendriers/application/use_cases/team.dart';
import 'package:tournee_calendriers/application/use_cases/undo_last_change.dart';
import 'package:tournee_calendriers/application/use_cases/unreadable_streets.dart';
import 'package:tournee_calendriers/domain/sector/sector_repository.dart';
import 'package:tournee_calendriers/domain/street/street_repository.dart';

// Ports, bound by bootstrap/.

/// The streets every street use case works on: those of the open
/// secteur; none while no secteur is open (PLAN §5.0). The composition
/// root makes it follow the open secteur, so every use case, and every
/// screen that watches one, follows a switch of secteur by itself.
final streetRepositoryProvider = Provider<StreetRepository>(
  (ref) => _unbound('StreetRepository'),
);

/// What the open secteur's streets still have to send to the server. The
/// composition root binds it to the same adapter as
/// [streetRepositoryProvider], so one listener serves both; with no
/// secteur open there is nothing to send.
final pendingSyncProvider = Provider<PendingSync>(
  (ref) => _unbound('PendingSync'),
);

/// Whether the phone reaches the server. The composition root binds it to
/// the same adapter as [streetRepositoryProvider] too: the open secteur's
/// listener tells it; with no secteur open, nothing does.
final serverConnectionProvider = Provider<ServerConnection>(
  (ref) => _unbound('ServerConnection'),
);

/// The open secteur's streets that cannot be read (#149). The composition
/// root binds it to the same adapter as [streetRepositoryProvider] too:
/// one listener reads them all; with no secteur open there are none.
final unreadableStreetsProvider = Provider<UnreadableStreets>(
  (ref) => _unbound('UnreadableStreets'),
);

/// Which secteur holds which part of a BAN street (PLAN §5.15): the open
/// secteur's own entries are written through [streetRepositoryProvider],
/// which the composition root wraps with it; the screens read the other
/// secteurs' through `ReadOtherSectorParts`.
final streetPartIndexProvider = Provider<StreetPartIndex>(
  (ref) => _unbound('StreetPartIndex'),
);
final addressDirectoryProvider = Provider<AddressDirectory>(
  (ref) => _unbound('AddressDirectory'),
);
final communeSearchProvider = Provider<CommuneSearch>(
  (ref) => _unbound('CommuneSearch'),
);
final streetShapesProvider = Provider<StreetShapes>(
  (ref) => _unbound('StreetShapes'),
);
final clockProvider = Provider<Clock>((ref) => _unbound('Clock'));
final idGeneratorProvider = Provider<IdGenerator>(
  (ref) => _unbound('IdGenerator'),
);
final identityProvider = Provider<IdentityProvider>(
  (ref) => _unbound('IdentityProvider'),
);
final streetViewPreferencesProvider = Provider<StreetViewPreferences>(
  (ref) => _unbound('StreetViewPreferences'),
);
final memberAccountProvider = Provider<MemberAccount>(
  (ref) => _unbound('MemberAccount'),
);
final mySectorsStoreProvider = Provider<MySectorsStore>(
  (ref) => _unbound('MySectorsStore'),
);
final phoneSettingsProvider = Provider<PhoneSettings>(
  (ref) => _unbound('PhoneSettings'),
);
final sectorDirectoryProvider = Provider<SectorDirectory>(
  (ref) => _unbound('SectorDirectory'),
);
final sectorRepositoryProvider = Provider<SectorRepository>(
  (ref) => _unbound('SectorRepository'),
);
final adminStatusProvider = Provider<AdminStatus>(
  (ref) => _unbound('AdminStatus'),
);

/// The administrators, for the super admin's Administrateurs screen (PLAN
/// §5.23).
final adminDirectoryProvider = Provider<AdminDirectory>(
  (ref) => _unbound('AdminDirectory'),
);

/// The campaigns of the secteurs on the server, for an admin starting a
/// new one (PLAN §5.10).
final campaignStoreProvider = Provider<CampaignStore>(
  (ref) => _unbound('CampaignStore'),
);

/// The streets an admin set aside for a CS (« Hors CS », PLAN §5.22).
final outsideStreetsProvider = Provider<OutsideStreets>(
  (ref) => _unbound('OutsideStreets'),
);

/// The streets of any secteur of a CS on the server, for an admin with
/// « Rues » organising it (PLAN §5.22, #178).
final centreStreetsProvider = Provider<CentreStreets>(
  (ref) => _unbound('CentreStreets'),
);

/// The streets of a secteur as the server has them, for its download
/// (PLAN §7).
final streetsDownloadProvider = Provider<StreetsDownload>(
  (ref) => _unbound('StreetsDownload'),
);

/// The map regions kept on the phone for offline use.
final offlineMapStoreProvider = Provider<OfflineMapStore>(
  (ref) => _unbound('OfflineMapStore'),
);

/// The secteurs downloaded on this phone, when, and how much.
final sectorDownloadsProvider = Provider<SectorDownloads>(
  (ref) => _unbound('SectorDownloads'),
);

/// The tournée on, kept on the phone (PLAN §6.3).
final openRoundStoreProvider = Provider<OpenRoundStore>(
  (ref) => _unbound('OpenRoundStore'),
);

/// Where the summaries of the validated tournées go (« Collecte »).
final roundLedgerProvider = Provider<RoundLedger>(
  (ref) => _unbound('RoundLedger'),
);

/// Empties the phone's copy of the server's data at the next start, once
/// a secteur is forgotten (PLAN §8.3).
final phoneCacheResetProvider = Provider<PhoneCacheReset>(
  (ref) => _unbound('PhoneCacheReset'),
);

/// The phone's notifications, for the reminders to come back (PLAN
/// §5.17).
final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => _unbound('ReminderScheduler'),
);

/// « Rappels pour repasser » and whether Android's permission was asked,
/// on the phone (PLAN §6.3).
final reminderPreferencesProvider = Provider<ReminderPreferences>(
  (ref) => _unbound('ReminderPreferences'),
);

/// The source join codes are drawn from: `Random.secure()` in the app
/// (PLAN §5.2), a scripted one in tests. `Random` (`dart:math`) is an
/// interface, so it is bound like a port.
final randomProvider = Provider<Random>((ref) => _unbound('Random'));

/// `Never`: this function never returns, it always throws, so it can stand
/// where a port is expected.
Never _unbound(String port) => throw StateError(
  '$port has no adapter: bind it in bootstrap/ (or a test override).',
);

// Use cases. `ref.watch` (not `ref.read`) ties each use case to its ports:
// should a port be replaced, the use case is built again with the new one.

final observeStreetProvider = Provider(
  (ref) => ObserveStreet(ref.watch(streetRepositoryProvider)),
);
final observeStreetsProvider = Provider(
  (ref) => ObserveStreets(ref.watch(streetRepositoryProvider)),
);

/// The step of the status use cases that tells the tournée on about a ✓
/// or ⊘ (PLAN §5.13).
final roundVisitsProvider = Provider(
  (ref) => RoundVisits(
    ref.watch(openRoundStoreProvider),
    ref.watch(mySectorsStoreProvider),
  ),
);
final setHouseDetailsProvider = Provider(
  (ref) => SetHouseDetails(
    ref.watch(streetRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(identityProvider),
    ref.watch(roundVisitsProvider),
  ),
);
final markDwellingProvider = Provider(
  (ref) => MarkDwelling(
    ref.watch(streetRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(identityProvider),
    ref.watch(roundVisitsProvider),
  ),
);
final describeBuildingProvider = Provider(
  (ref) => DescribeBuilding(
    ref.watch(streetRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(identityProvider),
    ref.watch(roundVisitsProvider),
  ),
);
final editStreetNumbersProvider = Provider(
  (ref) => EditStreetNumbers(
    ref.watch(streetRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(identityProvider),
  ),
);
final changeStreetPartProvider = Provider(
  (ref) => ChangeStreetPart(
    ref.watch(streetRepositoryProvider),
    ref.watch(addressDirectoryProvider),
    ref.watch(clockProvider),
    ref.watch(identityProvider),
  ),
);
final readStreetPartChoiceProvider = Provider(
  (ref) => ReadStreetPartChoice(
    ref.watch(streetRepositoryProvider),
    ref.watch(addressDirectoryProvider),
  ),
);
final lookUpStreetProvider = Provider(
  (ref) => LookUpStreet(
    ref.watch(addressDirectoryProvider),
    ref.watch(streetRepositoryProvider),
    ref.watch(streetShapesProvider),
  ),
);
final addStreetFromMapProvider = Provider(
  (ref) => AddStreetFromMap(
    ref.watch(streetRepositoryProvider),
    ref.watch(idGeneratorProvider),
  ),
);
final lookUpStreetShapeProvider = Provider(
  (ref) => LookUpStreetShape(ref.watch(streetShapesProvider)),
);
final findZoneStreetsProvider = Provider(
  (ref) => FindZoneStreets(
    ref.watch(streetShapesProvider),
    ref.watch(addressDirectoryProvider),
    ref.watch(streetRepositoryProvider),
  ),
);
final fillStreetShapeProvider = Provider(
  (ref) => FillStreetShape(
    ref.watch(streetShapesProvider),
    ref.watch(streetRepositoryProvider),
  ),
);
final addManualStreetProvider = Provider(
  (ref) => AddManualStreet(
    ref.watch(streetRepositoryProvider),
    ref.watch(idGeneratorProvider),
  ),
);
final searchStreetProvider = Provider(
  (ref) => SearchStreet(ref.watch(addressDirectoryProvider)),
);
final undoLastChangeProvider = Provider(
  (ref) => UndoLastChange(
    ref.watch(streetRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(identityProvider),
    ref.watch(roundVisitsProvider),
  ),
);
final readOtherSectorPartsProvider = Provider(
  (ref) => ReadOtherSectorParts(ref.watch(streetPartIndexProvider)),
);
final readStreetNumbersProvider = Provider(
  (ref) => ReadStreetNumbers(ref.watch(addressDirectoryProvider)),
);
final listCommuneStreetsProvider = Provider(
  (ref) => ListCommuneStreets(ref.watch(addressDirectoryProvider)),
);
final importReferenceAreaProvider = Provider(
  (ref) => ImportReferenceArea(
    ref.watch(addressDirectoryProvider),
    ref.watch(streetRepositoryProvider),
    ref.watch(idGeneratorProvider),
  ),
);
final searchCommunesProvider = Provider(
  (ref) => SearchCommunes(ref.watch(communeSearchProvider)),
);
final findImportedStreetsProvider = Provider(
  (ref) => FindImportedStreets(ref.watch(streetRepositoryProvider)),
);
final readHideDoneProvider = Provider(
  (ref) => ReadHideDone(ref.watch(streetViewPreferencesProvider)),
);
final saveHideDoneProvider = Provider(
  (ref) => SaveHideDone(ref.watch(streetViewPreferencesProvider)),
);
final readSignedInMemberProvider = Provider(
  (ref) => ReadSignedInMember(ref.watch(memberAccountProvider)),
);
final signInProvider = Provider(
  (ref) => SignIn(ref.watch(memberAccountProvider)),
);
final observeSignInProvider = Provider(
  (ref) => ObserveSignIn(ref.watch(memberAccountProvider)),
);
final readMySectorsProvider = Provider(
  (ref) => ReadMySectors(ref.watch(mySectorsStoreProvider)),
);
final observeMySectorsProvider = Provider(
  (ref) => ObserveMySectors(ref.watch(mySectorsStoreProvider)),
);
final openSectorProvider = Provider(
  (ref) => OpenSector(ref.watch(mySectorsStoreProvider)),
);
final watchJoinRequestProvider = Provider(
  (ref) => WatchJoinRequest(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
  ),
);
final settleJoinRequestProvider = Provider(
  (ref) => SettleJoinRequest(ref.watch(mySectorsStoreProvider)),
);
final watchMembershipProvider = Provider(
  (ref) => WatchMembership(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
  ),
);
final watchOwnNameProvider = Provider(
  (ref) => WatchOwnName(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
  ),
);
final forgetLostSectorProvider = Provider(
  (ref) => ForgetLostSector(
    ref.watch(mySectorsStoreProvider),
    ref.watch(phoneCacheResetProvider),
  ),
);
final readPhoneSettingsProvider = Provider(
  (ref) => ReadPhoneSettings(ref.watch(phoneSettingsProvider)),
);
final changeMemberNameProvider = Provider(
  (ref) => ChangeMemberName(
    ref.watch(phoneSettingsProvider),
    ref.watch(sectorRepositoryProvider),
    ref.watch(identityProvider),
    ref.watch(mySectorsStoreProvider),
  ),
);
final catchUpMemberNameProvider = Provider(
  (ref) => CatchUpMemberName(
    ref.watch(phoneSettingsProvider),
    ref.watch(sectorRepositoryProvider),
    ref.watch(identityProvider),
    ref.watch(mySectorsStoreProvider),
  ),
);
final changeSectorNameProvider = Provider(
  (ref) => ChangeSectorName(
    ref.watch(sectorRepositoryProvider),
    ref.watch(identityProvider),
    ref.watch(mySectorsStoreProvider),
  ),
);
final chooseThemeProvider = Provider(
  (ref) => ChooseTheme(ref.watch(phoneSettingsProvider)),
);
final observeCorbeilleProvider = Provider(
  (ref) => ObserveCorbeille(ref.watch(streetRepositoryProvider)),
);
final purgeCorbeilleProvider = Provider(
  (ref) => PurgeCorbeille(
    ref.watch(streetRepositoryProvider),
    ref.watch(clockProvider),
  ),
);
final observePendingSyncProvider = Provider(
  (ref) => ObservePendingSync(ref.watch(pendingSyncProvider)),
);
final observeUnreadableStreetsProvider = Provider(
  (ref) => ObserveUnreadableStreets(ref.watch(unreadableStreetsProvider)),
);
final deleteUnreadableStreetProvider = Provider(
  (ref) => DeleteUnreadableStreet(ref.watch(unreadableStreetsProvider)),
);
final observeOfflineProvider = Provider(
  (ref) => ObserveOffline(ref.watch(serverConnectionProvider)),
);
final observeTeamProvider = Provider(
  (ref) => ObserveTeam(ref.watch(sectorRepositoryProvider)),
);
final observeSectorCommunesProvider = Provider(
  (ref) => ObserveSectorCommunes(ref.watch(sectorRepositoryProvider)),
);
final addCommuneProvider = Provider(
  (ref) => AddCommune(
    ref.watch(sectorRepositoryProvider),
    ref.watch(identityProvider),
    ref.watch(adminStatusProvider),
  ),
);
final removeCommuneProvider = Provider(
  (ref) => RemoveCommune(
    ref.watch(sectorRepositoryProvider),
    ref.watch(identityProvider),
    ref.watch(adminStatusProvider),
  ),
);
final readCurrentMemberProvider = Provider(
  (ref) => ReadCurrentMember(ref.watch(identityProvider)),
);
final acceptMemberProvider = Provider(
  (ref) => AcceptMember(
    ref.watch(sectorRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(identityProvider),
    ref.watch(adminStatusProvider),
  ),
);
final refuseMemberProvider = Provider(
  (ref) => RefuseMember(
    ref.watch(sectorRepositoryProvider),
    ref.watch(identityProvider),
    ref.watch(adminStatusProvider),
  ),
);
final removeMemberProvider = Provider(
  (ref) => RemoveMember(
    ref.watch(sectorRepositoryProvider),
    ref.watch(identityProvider),
    ref.watch(adminStatusProvider),
    ref.watch(randomProvider),
  ),
);
final leaveSectorProvider = Provider(
  (ref) => LeaveSector(
    ref.watch(sectorRepositoryProvider),
    ref.watch(identityProvider),
    ref.watch(mySectorsStoreProvider),
    ref.watch(phoneCacheResetProvider),
  ),
);
final regenerateJoinCodeProvider = Provider(
  (ref) => RegenerateJoinCode(
    ref.watch(sectorRepositoryProvider),
    ref.watch(identityProvider),
    ref.watch(adminStatusProvider),
    ref.watch(randomProvider),
  ),
);
final deleteSectorProvider = Provider(
  (ref) => DeleteSector(
    ref.watch(sectorRepositoryProvider),
    ref.watch(identityProvider),
    ref.watch(adminStatusProvider),
    ref.watch(mySectorsStoreProvider),
    ref.watch(phoneCacheResetProvider),
  ),
);
final joinAsAdminProvider = Provider(
  (ref) => JoinAsAdmin(
    ref.watch(sectorRepositoryProvider),
    ref.watch(identityProvider),
    ref.watch(adminStatusProvider),
    ref.watch(clockProvider),
    ref.watch(phoneSettingsProvider),
    ref.watch(mySectorsStoreProvider),
  ),
);
final forgetVisitedSectorProvider = Provider(
  (ref) => ForgetVisitedSector(ref.watch(mySectorsStoreProvider)),
);
final observeAdminStatusProvider = Provider(
  (ref) => ObserveAdminStatus(ref.watch(adminStatusProvider)),
);
final isMemberAdminProvider = Provider(
  (ref) => IsMemberAdmin(ref.watch(adminStatusProvider)),
);
final listAdminsProvider = Provider(
  (ref) => ListAdmins(
    ref.watch(adminDirectoryProvider),
    ref.watch(memberAccountProvider),
  ),
);
final addAdminProvider = Provider(
  (ref) => AddAdmin(
    ref.watch(adminDirectoryProvider),
    ref.watch(memberAccountProvider),
  ),
);
final changeAdminProvider = Provider(
  (ref) => ChangeAdmin(
    ref.watch(adminDirectoryProvider),
    ref.watch(memberAccountProvider),
  ),
);
final removeAdminProvider = Provider(
  (ref) => RemoveAdmin(
    ref.watch(adminDirectoryProvider),
    ref.watch(memberAccountProvider),
  ),
);
final listAllSectorsProvider = Provider(
  (ref) => ListAllSectors(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
    ref.watch(adminStatusProvider),
  ),
);
final openAsAdminProvider = Provider(
  (ref) => OpenAsAdmin(ref.watch(mySectorsStoreProvider)),
);

/// The year of a CS (PLAN §5.10, §5.22), for the CS page: what it shows of
/// a centre, one secteur moved to a later year, every secteur of a centre
/// ended, reopened or moved on one year, and whether a campaign is ended.
final readCentreProvider = Provider(
  (ref) => ReadCentre(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
    ref.watch(campaignStoreProvider),
  ),
);

/// The Couverture of a CS (PLAN §5.22): read on demand, a gap set aside
/// « Hors CS », a street put back.
final readCoverageProvider = Provider(
  (ref) => ReadCoverage(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
    ref.watch(campaignStoreProvider),
    ref.watch(addressDirectoryProvider),
    ref.watch(outsideStreetsProvider),
  ),
);
final setStreetOutsideProvider = Provider(
  (ref) => SetStreetOutside(
    ref.watch(memberAccountProvider),
    ref.watch(outsideStreetsProvider),
    ref.watch(clockProvider),
  ),
);
final restoreOutsideStreetProvider = Provider(
  (ref) => RestoreOutsideStreet(ref.watch(outsideStreetsProvider)),
);

/// Organising a CS (PLAN §5.22, #178): a gap added to a secteur, a street
/// moved, its part changed, removed from its secteur.
final addStreetToSectorProvider = Provider(
  (ref) => AddStreetToSector(
    ref.watch(addressDirectoryProvider),
    ref.watch(centreStreetsProvider),
    ref.watch(streetShapesProvider),
    ref.watch(idGeneratorProvider),
    ref.watch(memberAccountProvider),
    ref.watch(clockProvider),
  ),
);
final moveStreetProvider = Provider(
  (ref) => MoveStreet(
    ref.watch(addressDirectoryProvider),
    ref.watch(centreStreetsProvider),
  ),
);
final removeStreetFromSectorProvider = Provider(
  (ref) => RemoveStreetFromSector(
    ref.watch(centreStreetsProvider),
    ref.watch(memberAccountProvider),
    ref.watch(clockProvider),
  ),
);
final readSectorStreetPartChoiceProvider = Provider(
  (ref) => ReadSectorStreetPartChoice(
    ref.watch(centreStreetsProvider),
    ref.watch(addressDirectoryProvider),
  ),
);
final readSectorOtherPartsProvider = Provider(
  (ref) => ReadSectorOtherParts(ref.watch(centreStreetsProvider)),
);
final changeSectorStreetPartProvider = Provider(
  (ref) => ChangeSectorStreetPart(
    ref.watch(centreStreetsProvider),
    ref.watch(addressDirectoryProvider),
    ref.watch(memberAccountProvider),
    ref.watch(clockProvider),
  ),
);
final listMoveTargetsProvider = Provider(
  (ref) => ListMoveTargets(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
  ),
);
final rollOverSectorProvider = Provider(
  (ref) => RollOverSector(ref.watch(campaignStoreProvider)),
);
final startCampaignProvider = Provider(
  (ref) => StartCampaign(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
    ref.watch(campaignStoreProvider),
  ),
);
final endCampaignProvider = Provider(
  (ref) => EndCampaign(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
    ref.watch(campaignStoreProvider),
  ),
);
final reopenCampaignProvider = Provider(
  (ref) => ReopenCampaign(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
    ref.watch(campaignStoreProvider),
  ),
);
final watchCampaignEndedProvider = Provider(
  (ref) => WatchCampaignEnded(ref.watch(sectorDirectoryProvider)),
);
final watchCampaignProvider = Provider(
  (ref) => WatchCampaign(ref.watch(sectorDirectoryProvider)),
);
final followCampaignProvider = Provider(
  (ref) => FollowCampaign(ref.watch(mySectorsStoreProvider)),
);
final chooseStartPointProvider = Provider(
  (ref) => ChooseStartPoint(ref.watch(mySectorsStoreProvider)),
);
final listRescueCentresProvider = Provider(
  (ref) => ListRescueCentres(ref.watch(sectorDirectoryProvider)),
);
final readCentreYearProvider = Provider(
  (ref) => ReadCentreYear(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
  ),
);
final checkSectorTakenProvider = Provider(
  (ref) => CheckSectorTaken(ref.watch(sectorDirectoryProvider)),
);
final createSectorProvider = Provider(
  (ref) => CreateSector(
    ref.watch(sectorRepositoryProvider),
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
    ref.watch(adminStatusProvider),
    ref.watch(mySectorsStoreProvider),
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    ref.watch(randomProvider),
  ),
);
final previewJoinProvider = Provider(
  (ref) => PreviewJoin(ref.watch(sectorDirectoryProvider)),
);
final requestToJoinProvider = Provider(
  (ref) => RequestToJoin(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
    ref.watch(mySectorsStoreProvider),
    ref.watch(clockProvider),
  ),
);
final cancelJoinRequestProvider = Provider(
  (ref) => CancelJoinRequest(
    ref.watch(sectorDirectoryProvider),
    ref.watch(memberAccountProvider),
    ref.watch(mySectorsStoreProvider),
  ),
);

// Offline download (PLAN §7), run by the app unseen.

final downloadSectorProvider = Provider(
  (ref) => DownloadSector(
    ref.watch(streetsDownloadProvider),
    ref.watch(offlineMapStoreProvider),
    ref.watch(sectorDownloadsProvider),
    ref.watch(clockProvider),
  ),
);
final refreshOfflineMapsProvider = Provider(
  (ref) => RefreshOfflineMaps(
    ref.watch(offlineMapStoreProvider),
    ref.watch(sectorDownloadsProvider),
  ),
);
final readSectorDownloadsProvider = Provider(
  (ref) => ReadSectorDownloads(ref.watch(sectorDownloadsProvider)),
);
final observeSectorDownloadsProvider = Provider(
  (ref) => ObserveSectorDownloads(ref.watch(sectorDownloadsProvider)),
);
final deleteSectorDownloadProvider = Provider(
  (ref) => DeleteSectorDownload(
    ref.watch(offlineMapStoreProvider),
    ref.watch(sectorDownloadsProvider),
  ),
);
final pruneSectorDownloadsProvider = Provider(
  (ref) => PruneSectorDownloads(
    ref.watch(mySectorsStoreProvider),
    ref.watch(deleteSectorDownloadProvider),
    ref.watch(offlineMapStoreProvider),
    ref.watch(sectorDownloadsProvider),
  ),
);

// Tournées (PLAN §5.13): all on the phone, offline too, until « Valider la
// tournée » hands the summary to the ledger.

final startRoundProvider = Provider(
  (ref) => StartRound(
    ref.watch(openRoundStoreProvider),
    ref.watch(mySectorsStoreProvider),
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
  ),
);
final watchOpenRoundProvider = Provider(
  (ref) => WatchOpenRound(ref.watch(openRoundStoreProvider)),
);
final addDonationProvider = Provider(
  (ref) => AddDonation(
    ref.watch(openRoundStoreProvider),
    ref.watch(streetRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(identityProvider),
  ),
);

/// « − » of the calendars of a house or door done (#114).
final removeCalendarProvider = Provider(
  (ref) => RemoveCalendar(
    ref.watch(streetRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(identityProvider),
  ),
);
final changeDonationProvider = Provider(
  (ref) => ChangeDonation(ref.watch(openRoundStoreProvider)),
);
final removeDonationProvider = Provider(
  (ref) => RemoveDonation(ref.watch(openRoundStoreProvider)),
);

/// « Valider la tournée »: only the phone's store; the summary is sent by
/// [sendUnsentRoundsProvider] (#143).
final validateRoundProvider = Provider(
  (ref) => ValidateRound(
    ref.watch(openRoundStoreProvider),
    ref.watch(clockProvider),
  ),
);

/// Sends the validated tournées waiting on the phone (#143). One instance
/// for the app: it remembers which tournées are on their way.
final sendUnsentRoundsProvider = Provider(
  (ref) => SendUnsentRounds(
    ref.watch(openRoundStoreProvider),
    ref.watch(roundLedgerProvider),
  ),
);

/// « Réessayer » and « Effacer » of a tournée refused (PLAN §5.16).
final retryUnsentRoundProvider = Provider(
  (ref) => RetryUnsentRound(ref.watch(openRoundStoreProvider)),
);
final eraseUnsentRoundProvider = Provider(
  (ref) => EraseUnsentRound(ref.watch(openRoundStoreProvider)),
);

/// Whether the phone's tournées could not be read at start-up (#143).
final roundsUnreadableAtStartProvider = Provider(
  (ref) => RoundsUnreadableAtStart(ref.watch(openRoundStoreProvider)),
);

/// « Abandonner la tournée » (#136): only the phone's store, so nothing of
/// the tournée can reach the ledger.
final abandonRoundProvider = Provider(
  (ref) => AbandonRound(ref.watch(openRoundStoreProvider)),
);

/// « Collecte 2026 » (#111): the validated tournées from the ledger, and
/// those of the phone not yet sent (#143).
final watchCollecteProvider = Provider(
  (ref) => WatchCollecte(
    ref.watch(roundLedgerProvider),
    ref.watch(openRoundStoreProvider),
  ),
);

// Correcting a validated tournée and its forgotten houses (PLAN §5.20,
// #168): through the ledger, kept on the phone and sent later.

final correctRoundDonationsProvider = Provider(
  (ref) => CorrectRoundDonations(
    ref.watch(roundLedgerProvider),
    ref.watch(clockProvider),
  ),
);
final correctRoundTotalsProvider = Provider(
  (ref) => CorrectRoundTotals(
    ref.watch(roundLedgerProvider),
    ref.watch(clockProvider),
  ),
);
final ignoreForgottenHouseProvider = Provider(
  (ref) => IgnoreForgottenHouse(ref.watch(roundLedgerProvider)),
);
final markForgottenHouseProvider = Provider(
  (ref) => MarkForgottenHouse(
    ref.watch(roundLedgerProvider),
    ref.watch(streetRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(identityProvider),
  ),
);

// « À repasser » and the reminders (PLAN §5.17): on the phone, offline too.

final observeComeBacksProvider = Provider(
  (ref) => ObserveComeBacks(ref.watch(streetRepositoryProvider)),
);
final planRemindersProvider = Provider(
  (ref) => PlanReminders(
    ref.watch(reminderPreferencesProvider),
    ref.watch(identityProvider),
    ref.watch(clockProvider),
  ),
);
final scheduleRemindersProvider = Provider(
  (ref) => ScheduleReminders(
    ref.watch(planRemindersProvider),
    ref.watch(reminderSchedulerProvider),
  ),
);
final readRemindersOnProvider = Provider(
  (ref) => ReadRemindersOn(ref.watch(reminderPreferencesProvider)),
);
final readRemindersAllowedProvider = Provider(
  (ref) => ReadRemindersAllowed(ref.watch(reminderSchedulerProvider)),
);
final switchRemindersProvider = Provider(
  (ref) => SwitchReminders(
    ref.watch(reminderPreferencesProvider),
    ref.watch(reminderSchedulerProvider),
  ),
);
final askForRemindersOnceProvider = Provider(
  (ref) => AskForRemindersOnce(
    ref.watch(reminderPreferencesProvider),
    ref.watch(reminderSchedulerProvider),
  ),
);
final openReminderSettingsProvider = Provider(
  (ref) => OpenReminderSettings(ref.watch(reminderSchedulerProvider)),
);
final followReminderTapsProvider = Provider(
  (ref) => FollowReminderTaps(ref.watch(reminderSchedulerProvider)),
);
