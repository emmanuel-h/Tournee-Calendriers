import 'package:tournee_calendriers/application/use_cases/campaigns.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/campaign_roll_over.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/shared/same_items.dart';
import 'package:tournee_calendriers/domain/street/setup_tally.dart';

// The view state of the CS page (PLAN §5.22, mockups Centre, CentreEnd,
// CentreEnded, CentreStart): plain data, tested without widgets.

/// What the CS page shows. `sealed`: the screen's `switch` handles each
/// case.
sealed class CentreState {
  const CentreState();
}

/// The server is being asked.
final class CentreLoading extends CentreState {
  const CentreLoading();

  @override
  bool operator ==(Object other) => other is CentreLoading;

  @override
  int get hashCode => (CentreLoading).hashCode;
}

/// The server could not be reached (« Pas de réseau : le centre de
/// secours ne peut pas être affiché. » and « Réessayer »).
final class CentreOffline extends CentreState {
  const CentreOffline();

  @override
  bool operator ==(Object other) => other is CentreOffline;

  @override
  int get hashCode => (CentreOffline).hashCode;
}

/// The server refused: the phone holds no permission in the CS any more
/// (« Vous n'êtes plus administrateur. »).
final class CentreNotAdmin extends CentreState {
  const CentreNotAdmin();

  @override
  bool operator ==(Object other) => other is CentreNotAdmin;

  @override
  int get hashCode => (CentreNotAdmin).hashCode;
}

/// Which of the three actions on the year.
enum CentreAction {
  /// « Terminer 2026 ».
  end,

  /// « Démarrer 2027 ».
  start,

  /// « Rouvrir 2026 ».
  reopen,
}

/// Why an action on the year did not go through, as the page says it.
enum CentreActionFailure {
  /// « Pas de réseau. Réessayez une fois connecté. »: what was done
  /// stays done, the same action again finishes it.
  noNetwork,

  /// The server refused: the phone no longer holds « Campagne » in the
  /// CS.
  notAllowed,

  /// The year moved meanwhile (another admin ended, started or reopened
  /// it, a secteur was added): the page is shown again as it is now.
  changedMeanwhile,
}

/// Where an action on the year stands. `sealed`: the card handles each.
sealed class CentreRun {
  const CentreRun();
}

/// Nothing is under way: the card offers its actions.
final class CentreIdle extends CentreRun {
  const CentreIdle();

  @override
  bool operator ==(Object other) => other is CentreIdle;

  @override
  int get hashCode => (CentreIdle).hashCode;
}

/// [action] is under way: its button shows the progress, the others wait.
final class CentreRunning extends CentreRun {
  const CentreRunning(this.action);

  final CentreAction action;

  @override
  bool operator ==(Object other) =>
      other is CentreRunning && other.action == action;

  @override
  int get hashCode => Object.hash(CentreRunning, action);
}

/// [action] did not go through, for [failure]: said under the card.
final class CentreFailed extends CentreRun {
  const CentreFailed(this.action, this.failure);

  final CentreAction action;
  final CentreActionFailure failure;

  @override
  bool operator ==(Object other) =>
      other is CentreFailed &&
      other.action == action &&
      other.failure == failure;

  @override
  int get hashCode => Object.hash(CentreFailed, action, failure);
}

/// The CAMPAGNE card: the year, whether it is ended, and the actions the
/// admin may take on it.
final class CampaignCard {
  const CampaignCard({
    required this.year,
    required this.ended,
    required this.validatedRounds,
    required this.setup,
    this.endedBy,
    this.endedAt,
    this.nextYear,
    this.canEnd = false,
    this.canStart = false,
    this.canReopen = false,
  });

  /// The card of [report], whose season is [season], for an admin holding
  /// [grants]: the actions on the year need « Campagne » in the CS.
  factory CampaignCard.of(
    CentreReport report,
    CentreSeason season,
    AdminGrants grants,
  ) {
    final campaign = grants.may(Permission.campaign, report.centre.key);
    final end = report.end;
    return switch (season) {
      CentreYearRunning(:final year) => CampaignCard(
        year: year,
        ended: false,
        validatedRounds: report.validatedRounds,
        setup: report.setup,
        canEnd: campaign,
      ),
      CentreYearEnded(:final year, :final next, :final mayReopen) =>
        CampaignCard(
          year: year,
          ended: true,
          validatedRounds: report.validatedRounds,
          setup: report.setup,
          endedBy: end?.by?.text,
          // The phone's time zone: « le 15 janv. » as the admin lived it.
          endedAt: end?.at.toLocal(),
          nextYear: next,
          canStart: campaign && next != null,
          canReopen: campaign && mayReopen,
        ),
    };
  }

  /// « 2026 ».
  final CampaignYear year;

  /// « Terminée » rather than « En cours ».
  final bool ended;

  /// « 14 tournées validées dans les 3 secteurs. », while it runs.
  final int validatedRounds;

  /// What « Démarrer 2027 ? » says it carries over.
  final SetupTally setup;

  /// « Par Léa, le 15 janv. »: who ended it (null: « Le 15 janv. ») and
  /// when (null: not said), once ended.
  final String? endedBy;
  final DateTime? endedAt;

  /// The year « Démarrer » starts; null when there is none.
  final CampaignYear? nextYear;

  /// « Terminer 2026 » shows.
  final bool canEnd;

  /// « Démarrer 2027 » shows.
  final bool canStart;

  /// « Rouvrir 2026 » shows.
  final bool canReopen;

  @override
  bool operator ==(Object other) =>
      other is CampaignCard &&
      other.year == year &&
      other.ended == ended &&
      other.validatedRounds == validatedRounds &&
      other.setup == setup &&
      other.endedBy == endedBy &&
      other.endedAt == endedAt &&
      other.nextYear == nextYear &&
      other.canEnd == canEnd &&
      other.canStart == canStart &&
      other.canReopen == canReopen;

  @override
  int get hashCode => Object.hash(
    year,
    ended,
    validatedRounds,
    setup,
    endedBy,
    endedAt,
    nextYear,
    canEnd,
    canStart,
    canReopen,
  );

  @override
  String toString() =>
      'CampaignCard(${year.value}${ended ? ' ended' : ''}, $validatedRounds rounds, '
      '$setup, by $endedBy at $endedAt, next ${nextYear?.value}, '
      'end $canEnd, start $canStart, reopen $canReopen)';
}

/// One secteur of SECTEURS: « Secteur 49 » over « 5 membres · 38 rues ».
final class CentreSectorRow {
  const CentreSectorRow({
    required this.id,
    required this.number,
    required this.members,
    required this.streets,
  });

  /// Which secteur a tap opens.
  final SectorId id;
  final int number;

  /// Its active members; 0 reads « Aucun membre », in red.
  final int members;
  final int streets;

  @override
  bool operator ==(Object other) =>
      other is CentreSectorRow &&
      other.id == id &&
      other.number == number &&
      other.members == members &&
      other.streets == streets;

  @override
  int get hashCode => Object.hash(id, number, members, streets);

  @override
  String toString() =>
      'CentreSectorRow(${id.value}, $number, $members members, '
      '$streets streets)';
}

/// The CS page, read: « CS Villefranche » over « Centre de secours · 3
/// secteurs », the CAMPAGNE card, SECTEURS and « + Nouveau secteur ».
final class CentreShown extends CentreState {
  CentreShown({
    required this.name,
    required this.card,
    required List<CentreSectorRow> sectors,
    required this.canCreateSector,
    this.showsCoverage = false,
    this.run = const CentreIdle(),
  }) : sectors = List.unmodifiable(sectors);

  /// The page of [report] for an admin holding [grants].
  factory CentreShown.of(CentreReport report, AdminGrants grants) {
    final season = report.season;
    return CentreShown(
      name: report.centre.name,
      card: season == null ? null : CampaignCard.of(report, season, grants),
      sectors: [
        for (final sector in report.sectors)
          CentreSectorRow(
            id: sector.overview.id,
            number: sector.overview.number.value,
            members: sector.overview.activeMembers,
            streets: sector.streets,
          ),
      ],
      canCreateSector: grants.mayCreateSectorIn(
        report.centre.key,
        centreExists: true,
      ),
      // The Couverture reads the streets « Hors CS », which only « Rues »
      // may read (PLAN §5.22).
      showsCoverage:
          report.sectors.isNotEmpty &&
          grants.may(Permission.streets, report.centre.key),
    );
  }

  /// The centre's name, as it was written.
  final String name;

  /// Null when the centre has no secteur: no year to show.
  final CampaignCard? card;

  /// Its secteurs, by number.
  final List<CentreSectorRow> sectors;

  /// « + Nouveau secteur » shows: the admin holds « Secteurs » in the CS.
  final bool canCreateSector;

  /// COUVERTURE shows: the centre has a secteur and the admin holds
  /// « Rues » in it.
  final bool showsCoverage;

  final CentreRun run;

  /// The same page with [run].
  CentreShown withRun(CentreRun run) => CentreShown(
    name: name,
    card: card,
    sectors: sectors,
    canCreateSector: canCreateSector,
    showsCoverage: showsCoverage,
    run: run,
  );

  @override
  bool operator ==(Object other) =>
      other is CentreShown &&
      other.name == name &&
      other.card == card &&
      sameItems(other.sectors, sectors) &&
      other.canCreateSector == canCreateSector &&
      other.showsCoverage == showsCoverage &&
      other.run == run;

  @override
  int get hashCode => Object.hash(
    name,
    card,
    Object.hashAll(sectors),
    canCreateSector,
    showsCoverage,
    run,
  );

  @override
  String toString() =>
      'CentreShown($name, $card, $sectors, create $canCreateSector, '
      'coverage $showsCoverage, $run)';
}
