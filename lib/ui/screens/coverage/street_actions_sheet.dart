import 'package:flutter/material.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/ui/components/sheet_scaffold.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_words.dart';
import 'package:tournee_calendriers/ui/screens/coverage/sheet_rows.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// What was chosen for a street a secteur holds, in the sheet of an
/// overlap or of a street of « Rues dans un secteur » (#178). `sealed`:
/// the Couverture handles each case.
sealed class StreetAction {
  const StreetAction(this.street);

  /// The street, as the secteur holds it.
  final HeldStreet street;
}

/// « Déplacer vers le secteur… » then « Secteur [to] ».
final class MoveStreetTo extends StreetAction {
  const MoveStreetTo(super.street, this.to);

  final SectorNumber to;
}

/// « Modifier la partie ».
final class ChangeStreetPartOf extends StreetAction {
  const ChangeStreetPartOf(super.street);
}

/// « Retirer du secteur 49 ».
final class RemoveStreetFrom extends StreetAction {
  const RemoveStreetFrom(super.street);
}

/// The sheet of an overlap (PLAN §5.22, mockup CoverageOverlap): « Rue
/// Nationale » over « ! N° 1–40 dans deux secteurs », then one block per
/// secteur holding the street ([held]): « Secteur 49 · toute la rue »,
/// « Déplacer vers le secteur… ▸ », « Modifier la partie › », « Retirer du
/// secteur 49 ». [sectors] is every secteur of the CS, by number.
Future<StreetAction?> showOverlapSheet(
  BuildContext context,
  CoverageOverlap overlap, {
  required List<HeldStreet> held,
  required List<SectorNumber> sectors,
}) {
  final l10n = AppLocalizations.of(context);
  return showAppBottomSheet<StreetAction>(
    context: context,
    builder: (context) => _ActionsSheet(
      title: overlap.name.text,
      subtitle: l10n.coverageOverlapSubtitle(
        spanWords(l10n, overlap.numbers),
        overlap.sectors.length,
      ),
      warning: true,
      blocks: held,
      sectors: sectors,
      withHeaders: true,
    ),
  );
}

/// The sheet of a street of « Rues dans un secteur » (mockup
/// CoverageStreetSheet): « Rue des Lilas » over « Secteur 49 · impairs
/// 1–57 · pairs 2–30 », then the actions of that one secteur.
Future<StreetAction?> showHeldStreetSheet(
  BuildContext context,
  HeldStreet street, {
  required List<SectorNumber> sectors,
}) {
  final l10n = AppLocalizations.of(context);
  return showAppBottomSheet<StreetAction>(
    context: context,
    builder: (context) => _ActionsSheet(
      title: street.name.text,
      subtitle: holdingWords(l10n, street),
      warning: false,
      blocks: [street],
      sectors: sectors,
      withHeaders: false,
    ),
  );
}

/// « Secteur 49 · toute la rue », « Secteur 50 · impairs 1–57 · pairs
/// 2–30 »: what a secteur holds of a street.
String holdingWords(AppLocalizations l10n, HeldStreet street) =>
    l10n.coverageHolding(
      street.sector.value,
      lowerFirst(heldPartWords(l10n, street)),
    );

/// A `StatefulWidget`: the sheet remembers which block shows its secteurs
/// under « Déplacer vers le secteur… ».
final class _ActionsSheet extends StatefulWidget {
  const _ActionsSheet({
    required this.title,
    required this.subtitle,
    required this.warning,
    required this.blocks,
    required this.sectors,
    required this.withHeaders,
  });

  final String title;
  final String subtitle;
  final bool warning;
  final List<HeldStreet> blocks;
  final List<SectorNumber> sectors;
  final bool withHeaders;

  @override
  State<_ActionsSheet> createState() => _ActionsSheetState();
}

final class _ActionsSheetState extends State<_ActionsSheet> {
  /// The street whose « Déplacer vers le secteur… » is open.
  StreetId? _unfolded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    void choose(StreetAction action) => Navigator.of(context).pop(action);
    // The keys name the secteur too: two secteurs may hold streets of one id
    // (a street moved and back, or copied by hand).
    String keyOf(String what, HeldStreet street) =>
        'coverage.$what.${street.sector.value}.${street.street.value}';
    return SheetScaffold(
      spacing: 0,
      children: [
        const SizedBox(height: 12),
        SheetHeading(
          title: widget.title,
          subtitle: widget.subtitle,
          leading: widget.warning ? const WarningBadge() : null,
        ),
        for (final street in widget.blocks) ...[
          const SheetDivider(),
          if (widget.withHeaders)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Semantics(
                header: true,
                child: Text(
                  holdingWords(l10n, street).toUpperCase(),
                  style: AppTextStyles.small.copyWith(
                    color: colors.muted,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
          SheetRow(
            key: ValueKey(keyOf('move', street)),
            title: l10n.coverageMoveTo,
            trailing: UnfoldMark(open: _unfolded == street.street),
            onTap: () => setState(
              () =>
                  _unfolded = _unfolded == street.street ? null : street.street,
            ),
          ),
          if (_unfolded == street.street)
            for (final to in widget.sectors)
              if (to != street.sector)
                SheetRow(
                  key: ValueKey('${keyOf('move', street)}.${to.value}'),
                  title: l10n.centreSectorTitle(to.value),
                  semanticsLabel: l10n.coverageMoveToSemantics(to.value),
                  indented: true,
                  onTap: () => choose(MoveStreetTo(street, to)),
                ),
          SheetRow(
            key: ValueKey(keyOf('part', street)),
            title: l10n.coverageChangePart,
            trailing: const RowChevron(),
            onTap: () => choose(ChangeStreetPartOf(street)),
          ),
          SheetRow(
            key: ValueKey(keyOf('remove', street)),
            title: l10n.coverageRemoveFrom(street.sector.value),
            destructive: true,
            onTap: () => choose(RemoveStreetFrom(street)),
          ),
        ],
      ],
    );
  }
}
