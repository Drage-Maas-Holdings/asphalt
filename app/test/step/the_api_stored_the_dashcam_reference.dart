import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API stored the dashcam reference {'SD card in the glovebox'}
Future<void> theApiStoredTheDashcamReference(
  WidgetTester tester,
  String param1,
) async {
  final refs = fakeApi.claims[fakeClaimId]!['dashcam_refs']! as List<Object?>;
  expect(refs, [
    {'description': param1},
  ]);
}
