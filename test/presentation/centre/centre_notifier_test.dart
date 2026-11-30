// The CS page (PLAN §5.22): a centre de secours read from the server, its
// year ended, started or reopened by an admin with « Campagne ».
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test/test.dart';
import 'package:tournee_calendriers/application/ports/campaign_store.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/member.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/my_sectors.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/street/setup_tally.dart';
import 'package:tournee_calendriers/presentation/centre/centre_notifier.dart';
import 'package:tournee_calendriers/presentation/centre/centre_state.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';

import '../../application/use_cases/street_fixtures.dart';
import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_admin_status.dart';
import '../../support/fakes/fake_campaign_store.dart';
import '../../support/fakes/fake_member_account.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/results.dart';

CampaignYear _year(int value) => valueOf(CampaignYear.create(value));

/// Secteur [number] of the CS Villefranche on [year], ended or not.
SectorOverview _overview(
  String id,
  int number, {
  int year = 2026,
  bool ended = false,
  int members = 3,
}) => SectorOverview(
  id: SectorId(id),
  number: valueOf(SectorNumber.create(number)),
  centre: csVillefranche,
  campaign: _year(year),
  activeMembers: members,
  pendingRequests: 0,
  callerIsActive: false,
  campaignEnded: ended,
);

final _t49 = SectorId('t49');
final _t12 = SectorId('t12');
final _jan15 = DateTime.utc(2027, 1, 15, 9);

void main() {
  late FakeSectorDirectory directory;
  late FakeMemberAccount account;
  late FakeCampaignStore campaigns;
  late FakeMySectorsStore store;
  late FakeAdminStatus admins;

  ProviderContainer open() {
    final container = ProviderContainer(
      overrides: [
        sectorDirectoryProvider.overrideWithValue(directory),
        memberAccountProvider.overrideWithValue(account),
        campaignStoreProvider.overrideWithValue(campaigns),
        mySectorsStoreProvider.overrideWithValue(store),
        adminStatusProvider.overrideWithValue(admins),
      ],
    );
    addTearDown(container.dispose);
    // Kept alive as the screen keeps it while it shows.
    container.listen(centreProvider(csVillefranche), (_, _) {});
    return container;
  }

  CentreState stateOf(ProviderContainer container) =>
      container.read(centreProvider(csVillefranche));

  CentreShown shownOf(ProviderContainer container) =>
      stateOf(container) as CentreShown;

  CentreNotifier notifierOf(ProviderContainer container) =>
      container.read(centreProvider(csVillefranche).notifier);

  /// The page read, the grants known.
  Future<ProviderContainer> shown() async {
    final container = open();
    await pumpEventQueue();
    return container;
  }

  setUp(() {
    directory = FakeSectorDirectory()
      ..overviews = [
        _overview('t49', 49, members: 5),
        _overview('t12', 12, members: 0),
      ];
    account = FakeMemberAccount(signedInMember: samId);
    campaigns = FakeCampaignStore()
      ..streets[(_t49, _year(2026))] = [lilas]
      ..facts[(_t49, _year(2026))] = const CampaignFacts(validatedRounds: 9)
      ..facts[(_t12, _year(2026))] = const CampaignFacts(validatedRounds: 5);
    store = FakeMySectorsStore(MySectors.none);
    admins = FakeAdminStatus(phoneGrants: allInVillefranche);
  });

  /// The year ended in both secteurs, by Sam on 15 January.
  void endedBySam() {
    directory.overviews = [
      _overview('t49', 49, ended: true, members: 5),
      _overview('t12', 12, ended: true, members: 0),
    ];
    campaigns.facts[(_t12, _year(2026))] = CampaignFacts(
      validatedRounds: 5,
      end: CampaignEnd(at: _jan15, by: valueOf(MemberName.create('Sam'))),
    );
  }

  test('should be loading until the server answers', () {
    expect(stateOf(open()), const CentreLoading());
  });

  test('should show the centre, its year running and its secteurs by '
      'number', () async {
    final page = shownOf(await shown());

    expect(page.name, 'CS Villefranche');
    expect(page.sectors, [
      CentreSectorRow(id: _t12, number: 12, members: 0, streets: 0),
      CentreSectorRow(id: _t49, number: 49, members: 5, streets: 1),
    ]);
    expect(page.canCreateSector, isTrue);
    expect(page.run, const CentreIdle());
    expect(
      page.card,
      CampaignCard(
        year: _year(2026),
        ended: false,
        validatedRounds: 14,
        setup: const SetupTally(streets: 1, numbers: 3, buildings: 1),
        canEnd: true,
      ),
    );
  });

  test('should show the year ended, by whom and when, with « Démarrer » '
      'and « Rouvrir »', () async {
    endedBySam();

    final card = shownOf(await shown()).card!;

    expect(card.ended, isTrue);
    expect(card.endedBy, 'Sam');
    expect(card.endedAt, _jan15.toLocal());
    expect(card.nextYear, _year(2027));
    expect(card.canEnd, isFalse);
    expect(card.canStart, isTrue);
    expect(card.canReopen, isTrue);
  });

  test('should offer no action on the year without « Campagne », nor '
      '« + Nouveau secteur » without « Secteurs »', () async {
    endedBySam();
    admins = FakeAdminStatus(
      phoneGrants: grantsInVillefranche({Permission.teams}),
    );

    final page = shownOf(await shown());

    expect(page.canCreateSector, isFalse);
    expect(page.showsCoverage, isFalse);
    expect(page.card!.canStart, isFalse);
    expect(page.card!.canReopen, isFalse);
    expect(page.card!.ended, isTrue);
  });

  test('should offer no « Terminer » without « Campagne »', () async {
    admins = FakeAdminStatus(
      phoneGrants: grantsInVillefranche({Permission.sectors}),
    );

    final page = shownOf(await shown());

    expect(page.card!.canEnd, isFalse);
    expect(page.canCreateSector, isTrue);
  });

  test('should show COUVERTURE with « Rues » in the CS', () async {
    admins = FakeAdminStatus(
      phoneGrants: grantsInVillefranche({Permission.streets}),
    );

    expect(shownOf(await shown()).showsCoverage, isTrue);
  });

  test('should show no COUVERTURE in a centre without secteur', () async {
    directory.overviews = [];

    expect(shownOf(await shown()).showsCoverage, isFalse);
  });

  test('should offer no « Rouvrir » once a start is cut off, only '
      '« Démarrer » to finish it', () async {
    directory.overviews = [
      _overview('t49', 49, ended: true),
      _overview('t12', 12, year: 2027),
    ];

    final card = shownOf(await shown()).card!;

    expect(card.year, _year(2026));
    expect(card.nextYear, _year(2027));
    expect(card.canStart, isTrue);
    expect(card.canReopen, isFalse);
  });

  test('should offer no « Démarrer » after the last year the app '
      'takes', () async {
    directory.overviews = [
      _overview('t49', 49, year: CampaignYear.last, ended: true),
    ];

    final card = shownOf(await shown()).card!;

    expect(card.nextYear, isNull);
    expect(card.canStart, isFalse);
  });

  test('should show a centre without secteur with no year', () async {
    directory.overviews = const [];

    final page = shownOf(await shown());

    expect(page.card, isNull);
    expect(page.sectors, isEmpty);
  });

  test('should show the actions again when the grants change, without '
      'asking the server', () async {
    final container = await shown();
    final asked = directory.allAsked.length;

    admins.phoneGrants = grantsInVillefranche({Permission.teams});
    await pumpEventQueue();

    expect(shownOf(container).card!.canEnd, isFalse);
    expect(shownOf(container).canCreateSector, isFalse);
    expect(directory.allAsked, hasLength(asked));
  });

  test('should say when the server cannot be reached, then try '
      'again', () async {
    directory.offline = true;
    final container = await shown();

    expect(stateOf(container), const CentreOffline());

    directory.offline = false;
    final retrying = notifierOf(container).retry();
    expect(stateOf(container), const CentreLoading());
    await retrying;

    expect(stateOf(container), isA<CentreShown>());
  });

  test('should say when the server says the phone is no longer an '
      'admin\'s', () async {
    directory.notAdmin = true;

    expect(stateOf(await shown()), const CentreNotAdmin());
  });

  test('should drop the answer once the screen has closed', () async {
    account = FakeMemberAccount(nextMember: samId)..gate = Completer<void>();
    final container = open();
    await pumpEventQueue();

    container.dispose();
    account.gate.complete();
    await pumpEventQueue();

    expect(directory.allAsked, [samId]);
  });

  group('end', () {
    test('should end the year of every secteur, in progress meanwhile, then '
        'show the page again', () async {
      final container = await shown();

      final ending = notifierOf(container).end();
      expect(shownOf(container).run, const CentreRunning(CentreAction.end));
      await ending;

      expect(
        campaigns.steps,
        containsAllInOrder([
          'end t49 2026 by uid-sam',
          'end t12 2026 by uid-sam',
        ]),
      );
      // Read for the page, for the action, for the page again.
      expect(directory.allAsked, hasLength(3));
      expect(shownOf(container).run, const CentreIdle());
    });

    test('should do nothing without « Campagne »', () async {
      admins = FakeAdminStatus(
        phoneGrants: grantsInVillefranche({Permission.teams}),
      );
      final container = await shown();
      campaigns.steps.clear();

      await notifierOf(container).end();

      expect(campaigns.steps, isEmpty);
    });

    test('should say no network, the page kept', () async {
      final container = await shown();
      campaigns.failures['end t12 2026 by uid-sam'] = CampaignFailure.noNetwork;

      await notifierOf(container).end();

      expect(
        shownOf(container).run,
        const CentreFailed(CentreAction.end, CentreActionFailure.noNetwork),
      );
      expect(shownOf(container).card!.ended, isFalse);
    });

    test('should say the phone may no longer do it', () async {
      final container = await shown();
      campaigns.failures['end t12 2026 by uid-sam'] = CampaignFailure.notAdmin;

      await notifierOf(container).end();

      expect(
        shownOf(container).run,
        const CentreFailed(CentreAction.end, CentreActionFailure.notAllowed),
      );
    });

    test('should show the page as it is now when the year moved '
        'meanwhile', () async {
      final container = await shown();
      directory.overviews = [_overview('t49', 49, year: 2027)];

      await notifierOf(container).end();

      final page = shownOf(container);
      expect(
        page.run,
        const CentreFailed(
          CentreAction.end,
          CentreActionFailure.changedMeanwhile,
        ),
      );
      expect(page.card!.year, _year(2027));
    });

    test('should take one action at a time', () async {
      final container = await shown();
      account.gate = Completer<void>();
      final ending = notifierOf(container).end();
      campaigns.steps.clear();

      await notifierOf(container).end();
      account.gate.complete();
      await ending;

      expect(
        campaigns.steps.where((step) => step.startsWith('end ')),
        hasLength(2),
      );
    });

    test('should drop the answer once the screen has closed', () async {
      final container = await shown();
      account.gate = Completer<void>();
      final ending = notifierOf(container).end();

      container.dispose();
      account.gate.complete();
      await ending;

      expect(campaigns.steps, contains('end t49 2026 by uid-sam'));
    });
  });

  group('start', () {
    setUp(endedBySam);

    test('should move every secteur to the next year, then show the page '
        'again', () async {
      final container = await shown();

      final starting = notifierOf(container).start();
      expect(shownOf(container).run, const CentreRunning(CentreAction.start));
      await starting;

      expect(
        campaigns.steps,
        containsAll(['switchTo t12 2027', 'switchTo t49 2027']),
      );
      expect(directory.allAsked, hasLength(3));
      expect(shownOf(container).run, const CentreIdle());
    });

    test('should do nothing while the year runs', () async {
      directory.overviews = [_overview('t49', 49)];
      final container = await shown();
      campaigns.steps.clear();

      await notifierOf(container).start();

      expect(campaigns.steps, isEmpty);
    });

    test('should say no network', () async {
      final container = await shown();
      campaigns.failures['switchTo t12 2027'] = CampaignFailure.noNetwork;

      await notifierOf(container).start();

      expect(
        shownOf(container).run,
        const CentreFailed(CentreAction.start, CentreActionFailure.noNetwork),
      );
    });

    test('should say the phone may no longer do it', () async {
      final container = await shown();
      campaigns.failures['switchTo t12 2027'] = CampaignFailure.notAdmin;

      await notifierOf(container).start();

      expect(
        shownOf(container).run,
        const CentreFailed(CentreAction.start, CentreActionFailure.notAllowed),
      );
    });

    test('should show the page as it is now when the year was reopened '
        'meanwhile', () async {
      final container = await shown();
      directory.overviews = [_overview('t49', 49)];

      await notifierOf(container).start();

      final page = shownOf(container);
      expect(
        page.run,
        const CentreFailed(
          CentreAction.start,
          CentreActionFailure.changedMeanwhile,
        ),
      );
      expect(page.card!.ended, isFalse);
    });
  });

  group('reopen', () {
    setUp(endedBySam);

    test('should reopen the year of every secteur, then show the page '
        'again', () async {
      final container = await shown();

      final reopening = notifierOf(container).reopen();
      expect(shownOf(container).run, const CentreRunning(CentreAction.reopen));
      await reopening;

      expect(
        campaigns.steps,
        containsAll(['reopen t12 2026', 'reopen t49 2026']),
      );
      expect(directory.allAsked, hasLength(3));
      expect(shownOf(container).run, const CentreIdle());
    });

    test('should do nothing once the next year started', () async {
      directory.overviews = [
        _overview('t49', 49, ended: true),
        _overview('t12', 12, year: 2027),
      ];
      final container = await shown();
      campaigns.steps.clear();

      await notifierOf(container).reopen();

      expect(campaigns.steps, isEmpty);
    });

    test('should say no network', () async {
      final container = await shown();
      campaigns.failures['reopen t12 2026'] = CampaignFailure.noNetwork;

      await notifierOf(container).reopen();

      expect(
        shownOf(container).run,
        const CentreFailed(CentreAction.reopen, CentreActionFailure.noNetwork),
      );
    });

    test('should say the phone may no longer do it', () async {
      final container = await shown();
      campaigns.failures['reopen t12 2026'] = CampaignFailure.notAdmin;

      await notifierOf(container).reopen();

      expect(
        shownOf(container).run,
        const CentreFailed(CentreAction.reopen, CentreActionFailure.notAllowed),
      );
    });

    test('should show the page as it is now when the year was reopened '
        'meanwhile', () async {
      final container = await shown();
      directory.overviews = [_overview('t49', 49), _overview('t12', 12)];

      await notifierOf(container).reopen();

      expect(
        shownOf(container).run,
        const CentreFailed(
          CentreAction.reopen,
          CentreActionFailure.changedMeanwhile,
        ),
      );
      expect(shownOf(container).card!.ended, isFalse);
    });

    test('should show the page as it is now when the next year started '
        'meanwhile', () async {
      final container = await shown();
      directory.overviews = [_overview('t49', 49, year: 2027)];

      await notifierOf(container).reopen();

      expect(
        shownOf(container).run,
        const CentreFailed(
          CentreAction.reopen,
          CentreActionFailure.changedMeanwhile,
        ),
      );
    });
  });

  group('open', () {
    test('should open a secteur of the list as visited', () async {
      final container = await shown();

      await notifierOf(container).open(_t12);

      final mine = store.mySectors;
      expect(mine.current!.id, _t12);
      expect(mine.current!.status, MemberStatus.visiting);
    });

    test('should open nothing for a secteur not listed', () async {
      final container = await shown();

      await notifierOf(container).open(SectorId('t7'));

      expect(store.mySectors.current, isNull);
    });
  });

  group('the view state', () {
    test('should equal another of the same values only', () {
      CampaignCard card({int rounds = 14}) => CampaignCard(
        year: _year(2026),
        ended: false,
        validatedRounds: rounds,
        setup: SetupTally.none,
      );
      CentreShown page({
        bool create = true,
        bool coverage = true,
        CentreRun run = const CentreIdle(),
      }) => CentreShown(
        name: 'CS Villefranche',
        card: card(),
        sectors: [
          CentreSectorRow(id: _t49, number: 49, members: 5, streets: 38),
        ],
        canCreateSector: create,
        showsCoverage: coverage,
        run: run,
      );

      expect(page(), page());
      expect(page(), isNot(page(coverage: false)));
      expect(page().withRun(const CentreIdle()).showsCoverage, isTrue);
      expect(page().hashCode, page().hashCode);
      expect(page(), isNot(page(create: false)));
      expect(page(), isNot(page(run: const CentreRunning(CentreAction.end))));
      expect(card(), isNot(card(rounds: 13)));
      expect(card().hashCode, card().hashCode);
      expect(page().toString(), startsWith('CentreShown(CS Villefranche, '));
      expect(card().toString(), startsWith('CampaignCard(2026, 14 rounds'));
      expect(
        CentreSectorRow(
          id: _t49,
          number: 49,
          members: 5,
          streets: 38,
        ).toString(),
        'CentreSectorRow(t49, 49, 5 members, 38 streets)',
      );
      expect(
        CentreSectorRow(id: _t49, number: 49, members: 5, streets: 38).hashCode,
        CentreSectorRow(id: _t49, number: 49, members: 5, streets: 38).hashCode,
      );
    });

    test('should equal each simple state and run to itself only', () {
      expect(const CentreLoading(), const CentreLoading());
      expect(const CentreLoading().hashCode, const CentreLoading().hashCode);
      expect(const CentreOffline(), const CentreOffline());
      expect(const CentreOffline().hashCode, const CentreOffline().hashCode);
      expect(const CentreNotAdmin(), const CentreNotAdmin());
      expect(const CentreNotAdmin().hashCode, const CentreNotAdmin().hashCode);
      expect(const CentreLoading(), isNot(const CentreOffline()));
      expect(const CentreIdle().hashCode, const CentreIdle().hashCode);
      expect(
        const CentreRunning(CentreAction.end).hashCode,
        const CentreRunning(CentreAction.end).hashCode,
      );
      expect(
        const CentreRunning(CentreAction.end),
        isNot(const CentreRunning(CentreAction.start)),
      );
      expect(
        const CentreFailed(
          CentreAction.end,
          CentreActionFailure.noNetwork,
        ).hashCode,
        const CentreFailed(
          CentreAction.end,
          CentreActionFailure.noNetwork,
        ).hashCode,
      );
      expect(
        const CentreFailed(CentreAction.end, CentreActionFailure.noNetwork),
        isNot(
          const CentreFailed(CentreAction.end, CentreActionFailure.notAllowed),
        ),
      );
      expect(
        const CentreFailed(CentreAction.end, CentreActionFailure.noNetwork),
        isNot(
          const CentreFailed(CentreAction.start, CentreActionFailure.noNetwork),
        ),
      );
    });
  });
}
