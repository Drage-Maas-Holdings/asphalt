import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I add the witness {'Lee Naidoo'} through its form
Future<void> iAddTheWitnessThroughItsForm(
  WidgetTester tester,
  String param1,
) async {
  await tester.tap(find.text('Add witness'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('witness-name-field')), param1);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}
