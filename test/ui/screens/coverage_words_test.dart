// The French words of organising a CS (#178, PLAN §5.22): what a secteur
// holds of a street, and why an action did not go through.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/presentation/coverage/coverage_state.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';
import 'package:tournee_calendriers/ui/screens/coverage/coverage_words.dart';
import 'package:tournee_calendriers/ui/screens/coverage/street_actions_sheet.dart';

import '../../support/results.dart';
import '../../support/street_fixtures.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));
  final fifty = valueOf(SectorNumber.create(50));

  HeldStreet held(StreetPart part, {int count = 58}) => HeldStreet(
    sector: valueOf(SectorNumber.create(49)),
    street: StreetId('lilas'),
    name: streetName('Rue des Lilas'),
    part: part,
    numberCount: count,
  );

  test('should say a street held whole with its numbers', () {
    expect(
      heldPartWords(l10n, held(StreetPart.whole)),
      'Toute la rue · 58 numéros',
    );
    expect(
      holdingWords(l10n, held(StreetPart.whole, count: 1)),
      'Secteur 49 · toute la rue · 1 numéro',
    );
  });

  test('should say a street held in part by its part', () {
    final lilas = held(part(odd: range(1, 57), even: range(2, 30)));

    expect(heldPartWords(l10n, lilas), 'Impairs 1–57 · pairs 2–30');
    expect(holdingWords(l10n, lilas), 'Secteur 49 · impairs 1–57 · pairs 2–30');
  });

  test('should say why an action did not go through', () {
    expect(
      {
        for (final problem in OrganiseProblem.values)
          problem: organiseProblemWords(l10n, problem, target: fifty),
      },
      {
        OrganiseProblem.noNetwork:
            'Pas de réseau. Réessayez une fois connecté.',
        OrganiseProblem.notAllowed:
            'Vous n\'avez plus la permission « Rues » dans ce centre.',
        OrganiseProblem.serviceUnavailable:
            'La Base Adresse Nationale ne répond pas. Réessayez plus tard.',
        OrganiseProblem.gone:
            'La rue a changé entre-temps : la couverture est à jour.',
        OrganiseProblem.alreadyHeld:
            'Le secteur 50 a déjà cette rue : modifiez sa partie.',
      },
    );
  });

  test('should say a street held already changed when no secteur is '
      'named', () {
    expect(
      organiseProblemWords(l10n, OrganiseProblem.alreadyHeld),
      'La rue a changé entre-temps : la couverture est à jour.',
    );
  });
}
