// A SectorDirectory in memory, for « Mes secteurs », « Nouveau secteur »
// and « Rejoindre ». A test plays the server: it adds to the stream of a
// request ([answer]), says which codes show a secteur ([previews]), which
// numbers are taken ([taken]) and which centres are known ([centres]), or
// cuts the network ([offline]). It records the requests sent and cancelled.
// It also plays the server telling a member they lost a secteur ([lose]),
// the name it holds for them in a secteur ([hearName]), the campaign a
// secteur works on ([hearCampaign]) and whether a campaign is ended
// ([hearCampaignEnded]), and lists every
// secteur of the app for an admin ([overviews]), or refuses it to a phone
// no longer an admin's ([notAdmin]).
import 'dart:async';

import 'package:tournee_calendriers/application/ports/sector_directory.dart';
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
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';

final class FakeSectorDirectory implements SectorDirectory {
  /// Every (secteur, member) whose request was watched, in order.
  final watched = <(SectorId, MemberId)>[];

  final _requests = <SectorId, StreamController<MemberStatus?>>{};

  /// The secteur each code shows; any other code is unknown.
  final previews = <JoinCode, JoinPreview>{};

  /// The numbers taken, by the key of their centre: the same station
  /// however written.
  final taken = <(RescueCentreKey, SectorNumber)>{};

  /// The centres de secours the app knows.
  List<RescueCentre> centres = const [];

  /// Plays a phone without network: every read fails with `noNetwork`.
  var offline = false;

  /// Every code [preview] was asked, in order.
  final previewed = <JoinCode>[];

  /// Every (centre, number) [isTaken] was asked, in order.
  final takenAsked = <(RescueCentre, SectorNumber)>[];

  /// How many times [rescueCentres] was asked.
  var centresAsked = 0;

  /// Every request sent, in order.
  final sent = <JoinRequest>[];

  /// Every (secteur, member) whose request was cancelled, in order.
  final cancelled = <(SectorId, MemberId)>[];

  /// Answers held back, one per call of [preview] / [isTaken] in order
  /// while any is left: the call waits for its gate, so a test makes a
  /// slow server answer after a later one.
  final previewGates = <Completer<void>>[];
  final takenGates = <Completer<void>>[];

  /// The stream of the request to join [sector]; one per secteur.
  StreamController<MemberStatus?> _request(SectorId sector) =>
      _requests.putIfAbsent(sector, StreamController.broadcast);

  /// The server tells where the request to join [sector] stands.
  void answer(SectorId sector, MemberStatus? status) =>
      _request(sector).add(status);

  /// The listener of the request to join [sector] fails (no right to
  /// read, server error).
  void fail(SectorId sector) =>
      _request(sector).addError(StateError('listener failed'));

  /// Whether someone still listens to the request to join [sector].
  bool isWatching(SectorId sector) => _request(sector).hasListener;

  /// Every (secteur, member) whose membership was watched, in order.
  final memberships = <(SectorSummary, MemberId)>[];

  final _losses = <SectorId, StreamController<SectorLoss>>{};

  StreamController<SectorLoss> _loss(SectorId sector) =>
      _losses.putIfAbsent(sector, StreamController.broadcast);

  /// The server tells the member they lost [sector], for [loss].
  void lose(SectorId sector, SectorLoss loss) => _loss(sector).add(loss);

  /// The listener of the membership of [sector] fails (a server error).
  void failMembership(SectorId sector) =>
      _loss(sector).addError(StateError('listener failed'));

  /// Whether someone still listens to the membership of [sector].
  bool isFollowing(SectorId sector) => _loss(sector).hasListener;

  @override
  Stream<SectorLoss> watchMembership(SectorSummary sector, MemberId member) {
    memberships.add((sector, member));
    return _loss(sector.id).stream;
  }

  final _campaigns = <SectorId, StreamController<CampaignYear>>{};

  StreamController<CampaignYear> _campaign(SectorId sector) =>
      _campaigns.putIfAbsent(sector, StreamController.broadcast);

  /// The server tells [sector] works on [year].
  void hearCampaign(SectorId sector, CampaignYear year) =>
      _campaign(sector).add(year);

  /// The listener of the campaign of [sector] fails (a server error).
  void failCampaign(SectorId sector) =>
      _campaign(sector).addError(StateError('listener failed'));

  /// Whether someone still listens to the campaign of [sector].
  bool isHearingCampaign(SectorId sector) => _campaign(sector).hasListener;

  @override
  Stream<CampaignYear> watchCurrentCampaign(SectorId sector) =>
      _campaign(sector).stream;

  /// Every (secteur, year) whose end was watched, in order.
  final endsWatched = <(SectorId, CampaignYear)>[];

  final _ends = <(SectorId, CampaignYear), StreamController<bool>>{};

  StreamController<bool> _end(SectorId sector, CampaignYear year) =>
      _ends.putIfAbsent((sector, year), StreamController.broadcast);

  /// The server tells whether the campaign [year] of [sector] is ended.
  void hearCampaignEnded(SectorId sector, CampaignYear year, bool ended) =>
      _end(sector, year).add(ended);

  /// Whether someone still listens to the end of the campaign [year] of
  /// [sector].
  bool isHearingEnd(SectorId sector, CampaignYear year) =>
      _end(sector, year).hasListener;

  @override
  Stream<bool> watchCampaignEnded(SectorId sector, CampaignYear year) {
    endsWatched.add((sector, year));
    return _end(sector, year).stream;
  }

  /// Every (secteur, member) whose own name was watched, in order.
  final ownNames = <(SectorId, MemberId)>[];

  final _names = <SectorId, StreamController<MemberName>>{};

  StreamController<MemberName> _name(SectorId sector) =>
      _names.putIfAbsent(sector, StreamController.broadcast);

  /// The server tells the member's name in [sector] is [name].
  void hearName(SectorId sector, MemberName name) => _name(sector).add(name);

  /// The listener of the member's name in [sector] fails (a server error).
  void failOwnName(SectorId sector) =>
      _name(sector).addError(StateError('listener failed'));

  /// Whether someone still listens to the member's name in [sector].
  bool isHearingName(SectorId sector) => _name(sector).hasListener;

  @override
  Stream<MemberName> watchOwnName(SectorId sector, MemberId member) {
    ownNames.add((sector, member));
    return _name(sector).stream;
  }

  @override
  Stream<MemberStatus?> watchRequest(SectorId sector, MemberId member) {
    watched.add((sector, member));
    return _request(sector).stream;
  }

  @override
  Future<Result<JoinPreview, JoinFailure>> preview(JoinCode code) async {
    previewed.add(code);
    if (previewGates.isNotEmpty) await previewGates.removeAt(0).future;
    if (offline) return const Err(JoinFailure.noNetwork);
    return switch (previews[code]) {
      final preview? => Ok(preview),
      null => const Err(JoinFailure.unknownCode),
    };
  }

  /// The names the members hold on the server, by secteur and
  /// `MemberName.key`: a request under one fails with `nameTaken`.
  final takenNames = <(SectorId, String)>{};

  /// Plays a code changed since it was shown: a request fails with
  /// `unknownCode`.
  var codeChanged = false;

  @override
  Future<Result<void, JoinRequestFailure>> requestToJoin(
    JoinRequest request,
  ) async {
    if (offline) return const Err(JoinRequestFailure.noNetwork);
    if (codeChanged) return const Err(JoinRequestFailure.unknownCode);
    if (takenNames.contains((request.sector, request.member.name.key))) {
      return const Err(JoinRequestFailure.nameTaken);
    }
    sent.add(request);
    return const Ok(null);
  }

  /// The name freed with each request cancelled, in the order of
  /// [cancelled].
  final cancelledNames = <MemberName?>[];

  @override
  Future<void> cancelRequest(
    SectorId sector,
    MemberId member,
    MemberName? name,
  ) async {
    cancelled.add((sector, member));
    cancelledNames.add(name);
  }

  @override
  Future<Result<bool, DirectoryFailure>> isTaken(
    RescueCentre centre,
    SectorNumber number,
  ) async {
    takenAsked.add((centre, number));
    if (takenGates.isNotEmpty) await takenGates.removeAt(0).future;
    if (offline) return const Err(DirectoryFailure.noNetwork);
    return Ok(taken.contains((centre.key, number)));
  }

  /// Every secteur of the app; [allSectors] gives those of the centres
  /// asked for, as the server's query does.
  List<SectorOverview> overviews = const [];

  /// Every admin [allSectors] was asked for, in order.
  final allAsked = <MemberId>[];

  /// The centres of each call to [allSectors], in order.
  final allCentresAsked = <Set<RescueCentreKey>>[];

  /// Plays a server that no longer takes the phone for an admin's:
  /// [allSectors] fails with `notAdmin`.
  var notAdmin = false;

  @override
  Future<Result<List<SectorOverview>, DirectoryFailure>> allSectors(
    MemberId caller, {
    required Set<RescueCentreKey> centres,
  }) async {
    allAsked.add(caller);
    allCentresAsked.add(centres);
    if (offline) return const Err(DirectoryFailure.noNetwork);
    if (notAdmin) return const Err(DirectoryFailure.notAdmin);
    return Ok([
      for (final sector in overviews)
        if (centres.contains(sector.centre.key)) sector,
    ]);
  }

  @override
  Future<Result<List<RescueCentre>, DirectoryFailure>> rescueCentres() async {
    centresAsked++;
    if (offline) return const Err(DirectoryFailure.noNetwork);
    return Ok(centres);
  }
}
