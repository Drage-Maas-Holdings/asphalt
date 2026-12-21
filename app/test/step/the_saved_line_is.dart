import 'package:flutter_test/flutter_test.dart';

/// Usage: the saved line {'Your progress is saved automatically'} is "absent"
Future<void> theSavedLineIs(
  WidgetTester tester,
  String line,
  String shown,
) async {
  expect(find.text(line), shown == 'present' ? findsOneWidget : findsNothing);
}
