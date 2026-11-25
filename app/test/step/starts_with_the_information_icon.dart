import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: {'Keep your original recordings'} starts with the information icon
Future<void> startsWithTheInformationIcon(
  WidgetTester tester,
  String param1,
) async {
  final row = find
      .ancestor(of: find.text(param1), matching: find.byType(Row))
      .first;
  final children = tester.widget<Row>(row).children;
  expect(children.first, isA<Icon>());
  expect((children.first as Icon).icon, Icons.info_outline);
}
