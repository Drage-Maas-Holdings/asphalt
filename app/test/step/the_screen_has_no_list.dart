import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the screen has no list
Future<void> theScreenHasNoList(WidgetTester tester) async {
  expect(find.byType(ListView), findsNothing);
}
