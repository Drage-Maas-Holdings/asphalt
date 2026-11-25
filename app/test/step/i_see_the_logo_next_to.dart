import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I see the logo next to {'Asphalt'}
Future<void> iSeeTheLogoNextTo(WidgetTester tester, String param1) async {
  final logo = find.byKey(const Key('app-logo'));
  expect(logo, findsOneWidget);
  final logoRect = tester.getRect(logo);
  expect(logoRect.size, const Size(28, 28));
  expect(logoRect.right, lessThan(tester.getRect(find.text(param1)).left));
}
