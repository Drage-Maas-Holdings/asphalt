import 'package:asphalt/claim.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_api.dart';
import 'fake_device.dart';
import 'journey.dart';

/// Usage: a draft claim missing {'the policy number'} on step 5
///
/// The "nothing missing" row builds a complete claim, which opens at step 5 on its own.
Future<void> aDraftClaimMissingOnStep5(
  WidgetTester tester,
  String missing,
) async {
  final claim = missing == 'nothing missing'
      ? completeClaim()
      : claimJson(missing: [missing]);
  fakeApi = FakeClaimsApi(claims: [claim]);
  fakeDevice = FakeDevice();
  await pumpJourney(tester, claim: Claim.fromJson(claim));
  for (var taps = 0; find.text('Step 5 of 5').evaluate().isEmpty; taps++) {
    expect(taps, lessThan(5), reason: 'the journey should reach step 5');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
  }
}
