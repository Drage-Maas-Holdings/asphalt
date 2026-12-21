import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I see the tick box {'I confirm these details are accurate to the best of my knowledge.'} unticked
Future<void> iSeeTheTickBoxUnticked(WidgetTester tester, String label) async {
  final tile = find.widgetWithText(CheckboxListTile, label);
  expect(tile, findsOneWidget);
  final box = tester.widget<Checkbox>(
    find.descendant(of: tile, matching: find.byType(Checkbox)),
  );
  expect(box.value, isFalse);
}
