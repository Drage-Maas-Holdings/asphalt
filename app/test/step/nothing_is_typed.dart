import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: nothing is typed
Future<void> nothingIsTyped(WidgetTester tester) async {
  final field = tester.widget<TextField>(
    find.byKey(const Key('location-field')),
  );
  expect(field.controller?.text ?? '', isEmpty);
}
