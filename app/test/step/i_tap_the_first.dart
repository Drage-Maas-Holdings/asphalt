import 'package:flutter_test/flutter_test.dart';

/// Usage: I tap the first {'Edit'}
Future<void> iTapTheFirst(WidgetTester tester, String param1) async {
  final target = find.text(param1).first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}
