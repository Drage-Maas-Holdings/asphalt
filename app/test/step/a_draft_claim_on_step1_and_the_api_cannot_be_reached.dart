import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: a draft claim on step 1 and the API cannot be reached
Future<void> aDraftClaimOnStep1AndTheApiCannotBeReached(
  WidgetTester tester,
) async {
  await pumpDraftWithUnreachableApi(tester, missing: const ['a vehicle']);
  await tapBack(tester);
}
