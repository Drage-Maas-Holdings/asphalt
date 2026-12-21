import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: {'Your safety comes first'} starts with the danger icon
Future<void> startsWithTheDangerIcon(WidgetTester tester, String text) async {
  final row = find
      .ancestor(of: find.text(text), matching: find.byType(Row))
      .first;
  final children = tester.widget<Row>(row).children;
  expect(children.first, isA<Icon>());
  expect((children.first as Icon).icon, Icons.warning_amber_rounded);
}
