import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: Back and Next are inside the visible area
Future<void> backAndNextAreInsideTheVisibleArea(WidgetTester tester) async {
  final screenHeight =
      tester.view.physicalSize.height / tester.view.devicePixelRatio;
  final visibleBottom = screenHeight - tester.view.viewInsets.bottom;
  // The primary button reads Next, or Skip while the answer is empty; both sit in the bar
  // beside Back.
  final buttons = [
    tester.getRect(find.byType(OutlinedButton)),
    tester.getRect(find.byType(FilledButton)),
  ];
  for (final rect in buttons) {
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.bottom, lessThanOrEqualTo(visibleBottom));
  }
}
