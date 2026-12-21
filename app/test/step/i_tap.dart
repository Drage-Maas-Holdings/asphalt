import 'package:flutter_test/flutter_test.dart';

/// Usage: I tap {'Start a new claim'}
///
/// Taps only when exactly one widget shows the text, so a tap cannot land on the wrong one.
Future<void> iTap(WidgetTester tester, String param1) async {
  final target = find.text(param1);
  expect(target, findsOneWidget);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}
