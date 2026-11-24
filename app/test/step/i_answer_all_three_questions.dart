import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: I answer all three questions
Future<void> iAnswerAllThreeQuestions(WidgetTester tester) async {
  await pumpJourney(tester);
  await answerWhenAndWhere(tester);
  await tester.tap(find.text(journeyIncident));
  await tester.pumpAndSettle();
  await tapNext(tester);
}
