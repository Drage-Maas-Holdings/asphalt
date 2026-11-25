import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: a new journey
Future<void> aNewJourney(WidgetTester tester) async {
  setUpJourney();
  await pumpJourney(tester);
}
