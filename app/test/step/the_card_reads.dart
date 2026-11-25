import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: the {'GP 987-654'} card reads {'Other vehicle'}
Future<void> theCardReads(
  WidgetTester tester,
  String param1,
  String param2,
) async {
  final card = find.ancestor(
    of: find.text(param1),
    matching: find.byType(Card),
  );
  expect(card, findsOneWidget);
  expect(
    find.descendant(of: card, matching: find.text(param2)),
    findsOneWidget,
  );
}
