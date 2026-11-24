import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: I answer the three accident questions
Future<void> iAnswerTheThreeAccidentQuestions(WidgetTester tester) async {
  await answerWhenAndWhere(tester);
  await tester.tap(find.text(journeyIncident));
  await tester.pumpAndSettle();
  await tapNext(tester);
}
