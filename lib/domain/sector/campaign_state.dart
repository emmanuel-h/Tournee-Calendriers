import 'package:tournee_calendriers/domain/sector/campaign_year.dart';

/// Where the campaign a secteur works on stands (PLAN §5.22): its [year],
/// and whether its centre de secours ended it (« Terminer 2026 »).
///
/// A centre de secours runs one year for all its secteurs: « Terminer »
/// ends it for every one of them, and only then does « Démarrer 2027 »
/// copy their setup into the next year. Once ended, the marks, the
/// tournées and the dons of that year are frozen (the security rules
/// refuse them), while the setup (streets, numbers, parts, buildings)
/// stays editable for the season between, by the admins with « Rues »
/// alone ([isStreetSetupOpen]). An admin with « Campagne » may reopen it
/// as long as the next year has not started.
///
/// An immutable value, equal to another with the same fields.
final class CampaignState {
  const CampaignState({required this.year, required this.isEnded});

  /// The year whose streets and statuses the team works on.
  final CampaignYear year;

  /// Whether the centre de secours ended [year]: no tournée, no mark, no
  /// don, no member's setup until the next year starts (or an admin with
  /// « Campagne » reopens it).
  final bool isEnded;

  @override
  bool operator ==(Object other) =>
      other is CampaignState && other.year == year && other.isEnded == isEnded;

  @override
  int get hashCode => Object.hash(year, isEnded);

  @override
  String toString() =>
      'CampaignState(${year.value}${isEnded ? ', ended' : ''})';
}

/// Whether the phone may change the setup of a secteur's streets (a street
/// added, renamed or sent to the Corbeille, its numbers, its part, its
/// shape, a building laid out; PLAN §5.22): while the year runs, whoever
/// prepares them does (an active member, an admin with « Rues »); once
/// [campaignEnded], only an admin holding « Rues » in the secteur's CS
/// ([holdsStreets]), who prepares the next year. The security rules decide
/// the same (`mayWriteStreets`); the app asks it before the writes it makes
/// on its own, so that none is sent only to be refused.
bool isStreetSetupOpen({
  required bool campaignEnded,
  required bool holdsStreets,
}) => !campaignEnded || holdsStreets;
