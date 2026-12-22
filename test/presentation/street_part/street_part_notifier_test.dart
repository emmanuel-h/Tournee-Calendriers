import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/map/part_drawing.dart';
import 'package:tournee_calendriers/domain/sector/my_sectors.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/street/house_numbers_input.dart';
import 'package:tournee_calendriers/domain/street/sector_part.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street/street_part_choice.dart';
import 'package:tournee_calendriers/domain/street/street_shape.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';
import 'package:tournee_calendriers/presentation/street_part/other_sectors.dart';
import 'package:tournee_calendriers/presentation/street_part/street_part_notifier.dart';
import 'package:tournee_calendriers/presentation/street_part/street_part_state.dart';

import '../../domain/sector/my_sectors_fixtures.dart';
import '../../support/fakes/fake_centre_streets.dart';
import '../../support/fakes/fake_my_sectors_store.dart';
import '../../support/fakes/fake_street_part_index.dart';
import '../../support/geo_fixtures.dart';
import '../../support/results.dart';
import '../../support/street_fixtures.dart';

// The Rue Nationale of Villefranche-sur-Saône, as on the StreetPart mockup
// but shorter: 1, 3, 5, 7 north of a road running east, 2, 4, 6 south.
final _road = StreetShape([
  [at(45.98, 4.7195), at(45.98, 4.7210)],
]);

StreetPartChoice _choice({
  StreetPart part = StreetPart.whole,
  StreetShape? road,
}) => StreetPartChoice.start(
  numbers: [
    for (var k = 0; k < 4; k++)
      PartNumber(n('${2 * k + 1}'), position: at(45.98005, 4.72 + k * 1e-4)),
    for (var k = 0; k < 3; k++)
      PartNumber(n('${2 * k + 2}'), position: at(45.97995, 4.72 + k * 1e-4)),
  ],
  road: road ?? _road,
  part: part,
);

void main() {
  late ProviderContainer container;
  late StreetPartRequest request;

  void open(StreetPartChoice choice) {
    container = ProviderContainer();
    addTearDown(container.dispose);
    request = StreetPartRequest(streetName: 'Rue Nationale', choice: choice);
    // Keeps the auto-disposed provider alive, as the screen does.
    container.listen(streetPartProvider(request), (_, _) {});
  }

  StreetPartView view() => container.read(streetPartProvider(request));
  StreetPartNotifier notifier() =>
      container.read(streetPartProvider(request).notifier);

  test('should show the street, its numbers and the part it starts from', () {
    open(
      _choice(
        part: part(odd: range(3, 5), even: SidePart.all),
      ),
    );

    final shown = view();
    expect(shown.streetName, 'Rue Nationale');
    expect(shown.lowest, 1);
    expect(shown.highest, 7);
    expect(shown.side, Sides.both);
    expect(shown.part, part(odd: range(3, 5), even: SidePart.all));
    expect(shown.keptCount, 5);
    expect(shown.numberCount, 7);
    expect(shown.drawing!.dots, hasLength(7));
    expect(shown.bounds, (from: 3, to: 5));
    expect(notifier().chosen, part(odd: range(3, 5), even: SidePart.all));
  });

  test('should show one side with its own marks', () {
    open(
      _choice(
        part: part(odd: range(3, 5), even: SidePart.all),
      ),
    );

    notifier().chooseSide(Sides.odd);

    expect(view().side, Sides.odd);
    expect(view().drawing!.first!.place, const MarkBetween(1, 3));
    expect(view().drawing!.last!.place, const MarkBetween(5, 7));
  });

  test('should work the part out again when a mark moves', () {
    open(_choice());
    notifier().chooseSide(Sides.odd);

    notifier().moveMark(PartMark.first, 2);

    expect(view().part, part(odd: range(5, 7), even: SidePart.all));
    expect(view().keptCount, 5);
    expect(notifier().chosen, part(odd: range(5, 7), even: SidePart.all));
  });

  test('should hold the whole side shown', () {
    open(
      _choice(
        part: part(odd: range(3, 5), even: SidePart.none),
      ),
    );
    notifier().chooseSide(Sides.odd);

    notifier().holdAll();

    expect(view().part, part(odd: SidePart.all, even: SidePart.none));
  });

  test('should hold nothing of the side shown', () {
    open(_choice());
    notifier().chooseSide(Sides.even);

    notifier().holdNothing();

    expect(view().part, part(odd: SidePart.all, even: SidePart.none));
  });

  test('should keep the numbers between the bounds typed', () {
    open(_choice(road: StreetShape.none));
    notifier().chooseSide(Sides.odd);

    notifier().typeBounds(from: ' 3 ', to: '5');

    expect(view().part, part(odd: range(3, 5), even: SidePart.all));
    expect(view().bounds, (from: 3, to: 5));
  });

  test('should take a blank or unreadable bound as the end of the side', () {
    open(_choice());
    notifier().chooseSide(Sides.odd);

    notifier().typeBounds(from: '', to: '5');
    expect(view().part, part(odd: range(1, 5), even: SidePart.all));

    notifier().typeBounds(from: '3', to: '99999999999999999999999');
    expect(view().part, part(odd: range(3, 7), even: SidePart.all));
  });

  group('other secteurs', () {
    final nationale = BanStreetId('69264_0001');
    SectorPart other(int sector, String centre, StreetPart held) => SectorPart(
      sector: valueOf(SectorNumber.create(sector)),
      centre: valueOf(RescueCentre.create(centre)),
      part: held,
    );
    late FakeStreetPartIndex index;

    /// Opens the screen on [choice] of the BAN street [banId], the 49 of
    /// the CS Villefranche open.
    void openFromBan(StreetPartChoice choice, {BanStreetId? banId}) {
      container = ProviderContainer(
        overrides: [
          streetPartIndexProvider.overrideWithValue(index),
          mySectorsStoreProvider.overrideWithValue(
            FakeMySectorsStore(
              valueOf(MySectors.none.remember(sector49).open(sector49.id)),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      request = StreetPartRequest(
        streetName: 'Rue Nationale',
        choice: choice,
        banId: banId,
      );
      container.listen(streetPartProvider(request), (_, _) {});
    }

    setUp(() {
      index = FakeStreetPartIndex({
        nationale: [
          other(
            12,
            'CS Villefranche',
            part(odd: range(5, 7), even: SidePart.none),
          ),
          other(3, 'CS Arnas', part(odd: SidePart.none, even: range(2, 2))),
        ],
      });
    });

    test('should show nothing of the others until the index answers, then '
        'name the numbers they share, the centre only when not ours', () async {
      index.holdReads = Completer<void>();
      openFromBan(_choice(), banId: nationale);

      expect(view().overlaps, isEmpty);
      expect(view().drawing!.others, isEmpty);
      index.holdReads!.complete();
      await pumpEventQueue();

      expect(index.asked, [nationale]);
      expect(view().overlaps, [
        OverlapLine(sector: 3, centre: 'CS Arnas', numbers: ['2']),
        OverlapLine(sector: 12, numbers: ['5', '7']),
      ]);
      expect(view().drawing!.others.map((stretch) => stretch.sector.value), [
        3,
        12,
      ]);
      expect(
        view().drawing!.dots.where((dot) => dot.look == PartDotLook.shared),
        hasLength(3),
      );
    });

    test('should follow the part chosen, keeping the others', () async {
      openFromBan(_choice(), banId: nationale);
      await pumpEventQueue();

      notifier().chooseSide(Sides.odd);
      notifier().holdNothing();

      expect(view().overlaps, [
        OverlapLine(sector: 3, centre: 'CS Arnas', numbers: ['2']),
      ]);
      notifier().chooseSide(Sides.even);
      notifier().holdNothing();
      expect(view().overlaps, isEmpty);
      expect(view().drawing!.others, hasLength(2));
    });

    test(
      'should still give back the part chosen: a warning never blocks',
      () async {
        openFromBan(_choice(), banId: nationale);
        await pumpEventQueue();

        expect(view().overlaps, isNotEmpty);
        expect(notifier().chosen, StreetPart.whole);
      },
    );

    test(
      'should change nothing when no other secteur holds the street',
      () async {
        index = FakeStreetPartIndex();
        openFromBan(_choice(), banId: nationale);
        final before = view();
        await pumpEventQueue();

        expect(index.asked, [nationale]);
        expect(view(), same(before));
      },
    );

    test('should not ask the index for a street typed by hand', () async {
      openFromBan(_choice());
      await pumpEventQueue();

      expect(index.asked, isEmpty);
      expect(view().overlaps, isEmpty);
    });

    test('should drop an answer coming once the screen is gone', () async {
      index.holdReads = Completer<void>();
      openFromBan(_choice(), banId: nationale);
      container.dispose();

      index.holdReads!.complete();
      await pumpEventQueue();

      expect(index.asked, [nationale]);
    });
  });

  group('other secteurs, from the CS page (#195)', () {
    final nationale = BanStreetId('69264_0001');
    final csArnas = valueOf(RescueCentre.create('CS Arnas'));
    final csVillefranche = valueOf(RescueCentre.create('CS Villefranche'));
    SectorPart held(int sector, RescueCentre centre, StreetPart part) =>
        SectorPart(
          sector: valueOf(SectorNumber.create(sector)),
          centre: centre,
          part: part,
        );
    late FakeCentreStreets centreStreets;
    late FakeStreetPartIndex index;

    /// Opens the screen from the CS page of [centre] on [choice] of the
    /// BAN street [banId], for the secteur [sector] (null: a gap), the 49
    /// of the CS Villefranche open on the phone unless [noneOpen].
    void openFromCentre(
      StreetPartChoice choice, {
      required RescueCentre centre,
      SectorId? sector,
      BanStreetId? banId,
      bool noneOpen = false,
    }) {
      container = ProviderContainer(
        overrides: [
          centreStreetsProvider.overrideWithValue(centreStreets),
          streetPartIndexProvider.overrideWithValue(index),
          mySectorsStoreProvider.overrideWithValue(
            FakeMySectorsStore(
              noneOpen
                  ? MySectors.none
                  : valueOf(
                      MySectors.none.remember(sector49).open(sector49.id),
                    ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      request = StreetPartRequest(
        streetName: 'Rue Nationale',
        choice: choice,
        banId: banId,
        othersOf: OthersOfCentreSector(centre, sector: sector),
      );
      container.listen(streetPartProvider(request), (_, _) {});
    }

    setUp(() {
      // The open secteur's index knows another street only: asking it
      // would hatch nothing.
      index = FakeStreetPartIndex();
      centreStreets = FakeCentreStreets()
        ..parts[nationale] = {
          SectorId('t49'): held(
            49,
            csVillefranche,
            part(odd: SidePart.none, even: range(2, 2)),
          ),
          SectorId('t50'): held(50, csVillefranche, StreetPart.whole),
          SectorId('t3'): held(
            3,
            csArnas,
            part(odd: range(5, 7), even: SidePart.none),
          ),
        };
    });

    test('should hatch the secteurs besides the one organised, the open '
        'one included, and not its own', () async {
      openFromCentre(
        _choice(),
        centre: csVillefranche,
        sector: SectorId('t50'),
        banId: nationale,
      );
      await pumpEventQueue();

      expect(centreStreets.partsAsked, [(nationale, SectorId('t50'))]);
      expect(index.asked, isEmpty);
      expect(view().drawing!.others.map((stretch) => stretch.sector.value), [
        3,
        49,
      ]);
      expect(view().overlaps, [
        OverlapLine(sector: 3, centre: 'CS Arnas', numbers: ['5', '7']),
        OverlapLine(sector: 49, numbers: ['2']),
      ]);
    });

    test('should name the centres relative to the CS organised, not to the '
        'open secteur\'s', () async {
      openFromCentre(
        _choice(),
        centre: csArnas,
        sector: SectorId('t3'),
        banId: nationale,
      );
      await pumpEventQueue();

      expect(view().overlaps, [
        OverlapLine(sector: 49, centre: 'CS Villefranche', numbers: ['2']),
        OverlapLine(
          sector: 50,
          centre: 'CS Villefranche',
          numbers: ['1', '2', '3', '4', '5', '6', '7'],
        ),
      ]);
    });

    test('should hatch them with no secteur open on the phone', () async {
      openFromCentre(
        _choice(),
        centre: csVillefranche,
        sector: SectorId('t50'),
        banId: nationale,
        noneOpen: true,
      );
      await pumpEventQueue();

      expect(view().drawing!.others, hasLength(2));
      expect(view().overlaps.map((line) => (line.sector, line.centre)), [
        (3, 'CS Arnas'),
        (49, null),
      ]);
    });

    test('should hatch every secteur holding some for a gap, whose secteur '
        'is chosen afterwards', () async {
      openFromCentre(_choice(), centre: csVillefranche, banId: nationale);
      await pumpEventQueue();

      expect(centreStreets.partsAsked, [(nationale, null)]);
      // The 50 holds both sides: a stretch on each.
      expect(
        view().drawing!.others.map((stretch) => stretch.sector.value).toSet(),
        {3, 49, 50},
      );
    });

    test('should show nothing of them until the index answers, and still '
        'give back the part chosen', () async {
      centreStreets.holdPartsReads = Completer<void>();
      openFromCentre(
        _choice(),
        centre: csVillefranche,
        sector: SectorId('t50'),
        banId: nationale,
      );

      expect(view().drawing!.others, isEmpty);
      expect(view().overlaps, isEmpty);
      centreStreets.holdPartsReads!.complete();
      await pumpEventQueue();

      expect(view().overlaps, hasLength(2));
      expect(notifier().chosen, StreetPart.whole);
    });

    test('should change nothing when the index gives none (unreadable or '
        'no other secteur)', () async {
      centreStreets.parts.clear();
      openFromCentre(
        _choice(),
        centre: csVillefranche,
        sector: SectorId('t50'),
        banId: nationale,
      );
      final before = view();
      await pumpEventQueue();

      expect(centreStreets.partsAsked, [(nationale, SectorId('t50'))]);
      expect(view(), same(before));
    });

    test('should not ask for a street typed by hand', () async {
      openFromCentre(
        _choice(),
        centre: csVillefranche,
        sector: SectorId('t50'),
      );
      await pumpEventQueue();

      expect(centreStreets.partsAsked, isEmpty);
    });
  });
}
