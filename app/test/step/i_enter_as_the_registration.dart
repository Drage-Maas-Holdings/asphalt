import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I enter {'CA 123-456'} as the registration
Future<void> iEnterAsTheRegistration(WidgetTester tester, String param1) async {
  await tester.enterText(
    find.byKey(const Key('vehicle-registration-field')),
    param1,
  );
  await tester.pumpAndSettle();
}
