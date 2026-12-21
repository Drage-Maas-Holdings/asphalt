import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I enter {'CAS 123/11/2026'} in the {'police-case-field'} field
Future<void> iEnterInTheField(
  WidgetTester tester,
  String param1,
  String param2,
) async {
  await tester.enterText(find.byKey(Key(param2)), param1);
  await tester.pumpAndSettle();
}
