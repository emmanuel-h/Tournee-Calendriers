import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/presentation/admins/admins_notifier.dart';
import 'package:tournee_calendriers/presentation/admins/admins_state.dart';
import 'package:tournee_calendriers/ui/components/action_snack_bar.dart';
import 'package:tournee_calendriers/ui/components/app_buttons.dart';
import 'package:tournee_calendriers/ui/components/confirm_dialog.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';
import 'package:tournee_calendriers/ui/screens/admins/admin_words.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// « Administrateurs » (PLAN §5.23, Admins, AdminsMenu and AdminRemove
/// mockups), for the super admin only: every administrator, the super
/// admin first « (vous) », each with their CS and permissions; ⋮ →
/// « Modifier » (their own row too) and « Retirer » (never their own, never
/// a document holding a global permission, which has no ⋮); « + Ajouter un
/// administrateur ». Needs the network: offline it says so and offers
/// « Réessayer ».
final class AdminsScreen extends ConsumerWidget {
  const AdminsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final state = ref.watch(adminsProvider);
    final notifier = ref.read(adminsProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: AppSizes.titleBarWithSubtitleHeight,
        titleSpacing: 4,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            Text(l10n.settingsAdmins),
            Text(
              l10n.adminsSubtitle,
              style: AppTextStyles.small.copyWith(color: colors.muted),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: switch (state) {
          AdminsLoading() => const Center(child: CircularProgressIndicator()),
          AdminsOffline() => _Problem(
            message: l10n.allSectorsOffline,
            messageKey: const Key('admins.offline'),
            onRetry: () => unawaited(notifier.retry()),
          ),
          // Asking again would be refused again: no « Réessayer ».
          AdminsRefused() => _Problem(
            message: l10n.adminsRefused,
            messageKey: const Key('admins.refused'),
          ),
          AdminsShown(:final rows) => ListView(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colors.divider)),
                ),
                child: Column(
                  children: [
                    for (final row in rows)
                      _AdminTile(
                        key: ValueKey('admins.${row.id.value}'),
                        row: row,
                        onChange: () => _openForm(context, ref, row.id),
                        onRemove: () => _remove(context, ref, row),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSizes.gutter),
                child: SecondaryButton(
                  key: const Key('admins.add'),
                  label: l10n.adminsAdd,
                  strong: true,
                  leading: const Icon(Icons.add),
                  onPressed: () => _openForm(context, ref, null),
                ),
              ),
            ],
          ),
        },
      ),
    );
  }

  /// The form of [admin] (« Modifier »), or of a new one (null); the list
  /// is asked again once it saved.
  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref,
    MemberId? admin,
  ) async {
    final notifier = ref.read(adminsProvider.notifier);
    final subject = notifier.formFor(admin);
    if (subject == null) return;
    // `push` returns what the form pops with: true once saved.
    final saved = await context.push<bool>(AppRoutes.adminForm, extra: subject);
    if (saved ?? false) await notifier.refresh();
  }

  /// « Retirer Léa ? », then the removal; a snackbar says why it failed.
  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    AdminRow row,
  ) async {
    final l10n = AppLocalizations.of(context);
    // Taken before the `await`s: the context must not be used after them.
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(adminsProvider.notifier);
    final confirmed = await showConfirmDialog(
      context,
      name: 'admins.remove',
      title: l10n.adminsRemoveTitle(adminShortName(row)),
      body: removeBody(l10n, row),
      aside: l10n.adminsRemoveAside,
      confirmLabel: l10n.adminsRemove,
      destructive: true,
    );
    if (!confirmed) return;
    final failure = await notifier.remove(row.id);
    if (failure != null) {
      showMessageSnackBar(messenger, message: adminsProblemText(l10n, failure));
    }
  }
}

/// The ⋮ items of an administrator.
enum _AdminAction { change, remove }

/// « Léa » over « CS Villefranche : tout · CS Gleizé : Équipes », and its
/// ⋮ when the super admin may change or remove them.
final class _AdminTile extends StatelessWidget {
  const _AdminTile({
    super.key,
    required this.row,
    required this.onChange,
    required this.onRemove,
  });

  final AdminRow row;
  final VoidCallback onChange;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final title = adminTitle(l10n, row);
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.streetRowHeight),
      padding: EdgeInsets.fromLTRB(20, 8, row.hasMenu ? 4 : 20, 8),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.divider)),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            // One node for screen readers: the name and what they hold.
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.sectorRowTitle.copyWith(
                      color: colors.ink,
                    ),
                  ),
                  Text(
                    adminDetails(l10n, row),
                    style: AppTextStyles.small.copyWith(color: colors.muted),
                  ),
                ],
              ),
            ),
          ),
          if (row.hasMenu)
            // `onSelected` runs once the menu has closed, so the dialog it
            // opens is not closed with the menu.
            PopupMenuButton<_AdminAction>(
              key: ValueKey('admins.options.${row.id.value}'),
              tooltip: l10n.adminsOptions(title),
              icon: Icon(Icons.more_vert, color: colors.ink),
              onSelected: (action) => switch (action) {
                _AdminAction.change => onChange(),
                _AdminAction.remove => onRemove(),
              },
              itemBuilder: (context) => [
                if (row.mayChange)
                  PopupMenuItem(
                    key: const Key('admins.change'),
                    value: _AdminAction.change,
                    child: Text(l10n.adminsChange),
                  ),
                if (row.mayRemove)
                  PopupMenuItem(
                    key: const Key('admins.remove'),
                    value: _AdminAction.remove,
                    child: Text(
                      l10n.adminsRemove,
                      style: TextStyle(
                        color: colors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Why the list cannot be shown, centred: « Pas de réseau : la liste ne
/// peut pas être affichée. » with « Réessayer » ([onRetry]), or « Vous
/// n'êtes plus super administrateur. » alone.
final class _Problem extends StatelessWidget {
  const _Problem({
    required this.message,
    required this.messageKey,
    this.onRetry,
  });

  final String message;
  final Key messageKey;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final onRetry = this.onRetry;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                key: messageKey,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: colors.muted),
              ),
            ),
            if (onRetry != null)
              PillButton(
                key: const Key('admins.retry'),
                label: l10n.retry,
                onPressed: onRetry,
              ),
          ],
        ),
      ),
    );
  }
}
