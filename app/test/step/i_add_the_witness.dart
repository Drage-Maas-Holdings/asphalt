import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: I add the witness {'Lee Naidoo'}
Future<void> iAddTheWitness(WidgetTester tester, String param1) async {
  await tester.enterText(find.byKey(const Key('witness-name-field')), param1);
  final add = find.text('Add witness');
  await tester.dragUntilVisible(
    add,
    find.byType(ListView).first,
    const Offset(0, -120),
  );
  await tester.tap(add);
  await tester.pumpAndSettle();
}
