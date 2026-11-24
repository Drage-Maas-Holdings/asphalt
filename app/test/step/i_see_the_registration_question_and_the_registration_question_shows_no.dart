import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I see the registration question, and the registration question shows no {'Back'}
Future<void> iSeeTheRegistrationQuestionAndTheRegistrationQuestionShowsNo(
  WidgetTester tester,
  String param1,
) async {
  expect(find.text('What is the registration?'), findsOneWidget);
  expect(find.widgetWithText(OutlinedButton, param1), findsNothing);
}
