import 'package:asphalt/claim.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'fake_device.dart';
import 'journey.dart';

/// Usage: a draft claim missing {'the policy number'} on step 4
///
/// Name several missing items in one phrase, joined with " and ".
Future<void> aDraftClaimMissingOnStep4(
  WidgetTester tester,
  String missing,
) async {
  final claim = claimJson(missing: missing.split(' and '));
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  await pumpJourney(tester, claim: Claim.fromJson(claim));
  await walkForwardToStepFour(tester);
}
