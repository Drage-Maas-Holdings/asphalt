import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the step has a scroll view
Future<void> theStepHasAScrollView(WidgetTester tester) async {
  expect(find.byType(SingleChildScrollView), findsOneWidget);
}
