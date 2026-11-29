import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/presentation/new_sector/new_sector_notifier.dart';
import 'package:tournee_calendriers/presentation/new_sector/new_sector_state.dart';
import 'package:tournee_calendriers/ui/components/alert_box.dart';
import 'package:tournee_calendriers/ui/components/app_buttons.dart';
import 'package:tournee_calendriers/ui/components/join_code_text.dart';
import 'package:tournee_calendriers/ui/components/join_qr_code.dart';
import 'package:tournee_calendriers/ui/components/section_header.dart';
import 'package:tournee_calendriers/ui/components/sheet_scaffold.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/router/app_routes.dart';
import 'package:tournee_calendriers/ui/screens/communes/commune_picker_field.dart';
import 'package:tournee_calendriers/ui/screens/import_streets/import_messages.dart';
import 'package:tournee_calendriers/ui/screens/onboarding/account_line.dart';
import 'package:tournee_calendriers/ui/screens/onboarding/onboarding_parts.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// « Nouveau secteur » (PLAN §5.2, §5.23; Create, CreateTaken and
/// CreateCentre mockups): the centre de secours picked from a sheet of
/// those where the admin holds « Secteurs » (or a new one, typed by the
/// super admin), the communes, the number, checked as it is typed, and the
/// year (the CS's once it has secteurs); « Créer », then the code and its
/// QR code to show the team on the same screen, and « Continuer » to the
/// start screen, where the new secteur is open.
final class CreateSectorScreen extends ConsumerStatefulWidget {
  const CreateSectorScreen({super.key});

  @override
  ConsumerState<CreateSectorScreen> createState() => _CreateSectorScreenState();
}

/// A `State`: the screen keeps its fields' controllers and focus.
final class _CreateSectorScreenState extends ConsumerState<CreateSectorScreen> {
  final _number = TextEditingController();
  late final _year = TextEditingController(
    text: ref.read(newSectorProvider).initialYear,
  );
  final _numberFocus = FocusNode();

  @override
  void dispose() {
    _number.dispose();
    _year.dispose();
    _numberFocus.dispose();
    super.dispose();
  }

  /// The sheet of « Centre de secours » (CreateCentre mockup), then the
  /// window of a new centre when « + Nouveau centre de secours » is
  /// tapped. The number comes next.
  Future<void> _pickCentre() async {
    final notifier = ref.read(newSectorProvider.notifier);
    final pick = await showAppBottomSheet<_CentrePick>(
      context: context,
      builder: (context) => const _CentreSheet(),
    );
    if (!mounted || pick == null) return;
    switch (pick) {
      case _KnownCentrePick(:final centre):
        notifier.chooseCentre(centre);
      case _NewCentrePick():
        final centre = await showDialog<RescueCentre>(
          context: context,
          builder: (context) => const _NewCentreDialog(),
        );
        if (!mounted || centre == null) return;
        notifier.chooseNewCentre(centre);
    }
    _numberFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(newSectorProvider);
    final notifier = ref.read(newSectorProvider.notifier);
    final created = switch (state.run) {
      final SectorCreated created => created,
      _ => null,
    };
    final taken = state.duplicate == DuplicateCheck.taken && created == null;
    // Once created, going back opens the start screen on the new secteur:
    // the screen it came from (« Bienvenue ») has nothing more to offer.
    return PopScope(
      canPop: created == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.home);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.screenCreate), titleSpacing: 4),
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                sliver: SliverList.list(
                  children: [
                    const AccountLine(),
                    const SizedBox(height: 12),
                    FieldLabel(l10n.createCentreLabel),
                    const SizedBox(height: 6),
                    _CentreField(
                      name: state.centre?.name,
                      onTap: created == null && state.known is CentresLoaded
                          ? () => unawaited(_pickCentre())
                          : null,
                    ),
                    if (state.known is CentresUnavailable) ...[
                      const SizedBox(height: 6),
                      ScreenMessage(
                        l10n.allSectorsOffline,
                        key: const Key('create.centresOffline'),
                        action: PillButton(
                          key: const Key('create.centresRetry'),
                          label: l10n.retry,
                          onPressed: () => unawaited(notifier.retryCentres()),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _Communes(state: state),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: _NumberField(
                            fieldKey: const Key('create.number'),
                            label: l10n.createNumberLabel,
                            controller: _number,
                            focusNode: _numberFocus,
                            enabled: created == null,
                            framed: taken,
                            problem: state.numberInvalid
                                ? l10n.createNumberInvalid(SectorNumber.max)
                                : null,
                            onChanged: notifier.typeNumber,
                          ),
                        ),
                        Expanded(
                          child: switch (state.centreYear) {
                            CentreYearOfCentre(:final year) => _YearOfCentre(
                              year: year,
                            ),
                            CentreYearOpen() ||
                            CentreYearLoading() => _NumberField(
                              fieldKey: const Key('create.year'),
                              label: l10n.createYearLabel,
                              controller: _year,
                              enabled:
                                  created == null &&
                                  state.centreYear is CentreYearOpen,
                              problem: state.yearInvalid
                                  ? l10n.createYearInvalid(
                                      CampaignYear.first,
                                      CampaignYear.last,
                                    )
                                  : null,
                              onChanged: notifier.typeYear,
                            ),
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (taken) ...[
                      _TakenAlert(
                        title: l10n.createTakenTitle(
                          '${state.number?.value}',
                          state.centre?.name ?? '',
                        ),
                        body: l10n.createTakenBody,
                      ),
                      const SizedBox(height: 16),
                    ],
                    PrimaryButton(
                      key: const Key('create.create'),
                      label: l10n.createAction,
                      onPressed: state.canCreate
                          ? () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              unawaited(notifier.create());
                            }
                          : null,
                    ),
                    if (state.run is CreateOffline) ...[
                      const SizedBox(height: 12),
                      ScreenMessage(l10n.onboardingOffline),
                    ],
                    if (state.run is CreateNotAdmin) ...[
                      const SizedBox(height: 12),
                      ScreenMessage(
                        l10n.notAdminAnyMore,
                        key: const Key('create.notAdmin'),
                      ),
                    ],
                    if (taken) ...[
                      const SizedBox(height: 12),
                      SecondaryButton(
                        key: const Key('create.joinWithCode'),
                        label: l10n.createJoinWithCode,
                        strong: true,
                        onPressed: () =>
                            context.pushReplacement(AppRoutes.join),
                      ),
                    ],
                    if (created != null) ...[
                      const SizedBox(height: 24),
                      _CodeCard(created: created),
                    ],
                  ],
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                    child: created == null
                        ? const SizedBox.shrink()
                        : SecondaryButton(
                            key: const Key('create.continue'),
                            label: l10n.createContinue,
                            onPressed: () => context.go(AppRoutes.home),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// « Communes »: a chip with ✕ for each commune picked, then « + Ajouter
/// une commune… », which searches geo.api.gouv.fr (Create mockup, #78).
/// At least one is needed to « Créer ».
final class _Communes extends ConsumerWidget {
  const _Communes({required this.state});

  final NewSectorState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(newSectorProvider.notifier);
    final editable = !state.isCreated;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        FieldLabel(l10n.communesLabel),
        if (state.communes.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final commune in state.communes)
                CommuneChip(
                  key: ValueKey('create.commune.${commune.inseeCode.value}'),
                  label: communeLabel(l10n, commune),
                  name: commune.name,
                  onRemove: editable
                      ? () => notifier.removeCommune(commune.inseeCode)
                      : null,
                ),
            ],
          ),
        if (state.canAddCommune)
          CommunePickerField(onPick: notifier.addCommune),
      ],
    );
  }
}

/// « Centre de secours »: drawn as a field, the name picked (or « Choisir
/// un centre de secours ») and ▾; a tap opens the sheet of centres. No
/// free text (PLAN §5.23). Off ([onTap] null) until the centres are known,
/// and once the secteur is created.
final class _CentreField extends StatelessWidget {
  const _CentreField({required this.name, required this.onTap});

  final String? name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final name = this.name;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: l10n.createCentreLabel,
      value: name ?? l10n.createCentreChoose,
      excludeSemantics: true,
      child: InkWell(
        key: const Key('create.centre'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.fieldRadius),
        // `InputDecorator` draws the theme's field around a plain text, so
        // the button looks like the other fields of the form.
        child: InputDecorator(
          isEmpty: name == null,
          decoration: InputDecoration(
            enabled: onTap != null,
            hintText: l10n.createCentreChoose,
            suffixIcon: Icon(Icons.keyboard_arrow_down, color: colors.muted),
          ),
          child: Text(
            name ?? '',
            style: AppTextStyles.bodyLarge.copyWith(color: colors.ink),
          ),
        ),
      ),
    );
  }
}

/// What the sheet of centres returns. `sealed`: the screen handles each.
sealed class _CentrePick {
  const _CentrePick();
}

/// A centre of the list.
final class _KnownCentrePick extends _CentrePick {
  const _KnownCentrePick(this.centre);

  final RescueCentre centre;
}

/// « + Nouveau centre de secours »: its name is typed next.
final class _NewCentrePick extends _CentrePick {
  const _NewCentrePick();
}

/// « Centre de secours » (CreateCentre mockup): the centres where the
/// admin holds « Secteurs », ✓ on the one picked, a line saying why only
/// those, then « + Nouveau centre de secours » under « Super
/// administrateur seulement » for the holder of « centres » only.
final class _CentreSheet extends ConsumerWidget {
  const _CentreSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final state = ref.watch(newSectorProvider);
    final picked = state.centreIsNew ? null : state.centre;
    return SheetScaffold(
      title: l10n.createCentreLabel,
      spacing: 0,
      children: [
        const SizedBox(height: 8),
        for (final centre in state.choices)
          _SheetRow(
            key: ValueKey('create.centre.${centre.key.value}'),
            label: centre.name,
            selected: centre == picked,
            onTap: () => Navigator.of(context).pop(_KnownCentrePick(centre)),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          // Only the holder of `centres` reads of the super admin: nothing
          // else in the app reveals the role (PLAN §5.23).
          child: Text(
            state.mayAddCentre
                ? l10n.createCentreSheetHelpSuper
                : l10n.createCentreSheetHelp,
            style: AppTextStyles.helper.copyWith(
              color: colors.muted,
              height: 1.4,
            ),
          ),
        ),
        if (state.mayAddCentre) ...[
          SectionHeader(
            l10n.createCentreSuperOnly,
            padding: const EdgeInsets.only(top: 14, bottom: 8),
          ),
          _SheetRow(
            key: const Key('create.centre.new'),
            label: l10n.createCentreNew,
            icon: Icons.add,
            color: colors.accent,
            onTap: () => Navigator.of(context).pop(const _NewCentrePick()),
          ),
        ],
      ],
    );
  }
}

/// A row of the sheet of centres: a centre, ✓ when it is the one picked,
/// or « + Nouveau centre de secours » in the accent red.
final class _SheetRow extends StatelessWidget {
  const _SheetRow({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.icon,
    this.color,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final ink = color ?? colors.ink;
    final icon = this.icon;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppSizes.choiceRowHeight,
          ),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.divider)),
          ),
          child: Row(
            spacing: 6,
            children: [
              if (icon != null)
                Icon(icon, size: AppSizes.smallIcon, color: ink),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (selected)
                Icon(
                  Icons.check,
                  key: const Key('create.centre.picked'),
                  size: AppSizes.smallIcon,
                  color: colors.doneInk,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// « Nouveau centre de secours »: its name, then « Ajouter », on only for
/// a station the app does not know (« CS Villefranche existe déjà. »).
/// Returns the centre typed, cleaned.
final class _NewCentreDialog extends ConsumerStatefulWidget {
  const _NewCentreDialog();

  @override
  ConsumerState<_NewCentreDialog> createState() => _NewCentreDialogState();
}

final class _NewCentreDialogState extends ConsumerState<_NewCentreDialog> {
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final check = ref.watch(newSectorProvider).checkNewCentre(_typed.text);
    final problem = switch (check) {
      NewCentreTooLong() => l10n.createCentreTooLong(RescueCentre.maxLength),
      NewCentreKnown(:final known) => l10n.createCentreKnown(known.name),
      NewCentreBlank() || NewCentreFree() => null,
    };
    return AlertDialog(
      title: Text(l10n.createCentreNew),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          TextField(
            key: const Key('create.newCentre.name'),
            controller: _typed,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.createCentreNewName),
            // Redrawn at each key: the problem and « Ajouter » follow it.
            onChanged: (_) => setState(() {}),
          ),
          if (problem != null) FieldProblem(problem),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('create.newCentre.cancel'),
          style: TextButton.styleFrom(foregroundColor: colors.ink),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('create.newCentre.add'),
          style: TextButton.styleFrom(foregroundColor: colors.accent),
          onPressed: switch (check) {
            NewCentreFree(:final centre) => () => Navigator.of(
              context,
            ).pop(centre),
            NewCentreBlank() || NewCentreTooLong() || NewCentreKnown() => null,
          },
          child: Text(l10n.createCentreNewAdd),
        ),
      ],
    );
  }
}

/// « Année » once the CS picked has a year: « 2026 (celle du CS) », not to
/// be changed (CreateCentre mockup, PLAN §5.22).
final class _YearOfCentre extends StatelessWidget {
  const _YearOfCentre({required this.year});

  final CampaignYear year;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          FieldLabel(l10n.createYearLabel),
          Container(
            constraints: const BoxConstraints(minHeight: AppSizes.fieldHeight),
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.createYearOfCentre('${year.value}'),
              key: const Key('create.yearOfCentre'),
              style: AppTextStyles.bodyLarge.copyWith(color: colors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// « N° de secteur » or « Année »: a label, a field of digits, and what is
/// wrong with it under it.
final class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.fieldKey,
    required this.label,
    required this.controller,
    required this.enabled,
    required this.problem,
    required this.onChanged,
    this.focusNode,
    this.framed = false,
  });

  final Key fieldKey;
  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool enabled;
  final String? problem;
  final ValueChanged<String> onChanged;

  /// Framed in red: the number is taken (CreateTaken mockup).
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final problem = this.problem;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          FieldLabel(label),
          TextField(
            key: fieldKey,
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            style: AppTextStyles.bodyLarge.copyWith(color: colors.ink),
            decoration: InputDecoration(
              enabledBorder: framed
                  ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.fieldRadius),
                      borderSide: BorderSide(
                        color: colors.accent,
                        width: AppSizes.borderWidth,
                      ),
                    )
                  : null,
            ),
            onChanged: onChanged,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          ),
          if (problem != null) FieldProblem(problem),
        ],
      ),
    );
  }
}

/// « ⚠ Le secteur 49 du CS Villefranche existe déjà. Demandez le code… »
final class _TakenAlert extends StatelessWidget {
  const _TakenAlert({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) =>
      AlertBox(key: const Key('create.taken'), title: title, body: body);
}

/// The secteur just created: « Secteur 49 · CS Villefranche est prêt… »,
/// its QR code, its code with its copy button, and « Partager ».
final class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.created});

  final SectorCreated created;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.divider),
        borderRadius: BorderRadius.circular(AppSizes.codeCardRadius),
      ),
      child: Column(
        spacing: 14,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.createReady('${created.number}', created.centre),
              key: const Key('create.ready'),
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: colors.muted),
            ),
          ),
          JoinQrCode(
            key: const Key('create.qr'),
            data: created.qrData,
            code: created.code,
            size: AppSizes.createdQrCode,
          ),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              // The code and its copy button stay together on one line
              // should « Partager » not fit beside them.
              JoinCodeText(
                code: created.code,
                style: AppTextStyles.createdCode,
                codeKey: const Key('create.code'),
                copyKey: const Key('create.copy'),
              ),
              PillButton(
                key: const Key('create.share'),
                label: l10n.teamShare,
                onPressed: () => shareJoinCode(
                  l10n,
                  number: created.number,
                  centre: created.centre,
                  code: created.code,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
