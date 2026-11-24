import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I add the dashcam reference {'SD card in the glovebox'}
Future<void> iAddTheDashcamReference(WidgetTester tester, String param1) async {
  await tester.enterText(find.byKey(const Key('dashcam-field')), param1);
  final add = find.text('Add dashcam reference');
  await tester.dragUntilVisible(
    add,
    find.byType(ListView).first,
    const Offset(0, -120),
  );
  await tester.tap(add);
  await tester.pumpAndSettle();
}
