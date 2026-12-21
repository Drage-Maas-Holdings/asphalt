import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the text under {'Add vehicle or person'} starts with the information icon
Future<void> theTextUnderStartsWithTheInformationIcon(
  WidgetTester tester,
  String param1,
) async {
  final row = find.byWidgetPredicate(
    (widget) =>
        widget is Row &&
        widget.children.isNotEmpty &&
        widget.children.first is Icon &&
        (widget.children.first as Icon).icon == Icons.info_outline,
  );
  expect(row, findsOneWidget);
  expect(
    tester.getRect(row).top,
    greaterThan(tester.getRect(find.text(param1)).bottom),
  );
}
