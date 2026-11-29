import 'package:flutter/material.dart';
import 'package:tournee_calendriers/presentation/centre/centre_state.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/theme/app_colors.dart';
import 'package:tournee_calendriers/ui/theme/app_sizes.dart';
import 'package:tournee_calendriers/ui/theme/app_typography.dart';

// The two confirmations of the CS page (PLAN §5.22): « Terminer 2026 ? »
// (CentreEnd mockup) and « Démarrer 2027 ? » (CentreStart mockup). Each
// returns true only when its red button was tapped; tapping beside it or
// going back counts as cancelling.

/// « Terminer 2026 ? »: nobody marks a house or validates a tournée in the
/// [sectors] secteurs of [centre] any more; an open or unsent tournée is
/// refused; the setup stays editable.
Future<bool> confirmEndCampaign(
  BuildContext context, {
  required int year,
  required int sectors,
  required String centre,
}) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => _CampaignDialog(
      name: 'centre.confirmEnd',
      title: l10n.centreEndTitle(year),
      confirmLabel: l10n.centreEndConfirm,
      children: [
        _Paragraph(l10n.centreEndFrozen(sectors, centre)),
        _Paragraph(l10n.centreEndRefused),
        _Paragraph(l10n.centreEndSetupOpen),
      ],
    ),
  );
  return confirmed ?? false;
}

/// « Démarrer 2027 ? »: what is carried over from the year of [card] (its
/// [sectors] secteurs, their streets, numbers and buildings), what starts
/// again, that the year left is no longer shown, and that it needs the
/// network.
Future<bool> confirmStartCampaign(
  BuildContext context, {
  required CampaignCard card,
  required int sectors,
}) async {
  final l10n = AppLocalizations.of(context);
  final setup = card.setup;
  final year = card.year.value;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final colors = AppColors.of(context);
      return _CampaignDialog(
        name: 'centre.confirmStart',
        title: l10n.centreStartTitle(card.nextYear?.value ?? year + 1),
        confirmLabel: l10n.centreStartConfirm,
        children: [
          _Heading(l10n.centreStartKept(year)),
          _Line(
            glyph: '✓',
            glyphColor: colors.doneInk,
            text: l10n.centreStartKeptSectors(sectors),
          ),
          _Line(
            glyph: '✓',
            glyphColor: colors.doneInk,
            text: _capitalised(
              l10n.centreStartSetup(
                l10n.centreStartStreets(setup.streets),
                l10n.centreStartNumbers(setup.numbers),
                l10n.centreStartBuildings(setup.buildings),
              ),
            ),
          ),
          _Heading(l10n.centreStartReset),
          _Line(
            glyph: '○',
            glyphColor: colors.muted,
            text: l10n.centreStartResetWhat,
          ),
          _Paragraph(l10n.centreStartHidden(year)),
          Row(
            spacing: 8,
            children: [
              Icon(Icons.wifi, size: AppSizes.smallIcon, color: colors.muted),
              Expanded(child: _Paragraph(l10n.centreStartNetwork)),
            ],
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// « aucune rue, … » with a capital: « Aucune rue, … ».
String _capitalised(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// The window both confirmations share: [title], [children] one under the
/// other, « Annuler » in ink and [confirmLabel] as the red pill. [name]
/// names the buttons for tests: `<name>.cancel`, `<name>.ok`.
final class _CampaignDialog extends StatelessWidget {
  const _CampaignDialog({
    required this.name,
    required this.title,
    required this.confirmLabel,
    required this.children,
  });

  final String name;
  final String title;
  final String confirmLabel;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    return AlertDialog(
      title: Text(title),
      // Scrollable: at 200 % text, « Démarrer 2027 ? » is taller than the
      // screen.
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: children,
        ),
      ),
      actions: [
        TextButton(
          key: ValueKey('$name.cancel'),
          style: TextButton.styleFrom(foregroundColor: colors.ink),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: ValueKey('$name.ok'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

/// A muted paragraph of a confirmation.
final class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTextStyles.body.copyWith(
      color: AppColors.of(context).muted,
      height: 1.4,
    ),
  );
}

/// « Repris de 2026 », « Remis à zéro »: in ink, bold.
final class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTextStyles.body.copyWith(
      color: AppColors.of(context).ink,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// « ✓ 3 secteurs, leurs membres et leurs codes »: a glyph (decoration,
/// the heading above says what it means) and the words.
final class _Line extends StatelessWidget {
  const _Line({
    required this.glyph,
    required this.glyphColor,
    required this.text,
  });

  final String glyph;
  final Color glyphColor;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: [
      ExcludeSemantics(
        child: Text(
          glyph,
          style: AppTextStyles.body.copyWith(
            color: glyphColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      Expanded(child: _Paragraph(text)),
    ],
  );
}
