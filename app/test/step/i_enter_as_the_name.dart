import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I enter {'Sam Dlamini'} as the name
Future<void> iEnterAsTheName(WidgetTester tester, String param1) async {
  await tester.enterText(find.byKey(const Key('person-name-field')), param1);
  await tester.pumpAndSettle();
}
