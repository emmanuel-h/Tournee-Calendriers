import 'package:tournee_calendriers/domain/street/house_number.dart';

/// Which side of a street the numbers of a [NumberSpan] are on.
enum SpanSide {
  /// Only odd numbers (« Impairs 31–45 »).
  odd,

  /// Only even numbers, 0 included (« Pairs 2–12 »).
  even,

  /// Numbers of both sides (« N° 1–40 »).
  both,
}

/// Some numbers of one street summed up for a line of the Couverture
/// (PLAN §5.22): the side they are on, the first and the last, and how many
/// they are (« Impairs 31–45 · 8 numéros »).
///
/// A summary, not the list: numbers left out between [first] and [last]
/// (« impairs 1–5 and 31–45 ») read as one stretch, as on the mockup.
final class NumberSpan {
  const NumberSpan._(this.side, this.first, this.last, this.count);

  /// The span of [numbers], given in any order and each once; null when
  /// there is none.
  static NumberSpan? of(Iterable<HouseNumber> numbers) {
    final sorted = numbers.toSet().toList()..sort();
    if (sorted.isEmpty) return null;
    final odd = sorted.where((number) => number.isOdd).length;
    final side = switch (odd) {
      0 => SpanSide.even,
      _ when odd == sorted.length => SpanSide.odd,
      _ => SpanSide.both,
    };
    return NumberSpan._(side, sorted.first, sorted.last, sorted.length);
  }

  final SpanSide side;

  /// The lowest number, in street order (`3 < 3bis < 4`).
  final HouseNumber first;

  /// The highest number; [first] when there is only one.
  final HouseNumber last;

  /// How many numbers; at least 1.
  final int count;

  @override
  bool operator ==(Object other) =>
      other is NumberSpan &&
      other.side == side &&
      other.first == first &&
      other.last == last &&
      other.count == count;

  @override
  int get hashCode => Object.hash(side, first, last, count);

  @override
  String toString() =>
      'NumberSpan(${side.name} ${first.label}–${last.label}, $count)';
}
