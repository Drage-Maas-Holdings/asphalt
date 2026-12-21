import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: typing {'N1 Bellville off-ramp south'} changes it
Future<void> typingChangesIt(WidgetTester tester, String param1) async {
  final field = find.byKey(const Key('location-field'));
  final before = tester.widget<TextField>(field).controller?.text;
  await tester.enterText(field, param1);
  await tester.pumpAndSettle();
  final after = tester.widget<TextField>(field).controller?.text;
  expect(after, param1);
  expect(after, isNot(before));
}
