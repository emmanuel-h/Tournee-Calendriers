import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street_coverage/number_span.dart';

import '../../support/results.dart';

HouseNumber _n(String text) => valueOf(HouseNumber.parse(text));

List<HouseNumber> _all(List<String> texts) => [for (final t in texts) _n(t)];

void main() {
  group('NumberSpan.of', () {
    test('should give none when there is no number', () {
      expect(NumberSpan.of(const []), isNull);
    });

    test('should be on the odd side when every number is odd, from the '
        'lowest to the highest whatever the order', () {
      final span = NumberSpan.of(_all(['45', '31', '33']))!;

      expect(span.side, SpanSide.odd);
      expect(span.first, _n('31'));
      expect(span.last, _n('45'));
      expect(span.count, 3);
    });

    test('should be on the even side when every number is even, 0 '
        'included', () {
      final span = NumberSpan.of(_all(['12', '0', '2']))!;

      expect(span.side, SpanSide.even);
      expect(span.first, _n('0'));
      expect(span.last, _n('12'));
      expect(span.count, 3);
    });

    test('should be on both sides when one number is on the other side', () {
      expect(NumberSpan.of(_all(['1', '3', '4']))!.side, SpanSide.both);
      expect(NumberSpan.of(_all(['2', '4', '5']))!.side, SpanSide.both);
    });

    test('should count each number once and order the suffixes after the '
        'plain number', () {
      final span = NumberSpan.of(_all(['3bis', '3', '3', '5']))!;

      expect(span.count, 3);
      expect(span.first, _n('3'));
      expect(span.last, _n('5'));
    });

    test('should start and end on the one number there is', () {
      final span = NumberSpan.of(_all(['7']))!;

      expect(span.first, _n('7'));
      expect(span.last, _n('7'));
      expect(span.count, 1);
      expect(span.side, SpanSide.odd);
    });
  });

  test('should be equal to a span of the same numbers, and differ by '
      'each field', () {
    final span = NumberSpan.of(_all(['1', '3']))!;

    expect(span, NumberSpan.of(_all(['3', '1'])));
    expect(span.hashCode, NumberSpan.of(_all(['3', '1'])).hashCode);
    expect(span, isNot(NumberSpan.of(_all(['1', '5']))));
    expect(span, isNot(NumberSpan.of(_all(['1', '3', '5']))));
    expect(span, isNot(NumberSpan.of(_all(['1', '2', '3']))));
    expect(span, isNot(NumberSpan.of(_all(['1', '3bis']))));
    // Only the count differs.
    expect(
      NumberSpan.of(_all(['1', '5'])),
      isNot(NumberSpan.of(_all(['1', '3', '5']))),
    );
    expect(span.toString(), 'NumberSpan(odd 1–3, 2)');
  });
}
