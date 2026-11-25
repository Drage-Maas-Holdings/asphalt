import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I go back to the home
Future<void> iGoBackToTheHome(WidgetTester tester) async {
  // The header's back arrow walks from the open step to step 1, and from step 1 it closes
  // the journey.
  for (var taps = 0; taps < 6; taps++) {
    final back = find.byKey(const Key('header-back'));
    if (back.evaluate().isEmpty) return;
    await tester.tap(back);
    await tester.pumpAndSettle();
  }
  expect(find.byKey(const Key('header-back')), findsNothing);
}
