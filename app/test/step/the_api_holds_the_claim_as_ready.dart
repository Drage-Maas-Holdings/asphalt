import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API holds the claim as ready
Future<void> theApiHoldsTheClaimAsReady(WidgetTester tester) async {
  expect(fakeApi.claims[fakeClaimId]!['status'], 'ready');
}
