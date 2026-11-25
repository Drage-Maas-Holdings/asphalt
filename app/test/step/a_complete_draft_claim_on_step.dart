import 'package:asphalt/claim.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'fake_device.dart';
import 'journey.dart';

/// Usage: a complete draft claim on step `<step>`
Future<void> aCompleteDraftClaimOnStep(WidgetTester tester, int step) async {
  final claim = completeClaim();
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  await pumpJourney(tester, claim: Claim.fromJson(claim));
  for (var current = 5; current > step; current--) {
    await tapBack(tester);
  }
  expect(find.text('Step $step of 5'), findsOneWidget);
}
