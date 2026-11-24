import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: the driver sees {'Any other vehicle?'}
Future<void> theDriverSees(WidgetTester tester, String param1) async {
  await openRegistrationQuestion(tester);
  await answerVehicle(tester);
  expect(find.text(param1), findsOneWidget);
}
