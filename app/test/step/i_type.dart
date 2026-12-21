import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I type {'M1 North, Grayston exit'}
Future<void> iType(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('location-field')), text);
  await tester.pumpAndSettle();
}
