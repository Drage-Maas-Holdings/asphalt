import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: I answer {'CA 123-456'} and {'Toyota Corolla'}
Future<void> iAnswerAnd(
  WidgetTester tester,
  String param1,
  String param2,
) async {
  await answerVehicle(tester, registration: param1, makeModel: param2);
}
