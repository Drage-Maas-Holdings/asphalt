import 'package:flutter_test/flutter_test.dart';

/// Usage: I see the photograph question
Future<void> iSeeThePhotographQuestion(WidgetTester tester) async {
  expect(find.text('Add a photograph of the accident'), findsOneWidget);
}
