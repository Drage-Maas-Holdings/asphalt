import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I choose {'Driver'}
Future<void> iChoose(WidgetTester tester, String param1) async {
  await tester.tap(find.widgetWithText(ChoiceChip, param1));
  await tester.pumpAndSettle();
}
