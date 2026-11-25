import 'package:flutter_test/flutter_test.dart';

import 'journey.dart';

/// Usage: a draft claim on step 2 and the API cannot be reached
Future<void> aDraftClaimOnStep2AndTheApiCannotBeReached(WidgetTester tester) =>
    pumpDraftWithUnreachableApi(
      tester,
      missing: const ['a vehicle', 'a driver'],
    );
