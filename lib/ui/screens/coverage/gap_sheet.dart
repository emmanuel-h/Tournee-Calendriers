import 'package:flutter/material.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/ui/components/sheet_scaffold.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_words.dart';
import 'package:tournee_calendriers/ui/screens/coverage/sheet_rows.dart';

/// What was chosen in the sheet of a gap. `sealed`: the Couverture handles
/// each case.
sealed class GapChoice {
  const GapChoice();
}

/// « + Ajouter au secteur [sector] ».
final class GapToSector extends GapChoice {
  const GapToSector(this.sector);

  final SectorNumber sector;
}

/// « Ajouter une partie… »: « Partie de la rue », then the secteur.
final class GapPart extends GapChoice {
  const GapPart();
}

/// « Hors CS »: no longer reported.
final class GapAside extends GapChoice {
  const GapAside();
}

/// The sheet of a gap of the Couverture (PLAN §5.22, mockup CoverageGap):
/// « Rue Pasteur » over « Sans secteur · toute la rue · 22 numéros », then
/// « + Ajouter au secteur 49 » per secteur of the CS ([sectors], by
/// number), « Ajouter une partie… » and « Hors CS ».
///
/// Null when the sheet was closed.
Future<GapChoice?> showGapSheet(
  BuildContext context,
  CoverageGap gap, {
  required List<SectorNumber> sectors,
}) => showAppBottomSheet<GapChoice>(
  context: context,
  builder: (context) => _GapSheet(gap: gap, sectors: sectors),
);

/// The secteur the part chosen on « Ajouter une partie… » goes to: « Rue
/// Pasteur » over « Ajouter impairs 31–45 », then « + Ajouter au secteur
/// 49 » per secteur of the CS. Null when the sheet was closed.
Future<SectorNumber?> showPartTargetSheet(
  BuildContext context, {
  required String street,
  required String part,
  required List<SectorNumber> sectors,
}) => showAppBottomSheet<SectorNumber>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    return SheetScaffold(
      spacing: 0,
      children: [
        const SizedBox(height: 12),
        SheetHeading(title: street, subtitle: l10n.coverageAddPartSheet(part)),
        const SheetDivider(),
        for (final sector in sectors)
          SheetRow(
            key: ValueKey('coverage.partTo.${sector.value}'),
            title: l10n.coverageAddTo(sector.value),
            onTap: () => Navigator.of(context).pop(sector),
          ),
      ],
    );
  },
);

final class _GapSheet extends StatelessWidget {
  const _GapSheet({required this.gap, required this.sectors});

  final CoverageGap gap;
  final List<SectorNumber> sectors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void choose(GapChoice choice) => Navigator.of(context).pop(choice);
    return SheetScaffold(
      spacing: 0,
      children: [
        const SizedBox(height: 12),
        SheetHeading(
          title: gap.name.text,
          subtitle: l10n.coverageGapSheetSubtitle(
            lowerFirst(gapWords(l10n, gap.numbers)),
          ),
        ),
        const SheetDivider(),
        for (final sector in sectors)
          SheetRow(
            key: ValueKey('coverage.addTo.${sector.value}'),
            title: l10n.coverageAddTo(sector.value),
            onTap: () => choose(GapToSector(sector)),
          ),
        SheetRow(
          key: const Key('coverage.addPart'),
          title: l10n.coverageAddPart,
          detail: l10n.coverageAddPartDetail,
          trailing: const RowChevron(),
          onTap: () => choose(const GapPart()),
        ),
        const SheetDivider(),
        SheetRow(
          key: const Key('coverage.setAside'),
          title: l10n.coverageSetAside,
          detail: l10n.coverageSetAsideDetail,
          onTap: () => choose(const GapAside()),
        ),
      ],
    );
  }
}
