import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I type {'Rear-ended at the traffic light'} into the {'Brief description'} box
Future<void> iTypeIntoTheBox(
  WidgetTester tester,
  String text,
  String label,
) async {
  final key = '${label.toLowerCase().replaceAll(' ', '-')}-field';
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pumpAndSettle();
}
