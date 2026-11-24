import 'package:flutter_test/flutter_test.dart';

/// Usage: I tap {'Start a new claim'}
Future<void> iTap(WidgetTester tester, String param1) async {
  await tester.tap(find.text(param1));
  await tester.pumpAndSettle();
}
