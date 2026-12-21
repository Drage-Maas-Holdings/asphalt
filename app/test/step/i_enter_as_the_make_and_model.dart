import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I enter {'Toyota Corolla'} as the make and model
Future<void> iEnterAsTheMakeAndModel(WidgetTester tester, String param1) async {
  await tester.enterText(
    find.byKey(const Key('vehicle-make-model-field')),
    param1,
  );
  await tester.pumpAndSettle();
}
