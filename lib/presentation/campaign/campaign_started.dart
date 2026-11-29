import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/presentation/my_sectors/my_sectors_notifier.dart';

/// What the app tells once the open secteur moved to a new year (PLAN
/// §5.10, RunNewYear mockup): « La campagne 2027 a commencé. ».
final class CampaignStartedNotice {
  const CampaignStartedNotice({required this.sector, required this.year});

  /// The secteur that moved: two secteurs moving to the same year are two
  /// notices.
  final SectorId sector;

  /// « 2027 ».
  final int year;

  @override
  bool operator ==(Object other) =>
      other is CampaignStartedNotice &&
      other.sector == sector &&
      other.year == year;

  @override
  int get hashCode => Object.hash(sector, year);

  @override
  String toString() => 'CampaignStartedNotice(${sector.value}, $year)';
}

/// The last new year the open secteur moved to, for the whole app. Not
/// `autoDispose`: the phone may follow the switch whatever screen is
/// shown, so the app listens to it from its root as long as it runs.
final campaignStartedProvider =
    NotifierProvider<CampaignStartedNotifier, CampaignStartedNotice?>(
      CampaignStartedNotifier.new,
    );

/// Tells, once, that the phone followed the open secteur to a later
/// campaign (`FollowCampaign`, an admin's « Démarrer 2027 »): the same
/// secteur still open, its year now later than the one shown. Opening
/// another secteur, or the same year again, tells nothing. Null until it
/// happens.
final class CampaignStartedNotifier extends Notifier<CampaignStartedNotice?> {
  @override
  CampaignStartedNotice? build() {
    // `ref.listen` gives the open secteur before and after each change.
    ref.listen(currentSectorProvider, (before, after) {
      if (before == null || after == null || before.id != after.id) return;
      if (after.campaign.value <= before.campaign.value) return;
      state = CampaignStartedNotice(
        sector: after.id,
        year: after.campaign.value,
      );
    });
    return null;
  }
}
