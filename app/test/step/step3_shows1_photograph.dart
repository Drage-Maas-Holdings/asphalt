import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: step 3 shows 1 photograph
Future<void> step3Shows1Photograph(WidgetTester tester) async {
  expect(find.byKey(const Key('photo-tile')), findsOneWidget);
}
