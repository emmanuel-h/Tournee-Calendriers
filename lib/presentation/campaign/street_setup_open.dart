import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/domain/sector/campaign_state.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/presentation/admin/admin_notifier.dart';
import 'package:tournee_calendriers/presentation/campaign/open_campaign_ended.dart';

/// Whether the phone may change the setup of the open secteur's streets
/// now (`isStreetSetupOpen`, PLAN §5.22): yes while its year runs; once
/// the centre de secours ended it, only when the phone holds « Rues » in
/// the secteur's CS. Asked before the writes the app makes on its own (a
/// street's missing shape), which the rules would refuse otherwise. The
/// screens still show their setup entries: #40 hides them.
///
/// Open while the year's end is not known yet (the phone's copy not read):
/// as before #176, the rules having the last word.
///
/// `autoDispose`, as the end it follows: kept only while someone listens.
final streetSetupOpenProvider = Provider.autoDispose<bool>((ref) {
  final ended = ref.watch(openCampaignEndedProvider).value ?? false;
  return isStreetSetupOpen(
    campaignEnded: ended,
    // The grants are followed only once the year is ended, the one case
    // where they change the answer.
    holdsStreets:
        ended &&
        ref.watch(openSectorPermissionsProvider).contains(Permission.streets),
  );
});
