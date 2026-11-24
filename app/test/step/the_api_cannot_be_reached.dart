import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// Usage: the API cannot be reached
Future<void> theApiCannotBeReached(WidgetTester tester) async {
  // Keep the claims a Given already remembered, as a phone with no signal still has them.
  final claims = fakeApiIsSet
      ? fakeApi.claims.values.toList()
      : const <Map<String, Object?>>[];
  fakeApi = FakeClaimsApi(claims: claims, reachable: false);
  fakeDevice = FakeDevice();
}
