import 'dart:async';

import 'package:flutter/material.dart';
// `appBuildName`: the app's version from `pubspec.yaml`, put into the app
// by the Flutter build itself, so no package is needed to read it.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/presentation/account/device_id_state.dart';
import 'package:tournee_calendriers/presentation/admin/admin_notifier.dart';
import 'package:tournee_calendriers/presentation/admins/admins_notifier.dart';
import 'package:tournee_calendriers/presentation/admins/admins_state.dart';
import 'package:tournee_calendriers/presentation/my_sectors/my_sectors_notifier.dart';
import 'package:tournee_calendriers/presentation/reminders/reminders_notifier.dart';
import 'package:tournee_calendriers/presentation/settings/settings_notifier.dart';
import 'package:tournee_calendriers/presentation/settings/settings_state.dart';
import 'package:tournee_calendriers/ui/components/app_buttons.dart';
import 'package:tournee_calendriers/ui/components/copy_button.dart';
import 'package:tournee_calendriers/ui/components/section_header.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';
import 'package:tournee_calendriers/ui/screens/my_sectors/my_sectors_sheet.dart';
import 'package:tournee_calendriers/ui/screens/settings/developer_contact.dart';
import 'package:tournee_calendriers/ui/screens/settings/name_sheet.dart';
import 'package:tournee_calendriers/ui/screens/settings/theme_sheet.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// Paramètres (⚙, PLAN §5.9, Settings mockup): the member's first name and
/// « Mes secteurs », « VOS NOMS PAR SECTEUR » when a secteur knows the
/// member under another name (#148, SettingsNameTaken mockup),
/// « RAPPELS » (#82, SettingsReminders mockup), « ADMINISTRATION » →
/// « Administrateurs » for the super admin only (PLAN §5.23, SettingsSuper
/// mockup), then the theme, the privacy page, the version (a tap
/// opens « Nouveautés »), the licences, the phone's uid (« Identifiant de
/// l'appareil », PLAN §5.12) and the data credits. « Écrire au développeur »
/// opens the phone's mail app (#118). Works offline; the
/// screen signs the phone in when it opens, so the uid shows once online.
///
/// No « Hors-ligne » section: the secteur downloads itself for offline use,
/// unseen (PLAN §7), so one line under « Mes secteurs » says only that the
/// app works without network.
final class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final settings = ref.watch(settingsProvider);
    final sector = ref.watch(currentSectorProvider);
    // Watching it signs the phone in (`accountProvider`).
    final deviceId = ref.watch(deviceIdProvider);
    final superAdmin = ref.watch(
      adminProvider.select((grants) => grants.role == AdminRole.superAdmin),
    );
    // Null only for a build without a version in `pubspec.yaml`.
    const version = appBuildName ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(l10n.screenSettings)),
      body: SafeArea(
        child: ListView(
          children: [
            SectionHeader(
              l10n.settingsYou,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            ),
            _RowGroup(
              children: [
                _SettingRow(
                  key: const Key('settings.name'),
                  label: l10n.settingsName,
                  value: settings.name,
                  onTap: () => showNameSheet(context),
                ),
                _SettingRow(
                  key: const Key('settings.mySectors'),
                  label: l10n.mySectorsTitle,
                  value: sector == null
                      ? null
                      : l10n.settingsMySectorsValue(
                          '${sector.number.value}',
                          '${sector.campaign.value}',
                        ),
                  onTap: () => showMySectorsSheet(context),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Text(
                l10n.settingsOfflineLine,
                key: const Key('settings.offlineLine'),
                style: AppTextStyles.small.copyWith(
                  color: colors.muted,
                  height: 1.4,
                ),
              ),
            ),
            if (settings.showsSectorNames) ...[
              SectionHeader(l10n.settingsSectorNames),
              _RowGroup(
                children: [
                  for (final line in settings.sectorNames)
                    _SectorNameRow(
                      key: ValueKey('settings.sectorName.${line.id.value}'),
                      line: line,
                    ),
                ],
              ),
            ],
            // « Rappels pour repasser » (#82, PLAN §5.17).
            SectionHeader(l10n.settingsReminders),
            const _RowGroup(children: [_RemindersRow()]),
            // Only the holder of the global `admins` sees it: nothing else
            // in the app reveals the role (PLAN §5.23).
            if (superAdmin) ...[
              SectionHeader(l10n.settingsAdministration),
              const _RowGroup(children: [_AdminsRow()]),
            ],
            SectionHeader(l10n.settingsApplication),
            _RowGroup(
              children: [
                _SettingRow(
                  key: const Key('settings.theme'),
                  label: l10n.settingsTheme,
                  value: themeName(l10n, settings.theme),
                  onTap: () => showThemeSheet(context),
                ),
                _SettingRow(
                  key: const Key('settings.privacy'),
                  label: l10n.settingsPrivacy,
                  onTap: () => context.push(AppRoutes.privacy),
                ),
                _SettingRow(
                  key: const Key('settings.contact'),
                  label: l10n.settingsContact,
                  semanticsLabel: l10n.settingsContactSemantics,
                  // The ↗ of the mockup: the mail app opens outside the app.
                  icon: Icons.open_in_new,
                  onTap: () => writeToDeveloper(context, version: version),
                ),
                _SettingRow(
                  key: const Key('settings.version'),
                  label: l10n.settingsVersion,
                  value: version,
                  semanticsLabel: l10n.settingsVersionSemantics(version),
                  onTap: () => context.push(AppRoutes.changelog),
                ),
                _SettingRow(
                  key: const Key('settings.licences'),
                  label: l10n.settingsLicences,
                  // Flutter's own page lists every licence registered: the
                  // packages' and the bundled fonts' (`font_licenses.dart`).
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: l10n.appTitle,
                    applicationVersion: version,
                  ),
                ),
                _DeviceIdRow(deviceId: deviceId),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Text(
                l10n.settingsCredits,
                key: const Key('settings.credits'),
                style: AppTextStyles.helper.copyWith(
                  color: colors.muted,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// « Administrateurs   3 › » (SettingsSuper mockup): opens the list. The
/// count of the other administrators shows once the server has listed
/// them; none offline, where the list says why it cannot show.
final class _AdminsRow extends ConsumerWidget {
  const _AdminsRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Watching it asks the server while Paramètres shows; the list opened
    // from here shares the answer, and asks again after each change.
    final admins = ref.watch(adminsProvider);
    return _SettingRow(
      key: const Key('settings.admins'),
      label: l10n.settingsAdmins,
      value: switch (admins) {
        AdminsShown(:final others) => '$others',
        AdminsLoading() || AdminsOffline() || AdminsRefused() => null,
      },
      onTap: () => context.push(AppRoutes.admins),
    );
  }
}

/// « Identifiant de l'appareil » over the whole uid (selectable, in
/// monospace so `l` and `1` differ), « Administrateur » under it on an
/// admin's phone, and its copy button; « Pas encore de compte… » offline
/// before any account. Not a button itself: the copy button is.
final class _DeviceIdRow extends StatelessWidget {
  const _DeviceIdRow({required this.deviceId});

  final DeviceIdState deviceId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final muted = AppTextStyles.small.copyWith(color: colors.muted);
    return Container(
      key: const Key('settings.deviceId'),
      constraints: const BoxConstraints(minHeight: AppSizes.settingRowHeight),
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.divider)),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            // One node for screen readers: the label and its value.
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    l10n.deviceIdLabel,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: colors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  ...switch (deviceId) {
                    DeviceIdShown(:final id, :final role) => [
                      // A long press selects it, for whoever prefers that
                      // to the copy button.
                      SelectableText(
                        id,
                        key: const Key('settings.deviceIdValue'),
                        style: AppTextStyles.identifier.copyWith(
                          color: colors.ink,
                        ),
                      ),
                      // Only this phone ever names its role (PLAN §5.23).
                      ?switch (role) {
                        AdminRole.none => null,
                        AdminRole.admin => Text(
                          l10n.deviceIdIsAdmin,
                          key: const Key('settings.role'),
                          style: muted,
                        ),
                        AdminRole.superAdmin => Text(
                          l10n.deviceIdIsSuperAdmin,
                          key: const Key('settings.role'),
                          style: muted,
                        ),
                      },
                    ],
                    DeviceIdSigningIn() => [
                      Text(l10n.accountSigningIn, style: muted),
                    ],
                    DeviceIdOffline() => [
                      Text(l10n.deviceIdNoAccount, style: muted),
                    ],
                  },
                ],
              ),
            ),
          ),
          if (deviceId case DeviceIdShown(:final id))
            DeviceIdCopyButton(key: const Key('settings.copyDeviceId'), id: id),
        ],
      ),
    );
  }
}

/// « Secteur 49 · CS Villefranche    Paul D. » (SettingsNameTaken mockup):
/// the name the member goes by in one secteur. Not a button: a name changes
/// through « Prénom ».
final class _SectorNameRow extends StatelessWidget {
  const _SectorNameRow({super.key, required this.line});

  final SectorNameLine line;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final label = l10n.joinPreviewTitle('${line.number}', line.centre);
    final name = line.name ?? '';
    return Semantics(
      container: true,
      label: l10n.settingsRowSemantics(label, name),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.settingRowHeight),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(bottom: BorderSide(color: colors.divider)),
        ),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyLarge.copyWith(color: colors.ink),
              ),
            ),
            Text(
              name,
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// « Rappels pour repasser » and its switch, with when they ring under it
/// (SettingsReminders mockup); « Bloqués par Android » in red and
/// « Réglages » in place of the switch while Android refuses the
/// notifications. Asks Android again each time the app comes back to the
/// foreground: the member may have changed its settings meanwhile.
final class _RemindersRow extends ConsumerStatefulWidget {
  const _RemindersRow();

  @override
  ConsumerState<_RemindersRow> createState() => _RemindersRowState();
}

final class _RemindersRowState extends ConsumerState<_RemindersRow> {
  /// Tells when the app comes back from Android's settings.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          unawaited(ref.read(remindersProvider.notifier).checkAllowed()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final reminders = ref.watch(remindersProvider);
    final notifier = ref.read(remindersProvider.notifier);
    final title = Text(
      l10n.settingsRemindersSwitch,
      style: AppTextStyles.bodyLarge.copyWith(
        color: colors.ink,
        fontWeight: FontWeight.w700,
      ),
    );
    return Material(
      color: colors.surface,
      child: Container(
        key: const Key('settings.reminders'),
        constraints: const BoxConstraints(
          minHeight: AppSizes.settingRowWithHelpHeight,
        ),
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.divider)),
        ),
        child: reminders.blocked
            ? Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          title,
                          Text(
                            l10n.settingsRemindersBlocked,
                            key: const Key('settings.reminders.blocked'),
                            style: AppTextStyles.small.copyWith(
                              color: colors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  PillButton(
                    key: const Key('settings.reminders.openSettings'),
                    label: l10n.settingsRemindersOpenSettings,
                    strong: true,
                    onPressed: () => unawaited(notifier.openSettings()),
                  ),
                ],
              )
            // One node for screen readers: the label, its help and the
            // switch's state, toggled by a double tap.
            : MergeSemantics(
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          title,
                          Text(
                            l10n.settingsRemindersHelp,
                            style: AppTextStyles.small.copyWith(
                              color: colors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      key: const Key('settings.reminders.switch'),
                      value: reminders.on,
                      onChanged: (on) => unawaited(notifier.turn(on: on)),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Rows on white with a line above the first and under each one.
final class _RowGroup extends StatelessWidget {
  const _RowGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.of(context).divider)),
    ),
    child: Column(children: children),
  );
}

/// « Prénom    Manu › »: what the row sets, its value, and a chevron.
final class _SettingRow extends StatelessWidget {
  const _SettingRow({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
    this.semanticsLabel,
    this.icon = Icons.chevron_right,
  });

  final String label;

  /// Shown at the right, before the chevron; none when null.
  final String? value;

  /// What screen readers hear instead of « label, value ».
  final String? semanticsLabel;

  /// At the right edge: › for a page or a sheet of the app, ↗ for another
  /// app.
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final value = this.value ?? '';
    final labelText = Text(
      label,
      style: AppTextStyles.bodyLarge.copyWith(
        color: colors.ink,
        fontWeight: FontWeight.w700,
      ),
    );
    return Semantics(
      button: true,
      label:
          semanticsLabel ??
          (value.isEmpty ? label : l10n.settingsRowSemantics(label, value)),
      excludeSemantics: true,
      child: Material(
        color: colors.surface,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSizes.settingRowHeight,
            ),
            padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.divider)),
            ),
            child: Row(
              spacing: 12,
              children: [
                if (value.isEmpty)
                  // Without a value, a long label (« Écrire au
                  // développeur » in large text) wraps instead of pushing
                  // the icon off the edge.
                  Expanded(child: labelText)
                else ...[
                  labelText,
                  // Takes the room left, so the value and the chevron sit
                  // at the right edge.
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ),
                ],
                Icon(icon, size: AppSizes.smallIcon, color: colors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
