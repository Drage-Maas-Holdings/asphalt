import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'i_tick_the_declaration.dart';

/// Usage: the box is {'ticked'} or {'not ticked'}
Future<void> theBoxIs(WidgetTester tester, String value) async {
  if (value == 'ticked') await iTickTheDeclaration(tester);
  final box = tester.widget<Checkbox>(
    find.descendant(
      of: find.byType(CheckboxListTile),
      matching: find.byType(Checkbox),
    ),
  );
  expect(box.value, value == 'ticked', reason: 'the box should be $value');
}
