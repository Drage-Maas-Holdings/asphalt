import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: I tap the back arrow in the header until step 3
Future<void> iTapTheBackArrowInTheHeaderUntilStep3(WidgetTester tester) async {
  for (var taps = 0; taps < 5; taps++) {
    if (find.text('Step 3 of 5').evaluate().isNotEmpty) return;
    await tapBack(tester);
  }
  expect(find.text('Step 3 of 5'), findsOneWidget);
}
