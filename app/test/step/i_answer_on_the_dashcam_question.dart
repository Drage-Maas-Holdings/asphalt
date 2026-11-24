import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journey.dart';

/// Usage: I answer {'SD card in the glovebox'} on the dashcam question
Future<void> iAnswerOnTheDashcamQuestion(
  WidgetTester tester,
  String param1,
) async {
  await tester.enterText(find.byKey(const Key('dashcam-field')), param1);
  await tester.pumpAndSettle();
  await tapNext(tester);
}
