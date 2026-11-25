import 'package:asphalt/claim.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'fake_device.dart';
import 'journey.dart';

/// Usage: a draft claim on step 3
Future<void> aDraftClaimOnStep3(WidgetTester tester) async {
  final claim = claimJson(missing: const ['an accident photograph']);
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  await pumpJourney(tester, claim: Claim.fromJson(claim));
}
