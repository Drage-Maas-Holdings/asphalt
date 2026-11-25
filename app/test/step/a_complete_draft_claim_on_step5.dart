import 'package:asphalt/claim.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'fake_device.dart';
import 'journey.dart';

/// Usage: a complete draft claim on step 5
Future<void> aCompleteDraftClaimOnStep5(WidgetTester tester) async {
  final claim = completeClaim();
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  await pumpJourney(tester, claim: Claim.fromJson(claim));
  expect(find.text('Step 5 of 5'), findsOneWidget);
}
