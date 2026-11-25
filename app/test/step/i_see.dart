import 'package:flutter_test/flutter_test.dart';

/// Usage: I see {'Return to claim details'} {'once'} or {'never'}
Future<void> iSee(WidgetTester tester, String text, String times) async {
  expect(
    find.text(text),
    times == 'once' ? findsOneWidget : findsNothing,
    reason: 'the text should be seen $times',
  );
}
