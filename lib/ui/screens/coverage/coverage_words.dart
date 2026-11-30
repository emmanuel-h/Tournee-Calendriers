import 'package:flutter/material.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/domain/street_coverage/number_span.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/ui/components/street_part_words.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

// The French words of the Couverture (PLAN §5.22), shared by its screens,
// the sheet of a gap and the CS page.

/// « Impairs 31–45 », « Pairs 2–12 », « N° 1–40 », « N° 7 ».
String spanWords(AppLocalizations l10n, NumberSpan span) {
  final (first, last) = (span.first.label, span.last.label);
  if (span.first == span.last) return l10n.coverageSpanOne(first);
  return switch (span.side) {
    SpanSide.odd => l10n.coverageSpanOdd(first, last),
    SpanSide.even => l10n.coverageSpanEven(first, last),
    SpanSide.both => l10n.coverageSpanBoth(first, last),
  };
}

/// « Toute la rue · 22 numéros », « Impairs 31–45 · 8 numéros ».
String gapWords(AppLocalizations l10n, GapNumbers numbers) {
  final count = l10n.coverageNumbers(numbers.count);
  return switch (numbers) {
    WholeStreetGap() => l10n.coverageWholeStreet(count),
    SomeNumbersGap(:final span) => l10n.coverageLine(
      spanWords(l10n, span),
      count,
    ),
  };
}

/// « Secteur 49 et Secteur 50 », « Secteur 49, Secteur 50 et Secteur 51 ».
String sectorsWords(AppLocalizations l10n, List<SectorNumber> sectors) {
  final names = [
    for (final sector in sectors) l10n.centreSectorTitle(sector.value),
  ];
  if (names.length < 2) return names.join();
  return l10n.coverageSectorsAnd(
    names.sublist(0, names.length - 1).join(', '),
    names.last,
  );
}

/// « 412 rues · 393 dans un secteur », and « · 5 hors CS » when [outside]
/// is not 0.
String countsWords(
  AppLocalizations l10n, {
  required int streets,
  required int inSector,
  int outside = 0,
}) {
  final line = l10n.coverageLine(
    l10n.coverageStreets(streets),
    l10n.coverageInSector(inSector),
  );
  return outside == 0
      ? line
      : l10n.coverageLine(line, l10n.coverageOutsideCount(outside));
}

/// What the Couverture says when it is not shown.
String problemWords(AppLocalizations l10n, CoverageProblem problem) =>
    switch (problem) {
      CoverageProblem.noNetwork => l10n.coverageOffline,
      CoverageProblem.serviceUnavailable => l10n.coverageUnavailable,
      CoverageProblem.notAllowed => l10n.coverageNotAllowed,
    };

/// What a snackbar says when « Hors CS » or « Rétablir » did not go
/// through.
String outsideFailureWords(
  AppLocalizations l10n,
  OutsideActionFailure failure,
) => switch (failure) {
  OutsideActionFailure.noNetwork => l10n.centreFailedNoNetwork,
  OutsideActionFailure.notAllowed => l10n.coverageNotAllowed,
};

/// What a secteur holds of [street]: « Toute la rue · 58 numéros », or its
/// part, « Impairs 1–57 · pairs 2–30 » (mockup CoverageStreets).
String heldPartWords(AppLocalizations l10n, HeldStreet street) =>
    street.part.isWhole
    ? l10n.coverageWholeStreet(l10n.coverageNumbers(street.numberCount))
    : streetPartText(l10n, street.part);

/// What a snackbar says when an action organising the CS (#178) did not go
/// through; [target] is the secteur a street was added or moved to (« Le
/// secteur 50 a déjà cette rue… »), none for a reading, which is never
/// refused so.
String organiseProblemWords(
  AppLocalizations l10n,
  OrganiseProblem problem, {
  SectorNumber? target,
}) => switch (problem) {
  OrganiseProblem.noNetwork => l10n.centreFailedNoNetwork,
  OrganiseProblem.notAllowed => l10n.coverageNotAllowed,
  OrganiseProblem.serviceUnavailable => l10n.coverageUnavailable,
  OrganiseProblem.gone => l10n.coverageGone,
  OrganiseProblem.alreadyHeld => switch (target) {
    final target? => l10n.coverageAlreadyHeld(target.value),
    null => l10n.coverageGone,
  },
};

/// [text] with its first letter in lower case: « toute la rue · 22
/// numéros » after « Sans secteur · ».
String lowerFirst(String text) =>
    text.isEmpty ? text : text[0].toLowerCase() + text.substring(1);

/// The round « ! » before a warning: amber ([alert] false, the Couverture's
/// headers) or red (the CS page's rows). Decoration only: the words beside
/// it say the warning.
final class WarningBadge extends StatelessWidget {
  const WarningBadge({super.key, this.alert = false});

  final bool alert;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final size = alert
        ? AppSizes.coverageAlertBadge
        : AppSizes.coverageWarnBadge;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: alert ? colors.alert : colors.nobodyHomePale,
          border: Border.all(
            color: alert ? colors.accent : colors.nobodyHomeBorder,
            width: AppSizes.borderWidth,
          ),
        ),
        child: Text(
          '!',
          style: AppTextStyles.small.copyWith(
            color: alert ? colors.accent : colors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// A white row of the Couverture: [title] in the display font over
/// [details], with [trailing] at the end (a chevron, « + ▾ »,
/// « Rétablir »), a tap running [onTap].
final class CoverageTile extends StatelessWidget {
  const CoverageTile({
    super.key,
    required this.title,
    this.details,
    this.leading,
    this.trailing,
    this.onTap,
    this.semanticsLabel,
  });

  final String title;

  /// The line under [title]; none when null.
  final String? details;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// What a screen reader says of the row; [title] and [details] when null.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final leading = this.leading;
    final trailing = this.trailing;
    final details = this.details;
    return Semantics(
      button: onTap != null,
      label: semanticsLabel,
      child: Material(
        color: colors.surface,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSizes.streetRowHeight,
            ),
            padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.divider)),
            ),
            child: Row(
              spacing: 12,
              children: [
                ?leading,
                Expanded(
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
                      if (details != null)
                        Text(
                          details,
                          style: AppTextStyles.small.copyWith(
                            color: colors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The chevron at the end of a row that opens another screen.
final class RowChevron extends StatelessWidget {
  const RowChevron({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 4),
    child: Icon(
      Icons.chevron_right,
      size: AppSizes.smallIcon,
      color: AppColors.of(context).muted,
    ),
  );
}
