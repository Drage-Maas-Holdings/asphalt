import 'package:asphalt/claim.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'fake_device.dart';
import 'journey.dart';

/// Usage: a draft claim on step 1 and the API cannot be reached
Future<void> aDraftClaimOnStep1AndTheApiCannotBeReached(
  WidgetTester tester,
) async {
  final claim = claimJson(missing: const ['a vehicle']);
  fakeApi = FakeClaimsApi(claims: [claim], reachable: false);
  fakeDevice = FakeDevice();
  await pumpJourney(tester, claim: Claim.fromJson(claim));
  await tapBack(tester);
}
