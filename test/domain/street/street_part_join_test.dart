// The parts a centre de secours works with when it organises its streets
// (PLAN §5.22, #178): the part holding the numbers of a gap, and two parts
// of one street joined into one when a secteur receives another's.
import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';

import '../../support/street_fixtures.dart';

/// The numbers of [labels].
List<HouseNumber> numbers(String labels) => [
  for (final label in labels.split(' ')) n(label),
];

void main() {
  group('StreetPart.covering', () {
    test('should be the whole street when every number is picked', () {
      expect(
        StreetPart.covering(numbers('1 2 3'), among: numbers('1 2 3')),
        StreetPart.whole,
      );
    });

    test('should hold none of a side without a number picked', () {
      expect(
        StreetPart.covering(numbers('1 3'), among: numbers('1 2 3 4')),
        part(odd: SidePart.all, even: SidePart.none),
      );
    });

    test('should be a range from the lowest to the highest picked', () {
      expect(
        StreetPart.covering(
          numbers('31 33 45'),
          among: numbers('1 29 31 33 45 47 2'),
        ),
        part(odd: range(31, 45), even: SidePart.none),
      );
    });

    test('should take the integer part of a number with a suffix', () {
      expect(
        StreetPart.covering(numbers('3bis 7'), among: numbers('1 3bis 7 9')),
        part(odd: range(3, 7), even: SidePart.none),
      );
    });

    test('should be a range when one number of the side is left', () {
      expect(
        StreetPart.covering(numbers('2 4'), among: numbers('2 4 6')),
        part(odd: SidePart.none, even: range(2, 4)),
      );
    });

    test('should hold the side whole when the other numbers are another '
        "side's", () {
      expect(
        StreetPart.covering(numbers('2 4 6'), among: numbers('1 2 4 6')),
        part(odd: SidePart.none, even: SidePart.all),
      );
    });

    test('should be nothing when no number is picked', () {
      expect(
        StreetPart.covering(const [], among: numbers('1 2')),
        part(odd: SidePart.none, even: SidePart.none),
      );
    });
  });

  group('StreetPart.joinedWith', () {
    final all = numbers('1 3 5 7 9 11 2 4 6 8');

    test('should be the whole street when one of them is', () {
      expect(
        StreetPart.whole.joinedWith(
          part(odd: range(1, 3), even: SidePart.none),
          numbers: all,
        ),
        StreetPart.whole,
      );
      expect(
        part(
          odd: range(1, 3),
          even: SidePart.none,
        ).joinedWith(StreetPart.whole, numbers: all),
        StreetPart.whole,
      );
    });

    test('should keep the side of the one holding it when the other holds '
        'none', () {
      expect(
        part(odd: range(1, 5), even: SidePart.none).joinedWith(
          part(odd: SidePart.none, even: SidePart.all),
          numbers: all,
        ),
        part(odd: range(1, 5), even: SidePart.all),
      );
    });

    test('should join two ranges that meet into one', () {
      expect(
        part(odd: range(1, 5), even: SidePart.none).joinedWith(
          part(odd: range(5, 9), even: SidePart.none),
          numbers: all,
        ),
        part(odd: range(1, 9), even: SidePart.none),
      );
    });

    test('should join two ranges with no number between them', () {
      expect(
        part(odd: range(7, 11), even: SidePart.none).joinedWith(
          part(odd: range(1, 5), even: SidePart.none),
          numbers: all,
        ),
        part(odd: range(1, 11), even: SidePart.none),
      );
    });

    test('should leave alone the numbers before and after both ranges', () {
      expect(
        part(odd: range(3, 5), even: SidePart.none).joinedWith(
          part(odd: range(7, 7), even: SidePart.none),
          numbers: all,
        ),
        part(odd: range(3, 7), even: SidePart.none),
      );
    });

    test('should refuse two ranges with a number between them neither '
        'holds', () {
      expect(
        part(odd: range(1, 3), even: SidePart.none).joinedWith(
          part(odd: range(7, 11), even: SidePart.none),
          numbers: all,
        ),
        isNull,
      );
    });

    test('should refuse when a number with a suffix lies between', () {
      expect(
        part(odd: range(1, 3), even: SidePart.none).joinedWith(
          part(odd: range(7, 9), even: SidePart.none),
          numbers: numbers('1 3 5bis 7 9'),
        ),
        isNull,
      );
    });

    test('should refuse on the even side too', () {
      expect(
        part(odd: SidePart.none, even: range(2, 2)).joinedWith(
          part(odd: SidePart.none, even: range(8, 8)),
          numbers: all,
        ),
        isNull,
      );
    });

    test('should be nothing when both hold nothing', () {
      final nothing = part(odd: SidePart.none, even: SidePart.none);

      expect(nothing.joinedWith(nothing, numbers: all), nothing);
    });
  });
}
