import 'package:flutter/material.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

/// A row of the sheets of the Couverture (mockups CoverageGap,
/// CoverageOverlap, CoverageStreetSheet, EditMove): [title] in bold, 56 dp
/// high, over [detail] when there is one, [trailing] at the end (› or ▸),
/// a tap running [onTap].
///
/// [destructive] draws it red (« Retirer du secteur 49 »); [indented]
/// moves it under the row above it, in a lighter weight (the secteurs
/// under « Déplacer vers le secteur… »).
final class SheetRow extends StatelessWidget {
  const SheetRow({
    super.key,
    required this.title,
    this.detail,
    this.trailing,
    this.destructive = false,
    this.indented = false,
    this.semanticsLabel,
    required this.onTap,
  });

  final String title;
  final String? detail;
  final Widget? trailing;
  final bool destructive;
  final bool indented;

  /// What a screen reader says of the row; [title] and [detail] when null.
  final String? semanticsLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final detail = this.detail;
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppSizes.choiceRowHeight,
          ),
          padding: EdgeInsets.only(left: indented ? 24 : 0),
          child: Row(
            spacing: 14,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: destructive ? colors.accent : colors.ink,
                        fontWeight: indented
                            ? FontWeight.w400
                            : FontWeight.w700,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail,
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
    );
  }
}

/// « ▸ » after « Déplacer vers le secteur… », turned down once the
/// secteurs show under it. Decoration only: the row says it.
final class UnfoldMark extends StatelessWidget {
  const UnfoldMark({super.key, required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(
      open ? '▾' : '▸',
      style: AppTextStyles.body.copyWith(color: AppColors.of(context).muted),
    ),
  );
}

/// A thin line between the groups of a sheet.
final class SheetDivider extends StatelessWidget {
  const SheetDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      Divider(height: 9, color: AppColors.of(context).divider);
}

/// The street's name in the display font over [subtitle], at the top of a
/// sheet of the Couverture, with [leading] before the subtitle when given
/// (the amber « ! » of an overlap).
final class SheetHeading extends StatelessWidget {
  const SheetHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.leading,
  });

  final String title;
  final String subtitle;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: AppTextStyles.sectorTitle.copyWith(color: colors.ink),
            ),
          ),
          Row(
            spacing: 6,
            children: [
              ?leading,
              Expanded(
                child: Text(
                  subtitle,
                  style: AppTextStyles.small.copyWith(color: colors.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
