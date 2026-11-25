import 'package:flutter_test/flutter_test.dart';

/// Usage: I see the role question
Future<void> iSeeTheRoleQuestion(WidgetTester tester) async {
  expect(find.text('What was their role?'), findsOneWidget);
}
