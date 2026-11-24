import 'package:flutter_test/flutter_test.dart';

/// Usage: I don't see {'Add photograph'} on the evidence step
Future<void> iDontSeeOnTheEvidenceStep(
  WidgetTester tester,
  String param1,
) async {
  await tester.tap(find.text('Back'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Back'));
  await tester.pumpAndSettle();
  expect(find.text('Step 3 of 5'), findsOneWidget);
  expect(find.text(param1), findsNothing);
}
