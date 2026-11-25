import 'package:asphalt/journey/steps.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the checklist does not tick {"Insurer's name"}
Future<void> theChecklistDoesNotTick(WidgetTester tester, String param1) async {
  final item = readinessItems.firstWhere((item) => item.label == param1);
  final tile = find.byKey(Key('checklist-${item.missing}'));
  expect(tile, findsOneWidget);
  expect(
    find.descendant(
      of: tile,
      matching: find.byIcon(Icons.radio_button_unchecked),
    ),
    findsOneWidget,
  );
}
