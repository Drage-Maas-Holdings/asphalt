import 'package:flutter_test/flutter_test.dart';

/// Usage: step 2 opens
Future<void> step2Opens(WidgetTester tester) async {
  expect(find.text('Step 2 of 5'), findsOneWidget);
}
