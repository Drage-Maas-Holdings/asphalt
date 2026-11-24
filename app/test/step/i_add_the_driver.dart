import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I add the driver {'Sam Dlamini'}
Future<void> iAddTheDriver(WidgetTester tester, String param1) async {
  final driver = find.text('Driver');
  await tester.dragUntilVisible(
    driver,
    find.byType(ListView).first,
    const Offset(0, -120),
  );
  await tester.tap(driver);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('person-name-field')), param1);
  final add = find.text('Add person');
  await tester.dragUntilVisible(
    add,
    find.byType(ListView).first,
    const Offset(0, -120),
  );
  await tester.tap(add);
  await tester.pumpAndSettle();
}
