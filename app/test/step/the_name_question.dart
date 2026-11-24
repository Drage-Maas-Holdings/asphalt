import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: the name question
Future<void> theNameQuestion(WidgetTester tester) async {
  await openRoleQuestion(tester);
  await tester.tap(find.text('Driver'));
  await tester.pumpAndSettle();
  await tapNext(tester);
}
