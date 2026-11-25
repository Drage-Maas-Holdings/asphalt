import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I see the five pills
Future<void> iSeeTheFivePills(WidgetTester tester) async {
  const pills = [
    'Collision',
    'Single vehicle',
    'Hit and run',
    'Parked damage',
    'Other',
  ];
  for (final pill in pills) {
    expect(find.widgetWithText(ChoiceChip, pill), findsOneWidget);
  }
}
