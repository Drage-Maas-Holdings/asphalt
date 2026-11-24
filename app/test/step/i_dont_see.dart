import 'package:flutter_test/flutter_test.dart';

/// Usage: I don't see {'Back'}
Future<void> iDontSee(WidgetTester tester, String param1) async {
  expect(find.text(param1), findsNothing);
}
