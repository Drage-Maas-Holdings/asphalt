import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: I answer when and where
Future<void> iAnswerWhenAndWhere(WidgetTester tester) async {
  await pumpJourney(tester);
  await answerWhenAndWhere(tester);
}
