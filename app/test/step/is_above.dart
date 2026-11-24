import 'package:flutter_test/flutter_test.dart';

/// Usage: {'AS-BBBBBB'} is above {'AS-AAAAAA'}
Future<void> isAbove(WidgetTester tester, String param1, String param2) async {
  expect(
    tester.getTopLeft(find.text(param1)).dy,
    lessThan(tester.getTopLeft(find.text(param2)).dy),
  );
}
