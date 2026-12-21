import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: {'Generate PDF claim pack'} is off
Future<void> isOff(WidgetTester tester, String label) async {
  final button = tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, label),
  );
  expect(button.onPressed, isNull, reason: 'the button should be off');
}
