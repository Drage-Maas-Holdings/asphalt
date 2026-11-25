import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: no pill fits in the space left in an earlier row
Future<void> noPillFitsInTheSpaceLeftInAnEarlierRow(WidgetTester tester) async {
  const spacing = 8.0;
  final pills = find.byType(ChoiceChip);
  final rects = [
    for (var i = 0; i < pills.evaluate().length; i++)
      tester.getRect(pills.at(i)),
  ]..sort((a, b) => a.top.compareTo(b.top));
  expect(rects, hasLength(5));

  // The pills sit in the step body, so the body's width is the width a row may use.
  final body = find
      .ancestor(of: find.text('What happened?'), matching: find.byType(Column))
      .first;
  final available = tester.getSize(body).width;

  final rows = <List<Rect>>[];
  for (final rect in rects) {
    List<Rect>? row;
    for (final candidate in rows) {
      if ((candidate.first.top - rect.top).abs() < 1) row = candidate;
    }
    if (row == null) {
      rows.add([rect]);
    } else {
      row.add(rect);
    }
  }

  for (var i = 0; i < rows.length; i++) {
    final row = rows[i];
    final used = row.fold(0.0, (sum, rect) => sum + rect.width);
    // A later pill would need its own spacing after the last pill in this row.
    final free = available - used - spacing * row.length;
    for (final later in rows.skip(i + 1).expand((row) => row)) {
      expect(
        later.width,
        greaterThanOrEqualTo(free),
        reason:
            'a ${later.width} pill sits below row ${i + 1}, '
            'which leaves $free',
      );
    }
  }
}
