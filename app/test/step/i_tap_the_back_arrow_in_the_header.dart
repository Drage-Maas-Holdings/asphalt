import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: I tap the back arrow in the header
Future<void> iTapTheBackArrowInTheHeader(WidgetTester tester) async {
  await tapBack(tester);
}
