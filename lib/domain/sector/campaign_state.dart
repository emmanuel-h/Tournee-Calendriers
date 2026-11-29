import 'package:tournee_calendriers/domain/sector/campaign_year.dart';

/// Where the campaign a secteur works on stands (PLAN §5.22): its [year],
/// and whether its centre de secours ended it (« Terminer 2026 »).
///
/// A centre de secours runs one year for all its secteurs: « Terminer »
/// ends it for every one of them, and only then does « Démarrer 2027 »
/// copy their setup into the next year. Once ended, the marks, the
/// tournées and the dons of that year are frozen (the security rules
/// refuse them), while the setup (streets, numbers, parts, buildings)
/// stays editable for the season between. The super admin may reopen it
/// as long as the next year has not started.
///
/// An immutable value, equal to another with the same fields.
final class CampaignState {
  const CampaignState({required this.year, required this.isEnded});

  /// The year whose streets and statuses the team works on.
  final CampaignYear year;

  /// Whether the centre de secours ended [year]: no tournée, no mark, no
  /// don until the next year starts (or the super admin reopens it).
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
