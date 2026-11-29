// The values the CS page reads of a secteur's campaign (PLAN §5.22).
import 'package:test/test.dart';
import 'package:tournee_calendriers/application/ports/campaign_store.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';

import '../../support/results.dart';

final _lea = valueOf(MemberName.create('Léa'));
final _paul = valueOf(MemberName.create('Paul'));
final _jan15 = DateTime.utc(2027, 1, 15, 9);

void main() {
  group('CampaignEnd', () {
    test('should hold when and by whom', () {
      final end = CampaignEnd(at: _jan15, by: _lea);

      expect(end.at, _jan15);
      expect(end.by, _lea);
      expect(CampaignEnd(at: _jan15).by, isNull);
    });

    test('should equal another of the same time and name only', () {
      final end = CampaignEnd(at: _jan15, by: _lea);

      expect(end, CampaignEnd(at: _jan15, by: _lea));
      expect(end.hashCode, CampaignEnd(at: _jan15, by: _lea).hashCode);
      expect(end, isNot(CampaignEnd(at: _jan15, by: _paul)));
      expect(end, isNot(CampaignEnd(at: _jan15)));
      expect(
        end,
        isNot(CampaignEnd(at: _jan15.add(const Duration(hours: 1)), by: _lea)),
      );
    });

    test('should tell when and by whom', () {
      expect(
        CampaignEnd(at: _jan15, by: _lea).toString(),
        'CampaignEnd(2027-01-15 09:00:00.000Z, Léa)',
      );
      expect(
        CampaignEnd(at: _jan15).toString(),
        'CampaignEnd(2027-01-15 09:00:00.000Z, -)',
      );
    });
  });

  group('CampaignFacts', () {
    test('should hold its tournées and its end', () {
      final facts = CampaignFacts(
        validatedRounds: 14,
        end: CampaignEnd(at: _jan15, by: _lea),
      );

      expect(facts.validatedRounds, 14);
      expect(facts.end, CampaignEnd(at: _jan15, by: _lea));
      expect(const CampaignFacts(validatedRounds: 3).end, isNull);
    });

    test('should equal other facts of the same values only', () {
      final facts = CampaignFacts(
        validatedRounds: 14,
        end: CampaignEnd(at: _jan15),
      );

      expect(
        facts,
        CampaignFacts(validatedRounds: 14, end: CampaignEnd(at: _jan15)),
      );
      expect(
        facts.hashCode,
        CampaignFacts(
          validatedRounds: 14,
          end: CampaignEnd(at: _jan15),
        ).hashCode,
      );
      expect(
        facts,
        isNot(CampaignFacts(validatedRounds: 13, end: CampaignEnd(at: _jan15))),
      );
      expect(facts, isNot(const CampaignFacts(validatedRounds: 14)));
    });

    test('should tell its tournées and its end', () {
      expect(
        const CampaignFacts(validatedRounds: 14).toString(),
        'CampaignFacts(14 rounds, null)',
      );
    });
  });
}
