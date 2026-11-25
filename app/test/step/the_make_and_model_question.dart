import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journey.dart';

/// Usage: the make and model question
Future<void> theMakeAndModelQuestion(WidgetTester tester) async {
  await openRegistrationQuestion(tester);
  await tester.enterText(
    find.byKey(const Key('vehicle-registration-field')),
    'CA 123-456',
  );
  await tester.pumpAndSettle();
  await tapNext(tester);
}
