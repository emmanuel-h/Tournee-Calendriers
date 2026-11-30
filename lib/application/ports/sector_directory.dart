import 'package:tournee_calendriers/domain/sector/campaign_state.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/join_code.dart';
import 'package:tournee_calendriers/domain/sector/join_request.dart';
import 'package:tournee_calendriers/domain/sector/member.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_loss.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/sector/sector_summary.dart';
import 'package:tournee_calendriers/domain/shared/commune.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/shared/same_items.dart';

/// What the join screen shows before the newcomer asks to join (« Secteur
/// 49 · CS Villefranche · Campagne 2026 », PLAN §5.2), read with the exact
/// [code] typed or scanned. Nothing else about the secteur is readable
/// before an active member accepts the request (PLAN §8.1).
final class JoinPreview {
  const JoinPreview({
    required this.code,
    required this.sectorId,
    required this.number,
    required this.centre,
    required this.campaign,
  });

  /// The code that found the secteur; the request carries it, so the
  /// server can check it is still the secteur's code.
  final JoinCode code;

  final SectorId sectorId;
  final SectorNumber number;
  final RescueCentre centre;

  /// The year being worked on.
  final CampaignYear campaign;

  @override
  bool operator ==(Object other) =>
      other is JoinPreview &&
      other.code == code &&
      other.sectorId == sectorId &&
      other.number == number &&
      other.centre == centre &&
      other.campaign == campaign;

  @override
  int get hashCode => Object.hash(code, sectorId, number, centre, campaign);

  @override
  String toString() =>
      'JoinPreview(${code.display}, ${sectorId.value}, ${number.value}, '
      '${centre.name}, ${campaign.value})';
}

/// One secteur of the app as « Tous les secteurs » lists it for an admin
/// (PLAN §5.12): « Secteur 12 · 2026 » under its centre, « 3 membres · 1
/// demande en attente », « · vous en êtes membre »; and whether its CS
/// ended that year (PLAN §5.22), which the CS page shows.
final class SectorOverview {
  const SectorOverview({
    required this.id,
    required this.number,
    required this.centre,
    required this.campaign,
    required this.activeMembers,
    required this.pendingRequests,
    required this.callerIsActive,
    this.campaignEnded = false,
    this.communes = const [],
  });

  final SectorId id;
  final SectorNumber number;
  final RescueCentre centre;

  /// The year being worked on.
  final CampaignYear campaign;

  /// Whether [campaign] was ended (« Terminer 2026 », PLAN §5.22).
  final bool campaignEnded;

  /// [campaign] and whether it is ended, as one value.
  CampaignState get campaignState =>
      CampaignState(year: campaign, isEnded: campaignEnded);

  /// How many members are in the team (accepted); 0 once all left.
  final int activeMembers;

  /// How many requests to join wait for an answer.
  final int pendingRequests;

  /// Whether the admin asking is an active member of it.
  final bool callerIsActive;

  /// The communes it covers, in the order picked: with those of its
  /// streets, what the CS's Couverture compares (PLAN §5.22).
  final List<Commune> communes;

  @override
  bool operator ==(Object other) =>
      other is SectorOverview &&
      other.id == id &&
      other.number == number &&
      other.centre == centre &&
      other.campaign == campaign &&
      other.campaignEnded == campaignEnded &&
      other.activeMembers == activeMembers &&
      other.pendingRequests == pendingRequests &&
      other.callerIsActive == callerIsActive &&
      sameItems(other.communes, communes);

  @override
  int get hashCode => Object.hash(
    id,
    number,
    centre,
    campaign,
    campaignEnded,
    activeMembers,
    pendingRequests,
    callerIsActive,
    Object.hashAll(communes),
  );

  @override
  String toString() =>
      'SectorOverview(${id.value}, ${number.value}, ${centre.name}, '
      '${campaign.value}${campaignEnded ? ' ended' : ''}, '
      '$activeMembers active, $pendingRequests pending, '
      'caller ${callerIsActive ? 'in' : 'out'}'
      '${communes.isEmpty ? '' : ', ${communes.map((c) => c.inseeCode.value).join(' ')}'})';
}

/// Why a join code shows no secteur (« Rejoindre », PLAN §5.2).
enum JoinFailure {
  /// No secteur has this code: mistyped, or replaced by a new one (« Nouveau
  /// code »).
  unknownCode,

  /// The phone could not reach the server: joining needs the network
  /// (PLAN §7).
  noNetwork,
}

/// Why a request to join was not sent (« Demander à rejoindre », PLAN
/// §5.2, §5.16).
enum JoinRequestFailure {
  /// A member of the secteur, pending or active, holds the name the
  /// request carries, case and accents ignored (`MemberName.key`): names
  /// are unique within a secteur (#148). Ask again under another name.
  nameTaken,

  /// The secteur's code changed since it was shown (« Nouveau code »), or
  /// the secteur was deleted: the server refused the request.
  unknownCode,

  /// The phone could not reach the server, which alone tells whether the
  /// name is free in the secteur.
  noNetwork,
}

/// Why the directory could not answer.
enum DirectoryFailure {
  /// The phone could not reach the server: creating a secteur needs the
  /// network (PLAN §7).
  noNetwork,

  /// The server refused: only an admin with a permission in a centre de
  /// secours lists its secteurs ([SectorDirectory.allSectors]), and the
  /// member on the phone no longer holds one (PLAN §5.23).
  notAdmin,
}

/// What someone outside a secteur needs from the server: the newcomer who
/// joins with a code, the admin who creates a secteur or looks at all of
/// them (PLAN Q20, §8.1, §5.12).
///
/// An application port: the use cases own this interface, an adapter in
/// `infrastructure/` implements it with Firestore (a `joinCodes/{code}` get
/// and a pending member document, on the phone, PLAN §6.2). A server-side
/// join with rate limiting (a Cloud Function, PLAN Q20) would be another
/// adapter of this same port, with no change to the use cases.
///
/// `SectorRepository` is for the members of a secteur; a pending newcomer
/// cannot read it (PLAN §8.2), hence this separate port.
///
/// Failures the user can act on are returned; a storage failure they
/// cannot act on is thrown.
abstract interface class SectorDirectory {
  /// The secteur whose join code is [code], from the server.
  ///
  /// Fails with [JoinFailure.unknownCode] when no secteur has it and with
  /// [JoinFailure.noNetwork] offline.
  Future<Result<JoinPreview, JoinFailure>> preview(JoinCode code);

  /// Asks to join a secteur (« Rejoindre »): stores [request], whose
  /// pending member any active member then accepts or refuses (PLAN §5.8),
  /// with its name held in the secteur (#148). [watchRequest] tells what
  /// became of it.
  ///
  /// Needs the server, which alone tells whether the name is free there:
  /// fails with [JoinRequestFailure.nameTaken] when a member holds it,
  /// [JoinRequestFailure.unknownCode] when the code no longer opens the
  /// secteur, [JoinRequestFailure.noNetwork] offline. Nothing is stored
  /// then.
  Future<Result<void, JoinRequestFailure>> requestToJoin(JoinRequest request);

  /// Where the request of [member] to join [sector] stands, now and after
  /// each change: pending, then active once accepted (« Demande envoyée »
  /// then Accueil, PLAN §5.2). Null when there is no request any more:
  /// refused, cancelled, or refused by the server because the code changed
  /// in the meantime.
  Stream<MemberStatus?> watchRequest(SectorId sector, MemberId member);

  /// Cancels the pending request of [member] to join [sector] (« Annuler
  /// la demande »), freeing the [name] it held there (#148; null when the
  /// phone does not know it: a request sent before #148, which held none).
  /// Applied on the phone at once, sent with the network.
  Future<void> cancelRequest(
    SectorId sector,
    MemberId member,
    MemberName? name,
  );

  /// Tells once the server says [member] is no longer in [sector], one of
  /// their secteurs (PLAN §5.3): [SectorLoss.removed] while the secteur
  /// goes on without them, [SectorLoss.deleted] once it is gone.
  ///
  /// For a secteur the member only visits as an admin (PLAN §5.12, its
  /// status `visiting`), whether they may still see it:
  /// [SectorLoss.deleted] once it is gone, [SectorLoss.adminRevoked]
  /// once they are no longer an admin.
  ///
  /// Only the server's answer counts: the phone's copy alone (offline, or
  /// a secteur never read on this phone) never says a secteur is lost, so
  /// an offline phone keeps all its secteurs (PLAN §7). Neither does a
  /// change made on this phone (leaving, deleting), which the use cases
  /// settle themselves. Emits nothing while the member is in.
  Stream<SectorLoss> watchMembership(SectorSummary sector, MemberId member);

  /// The first name the server holds for [member] in [sector], now and
  /// after each change, while they are active in it (PLAN §5.9): what
  /// Équipe shows the team. Cleaned as `MemberName` cleans it.
  ///
  /// Only the server's answer counts: nothing is told offline, while the
  /// request still waits, or while a rename made on this phone is not yet
  /// sent. Lets the phone send its current name where the team still
  /// sees another one.
  Stream<MemberName> watchOwnName(SectorId sector, MemberId member);

  /// The campaign [sector] works on, now and after each change: a new
  /// campaign started by an admin (PLAN §5.10) moves every phone of the
  /// team to it. Read from the phone's copy first; a secteur the member
  /// may no longer read, or one without a readable year, tells nothing.
  Stream<CampaignYear> watchCurrentCampaign(SectorId sector);

  /// Whether the campaign [year] of [sector] is ended (« Terminer 2026 »,
  /// PLAN §5.22), now and after each change: ended, then open again when
  /// an admin with « Campagne » reopens it. Read from the phone's copy first, so an
  /// offline start knows it; a campaign the member may not read, or that
  /// the phone never read, tells nothing.
  Stream<bool> watchCampaignEnded(SectorId sector, CampaignYear year);

  /// Whether a secteur [number] already exists in [centre] (the same
  /// station, however written: `RescueCentre.isSameStationAs`), asked
  /// while the creator types (« Le secteur 49 du CS Villefranche existe
  /// déjà », PLAN §5.2). Fails with [DirectoryFailure.noNetwork] offline.
  Future<Result<bool, DirectoryFailure>> isTaken(
    RescueCentre centre,
    SectorNumber number,
  );

  /// The centres de secours already known to the app, for the admin to
  /// pick from (PLAN §5.2), one per station, by name. Fails with
  /// [DirectoryFailure.noNetwork] offline.
  Future<Result<List<RescueCentre>, DirectoryFailure>> rescueCentres();

  /// Every secteur of the centres de secours [centres], for an admin
  /// holding a permission in each (« Tous les secteurs », PLAN §5.12,
  /// §5.23), each with whether its year is ended (PLAN §5.22), in no
  /// particular order; [caller] is the admin asking, to tell
  /// the secteurs they are an active member of. Asked of the server, never
  /// answered from the phone's copy, which may miss secteurs: fails with
  /// [DirectoryFailure.noNetwork] offline, and with
  /// [DirectoryFailure.notAdmin] when the server says [caller] holds no
  /// permission in one of [centres].
  Future<Result<List<SectorOverview>, DirectoryFailure>> allSectors(
    MemberId caller, {
    required Set<RescueCentreKey> centres,
  });
}
