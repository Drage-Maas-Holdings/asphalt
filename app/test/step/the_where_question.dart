import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: the where question
Future<void> theWhereQuestion(WidgetTester tester) async {
  setUpJourney();
  await pumpJourney(tester);
  await tapNext(tester);
}
