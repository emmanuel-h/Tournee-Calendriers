import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/campaign_document_mapper.dart';

import '../../../domain/sector/my_sectors_fixtures.dart';
import '../../../domain/sector/sector_fixtures.dart' show campaign2026, samId;
import '../../../support/results.dart';

void main() {
  group('nextCampaignDocument', () {
    test('should name the year it is copied from, started at the server\'s '
        'time', () {
      final doc = nextCampaignDocument(from: campaign2026);

      expect(doc.keys, unorderedEquals(['startedAt', 'previousYear']));
      expect(doc['previousYear'], 2026);
      expect(doc['startedAt'], FieldValue.serverTimestamp());
    });
  });

  group('campaignYearOf', () {
    test('should read the year a campaign document is named after', () {
      expect(campaignYearOf('2027'), campaign2027);
    });

    test('should read nothing of an id that is not a year in range', () {
      expect(campaignYearOf('next'), isNull);
      expect(campaignYearOf('1999'), isNull);
      expect(campaignYearOf(''), isNull);
    });
  });

  group('currentCampaignOf', () {
    test('should read the year a secteur works on', () {
      expect(
        currentCampaignOf({'number': 49, 'currentCampaign': 2027}),
        campaign2027,
      );
    });

    test('should read nothing of a missing secteur, or a year that is not '
        'one', () {
      expect(currentCampaignOf(null), isNull);
      expect(currentCampaignOf({'number': 49}), isNull);
      expect(currentCampaignOf({'currentCampaign': '2027'}), isNull);
      expect(currentCampaignOf({'currentCampaign': 2100}), isNull);
    });
  });

  test('should move the secteur and its join preview to the year', () {
    expect(campaignSwitchFields(campaign2027), {'currentCampaign': 2027});
    expect(previewCampaignFields(campaign2027), {'campaign': 2027});
  });

  group('the end of a campaign', () {
    test('should record who ended it, at the server\'s time', () {
      expect(campaignEndFields(samId), {
        'endedAt': FieldValue.serverTimestamp(),
        'endedBy': 'uid-sam',
      });
    });

    test('should remove both marks when it is reopened', () {
      expect(campaignReopenFields(), {
        'endedAt': FieldValue.delete(),
        'endedBy': FieldValue.delete(),
      });
    });

    test('should read a campaign holding its end as ended', () {
      expect(
        isCampaignEndedIn({
          'startedAt': Timestamp(1, 0),
          'previousYear': null,
          'endedAt': Timestamp(2, 0),
          'endedBy': 'uid-sam',
        }),
        isTrue,
      );
    });

    test('should read a campaign without its end, or of before #176, as '
        'running', () {
      expect(
        isCampaignEndedIn({'startedAt': Timestamp(1, 0), 'previousYear': null}),
        isFalse,
      );
      expect(isCampaignEndedIn({'endedAt': null}), isFalse);
    });
  });

  group('campaignEndIn', () {
    test('should read who ended the campaign and when', () {
      final end = campaignEndIn({
        'previousYear': 2025,
        'endedAt': Timestamp.fromDate(DateTime.utc(2027, 1, 15, 9)),
        'endedBy': 'uid-sam',
      })!;

      expect(end.by, samId);
      expect(end.at, DateTime.utc(2027, 1, 15, 9));
    });

    test('should read no end of a campaign running, or missing either '
        'mark', () {
      expect(campaignEndIn(null), isNull);
      expect(campaignEndIn({'previousYear': 2025}), isNull);
      expect(campaignEndIn({'endedAt': Timestamp(2, 0)}), isNull);
      expect(campaignEndIn({'endedBy': 'uid-sam'}), isNull);
      expect(
        campaignEndIn({'endedAt': 'yesterday', 'endedBy': 'uid-sam'}),
        isNull,
      );
    });
  });

  group('enderNameFrom', () {
    final lea = valueOf(MemberName.create('Léa'));

    test('should take the admin\'s name first', () {
      expect(
        enderNameFrom(admin: {'name': 'Léa'}, member: {'displayName': 'Paul'}),
        lea,
      );
    });

    test('should take the name in the secteur when the admin has none the '
        'app takes', () {
      expect(enderNameFrom(member: {'displayName': 'Léa'}), lea);
      expect(
        enderNameFrom(admin: {'name': '   '}, member: {'displayName': 'Léa'}),
        lea,
      );
      expect(
        enderNameFrom(admin: {'name': 3}, member: {'displayName': 'Léa'}),
        lea,
      );
    });

    test('should name nobody when neither holds a name', () {
      expect(enderNameFrom(), isNull);
      expect(enderNameFrom(admin: const {}, member: const {}), isNull);
      expect(enderNameFrom(member: {'displayName': ''}), isNull);
    });
  });
}
