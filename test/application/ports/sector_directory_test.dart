import 'package:test/test.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/campaign_state.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/commune.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/results.dart';

void main() {
  JoinPreview preview({
    String code = 'K7P2QX',
    String id = 't49',
    int number = 49,
    String centre = 'CS Villefranche',
    int campaign = 2026,
  }) => JoinPreview(
    code: codeOf(code),
    sectorId: SectorId(id),
    number: valueOf(SectorNumber.create(number)),
    centre: valueOf(RescueCentre.create(centre)),
    campaign: valueOf(CampaignYear.create(campaign)),
  );

  test('should keep what the join screen shows', () {
    final made = preview();

    expect(made.code, firstCode);
    expect(made.sectorId, sectorId);
    expect(made.number, number49);
    expect(made.centre, csVillefranche);
    expect(made.campaign, campaign2026);
  });

  test('should be equal when every field is equal', () {
    expect(preview(), preview());
    expect(preview().hashCode, preview().hashCode);
  });

  test('should differ when any field differs', () {
    expect(preview(), isNot(preview(code: '234567')));
    expect(preview(), isNot(preview(id: 't50')));
    expect(preview(), isNot(preview(number: 50)));
    expect(preview(), isNot(preview(centre: 'CIS Villefranche')));
    expect(preview(), isNot(preview(campaign: 2027)));
  });

  test('should name the secteur when printed', () {
    expect(
      '${preview()}',
      'JoinPreview(K7P-2QX, t49, 49, CS Villefranche, 2026)',
    );
  });

  group('SectorOverview', () {
    SectorOverview overview({
      String id = 't12',
      int number = 12,
      String centre = 'CS Villefranche',
      int campaign = 2026,
      int members = 3,
      int requests = 1,
      bool callerIsActive = true,
      bool ended = true,
      List<Commune> communes = const [],
    }) => SectorOverview(
      id: SectorId(id),
      number: valueOf(SectorNumber.create(number)),
      centre: valueOf(RescueCentre.create(centre)),
      campaign: valueOf(CampaignYear.create(campaign)),
      activeMembers: members,
      pendingRequests: requests,
      callerIsActive: callerIsActive,
      campaignEnded: ended,
      communes: communes,
    );

    test('should keep what « Tous les secteurs » shows of a secteur', () {
      final made = overview();

      expect(made.id, SectorId('t12'));
      expect(made.number.value, 12);
      expect(made.centre, csVillefranche);
      expect(made.campaign, campaign2026);
      expect(made.activeMembers, 3);
      expect(made.pendingRequests, 1);
      expect(made.callerIsActive, isTrue);
      expect(made.campaignEnded, isTrue);
      expect(
        made.campaignState,
        CampaignState(year: campaign2026, isEnded: true),
      );
    });

    test('should take the year as running unless told it is ended', () {
      final running = SectorOverview(
        id: SectorId('t12'),
        number: valueOf(SectorNumber.create(12)),
        centre: csVillefranche,
        campaign: campaign2026,
        activeMembers: 3,
        pendingRequests: 1,
        callerIsActive: true,
      );

      expect(running.campaignEnded, isFalse);
      expect(running.communes, isEmpty);
    });

    test('should keep the communes it covers, in their order', () {
      final made = overview(
        communes: [gleizeCommune.commune, villefrancheCommune.commune],
      );

      expect(made.communes, [
        gleizeCommune.commune,
        villefrancheCommune.commune,
      ]);
    });

    test('should be equal when every field is equal', () {
      expect(overview(), overview());
      expect(overview().hashCode, overview().hashCode);
    });

    test('should differ when any field differs', () {
      expect(overview(), isNot(overview(id: 't13')));
      expect(overview(), isNot(overview(number: 13)));
      expect(overview(), isNot(overview(centre: 'CIS Villefranche')));
      expect(overview(), isNot(overview(campaign: 2027)));
      expect(overview(), isNot(overview(ended: false)));
      expect(overview(), isNot(overview(members: 4)));
      expect(overview(), isNot(overview(requests: 2)));
      expect(overview(), isNot(overview(callerIsActive: false)));
      expect(
        overview(),
        isNot(overview(communes: [villefrancheCommune.commune])),
      );
    });

    test('should name the secteur and its team when printed', () {
      expect(
        '${overview()}',
        'SectorOverview(t12, 12, CS Villefranche, 2026 ended, 3 active, '
            '1 pending, caller in)',
      );
      expect(
        '${overview(callerIsActive: false, ended: false)}',
        'SectorOverview(t12, 12, CS Villefranche, 2026, 3 active, '
            '1 pending, caller out)',
      );
      expect(
        '${overview(communes: [villefrancheCommune.commune, gleizeCommune.commune])}',
        'SectorOverview(t12, 12, CS Villefranche, 2026 ended, 3 active, '
            '1 pending, caller in, 69264 69092)',
      );
    });
  });
}
