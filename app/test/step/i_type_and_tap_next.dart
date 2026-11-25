import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journey.dart';

/// Usage: I type {'CA 123-456'} and tap Next
Future<void> iTypeAndTapNext(WidgetTester tester, String param1) async {
  await tester.enterText(
    find.byKey(const Key('vehicle-registration-field')),
    param1,
  );
  await tester.pumpAndSettle();
  await tapNext(tester);
}
