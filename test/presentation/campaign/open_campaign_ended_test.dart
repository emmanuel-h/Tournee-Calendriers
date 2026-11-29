import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/sector/my_sectors.dart';
import 'package:tournee_calendriers/presentation/campaign/open_campaign_ended.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';

import '../../domain/sector/my_sectors_fixtures.dart';
import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_sector_directory.dart';
import '../../support/results.dart';

void main() {
  late FakeSectorDirectory directory;
  late FakeMySectorsStore store;

  ProviderContainer phone() {
    final container = ProviderContainer(
      overrides: [
        sectorDirectoryProvider.overrideWithValue(directory),
        mySectorsStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
    // `listen` keeps the auto-disposed provider alive, as a screen does.
    container.listen(openCampaignEndedProvider, (_, _) {});
    return container;
  }

  setUp(() {
    directory = FakeSectorDirectory();
    store = FakeMySectorsStore(
      valueOf(MySectors.none.remember(sector49).open(sector49.id)),
    );
  });

  test('should know nothing until the campaign is heard', () {
    expect(phone().read(openCampaignEndedProvider).value, isNull);
  });

  test('should follow the campaign the open secteur works on', () async {
    final container = phone();
    await pumpEventQueue();

    directory.hearCampaignEnded(sector49.id, campaign2026, true);
    await pumpEventQueue();
    expect(container.read(openCampaignEndedProvider).value, isTrue);
    expect(directory.endsWatched, [(sector49.id, campaign2026)]);

    directory.hearCampaignEnded(sector49.id, campaign2026, false);
    await pumpEventQueue();
    expect(container.read(openCampaignEndedProvider).value, isFalse);
  });

  test('should follow the new year once the phone moves to it', () async {
    final container = phone();
    await pumpEventQueue();
    directory.hearCampaignEnded(sector49.id, campaign2026, true);
    await pumpEventQueue();

    await store.save(
      store.mySectors.remember(sector49.followedTo(campaign2027)!),
    );
    await pumpEventQueue();
    directory.hearCampaignEnded(sector49.id, campaign2027, false);
    await pumpEventQueue();

    expect(container.read(openCampaignEndedProvider).value, isFalse);
    expect(directory.endsWatched.last, (sector49.id, campaign2027));
    expect(directory.isHearingEnd(sector49.id, campaign2026), isFalse);
  });

  test('should say not ended when no secteur is open', () async {
    store = FakeMySectorsStore();
    final container = phone();
    await pumpEventQueue();

    expect(container.read(openCampaignEndedProvider).value, isFalse);
    expect(directory.endsWatched, isEmpty);
  });
}
