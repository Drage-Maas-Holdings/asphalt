import 'package:flutter_test/flutter_test.dart';

/// Usage: I see the registration question
Future<void> iSeeTheRegistrationQuestion(WidgetTester tester) async {
  expect(find.text('What is the registration?'), findsOneWidget);
}
