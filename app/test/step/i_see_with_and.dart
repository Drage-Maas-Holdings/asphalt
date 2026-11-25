import 'package:flutter_test/flutter_test.dart';

/// Usage: I see {'Any other vehicle?'} with {'Yes, add one'} and {'No, continue'}
Future<void> iSeeWithAnd(
  WidgetTester tester,
  String param1,
  String param2,
  String param3,
) async {
  expect(find.text(param1), findsOneWidget);
  expect(find.text(param2), findsOneWidget);
  expect(find.text(param3), findsOneWidget);
}
