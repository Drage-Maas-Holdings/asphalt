import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: I answer where with {'N1 Bellville off-ramp'} and choose {'Hit and run'}
Future<void> iAnswerWhereWithAndChoose(
  WidgetTester tester,
  String param1,
  String param2,
) async {
  await pumpJourney(tester);
  await answerWhenAndWhere(tester, location: param1);
  await tester.tap(find.text(param2));
  await tester.pumpAndSettle();
  await tapNext(tester);
}
