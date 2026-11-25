import 'package:asphalt/journey/packed_rows.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('packRows puts each width in the first row it fits, longest first', () {
    expect(packRows([120, 90, 60, 140, 50], 200, 8), [
      [3, 4],
      [0, 2],
      [1],
    ]);
  });

  test('packRows gives a width wider than the row a row of its own', () {
    expect(packRows([250, 40], 200, 8), [
      [0],
      [1],
    ]);
  });
}
