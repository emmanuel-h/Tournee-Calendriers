import 'package:tournee_calendriers/application/ports/member_account.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';

/// The admin on the phone (signed in first when it has no account yet) and
/// every secteur of [centre], matched by station, read from the server.
/// Fails with [DirectoryFailure.noNetwork] when the phone cannot sign in or
/// reach the server, and with [DirectoryFailure.notAdmin] when the server
/// refuses it the CS's secteurs.
Future<Result<(MemberId, List<SectorOverview>), DirectoryFailure>>
centreSectorsOf(
  SectorDirectory directory,
  MemberAccount account,
  RescueCentre centre,
) async {
  final MemberId admin;
  switch (await account.signInIfNeeded()) {
    case Ok(:final value):
      admin = value;
    case Err():
      return const Err(DirectoryFailure.noNetwork);
  }
  switch (await directory.allSectors(admin, centres: {centre.key})) {
    case Err(:final failure):
      return Err(failure);
    case Ok(:final value):
      return Ok((
        admin,
        [
          for (final sector in value)
            if (sector.centre.isSameStationAs(centre)) sector,
        ],
      ));
  }
}
