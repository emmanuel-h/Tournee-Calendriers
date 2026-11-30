import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/domain/street_coverage/centre_coverage.dart';
import 'package:tournee_calendriers/domain/street_coverage/number_span.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';

import '../../support/results.dart';
import '../../support/street_fixtures.dart' show part;
import '../sector/sector_fixtures.dart';

final _villefranche = villefrancheCommune.commune;
final _gleize = gleizeCommune.commune;

SectorNumber _sector(int value) => valueOf(SectorNumber.create(value));
HouseNumber _n(String text) => valueOf(HouseNumber.parse(text));
List<HouseNumber> _numbers(Iterable<int> values) => [
  for (final value in values) HouseNumber.plain(value),
];
StreetName _name(String text) => valueOf(StreetName.create(text));
SidePart _range(int from, int to) => valueOf(SidePart.range(from, to));

final _pasteur = BanStreetId('69264_0100');
final _gambetta = BanStreetId('69264_0200');
final _nationale = BanStreetId('69264_0300');
final _tilleuls = BanStreetId('69264_0400');
final _lieuDit = BanStreetId('69264_0500');

BanStreet _street(BanStreetId id, String name, int count) =>
    BanStreet(id: id, name: _name(name), numberCount: count);

SectorHolding _whole(int sector) =>
    SectorHolding(sector: _sector(sector), part: StreetPart.whole);

SectorHolding _holding(int sector, {SidePart? odd, SidePart? even}) =>
    SectorHolding(
      sector: _sector(sector),
      part: part(odd: odd ?? SidePart.all, even: even ?? SidePart.all),
    );

OutsideStreet _outside(BanStreetId id, String name, {int day = 12}) =>
    OutsideStreet(
      id: id,
      name: _name(name),
      commune: 'Villefranche-sur-Saône',
      setBy: leaId,
      setAt: DateTime.utc(2026, 12, day),
    );

CommuneStreetList _villefrancheStreets(List<BanStreet> streets) =>
    CommuneStreetList(commune: _villefranche, streets: streets);

CentreCoverage _coverage({
  required List<BanStreet> streets,
  Map<BanStreetId, List<SectorHolding>> holdings = const {},
  Map<BanStreetId, List<HouseNumber>> numbers = const {},
  List<OutsideStreet> outside = const [],
  List<HeldStreet> held = const [],
}) => CentreCoverage(
  communes: [_villefrancheStreets(streets)],
  holdings: holdings,
  numbers: numbers,
  outside: outside,
  held: held,
);

HeldStreet _held(
  int sector,
  String id,
  String name, {
  BanStreetId? banId,
  StreetPart held = StreetPart.whole,
  int count = 12,
}) => HeldStreet(
  sector: _sector(sector),
  street: StreetId(id),
  name: _name(name),
  banId: banId,
  part: held,
  numberCount: count,
);

void main() {
  group('needsNumbers', () {
    test('should need no number for a street no secteur holds', () {
      expect(CentreCoverage.needsNumbers(const []), isFalse);
    });

    test('should need no number for a street one secteur holds whole', () {
      expect(CentreCoverage.needsNumbers([_whole(49)]), isFalse);
    });

    test('should need the numbers for a street one secteur holds in '
        'part', () {
      expect(
        CentreCoverage.needsNumbers([_holding(49, odd: SidePart.none)]),
        isTrue,
      );
    });

    test('should need the numbers for a street two secteurs hold, even '
        'whole', () {
      expect(CentreCoverage.needsNumbers([_whole(49), _whole(50)]), isTrue);
    });

    test('should count a secteur listed twice once, and one holding '
        'nothing not at all', () {
      expect(CentreCoverage.needsNumbers([_whole(49), _whole(49)]), isFalse);
      expect(
        CentreCoverage.needsNumbers([
          _whole(49),
          _holding(50, odd: SidePart.none, even: SidePart.none),
        ]),
        isFalse,
      );
    });
  });

  group('gaps', () {
    test('should give a street no secteur holds as a gap, whole, with the '
        'count of the BAN', () {
      final coverage = _coverage(
        streets: [_street(_pasteur, 'Rue Pasteur', 22)],
      );

      expect(coverage.gaps, [
        CoverageGap(
          street: _pasteur,
          name: _name('Rue Pasteur'),
          commune: _villefranche,
          numbers: const WholeStreetGap(22),
        ),
      ]);
      expect(coverage.overlaps, isEmpty);
    });

    test('should give no gap for a street one secteur holds whole', () {
      final coverage = _coverage(
        streets: [_street(_pasteur, 'Rue Pasteur', 22)],
        holdings: {
          _pasteur: [_whole(49)],
        },
      );

      expect(coverage.gaps, isEmpty);
      expect(coverage.overlaps, isEmpty);
    });

    test('should give no gap for a place with no number that no secteur '
        'holds', () {
      final coverage = _coverage(streets: [_street(_lieuDit, 'Les Prés', 0)]);

      expect(coverage.gaps, isEmpty);
      expect(coverage.communes.single.streets, 0);
    });

    test('should give the numbers of a street outside the parts held as a '
        'gap of some numbers', () {
      // The 49 holds the evens and the odds up to 29: 31–45 is left.
      final coverage = _coverage(
        streets: [_street(_gambetta, 'Rue Gambetta', 30)],
        holdings: {
          _gambetta: [_holding(49, odd: _range(1, 29))],
        },
        numbers: {
          _gambetta: _numbers([for (var n = 1; n <= 46; n++) n]),
        },
      );

      expect(coverage.gaps.single.numbers, SomeNumbersGap(_span(31, 45, 2)));
      expect(coverage.gaps.single.numbers.count, 8);
    });

    test('should take the number on the edge of a range as held', () {
      final coverage = _coverage(
        streets: [_street(_gambetta, 'Rue Gambetta', 3)],
        holdings: {
          _gambetta: [_holding(49, odd: _range(1, 3), even: SidePart.none)],
        },
        numbers: {
          _gambetta: _numbers([1, 3, 5]),
        },
      );

      expect(coverage.gaps.single.numbers, SomeNumbersGap(_span(5, 5, 2)));
    });

    test('should give a street whose parts hold none of its numbers as a '
        'gap, whole, with the numbers counted', () {
      final coverage = _coverage(
        streets: [_street(_gambetta, 'Rue Gambetta', 9)],
        holdings: {
          _gambetta: [_holding(49, odd: _range(101, 199))],
        },
        numbers: {
          _gambetta: _numbers([1, 3, 5]),
        },
      );

      expect(coverage.gaps.single.numbers, const WholeStreetGap(3));
    });

    test('should give no gap for a street held in part when the BAN gives '
        'no number for it', () {
      final coverage = _coverage(
        streets: [_street(_gambetta, 'Rue Gambetta', 9)],
        holdings: {
          _gambetta: [_holding(49, odd: SidePart.none)],
        },
      );

      expect(coverage.gaps, isEmpty);
      expect(coverage.overlaps, isEmpty);
    });

    test('should give no gap when two parts together hold every number', () {
      final coverage = _coverage(
        streets: [_street(_gambetta, 'Rue Gambetta', 4)],
        holdings: {
          _gambetta: [
            _holding(49, odd: SidePart.all, even: SidePart.none),
            _holding(50, odd: SidePart.none, even: SidePart.all),
          ],
        },
        numbers: {
          _gambetta: _numbers([1, 2, 3, 4]),
        },
      );

      expect(coverage.gaps, isEmpty);
      expect(coverage.overlaps, isEmpty);
    });

    test('should take a secteur holding nothing as holding no number', () {
      final coverage = _coverage(
        streets: [_street(_pasteur, 'Rue Pasteur', 22)],
        holdings: {
          _pasteur: [_holding(49, odd: SidePart.none, even: SidePart.none)],
        },
      );

      expect(coverage.gaps.single.numbers, const WholeStreetGap(22));
      expect(coverage.communes.single.inSector, 0);
    });

    test('should leave a street set aside out of the gaps', () {
      final coverage = _coverage(
        streets: [
          _street(_pasteur, 'Rue Pasteur', 22),
          _street(_tilleuls, 'Impasse des Tilleuls', 6),
        ],
        outside: [_outside(_pasteur, 'Rue Pasteur')],
      );

      expect(coverage.gaps.map((gap) => gap.street), [_tilleuls]);
    });

    test('should leave numbers of a street set aside out of the gaps, held '
        'in part', () {
      final coverage = _coverage(
        streets: [_street(_gambetta, 'Rue Gambetta', 4)],
        holdings: {
          _gambetta: [_holding(49, even: SidePart.none)],
        },
        numbers: {
          _gambetta: _numbers([1, 2, 3, 4]),
        },
        outside: [_outside(_gambetta, 'Rue Gambetta')],
      );

      expect(coverage.gaps, isEmpty);
    });

    test('should list the gaps by commune, then by street name, accents '
        'and case aside', () {
      final coverage = CentreCoverage(
        communes: [
          _villefrancheStreets([
            _street(_pasteur, 'Rue Pasteur', 2),
            _street(_tilleuls, 'impasse des Tilleuls', 2),
            _street(_gambetta, 'Écluse', 2),
          ]),
          CommuneStreetList(
            commune: _gleize,
            streets: [_street(BanStreetId('69092_0100'), 'Allée Verte', 2)],
          ),
        ],
        holdings: const {},
        numbers: const {},
        outside: const [],
      );

      expect(coverage.gaps.map((gap) => gap.name.text), [
        'Allée Verte',
        'Écluse',
        'impasse des Tilleuls',
        'Rue Pasteur',
      ]);
      expect(coverage.gaps.first.commune, _gleize);
      expect(coverage.communes.map((card) => card.commune), [
        _gleize,
        _villefranche,
      ]);
    });
  });

  group('overlaps', () {
    test('should give the numbers two secteurs hold, with both secteurs by '
        'number', () {
      final coverage = _coverage(
        streets: [_street(_nationale, 'Rue Nationale', 60)],
        holdings: {
          _nationale: [
            _whole(50),
            _holding(49, odd: _range(1, 39), even: SidePart.none),
          ],
        },
        numbers: {
          _nationale: _numbers([for (var n = 1; n <= 60; n++) n]),
        },
      );

      expect(coverage.overlaps, [
        CoverageOverlap(
          street: _nationale,
          name: _name('Rue Nationale'),
          commune: _villefranche,
          numbers: _span(1, 39, 2),
          sectors: [_sector(49), _sector(50)],
        ),
      ]);
      expect(coverage.gaps, isEmpty);
    });

    test('should give only the numbers held twice', () {
      final coverage = _coverage(
        streets: [_street(_nationale, 'Rue Nationale', 6)],
        holdings: {
          _nationale: [
            _holding(49, odd: _range(1, 3), even: SidePart.none),
            _holding(50, odd: _range(3, 5), even: SidePart.all),
          ],
        },
        numbers: {
          _nationale: _numbers([1, 2, 3, 4, 5, 6]),
        },
      );

      expect(coverage.overlaps.single.numbers, _span(3, 3, 2));
    });

    test('should name every secteur holding a number held twice, and not '
        'one that holds none of them', () {
      final coverage = _coverage(
        streets: [_street(_nationale, 'Rue Nationale', 6)],
        holdings: {
          _nationale: [
            _holding(51, odd: SidePart.none, even: _range(2, 2)),
            _holding(52, odd: _range(5, 5), even: SidePart.none),
            _holding(50, odd: SidePart.none, even: _range(4, 6)),
            _holding(49, odd: _range(1, 3), even: _range(2, 4)),
          ],
        },
        numbers: {
          _nationale: _numbers([1, 2, 3, 4, 5, 6]),
        },
      );

      expect(coverage.overlaps.single.sectors, [
        _sector(49),
        _sector(50),
        _sector(51),
      ]);
    });

    test('should give an overlap of a street set aside still', () {
      final coverage = _coverage(
        streets: [_street(_nationale, 'Rue Nationale', 2)],
        holdings: {
          _nationale: [_whole(49), _whole(50)],
        },
        numbers: {
          _nationale: _numbers([1, 2]),
        },
        outside: [_outside(_nationale, 'Rue Nationale')],
      );

      expect(coverage.overlaps, hasLength(1));
    });
  });

  group('communes', () {
    test('should count the streets, those in a secteur and those set aside '
        'in no secteur', () {
      final coverage = _coverage(
        streets: [
          _street(_pasteur, 'Rue Pasteur', 22),
          _street(_gambetta, 'Rue Gambetta', 8),
          _street(_nationale, 'Rue Nationale', 40),
          _street(_tilleuls, 'Impasse des Tilleuls', 6),
          // No number, but held: counted.
          _street(_lieuDit, 'Les Prés', 0),
        ],
        holdings: {
          _gambetta: [_holding(49, odd: SidePart.none)],
          _nationale: [_whole(49)],
          _lieuDit: [_whole(50)],
        },
        numbers: {
          _gambetta: _numbers([1, 2]),
        },
        outside: [
          _outside(_tilleuls, 'Impasse des Tilleuls'),
          // Held by the 49: not counted as set aside.
          _outside(_nationale, 'Rue Nationale'),
        ],
      );

      expect(coverage.communes, [
        CommuneCoverage(
          commune: _villefranche,
          streets: 5,
          inSector: 3,
          outside: 1,
        ),
      ]);
    });
  });

  group('outside', () {
    test('should list the streets set aside, the latest first, then by '
        'name', () {
      final coverage = _coverage(
        streets: const [],
        outside: [
          _outside(_pasteur, 'Rue Pasteur', day: 3),
          _outside(_tilleuls, 'Impasse des Tilleuls', day: 12),
          _outside(_gambetta, 'Rue Gambetta', day: 12),
        ],
      );

      expect(coverage.outside.map((street) => street.id), [
        _tilleuls,
        _gambetta,
        _pasteur,
      ]);
    });

    test('should take a gap out once its street is set aside, and put it '
        'back once restored', () {
      final coverage = _coverage(
        streets: [_street(_pasteur, 'Rue Pasteur', 22)],
      );
      final pasteur = _outside(_pasteur, 'Rue Pasteur');

      final setAside = coverage.setAside(pasteur);

      expect(setAside.gaps, isEmpty);
      expect(setAside.outside, [pasteur]);
      expect(setAside.communes.single.outside, 1);

      final restored = setAside.restore(_pasteur);

      expect(restored.gaps, coverage.gaps);
      expect(restored.outside, isEmpty);
      expect(restored, coverage);
    });

    test('should replace the entry of a street set aside again, and keep '
        'the others when restoring one', () {
      final coverage = _coverage(
        streets: const [],
        outside: [
          _outside(_pasteur, 'Rue Pasteur', day: 3),
          _outside(_tilleuls, 'Impasse des Tilleuls', day: 4),
        ],
      );
      final again = _outside(_pasteur, 'Rue Pasteur', day: 20);

      expect(coverage.setAside(again).outside.map((street) => street.setAt), [
        DateTime.utc(2026, 12, 20),
        DateTime.utc(2026, 12, 4),
      ]);
      expect(coverage.restore(_pasteur).outside.map((street) => street.id), [
        _tilleuls,
      ]);
    });

    test('should compute again from the answers given, not from the maps '
        'changed since', () {
      final holdings = {
        _pasteur: [_whole(49)],
      };
      final coverage = CentreCoverage(
        communes: [
          _villefrancheStreets([_street(_pasteur, 'Rue Pasteur', 22)]),
        ],
        holdings: holdings,
        numbers: const {},
        outside: const [],
      );

      holdings.clear();

      expect(coverage.restore(_tilleuls).gaps, isEmpty);
    });
  });

  test('should be equal to a coverage of the same results, and differ by '
      'each list', () {
    final streets = [_street(_pasteur, 'Rue Pasteur', 2)];
    final coverage = _coverage(streets: streets);

    expect(coverage, _coverage(streets: streets));
    expect(coverage.hashCode, _coverage(streets: streets).hashCode);
    // Another gap.
    expect(
      coverage,
      isNot(_coverage(streets: [_street(_pasteur, 'Rue Pasteur', 3)])),
    );
    // No gap, the same card.
    expect(
      coverage,
      isNot(
        _coverage(
          streets: streets,
          holdings: {
            _pasteur: [_holding(49, odd: SidePart.none)],
          },
        ),
      ),
    );
    // An overlap more.
    expect(
      _coverage(
        streets: streets,
        holdings: {
          _pasteur: [_whole(49), _whole(50)],
        },
        numbers: {
          _pasteur: _numbers([1, 2]),
        },
      ),
      isNot(
        _coverage(
          streets: streets,
          holdings: {
            _pasteur: [_whole(49), _holding(50, odd: SidePart.none)],
          },
          numbers: {
            _pasteur: _numbers([1, 2]),
          },
        ),
      ),
    );
    // A street set aside more, out of every commune.
    expect(
      coverage,
      isNot(
        _coverage(streets: streets, outside: [_outside(_lieuDit, 'Les Prés')]),
      ),
    );
    expect(coverage.toString(), contains('Rue Pasteur'));
  });

  group('values', () {
    test('should compare a holding by secteur and part', () {
      expect(_whole(49), _whole(49));
      expect(_whole(49).hashCode, _whole(49).hashCode);
      expect(_whole(49), isNot(_whole(50)));
      expect(_whole(49), isNot(_holding(49, odd: SidePart.none)));
      expect(_whole(49).toString(), 'SectorHolding(49, all, all)');
    });

    test('should compare a BAN street by id, name and count', () {
      final street = _street(_pasteur, 'Rue Pasteur', 22);

      expect(street, _street(_pasteur, 'Rue Pasteur', 22));
      expect(street.hashCode, _street(_pasteur, 'Rue Pasteur', 22).hashCode);
      expect(street, isNot(_street(_gambetta, 'Rue Pasteur', 22)));
      expect(street, isNot(_street(_pasteur, 'Rue Gambetta', 22)));
      expect(street, isNot(_street(_pasteur, 'Rue Pasteur', 21)));
      expect(street.toString(), 'BanStreet(69264_0100, Rue Pasteur, 22)');
    });

    test('should compare the gap numbers by kind and count', () {
      expect(const WholeStreetGap(3), const WholeStreetGap(3));
      expect(
        const WholeStreetGap(3).hashCode,
        const WholeStreetGap(3).hashCode,
      );
      expect(const WholeStreetGap(3), isNot(const WholeStreetGap(4)));
      expect(SomeNumbersGap(_span(1, 3, 2)), SomeNumbersGap(_span(1, 3, 2)));
      expect(
        SomeNumbersGap(_span(1, 3, 2)).hashCode,
        SomeNumbersGap(_span(1, 3, 2)).hashCode,
      );
      expect(
        SomeNumbersGap(_span(1, 3, 2)),
        isNot(SomeNumbersGap(_span(1, 5, 2))),
      );
      expect(SomeNumbersGap(_span(1, 3, 2)), isNot(const WholeStreetGap(2)));
      expect(const WholeStreetGap(3).toString(), 'WholeStreetGap(3)');
      expect(
        SomeNumbersGap(_span(1, 3, 2)).toString(),
        'SomeNumbersGap(NumberSpan(odd 1–3, 2))',
      );
    });

    test('should compare a gap by each field', () {
      CoverageGap gap({
        BanStreetId? street,
        String name = 'Rue Pasteur',
        bool inGleize = false,
        int count = 2,
      }) => CoverageGap(
        street: street ?? _pasteur,
        name: _name(name),
        commune: inGleize ? _gleize : _villefranche,
        numbers: WholeStreetGap(count),
      );

      expect(gap(), gap());
      expect(gap().hashCode, gap().hashCode);
      expect(gap(), isNot(gap(street: _gambetta)));
      expect(gap(), isNot(gap(name: 'Rue Gambetta')));
      expect(gap(), isNot(gap(inGleize: true)));
      expect(gap(), isNot(gap(count: 3)));
      expect(
        gap().toString(),
        'CoverageGap(69264_0100, Rue Pasteur, Villefranche-sur-Saône, '
        'WholeStreetGap(2))',
      );
    });

    test('should compare an overlap by each field', () {
      CoverageOverlap overlap({
        BanStreetId? street,
        String name = 'Rue Nationale',
        bool inGleize = false,
        int last = 3,
        List<int> sectors = const [49, 50],
      }) => CoverageOverlap(
        street: street ?? _nationale,
        name: _name(name),
        commune: inGleize ? _gleize : _villefranche,
        numbers: _span(1, last, 2),
        sectors: [for (final sector in sectors) _sector(sector)],
      );

      expect(overlap(), overlap());
      expect(overlap().hashCode, overlap().hashCode);
      expect(overlap(), isNot(overlap(street: _gambetta)));
      expect(overlap(), isNot(overlap(name: 'Rue Gambetta')));
      expect(overlap(), isNot(overlap(inGleize: true)));
      expect(overlap(), isNot(overlap(last: 5)));
      expect(overlap(), isNot(overlap(sectors: [49, 51])));
      expect(
        overlap().toString(),
        'CoverageOverlap(69264_0300, Rue Nationale, Villefranche-sur-Saône, '
        'NumberSpan(odd 1–3, 2), 49 50)',
      );
    });

    test('should compare a commune card by each field', () {
      CommuneCoverage card({
        bool inGleize = false,
        int streets = 4,
        int inSector = 3,
        int outside = 1,
      }) => CommuneCoverage(
        commune: inGleize ? _gleize : _villefranche,
        streets: streets,
        inSector: inSector,
        outside: outside,
      );

      expect(card(), card());
      expect(card().hashCode, card().hashCode);
      expect(card(), isNot(card(inGleize: true)));
      expect(card(), isNot(card(streets: 5)));
      expect(card(), isNot(card(inSector: 2)));
      expect(card(), isNot(card(outside: 0)));
      expect(
        card().toString(),
        'CommuneCoverage(Villefranche-sur-Saône, 4, 3 in, 1 out)',
      );
    });

    test('should compare a street set aside by each field', () {
      OutsideStreet street({
        BanStreetId? id,
        String name = 'Rue Pasteur',
        String commune = 'Villefranche-sur-Saône',
        MemberId? setBy,
        int day = 12,
        String? byName,
      }) => OutsideStreet(
        id: id ?? _pasteur,
        name: _name(name),
        commune: commune,
        setBy: setBy ?? leaId,
        setAt: DateTime.utc(2026, 12, day),
        setByName: byName == null ? null : nameOf(byName),
      );

      expect(street(), street());
      expect(street().hashCode, street().hashCode);
      expect(street(), isNot(street(id: _gambetta)));
      expect(street(), isNot(street(name: 'Rue Gambetta')));
      expect(street(), isNot(street(commune: 'Gleizé')));
      expect(street(), isNot(street(setBy: manuId)));
      expect(street(), isNot(street(day: 13)));
      expect(street(), isNot(street(byName: 'Léa')));
      expect(
        street(byName: 'Léa').toString(),
        'OutsideStreet(69264_0100, Rue Pasteur, Villefranche-sur-Saône, '
        'uid-lea, 2026-12-12 00:00:00.000Z, Léa)',
      );
      expect(street().toString(), endsWith(', -)'));
    });
  });

  test('should read a house number with a suffix as on its side', () {
    final coverage = _coverage(
      streets: [_street(_gambetta, 'Rue Gambetta', 2)],
      holdings: {
        _gambetta: [_holding(49, even: SidePart.none)],
      },
      numbers: {
        _gambetta: [_n('3'), _n('3bis'), _n('4')],
      },
    );

    expect(
      coverage.gaps.single.numbers,
      SomeNumbersGap(NumberSpan.of([_n('4')])!),
    );
  });

  group('partOf', () {
    test('should be the whole street for a street no secteur holds', () {
      final coverage = _coverage(
        streets: [_street(_pasteur, 'Rue Pasteur', 22)],
      );

      expect(coverage.partOf(coverage.gaps.single), StreetPart.whole);
    });

    test('should be the numbers no secteur holds, side by side', () {
      final coverage = _coverage(
        streets: [_street(_gambetta, 'Rue Gambetta', 8)],
        holdings: {
          _gambetta: [
            _holding(49, odd: _range(1, 29)),
            _holding(50, odd: SidePart.none, even: SidePart.none),
          ],
        },
        numbers: {
          _gambetta: _numbers([1, 29, 31, 33, 45, 2, 4]),
        },
      );

      expect(
        coverage.partOf(coverage.gaps.single),
        part(odd: _range(31, 45), even: SidePart.none),
      );
    });

    test('should be what is left of a street a secteur holds by side', () {
      final coverage = _coverage(
        streets: [_street(_gambetta, 'Rue Gambetta', 4)],
        holdings: {
          _gambetta: [_holding(49, even: SidePart.none)],
        },
        numbers: {
          _gambetta: _numbers([1, 3, 2, 4]),
        },
      );

      expect(
        coverage.partOf(coverage.gaps.single),
        part(odd: SidePart.none, even: SidePart.all),
      );
    });
  });

  group('held', () {
    test('should list the streets held by secteur number, then by name', () {
      final coverage = _coverage(
        streets: const [],
        held: [
          _held(50, 'b', 'Rue Nationale'),
          _held(49, 'c', 'Rue Paul Bert'),
          _held(49, 'd', 'Rue des Lilas'),
          _held(49, 'e', 'Avenue de la Libération'),
        ],
      );

      expect(
        [
          for (final street in coverage.held)
            '${street.sector.value} ${street.name.text}',
        ],
        [
          '49 Avenue de la Libération',
          '49 Rue des Lilas',
          '49 Rue Paul Bert',
          '50 Rue Nationale',
        ],
      );
    });

    test('should give the streets of one BAN street', () {
      final coverage = _coverage(
        streets: const [],
        held: [
          _held(50, 'a', 'Rue Nationale', banId: _nationale),
          _held(49, 'b', 'Rue Pasteur', banId: _pasteur),
          _held(49, 'c', 'Rue Nationale', banId: _nationale),
          _held(51, 'd', 'Rue Nationale'),
        ],
      );

      expect(
        [for (final street in coverage.heldOf(_nationale)) street.street.value],
        ['c', 'a'],
      );
    });

    test('should be kept when a street is set aside or put back', () {
      final coverage = _coverage(
        streets: [_street(_pasteur, 'Rue Pasteur', 22)],
        held: [_held(49, 'a', 'Rue des Lilas')],
      );
      final aside = coverage.setAside(_outside(_pasteur, 'Rue Pasteur'));

      expect(aside.held, coverage.held);
      expect(aside.restore(_pasteur).held, coverage.held);
    });

    test('should tell coverages apart by their streets held', () {
      CentreCoverage withHeld(int count) => _coverage(
        streets: const [],
        held: [_held(49, 'a', 'Rue des Lilas', count: count)],
      );

      expect(withHeld(3), withHeld(3));
      expect(withHeld(3).hashCode, withHeld(3).hashCode);
      expect(withHeld(3), isNot(withHeld(4)));
    });

    test('should be told by value', () {
      final street = _held(
        49,
        'a',
        'Rue des Lilas',
        banId: _pasteur,
        held: part(odd: _range(1, 57), even: SidePart.none),
        count: 29,
      );

      expect(street.sector, _sector(49));
      expect(street.street, StreetId('a'));
      expect(street.name, _name('Rue des Lilas'));
      expect(street.banId, _pasteur);
      expect(street.numberCount, 29);
      expect(
        street,
        _held(
          49,
          'a',
          'Rue des Lilas',
          banId: _pasteur,
          held: part(odd: _range(1, 57), even: SidePart.none),
          count: 29,
        ),
      );
      for (final other in [
        _held(
          50,
          'a',
          'Rue des Lilas',
          banId: _pasteur,
          held: part(odd: _range(1, 57), even: SidePart.none),
          count: 29,
        ),
        _held(
          49,
          'b',
          'Rue des Lilas',
          banId: _pasteur,
          held: part(odd: _range(1, 57), even: SidePart.none),
          count: 29,
        ),
        _held(
          49,
          'a',
          'Rue Pasteur',
          banId: _pasteur,
          held: part(odd: _range(1, 57), even: SidePart.none),
          count: 29,
        ),
        _held(
          49,
          'a',
          'Rue des Lilas',
          held: part(odd: _range(1, 57), even: SidePart.none),
          count: 29,
        ),
        _held(49, 'a', 'Rue des Lilas', banId: _pasteur, count: 29),
        _held(
          49,
          'a',
          'Rue des Lilas',
          banId: _pasteur,
          held: part(odd: _range(1, 57), even: SidePart.none),
          count: 28,
        ),
      ]) {
        expect(street, isNot(other));
      }
      expect(street.hashCode, street.hashCode);
      expect(
        street.toString(),
        'HeldStreet(49, a, Rue des Lilas, 69264_0100, 1–57 none, 29)',
      );
      expect(_held(49, 'a', 'Rue des Lilas').toString(), contains(', -, '));
    });
  });
}

/// The numbers from [from] to [to], every [step].
NumberSpan _span(int from, int to, int step) =>
    NumberSpan.of(_numbers([for (var n = from; n <= to; n += step) n]))!;
