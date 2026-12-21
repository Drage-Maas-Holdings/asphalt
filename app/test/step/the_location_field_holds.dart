import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the location field holds {'M1 North, Grayston exit'}
Future<void> theLocationFieldHolds(WidgetTester tester, String text) async {
  final field = tester.widget<TextField>(
    find.byKey(const Key('location-field')),
  );
  expect(field.controller?.text, text);
}
