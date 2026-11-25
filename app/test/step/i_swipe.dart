import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I swipe {'left'}
Future<void> iSwipe(WidgetTester tester, String direction) async {
  final offset = direction == 'left'
      ? const Offset(-400, 0)
      : const Offset(400, 0);
  await tester.fling(find.byType(PageView), offset, 1000);
  await tester.pumpAndSettle();
}
