// The year of a whole centre de secours (PLAN §5.10, §5.22): the year it
// moves from, only when all its secteurs work on the same one; whether it
// is ended; whether it may start the next one or reopen.
import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/sector/campaign_roll_over.dart';
import 'package:tournee_calendriers/domain/sector/campaign_state.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';

import '../../support/results.dart';

CampaignYear _year(int value) => valueOf(CampaignYear.create(value));

CampaignState _running(int year) =>
    CampaignState(year: _year(year), isEnded: false);

CampaignState _ended(int year) =>
    CampaignState(year: _year(year), isEnded: true);

void main() {
  group('commonCampaignOf', () {
    test('should give the year every secteur of the centre works on', () {
      expect(
        valueOf(commonCampaignOf([_year(2026), _year(2026), _year(2026)])),
        _year(2026),
      );
    });

    test('should give the year of a centre of one secteur', () {
      expect(valueOf(commonCampaignOf([_year(2025)])), _year(2025));
    });

    test('should refuse secteurs on different years', () {
      expect(
        failureOf(commonCampaignOf([_year(2026), _year(2025)])),
        CentreRollOverRefusal.mixedYears,
      );
    });

    test('should refuse a centre without secteur', () {
      expect(
        failureOf(commonCampaignOf(const [])),
        CentreRollOverRefusal.noSector,
      );
    });
  });

  group('centreCampaignOf', () {
    test('should be ended once every secteur of the centre is', () {
      expect(
        valueOf(centreCampaignOf([_ended(2026), _ended(2026)])),
        _ended(2026),
      );
    });

    test('should still run while one secteur is not ended', () {
      expect(
        valueOf(centreCampaignOf([_ended(2026), _running(2026)])),
        _running(2026),
      );
    });

    test('should refuse secteurs on different years', () {
      expect(
        failureOf(centreCampaignOf([_ended(2026), _running(2027)])),
        CentreRollOverRefusal.mixedYears,
      );
    });

    test('should refuse a centre without secteur', () {
      expect(
        failureOf(centreCampaignOf(const [])),
        CentreRollOverRefusal.noSector,
      );
    });
  });

  group('refusalToStart', () {
    test('should let a centre whose year is ended start the next one', () {
      expect(refusalToStart([_ended(2026), _ended(2026)], _year(2027)), isNull);
    });

    test('should let it start any later year', () {
      expect(refusalToStart([_ended(2026)], _year(2028)), isNull);
    });

    test('should refuse while one secteur is not ended', () {
      expect(
        refusalToStart([_ended(2026), _running(2026)], _year(2027)),
        CentreStartRefusal.notEnded,
      );
    });

    test('should leave out the secteurs already on the new year, which '
        'run', () {
      expect(
        refusalToStart([_running(2027), _ended(2026)], _year(2027)),
        isNull,
      );
    });

    test('should still want the others ended', () {
      expect(
        refusalToStart([_running(2027), _running(2026)], _year(2027)),
        CentreStartRefusal.notEnded,
      );
    });

    test('should let it finish once every secteur is on the new year', () {
      expect(
        refusalToStart([_running(2027), _running(2027)], _year(2027)),
        isNull,
      );
    });

    test('should refuse secteurs left on different years', () {
      expect(
        refusalToStart([
          _ended(2025),
          _ended(2026),
          _running(2027),
        ], _year(2027)),
        CentreStartRefusal.mixedYears,
      );
    });

    test('should refuse a year before the centre\'s', () {
      expect(
        refusalToStart([_ended(2026)], _year(2025)),
        CentreStartRefusal.notLater,
      );
    });

    test('should refuse a centre without secteur', () {
      expect(
        refusalToStart(const [], _year(2027)),
        CentreStartRefusal.noSector,
      );
    });
  });

  group('refusalToEnd', () {
    test('should let a centre end the year it works on', () {
      expect(
        refusalToEnd([_running(2026), _running(2026)], _year(2026)),
        isNull,
      );
    });

    test('should let it end the rest of a year ended in part', () {
      expect(refusalToEnd([_ended(2026), _running(2026)], _year(2026)), isNull);
    });

    test('should refuse another year than the centre\'s', () {
      expect(
        refusalToEnd([_running(2027)], _year(2026)),
        CentreEndRefusal.otherYear,
      );
      expect(
        refusalToEnd([_running(2026)], _year(2027)),
        CentreEndRefusal.otherYear,
      );
    });

    test('should refuse secteurs on different years', () {
      expect(
        refusalToEnd([_ended(2026), _running(2027)], _year(2026)),
        CentreEndRefusal.mixedYears,
      );
    });

    test('should refuse a centre without secteur', () {
      expect(refusalToEnd(const [], _year(2026)), CentreEndRefusal.noSector);
    });
  });

  group('refusalToReopen', () {
    test('should let the year the centre ended be reopened', () {
      expect(
        refusalToReopen([_ended(2026), _ended(2026)], _year(2026)),
        isNull,
      );
    });

    test('should let it be reopened when only some secteurs had it '
        'ended', () {
      expect(
        refusalToReopen([_running(2026), _ended(2026)], _year(2026)),
        isNull,
      );
    });

    test('should refuse a year no secteur has ended', () {
      expect(
        refusalToReopen([_running(2026), _running(2026)], _year(2026)),
        CentreReopenRefusal.notEnded,
      );
    });

    test('should refuse a year the centre does not work on', () {
      expect(
        refusalToReopen([_ended(2025)], _year(2026)),
        CentreReopenRefusal.notEnded,
      );
    });

    test('should refuse once a secteur is on a later year', () {
      expect(
        refusalToReopen([_ended(2026), _running(2027)], _year(2026)),
        CentreReopenRefusal.nextYearStarted,
      );
    });

    test('should refuse a centre without secteur', () {
      expect(
        refusalToReopen(const [], _year(2026)),
        CentreReopenRefusal.noSector,
      );
    });
  });
}
