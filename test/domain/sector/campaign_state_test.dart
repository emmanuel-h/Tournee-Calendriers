import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/sector/campaign_state.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';

import '../../support/results.dart';

CampaignYear _year(int value) => valueOf(CampaignYear.create(value));

void main() {
  test('should hold its year and whether it is ended', () {
    final state = CampaignState(year: _year(2026), isEnded: true);

    expect(state.year, _year(2026));
    expect(state.isEnded, isTrue);
  });

  test('should equal another with the same year and end', () {
    final ended = CampaignState(year: _year(2026), isEnded: true);

    expect(ended, CampaignState(year: _year(2026), isEnded: true));
    expect(
      ended.hashCode,
      CampaignState(year: _year(2026), isEnded: true).hashCode,
    );
    expect(ended, isNot(CampaignState(year: _year(2026), isEnded: false)));
    expect(ended, isNot(CampaignState(year: _year(2027), isEnded: true)));
  });

  test('should tell its year, and when it is ended', () {
    expect(
      CampaignState(year: _year(2026), isEnded: true).toString(),
      'CampaignState(2026, ended)',
    );
    expect(
      CampaignState(year: _year(2027), isEnded: false).toString(),
      'CampaignState(2027)',
    );
  });

  group('isStreetSetupOpen', () {
    test('should open the setup to everyone who prepares while the year '
        'runs', () {
      expect(
        isStreetSetupOpen(campaignEnded: false, holdsStreets: false),
        isTrue,
      );
      expect(
        isStreetSetupOpen(campaignEnded: false, holdsStreets: true),
        isTrue,
      );
    });

    test('should keep it to the admins with « Rues » once the year is '
        'ended', () {
      expect(
        isStreetSetupOpen(campaignEnded: true, holdsStreets: true),
        isTrue,
      );
      expect(
        isStreetSetupOpen(campaignEnded: true, holdsStreets: false),
        isFalse,
      );
    });
  });
}
