import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the add buttons are square and side by side
Future<void> theAddButtonsAreSquareAndSideBySide(WidgetTester tester) async {
  final witness = _buttonRect(tester, 'Add witness');
  final dashcam = _buttonRect(tester, 'Add dashcam reference');
  expect(witness.top, dashcam.top, reason: 'the buttons sit side by side');
  expect(witness.right, lessThanOrEqualTo(dashcam.left));
  expect(witness.width, closeTo(witness.height, 1));
  expect(dashcam.width, closeTo(dashcam.height, 1));
  expect(witness.width, greaterThanOrEqualTo(48));
}

Rect _buttonRect(WidgetTester tester, String label) =>
    tester.getRect(find.widgetWithText(InkWell, label));
