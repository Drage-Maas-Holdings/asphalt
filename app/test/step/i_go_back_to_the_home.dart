import 'package:flutter_test/flutter_test.dart';

/// Usage: I go back to the home
Future<void> iGoBackToTheHome(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}
