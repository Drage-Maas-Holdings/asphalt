import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'i_tap.dart';
import 'journey.dart';

/// Usage: I choose {'Driver'}, answer {'Sam Dlamini'} and tap {'Skip'} on the phone
Future<void> iChooseAnswerAndTapOnThePhone(
  WidgetTester tester,
  String param1,
  String param2,
  String param3,
) async {
  await tester.tap(find.text(param1));
  await tester.pumpAndSettle();
  await tapNext(tester);
  await tester.enterText(find.byKey(const Key('person-name-field')), param2);
  await tester.pumpAndSettle();
  await tapNext(tester);
  await iTap(tester, param3);
}
