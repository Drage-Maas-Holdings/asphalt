import 'package:flutter_test/flutter_test.dart';

/// Usage: after Back I see {'N1 Bellville off-ramp'}
Future<void> afterBackISee(WidgetTester tester, String param1) async {
  // Let the error snackbar leave, so it no longer covers the bar.
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Back'));
  await tester.pumpAndSettle();
  expect(find.text(param1), findsOneWidget);
}
