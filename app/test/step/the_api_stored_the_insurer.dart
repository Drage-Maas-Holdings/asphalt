import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API stored the insurer {'Example Insure'}
Future<void> theApiStoredTheInsurer(WidgetTester tester, String param1) async {
  final claim = fakeApi.claims[fakeClaimId]!;
  expect(claim['insurer_name'], param1);
}
