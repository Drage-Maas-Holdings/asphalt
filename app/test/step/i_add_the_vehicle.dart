import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I add the vehicle {'CA 123-456'}
Future<void> iAddTheVehicle(WidgetTester tester, String param1) async {
  await tester.enterText(
    find.byKey(const Key('vehicle-registration-field')),
    param1,
  );
  await tester.enterText(
    find.byKey(const Key('vehicle-make-model-field')),
    'Toyota Corolla',
  );
  final add = find.text('Add vehicle');
  await tester.dragUntilVisible(
    add,
    find.byType(ListView).first,
    const Offset(0, -120),
  );
  await tester.tap(add);
  await tester.pumpAndSettle();
}
