import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I enter policy number {'POL-0042'}
Future<void> iEnterPolicyNumber(WidgetTester tester, String param1) async {
  await tester.enterText(find.byKey(const Key('policy-field')), param1);
  await tester.pumpAndSettle();
}
