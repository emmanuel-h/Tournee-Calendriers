import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';
import 'package:tournee_calendriers/presentation/my_sectors/my_sectors_notifier.dart';

/// Whether the centre de secours ended the year the open secteur works on
/// (« Terminer 2026 », PLAN §5.22): Accueil then says « Campagne 2026
/// terminée » and offers no « Commencer une tournée » (#40). Read from
/// the phone's copy first, so an offline start knows it too; false when no
/// secteur is open.
///
/// A `StreamProvider` holds the latest value of a stream as an
/// `AsyncValue`: `.value` is null until the first answer. `select` with a
/// record (compared field by field): the campaign is followed again only
/// when the open secteur or its year changes, so a new year started
/// (`FollowCampaign`) follows the new year's campaign. `autoDispose`: it
/// is followed only while a screen shows it.
final openCampaignEndedProvider = StreamProvider.autoDispose<bool>((ref) {
  final open = ref.watch(
    currentSectorProvider.select(
      (sector) => sector == null ? null : (sector.id, sector.campaign),
    ),
  );
  if (open == null) return Stream.value(false);
  final (id, year) = open;
  return ref.watch(watchCampaignEndedProvider)(id, year);
});
