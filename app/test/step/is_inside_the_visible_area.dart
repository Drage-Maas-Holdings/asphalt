import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: {'Save & continue'} is inside the visible area
Future<void> isInsideTheVisibleArea(WidgetTester tester, String label) async {
  final screenHeight =
      tester.view.physicalSize.height / tester.view.devicePixelRatio;
  final visibleBottom = screenHeight - tester.view.viewInsets.bottom;
  final rect = tester.getRect(find.widgetWithText(FilledButton, label));
  expect(rect.top, greaterThanOrEqualTo(0));
  expect(rect.bottom, lessThanOrEqualTo(visibleBottom));
}
