import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journey.dart';

/// Usage: I answer {'Lee Naidoo'} on the witness question
Future<void> iAnswerOnTheWitnessQuestion(
  WidgetTester tester,
  String param1,
) async {
  await tester.enterText(find.byKey(const Key('witness-name-field')), param1);
  await tester.pumpAndSettle();
  await tapNext(tester);
}
