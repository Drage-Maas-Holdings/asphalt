import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I tick the declaration
Future<void> iTickTheDeclaration(WidgetTester tester) async {
  final tile = find.byType(CheckboxListTile);
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}
