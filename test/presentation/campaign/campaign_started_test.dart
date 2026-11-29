// « La campagne 2027 a commencé. », once, when the phone follows the open
// secteur to a new year (PLAN §5.10, RunNewYear mockup).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/my_sectors.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/presentation/campaign/campaign_started.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';

import '../../domain/sector/my_sectors_fixtures.dart';
import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/fakes/fake_sector_repository.dart';
import '../../support/results.dart';

void main() {
  late FakeMySectorsStore store;
  late List<CampaignStartedNotice?> told;

  ProviderContainer phone() {
    final container = ProviderContainer(
      overrides: [
        mySectorsStoreProvider.overrideWithValue(store),
        // « Mes secteurs » follows the team of the 12, not open.
        sectorRepositoryProvider.overrideWithValue(FakeSectorRepository()),
        sectorDirectoryProvider.overrideWithValue(FakeSectorDirectory()),
      ],
    );
    addTearDown(container.dispose);
    told = [];
    // `listen` keeps it alive and records each notice, as the app does.
    container.listen(campaignStartedProvider, (_, notice) => told.add(notice));
    return container;
  }

  setUp(() {
    store = FakeMySectorsStore(
      valueOf(
        MySectors.none.remember(sector49).remember(sector12).open(sector49.id),
      ),
    );
  });

  /// The phone keeps the secteur [id] on [year], as `FollowCampaign` does.
  Future<void> follow(String id, CampaignYear year) async {
    final mine = store.mySectors;
    await store.save(mine.remember(mine.find(SectorId(id))!.followedTo(year)!));
    await pumpEventQueue();
  }

  test('should tell nothing before the open secteur moves', () async {
    final container = phone();
    await pumpEventQueue();

    expect(container.read(campaignStartedProvider), isNull);
  });

  test('should tell once the open secteur moved to a later year', () async {
    final container = phone();
    await pumpEventQueue();

    await follow('t49', campaign2027);

    expect(
      container.read(campaignStartedProvider),
      CampaignStartedNotice(sector: sector49.id, year: 2027),
    );
    expect(told, [CampaignStartedNotice(sector: sector49.id, year: 2027)]);
  });

  test('should tell nothing when a secteur not open moves', () async {
    phone();
    await pumpEventQueue();

    await follow('t12', campaign2027);

    expect(told, isEmpty);
  });

  test('should tell nothing when another secteur opens', () async {
    final container = phone();
    await pumpEventQueue();
    await follow('t12', campaign2027);

    await container.read(openSectorProvider)(sector12.id);
    await pumpEventQueue();

    expect(told, isEmpty);
  });

  test('should tell nothing when the open secteur changes but not its '
      'year', () async {
    phone();
    await pumpEventQueue();

    await store.save(
      store.mySectors.remember(summaryOf('t49', 49, memberName: nameOf('Léa'))),
    );
    await pumpEventQueue();

    expect(told, isEmpty);
  });

  test('should tell nothing once no secteur is open', () async {
    final container = phone();
    await pumpEventQueue();

    await store.save(MySectors.none);
    await pumpEventQueue();

    expect(container.read(campaignStartedProvider), isNull);
  });

  test('should equal a notice of the same secteur and year only', () {
    final notice = CampaignStartedNotice(sector: sector49.id, year: 2027);

    expect(notice, CampaignStartedNotice(sector: sector49.id, year: 2027));
    expect(
      notice.hashCode,
      CampaignStartedNotice(sector: sector49.id, year: 2027).hashCode,
    );
    expect(
      notice,
      isNot(CampaignStartedNotice(sector: sector12.id, year: 2027)),
    );
    expect(
      notice,
      isNot(CampaignStartedNotice(sector: sector49.id, year: 2028)),
    );
    expect(notice.toString(), 'CampaignStartedNotice(t49, 2027)');
  });
}
