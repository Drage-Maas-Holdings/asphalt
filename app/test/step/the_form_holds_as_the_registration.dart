import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the form holds {'CA 123-456'} as the registration
Future<void> theFormHoldsAsTheRegistration(
  WidgetTester tester,
  String param1,
) async {
  final field = tester.widget<TextField>(
    find.byKey(const Key('vehicle-registration-field')),
  );
  expect(field.controller!.text, param1);
}
