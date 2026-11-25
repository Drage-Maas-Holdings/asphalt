import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I add the dashcam reference {'SD card in the glovebox'} through its form
Future<void> iAddTheDashcamReferenceThroughItsForm(
  WidgetTester tester,
  String param1,
) async {
  await tester.tap(find.text('Add dashcam reference'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('dashcam-description-field')),
    param1,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}
