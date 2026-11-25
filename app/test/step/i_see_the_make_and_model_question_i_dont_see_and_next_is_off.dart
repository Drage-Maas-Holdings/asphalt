import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I see the make and model question, I don't see {'Skip'}, and Next is off
Future<void> iSeeTheMakeAndModelQuestionIDontSeeAndNextIsOff(
  WidgetTester tester,
  String param1,
) async {
  expect(find.text('What is the make and model?'), findsOneWidget);
  expect(find.text(param1), findsNothing);
  final next = tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, 'Next'),
  );
  expect(next.onPressed, isNull);
}
