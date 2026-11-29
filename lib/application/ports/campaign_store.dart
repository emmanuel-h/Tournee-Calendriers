import 'package:tournee_calendriers/domain/sector/campaign_retention.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/domain/street/street.dart';

/// Why the server did not take a step of a new campaign.
enum CampaignFailure {
  /// The phone could not reach the server: a new campaign needs the
  /// network, every step of it (PLAN §5.10).
  noNetwork,

  /// The server refused: only an admin with « Campagne » in the CS ends,
  /// reopens or starts a campaign (PLAN §5.22, §5.23); the phone no longer
  /// holds that.
  notAdmin,
}

/// Who ended a campaign, and when (« Par Léa, le 15 janv. », PLAN
/// §5.22).
final class CampaignEnd {
  const CampaignEnd({required this.at, this.by});

  /// When it was ended, at the server's time.
  final DateTime at;

  /// The name of who ended it: their name as an administrator, or as a
  /// member of the secteur; null when the server knows none (« Le 15
  /// janv. »).
  final MemberName? by;

  @override
  bool operator ==(Object other) =>
      other is CampaignEnd && other.at == at && other.by == by;

  @override
  int get hashCode => Object.hash(at, by);

  @override
  String toString() => 'CampaignEnd($at, ${by?.text ?? '-'})';
}

/// What the CS page tells of the campaign of one secteur (PLAN §5.22):
/// its validated tournées (« 14 tournées validées dans les 3 secteurs »)
/// and, once ended, who ended it and when.
final class CampaignFacts {
  const CampaignFacts({required this.validatedRounds, this.end});

  final int validatedRounds;

  /// Null while the campaign is not ended.
  final CampaignEnd? end;

  @override
  bool operator ==(Object other) =>
      other is CampaignFacts &&
      other.validatedRounds == validatedRounds &&
      other.end == end;

  @override
  int get hashCode => Object.hash(validatedRounds, end);

  @override
  String toString() => 'CampaignFacts($validatedRounds rounds, $end)';
}

/// The campaigns of a secteur on the server, as an admin ending a year
/// and starting a new one handles them (« Terminer », « Démarrer », PLAN
/// §5.10, §5.22): the end of the current year (or its reopening), the
/// streets of the year left, their copies in the new year, the switch,
/// and the past years no longer kept.
///
/// An application port: the use case owns this interface, an adapter in
/// `infrastructure/` implements it with Firestore (`campaigns/{year}`,
/// PLAN §6.2), tests use a fake. Every step asks the server, never the
/// phone's copy, which may miss what a teammate wrote; each fails with
/// [CampaignFailure.noNetwork] offline and [CampaignFailure.notAdmin] when
/// the server refuses. Each step can be run again: the use case runs them
/// all again after a cut.
abstract interface class CampaignStore {
  /// Ends the campaign [year] of [sector] (« Terminer 2026 », PLAN §5.22),
  /// recording that [by] did it, and when (the server's time): its marks,
  /// tournées and dons are refused from then on, its setup stays editable
  /// by the admins with « Rues » alone.
  /// Nothing changes when the secteur works on another year (another admin
  /// moved it meanwhile), or when [year] is ended already.
  Future<Result<void, CampaignFailure>> end(
    SectorId sector,
    CampaignYear year, {
    required MemberId by,
  });

  /// Reopens the ended campaign [year] of [sector] (« Rouvrir 2026 », an
  /// admin with « Campagne », PLAN §5.22): marking, tournées and the
  /// members' setup are open again.
  /// Nothing changes when the secteur works on another year, or when
  /// [year] is not ended.
  Future<Result<void, CampaignFailure>> reopen(
    SectorId sector,
    CampaignYear year,
  );

  /// The validated tournées of the campaign [year] of [sector], and who
  /// ended it and when once it is ended: what the CS page shows of it
  /// (PLAN §5.22).
  Future<Result<CampaignFacts, CampaignFailure>> factsOf(
    SectorId sector,
    CampaignYear year,
  );

  /// The streets of [campaign] of [sector], those in the Corbeille
  /// included (they are not copied). A street the adapter cannot read is
  /// left out: it could not be copied either.
  Future<Result<List<Street>, CampaignFailure>> streetsOf(
    SectorId sector,
    CampaignYear campaign,
  );

  /// Writes the campaign [to] of [sector], copied from [from], holding
  /// exactly [streets] (`Street.forNextCampaign`): it is created if
  /// missing, each street written whole, and a street it held from an
  /// earlier try that is not among [streets] any more is deleted. Members
  /// still see [from] meanwhile: [switchTo] comes after.
  Future<Result<void, CampaignFailure>> writeCopies(
    SectorId sector, {
    required CampaignYear from,
    required CampaignYear to,
    required List<Street> streets,
  });

  /// Moves [sector] to the campaign [year], written before by
  /// [writeCopies]: every member's phone follows. Nothing changes when the
  /// secteur is on [year] or later already (another admin did it).
  Future<Result<void, CampaignFailure>> switchTo(
    SectorId sector,
    CampaignYear year,
  );

  /// Every campaign [sector] holds, the current one included, and whether
  /// each had a validated tournée: what `yearsToDeleteAtRollOver` decides
  /// on.
  Future<Result<List<CampaignRecord>, CampaignFailure>> campaignsOf(
    SectorId sector,
  );

  /// Deletes the campaigns [years] of [sector] for good: their streets,
  /// their validated tournées, then the campaign itself.
  Future<Result<void, CampaignFailure>> delete(
    SectorId sector,
    Set<CampaignYear> years,
  );
}
