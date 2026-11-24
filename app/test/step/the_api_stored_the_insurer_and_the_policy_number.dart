import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';

/// Usage: the API stored the insurer {'Example Insure'} and the policy number {'POL-0042'}
Future<void> theApiStoredTheInsurerAndThePolicyNumber(
  WidgetTester tester,
  String param1,
  String param2,
) async {
  final claim = fakeApi.claims[fakeClaimId]!;
  expect(claim['insurer_name'], param1);
  expect(claim['policy_number'], param2);
}
