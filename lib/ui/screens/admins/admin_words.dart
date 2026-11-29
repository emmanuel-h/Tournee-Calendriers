import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/presentation/admins/admins_state.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';

// How the Administrateurs screens word an administrator (PLAN §5.23,
// Admins and AdminRemove mockups).

/// The French name of [permission] (« Équipes »).
String permissionName(AppLocalizations l10n, Permission permission) =>
    switch (permission) {
      Permission.campaign => l10n.permissionCampaign,
      Permission.sectors => l10n.permissionSectors,
      Permission.teams => l10n.permissionTeams,
      Permission.streets => l10n.permissionStreets,
    };

/// What [permission] lets do, under its name in the form (« demandes,
/// retirer, rejoindre sans code »).
String permissionHint(AppLocalizations l10n, Permission permission) =>
    switch (permission) {
      Permission.campaign => l10n.permissionCampaignHint,
      Permission.sectors => l10n.permissionSectorsHint,
      Permission.teams => l10n.permissionTeamsHint,
      Permission.streets => l10n.permissionStreetsHint,
    };

/// « Léa », « Manu (vous) », « Sans nom ».
String adminTitle(AppLocalizations l10n, AdminRow row) {
  final name = row.name ?? l10n.adminsNoName;
  return row.isMe ? l10n.adminsYou(name) : name;
}

/// The name in « Retirer Léa ? »: the start and end of the identifier for
/// one without a name.
String adminShortName(AdminRow row) => row.name ?? row.shortId;

/// The line under the name: « Super administrateur · CS Villefranche :
/// tout · CS Gleizé : Équipes », « 7Hq2…Lc1 · aucune permission ».
String adminDetails(AppLocalizations l10n, AdminRow row) {
  final parts = [
    if (row.name == null) row.shortId,
    if (row.isSuperAdmin) l10n.deviceIdIsSuperAdmin,
    if (row.centres.isEmpty) l10n.adminsNoPermission,
    for (final line in row.centres)
      line.all
          ? l10n.adminsCentreAll(line.centre)
          : l10n.adminsCentrePermissions(
              line.centre,
              line.permissions
                  .map((permission) => permissionName(l10n, permission))
                  .reduce(l10n.adminsComma),
            ),
  ];
  return parts.reduce(l10n.adminsJoin);
}

/// The body of « Retirer Léa ? »: the CS they will no longer manage,
/// « CS Villefranche ni CS Gleizé ».
String removeBody(AppLocalizations l10n, AdminRow row) {
  final name = adminShortName(row);
  final centres = [for (final line in row.centres) line.centre];
  if (centres.isEmpty) return l10n.adminsRemoveBodyNoCentre(name);
  final listed = centres.length == 1
      ? centres.single
      : l10n.adminsNi(
          centres.sublist(0, centres.length - 1).reduce(l10n.adminsComma),
          centres.last,
        );
  return l10n.adminsRemoveBody(name, listed);
}

/// Why adding, changing or removing an administrator did nothing.
String adminsProblemText(AppLocalizations l10n, AdminsProblem problem) =>
    switch (problem) {
      AdminsProblem.noNetwork => l10n.adminsNoNetwork,
      AdminsProblem.refused => l10n.adminsRefused,
      AdminsProblem.alreadyAdmin => l10n.adminsAlreadyAdmin,
      AdminsProblem.gone => l10n.adminsGone,
      AdminsProblem.consoleOnly => l10n.adminsConsoleOnly,
    };
