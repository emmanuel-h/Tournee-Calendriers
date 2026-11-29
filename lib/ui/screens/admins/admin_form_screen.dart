import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/presentation/admins/admin_form_notifier.dart';
import 'package:tournee_calendriers/presentation/admins/admin_form_state.dart';
import 'package:tournee_calendriers/ui/components/app_buttons.dart';
import 'package:tournee_calendriers/ui/components/copy_button.dart';
import 'package:tournee_calendriers/ui/components/sheet_scaffold.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/screens/admins/admin_words.dart';
import 'package:tournee_calendriers/ui/screens/onboarding/onboarding_parts.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// « Nouvel administrateur » or « Léa » (PLAN §5.23, AdminEdit mockup): the
/// identifier of their phone (pasted for a new one, with its four last
/// characters to check together; shown with ⧉ for « Modifier »), their
/// name, then each CS with « Tout » and the four permissions, « + Ajouter
/// un centre de secours », and « Ajouter Léa » / « Enregistrer » pinned at
/// the bottom. Goes back to the list, popping `true`, once the server took
/// it.
final class AdminFormScreen extends ConsumerStatefulWidget {
  const AdminFormScreen({super.key, required this.subject});

  final AdminFormSubject subject;

  @override
  ConsumerState<AdminFormScreen> createState() => _AdminFormScreenState();
}

final class _AdminFormScreenState extends ConsumerState<AdminFormScreen> {
  // The fields own their text (and the cursor): the notifier only hears
  // each change.
  late final TextEditingController _identifier;
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    final form = ref.read(adminFormProvider(widget.subject));
    _identifier = TextEditingController(text: form.identifier);
    _name = TextEditingController(text: form.name);
  }

  @override
  void dispose() {
    _identifier.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final provider = adminFormProvider(widget.subject);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    // `listen`, not `watch`: going back is done once, when it is saved.
    ref.listen(provider.select((form) => form.saved), (_, saved) {
      if (saved) context.pop(true);
    });
    final name = state.validName;
    final failure = state.failure;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: AppSizes.titleBarWithSubtitleHeight,
        titleSpacing: 4,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            Text(state.editedName ?? l10n.adminFormNewTitle),
            Text(
              l10n.adminFormSubtitle,
              style: AppTextStyles.small.copyWith(color: colors.muted),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        FieldLabel(l10n.adminFormIdentifier),
                        if (state.isNew) ...[
                          TextField(
                            key: const Key('adminForm.identifier'),
                            controller: _identifier,
                            autocorrect: false,
                            enableSuggestions: false,
                            textInputAction: TextInputAction.next,
                            style: AppTextStyles.identifier.copyWith(
                              color: colors.ink,
                            ),
                            onChanged: notifier.setIdentifier,
                          ),
                          if (state.identifierProblem != null)
                            FieldProblem(l10n.adminFormMalformed)
                          else
                            _IdentifierHelp(lastFour: state.lastFour),
                        ] else
                          _FixedIdentifier(id: state.identifier),
                        const SizedBox(height: 8),
                        FieldLabel(l10n.adminFormName),
                        TextField(
                          key: const Key('adminForm.name'),
                          controller: _name,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: colors.ink,
                          ),
                          onChanged: notifier.setName,
                        ),
                        if (state.nameTooLong)
                          FieldProblem(
                            l10n.adminFormNameTooLong(MemberName.maxLength),
                          ),
                      ],
                    ),
                  ),
                  for (final section in state.sections)
                    _CentreSectionView(
                      key: ValueKey('adminForm.centre.${section.key.value}'),
                      section: section,
                      onToggle: (permission) =>
                          notifier.toggle(section.key, permission),
                      onToggleAll: () => notifier.toggleAll(section.key),
                    ),
                  if (state.addable.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          key: const Key('adminForm.addCentre'),
                          style: TextButton.styleFrom(
                            foregroundColor: colors.accent,
                            minimumSize: const Size(0, AppSizes.minTapTarget),
                            textStyle: AppTextStyles.button,
                          ),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.adminFormAddCentre),
                          onPressed: () => unawaited(_addCentre(state)),
                        ),
                      ),
                    ),
                  if (failure != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                      child: FieldProblem(
                        key: const Key('adminForm.failure'),
                        adminsProblemText(l10n, failure),
                      ),
                    ),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.divider)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    key: const Key('adminForm.save'),
                    label: !state.isNew
                        ? l10n.adminFormSave
                        : name == null
                        ? l10n.adminFormAddNoName
                        : l10n.adminFormAdd(name.text),
                    onPressed: state.canSave
                        ? () => unawaited(notifier.save())
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// « + Ajouter un centre de secours »: the known CS not in the form yet,
  /// in a sheet; the one tapped is added with no permission ticked.
  Future<void> _addCentre(AdminFormState state) async {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(adminFormProvider(widget.subject).notifier);
    final picked = await showAppBottomSheet<RescueCentre>(
      context: context,
      builder: (context) => SheetScaffold(
        title: l10n.adminFormAddCentre,
        spacing: 0,
        children: [
          for (final centre in state.addable)
            ListTile(
              key: ValueKey('adminForm.pick.${centre.key.value}'),
              minTileHeight: AppSizes.settingRowHeight,
              title: Text(centre.name, style: AppTextStyles.bodyLarge),
              onTap: () => Navigator.of(context).pop(centre),
            ),
        ],
      ),
    );
    if (picked != null) notifier.addCentre(picked);
  }
}

/// « Sur son téléphone : Paramètres → Identifiant de l'appareil. », then,
/// once the identifier has the right shape, « Vérifiez ensemble les 4
/// derniers caractères : Ha4s. », those four in bold.
final class _IdentifierHelp extends StatelessWidget {
  const _IdentifierHelp({required this.lastFour});

  final String? lastFour;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final style = AppTextStyles.helper.copyWith(
      color: colors.muted,
      height: 1.4,
    );
    final lastFour = this.lastFour;
    final spans = <InlineSpan>[TextSpan(text: l10n.adminFormIdentifierHelp)];
    if (lastFour != null) {
      final check = l10n.adminFormCheckLastFour(lastFour);
      // The four characters are cut out of the sentence to be set in bold,
      // wherever the translation puts them.
      final at = check.lastIndexOf(lastFour);
      spans.addAll([
        TextSpan(text: ' ${check.substring(0, at)}'),
        TextSpan(
          text: lastFour,
          style: AppTextStyles.identifier.copyWith(
            color: colors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
        TextSpan(text: check.substring(at + lastFour.length)),
      ]);
    }
    return Text.rich(
      TextSpan(children: spans),
      key: const Key('adminForm.identifierHelp'),
      style: style,
    );
  }
}

/// The identifier of the administrator changed, whole and selectable, with
/// its ⧉: it cannot change.
final class _FixedIdentifier extends StatelessWidget {
  const _FixedIdentifier({required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    return Row(
      children: [
        Expanded(
          child: SelectableText(
            id,
            key: const Key('adminForm.fixedIdentifier'),
            style: AppTextStyles.identifier.copyWith(color: colors.ink),
          ),
        ),
        CopyButton(
          text: id,
          tooltip: l10n.adminFormCopyIdentifier,
          copiedMessage: l10n.deviceIdCopied,
        ),
      ],
    );
  }
}

/// « CS VILLEFRANCHE   Tout ☑ » over its four permissions, each a box with
/// its name and what it lets do.
final class _CentreSectionView extends StatelessWidget {
  const _CentreSectionView({
    super.key,
    required this.section,
    required this.onToggle,
    required this.onToggleAll,
  });

  final CentreSection section;
  final ValueChanged<Permission> onToggle;
  final VoidCallback onToggleAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final key = section.key.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  label: section.name,
                  excludeSemantics: true,
                  child: Text(
                    section.name.toUpperCase(),
                    style: AppTextStyles.sectionHeader.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ),
              ),
              // « Tout » and its box are one tap target, as one checkbox
              // for screen readers.
              MergeSemantics(
                child: Semantics(
                  label: l10n.adminFormAllSemantics(section.name),
                  excludeSemantics: true,
                  checked: section.all,
                  child: InkWell(
                    key: ValueKey('adminForm.$key.all'),
                    onTap: onToggleAll,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSizes.minTapTarget,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.adminFormAll,
                            style: AppTextStyles.small.copyWith(
                              color: colors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Checkbox(
                            value: section.all,
                            onChanged: (_) => onToggleAll(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.divider)),
          ),
          child: Column(
            children: [
              for (final permission in Permission.values)
                Material(
                  color: colors.surface,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: colors.divider)),
                    ),
                    // One tap target of 56 dp, box and text alike; screen
                    // readers hear « case cochée » with the name.
                    child: CheckboxListTile(
                      key: ValueKey('adminForm.$key.${permission.name}'),
                      value: section.permissions.contains(permission),
                      onChanged: (_) => onToggle(permission),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      title: Text(
                        permissionName(l10n, permission),
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: colors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        permissionHint(l10n, permission),
                        style: AppTextStyles.small.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
